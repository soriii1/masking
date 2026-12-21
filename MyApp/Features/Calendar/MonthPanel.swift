import SwiftUI

/// 메인 창 왼쪽: "12월 2026" + 달력 격자 + 범례.
struct MonthPanel: View {
    let month: Date          // 보고 있는 달 (그 달의 아무 날)
    let entries: [Entry]
    @Binding var selected: Date

    private static let weekdays = ["일", "월", "화", "수", "목", "금", "토"]

    /// 일요일부터 시작하는 달력. computed property라 매번 계산돼 (JS의 getter).
    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 1
        return calendar
    }

    /// 기록을 날짜별로 묶어둔 것. JS의 lodash groupBy랑 같아.
    private var byDay: [Date: [Entry]] {
        Dictionary(grouping: entries) { calendar.startOfDay(for: $0.createdAt) }
    }

    /// 1일 앞을 빈칸(nil)으로 채워서 요일 칸을 맞춘 날짜 목록.
    private var cells: [Date?] {
        guard let first = calendar.dateInterval(of: .month, for: month)?.start,
              let days = calendar.range(of: .day, in: .month, for: month)
        else { return [] }
        let blanks = (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
        let dates = days.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: first) }
        return Array(repeating: nil, count: blanks) + dates
    }

    private let columns = Array(repeating: GridItem(.fixed(44), spacing: 12), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.bottom, 18)
            Text(summary)
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
                .padding(.bottom, 18)
            grid
            Spacer(minLength: 18)
            Text("테이프 = 붙인 줄 있는 날 · 점 = 쓰기만 한 날")
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
        }
        .padding(.horizontal, 32)
        .padding(.top, 28)
        .padding(.bottom, 28)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(month, format: .dateTime.month(.wide))
                .font(Typo.display)
                .foregroundStyle(Palette.ink)
            // String()으로 감싸야 "2,026"처럼 쉼표가 안 붙어.
            Text(String(calendar.component(.year, from: month)))
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Palette.pencil)
        }
    }

    private var summary: String {
        let isThisMonth = calendar.isDate(month, equalTo: .now, toGranularity: .month)
        let label = isThisMonth ? "이번 달" : month.formatted(.dateTime.month(.wide))
        let tapes = EntryStats.tapedDays(entries, inMonthOf: month, calendar: calendar)
        return "\(label) 테이프 \(tapes)장 · 연속 \(EntryStats.streak(entries))일"
    }

    private var grid: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 6) {
            ForEach(Self.weekdays, id: \.self) { name in
                Text(name)
                    .font(Typo.caption)
                    .foregroundStyle(Palette.pencil)
                    .frame(width: 44, height: 20)
            }
            // nil 칸이 섞여 있어서 순번(offset)을 id로 써.
            ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                if let date {
                    dayButton(date)
                } else {
                    Color.clear.frame(width: 44, height: 48)
                }
            }
        }
    }

    private func dayButton(_ date: Date) -> some View {
        let isFuture = calendar.startOfDay(for: date) > calendar.startOfDay(for: .now)
        return Button { selected = date } label: {
            DayCell(
                day: calendar.component(.day, from: date),
                mark: mark(for: date),
                isSelected: calendar.isDate(date, inSameDayAs: selected),
                isFuture: isFuture
            )
        }
        .buttonStyle(.plain)
        .disabled(isFuture)  // 미래 날짜는 아직 못 써
    }

    private func mark(for date: Date) -> DayCell.Mark {
        let dayEntries = byDay[calendar.startOfDay(for: date)] ?? []
        if let taped = dayEntries.first(where: { $0.style == .taped }) {
            return .tape(taped.tapeColor)
        }
        return dayEntries.isEmpty ? .none : .dot
    }
}
