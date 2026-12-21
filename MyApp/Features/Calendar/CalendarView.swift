import SwiftUI
import SwiftData
import AppKit

/// 메인 창 (Figma "Main Window"). 왼쪽 달력, 오른쪽 고른 날 자세히.
struct CalendarView: View {
    @Query(sort: \Entry.createdAt, order: .reverse) private var entries: [Entry]

    @State private var month = Date.now     // 보고 있는 달
    @State private var selected = Date.now  // 고른 날

    var body: some View {
        VStack(spacing: 0) {
            titleBar
            Rectangle().fill(Palette.divider).frame(height: 1)
            HStack(spacing: 0) {
                // $selected: 자식이 고른 날을 바꿀 수 있게 Binding으로 넘겨.
                MonthPanel(month: month, entries: entries, selected: $selected)
                    .frame(width: 444)
                Rectangle().fill(Palette.divider).frame(width: 1)
                DayDetail(day: selected, allEntries: entries)
            }
        }
        .frame(minWidth: 880, minHeight: 560)
        .background(Palette.surface)
        // 제목 막대 자리까지 우리가 직접 그려. 신호등 버튼만 시스템이 얹어줘.
        .ignoresSafeArea(.container, edges: .top)
    }

    private var titleBar: some View {
        ZStack {
            Text("마스킹")
                .font(Typo.uiTitle)
                .foregroundStyle(Palette.ink)
            HStack(spacing: 6) {
                Spacer()
                NavButton(title: "‹") { moveMonth(-1) }
                    .keyboardShortcut(.leftArrow, modifiers: .command)
                NavButton(title: "오늘") {
                    month = .now
                    selected = .now
                }
                .keyboardShortcut("t", modifiers: .command)
                NavButton(title: "›") { moveMonth(1) }
                    .keyboardShortcut(.rightArrow, modifiers: .command)
            }
            .padding(.trailing, 14)
        }
        .frame(height: 40)
        .background(Palette.paper)
    }

    private func moveMonth(_ value: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: value, to: month) {
            month = next
        }
    }
}

private struct NavButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typo.uiBody)
                .foregroundStyle(Palette.pencil)
                .padding(.horizontal, 4)
                .frame(height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview("Light") {
    CalendarView()
        .modelContainer(PreviewData.container)
        .environment(\.locale, Locale(identifier: "ko_KR"))
}

#Preview("Dark") {
    CalendarView()
        .modelContainer(PreviewData.container)
        .environment(\.locale, Locale(identifier: "ko_KR"))
        .preferredColorScheme(.dark)
}
