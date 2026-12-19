import SwiftUI
import SwiftData

/// 메뉴바 팝오버 화면 (Figma "Popover / 쓰기 + 최근 2줄").
struct WriteView: View {
    // SwiftData에서 기록을 최신순으로 바로 읽어와. RN의 useQuery 훅 같은 거고, DB가 바뀌면 화면도 자동 갱신돼.
    @Query(sort: \Entry.createdAt, order: .reverse) private var entries: [Entry]
    @Environment(\.modelContext) private var context

    // UserDefaults에 저장되는 값. RN의 AsyncStorage + useState를 합친 느낌.
    @AppStorage("tapeColor") private var tapeColor: TapeColor = .yellow

    @State private var draft = ""
    @State private var showMenu = false
    @FocusState private var inputFocused: Bool

    private var todayEntries: [Entry] { EntryStats.entries(entries, on: .now) }

    private var lastWeek: (date: Date, entry: Entry)? {
        guard let date = Calendar.current.date(byAdding: .day, value: -7, to: .now),
              let entry = EntryStats.representative(of: EntryStats.entries(entries, on: date))
        else { return nil }
        return (date, entry)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            input
            footer
            divider
            todayHeader
            recentLines
            if let lastWeek {
                divider
                pastSection(lastWeek.date, lastWeek.entry)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(width: 320)
        .background(Palette.surface)
        .onAppear { inputFocused = true }
    }

    // MARK: - 조각들 (RN에서 컴포넌트를 작은 함수로 쪼개는 것처럼)

    private var header: some View {
        HStack(spacing: 10) {
            Text(Date.now, format: .dateTime.month().day().weekday(.wide))
                .font(Typo.uiTitle)
                .foregroundStyle(Palette.ink)
            Spacer(minLength: 0)
            Text("연속 \(EntryStats.streak(entries))일")
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
            Button { showMenu.toggle() } label: { MoreDots() }
                .buttonStyle(.plain)
                .popover(isPresented: $showMenu, arrowEdge: .bottom) {
                    TapeMenu(selection: $tapeColor)
                }
        }
    }

    private var input: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("", text: $draft, prompt: Text("지금 떠오른 한 줄").foregroundStyle(Palette.pencil))
                .textFieldStyle(.plain)
                .font(Typo.lineM)
                .foregroundStyle(Palette.ink)
                .frame(height: 24)
                .focused($inputFocused)
                .onSubmit(save)
            Rectangle()
                .fill(Palette.pencil)
                .frame(height: 1.5)
        }
        .padding(.top, 4)
    }

    private var footer: some View {
        HStack {
            Text("⌘ Enter  저장")
                .font(Typo.sfCaption)
                .foregroundStyle(Palette.pencil)
            Spacer()
            Button(action: save) {
                Text("적기")
                    .font(Typo.uiBody)
                    .foregroundStyle(Palette.paper)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Palette.ink, in: RoundedRectangle(cornerRadius: 7))
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: .command)
            .disabled(trimmedDraft.isEmpty)
            .opacity(trimmedDraft.isEmpty ? 0.5 : 1)
        }
    }

    private var todayHeader: some View {
        HStack {
            Text("오늘 · \(todayEntries.count)줄")
            Spacer()
            // 메인 창(캘린더)은 다음 단계에서 만들어. 지금은 자리만.
            Text("모두 보기  ›")
        }
        .font(Typo.caption)
        .foregroundStyle(Palette.pencil)
    }

    @ViewBuilder
    private var recentLines: some View {
        if todayEntries.isEmpty {
            Text("아직 오늘 붙인 줄이 없어요")
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
                .padding(.vertical, 6)
        } else {
            VStack(spacing: 4) {
                // 팝오버엔 최근 2줄만.
                ForEach(todayEntries.prefix(2)) { entry in
                    EntryRow(
                        entry: entry,
                        onTape: { toggleTape(entry) },
                        onMask: { toggleMask(entry) }
                    )
                }
            }
        }
    }

    private func pastSection(_ date: Date, _ entry: Entry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("지난주 오늘 · \(date.formatted(.dateTime.month().day()))")
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
            TapedLine(text: entry.text, style: entry.style, color: entry.tapeColor.color)
        }
    }

    private var divider: some View {
        Rectangle().fill(Palette.divider).frame(height: 1)
    }

    // MARK: - 동작

    private var trimmedDraft: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func save() {
        guard !trimmedDraft.isEmpty else { return }
        context.insert(Entry(text: trimmedDraft))  // insert만 하면 SwiftData가 알아서 저장해
        draft = ""
    }

    /// 붙이기: 그날 대표 줄은 하나라서, 다른 줄에 붙어 있던 테이프는 떼고 이 줄에 붙여.
    private func toggleTape(_ entry: Entry) {
        if entry.style == .taped {
            entry.style = .plain
            return
        }
        for other in EntryStats.entries(entries, on: entry.createdAt) where other.style == .taped {
            other.style = .plain
        }
        entry.style = .taped
        entry.tapeColor = tapeColor
    }

    private func toggleMask(_ entry: Entry) {
        if entry.style == .masked {
            entry.style = .plain
        } else {
            entry.style = .masked
            entry.tapeColor = tapeColor
        }
    }
}

/// Figma "Button / More": 3pt 점 세 개.
private struct MoreDots: View {
    var body: some View {
        HStack(spacing: 2.5) {
            ForEach(0..<3, id: \.self) { _ in
                Circle().fill(Palette.pencil).frame(width: 3, height: 3)
            }
        }
        .frame(width: 22, height: 22)
        .contentShape(Rectangle())
    }
}

#Preview("Light") {
    WriteView()
        .modelContainer(PreviewData.container)
        .environment(\.locale, Locale(identifier: "ko_KR"))
}

#Preview("Dark") {
    WriteView()
        .modelContainer(PreviewData.container)
        .environment(\.locale, Locale(identifier: "ko_KR"))
        .preferredColorScheme(.dark)
}

/// 미리보기용 가짜 데이터 (메모리에만 저장).
enum PreviewData {
    static let container: ModelContainer = {
        let container = try! ModelContainer(
            for: Entry.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let now = Date.now
        let sunset = Entry(text: "옥상에서 본 노을이 진짜 예뻤다", createdAt: now.addingTimeInterval(-3 * 3600))
        sunset.style = .taped
        container.mainContext.insert(sunset)
        container.mainContext.insert(Entry(text: "자습 끝나고 먹은 컵라면", createdAt: now.addingTimeInterval(-600)))
        let past = Entry(text: "중간고사 끝. 아무 생각 없이 잤다", createdAt: now.addingTimeInterval(-7 * 86400))
        past.style = .taped
        past.tapeColor = .mint
        container.mainContext.insert(past)
        return container
    }()
}
