import SwiftUI
import SwiftData

/// 메인 창 오른쪽: 고른 날의 대표 줄 + 다른 줄들 + 그날에 한 줄 더 쓰기(몰아 채우기).
struct DayDetail: View {
    let day: Date
    let allEntries: [Entry]

    @Environment(\.modelContext) private var context
    @AppStorage("tapeColor") private var tapeColor: TapeColor = .yellow
    @State private var draft = ""

    private var calendar: Calendar { .current }
    private var isToday: Bool { calendar.isDateInToday(day) }
    private var isFuture: Bool { calendar.startOfDay(for: day) > calendar.startOfDay(for: .now) }
    private var dayWord: String { isToday ? "오늘" : "이날" }

    /// 그날 쓴 줄, 최신순.
    private var dayEntries: [Entry] {
        EntryStats.entries(allEntries, on: day).sorted { $0.createdAt > $1.createdAt }
    }
    private var taped: Entry? { dayEntries.first { $0.style == .taped } }
    private var others: [Entry] { dayEntries.filter { $0.id != taped?.id } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(day, format: .dateTime.month().day().weekday(.wide))
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
                .padding(.bottom, 12)

            hero
                .padding(.bottom, 14)

            Rectangle().fill(Palette.divider).frame(height: 1)
                .padding(.bottom, 14)

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("\(dayWord) 쓴 다른 줄 · \(others.count)")
                        .font(Typo.caption)
                        .foregroundStyle(Palette.pencil)
                        .padding(.bottom, 6)
                    ForEach(others) { entry in
                        DetailRow(
                            entry: entry,
                            onTape: { EntryActions.toggleTape(entry, among: allEntries, color: tapeColor) },
                            onMask: { EntryActions.toggleMask(entry, color: tapeColor) }
                        )
                    }
                    if !isFuture {
                        input.padding(.top, 8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.never)

            Text("가려둔 줄은 위젯과 저장한 이미지에 나오지 않아요")
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
                .padding(.top, 12)
        }
        .padding(.horizontal, 28)
        .padding(.top, 30)
        .padding(.bottom, 28)
        // 날짜를 바꾸면 쓰던 글은 비워. RN의 useEffect(() => …, [day])랑 같아.
        .onChange(of: day) { draft = "" }
    }

    @ViewBuilder
    private var hero: some View {
        if let taped {
            VStack(alignment: .leading, spacing: 10) {
                HeroLine(entry: taped) {
                    EntryActions.toggleTape(taped, among: allEntries, color: tapeColor)
                }
                Text("\(taped.createdAt.hhmm) · \(dayWord) 붙인 줄")
                    .font(Typo.caption)
                    .foregroundStyle(Palette.pencil)
            }
        } else {
            Text(dayEntries.isEmpty
                 ? (isFuture ? "아직 오지 않은 날이에요" : "아직 아무것도 안 쓴 날이에요")
                 : "아래 줄에 마우스를 올리고 붙이기를 누르면 \(dayWord)의 테이프가 돼요")
                .font(Typo.uiBody)
                .foregroundStyle(Palette.pencil)
                .frame(minHeight: 34, alignment: .leading)
        }
    }

    private var input: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField(
                "",
                text: $draft,
                prompt: Text(isToday ? "오늘 한 줄 더" : "이날 있었던 한 줄").foregroundStyle(Palette.pencil)
            )
            .textFieldStyle(.plain)
            .font(Typo.lineS)
            .foregroundStyle(Palette.ink)
            .onSubmit(save)
            Rectangle().fill(Palette.divider).frame(height: 1)
        }
    }

    private func save() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        // 지난 날짜면 그날 날짜로 저장돼. 이게 "몰아 채우기".
        context.insert(Entry(text: text, createdAt: EntryStats.moment(on: day)))
        draft = ""
    }
}

/// 크게 보여주는 그날의 대표 줄. 마우스 올리면 "떼기".
private struct HeroLine: View {
    let entry: Entry
    let onUntape: () -> Void
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 8) {
            TapedLine(
                text: entry.text,
                style: entry.style,
                color: entry.tapeColor.color,
                font: Typo.lineL,
                lineHeight: 30
            )
            if hovering {
                ActionChip(title: "떼기", isPrimary: true, action: onUntape)
            }
            Spacer(minLength: 0)
        }
        .onHover { hovering = $0 }
    }
}

/// 다른 줄 한 행: 왼쪽 시간 + 줄. 마우스 올리면 붙이기/가리기.
private struct DetailRow: View {
    let entry: Entry
    let onTape: () -> Void
    let onMask: () -> Void
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 10) {
            Text(entry.createdAt.hhmm)
                .font(Typo.sfBody)
                .foregroundStyle(Palette.pencil)
                .frame(width: 34, alignment: .leading)
            TapedLine(text: entry.text, style: entry.style, color: entry.tapeColor.color)
            Spacer(minLength: 0)
            if hovering {
                ActionChip(title: "붙이기", isPrimary: true, action: onTape)
                ActionChip(title: entry.style == .masked ? "보이기" : "가리기", isPrimary: false, action: onMask)
            }
        }
        .frame(minHeight: 26)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
    }
}
