import Foundation

/// 기록 목록에서 "오늘 줄", "연속 일수", "대표 줄"을 계산하는 함수 모음.
/// 위젯도 나중에 같은 계산을 쓰니까 Shared에 둬.
enum EntryStats {
    static func entries(_ all: [Entry], on day: Date, calendar: Calendar = .current) -> [Entry] {
        all.filter { calendar.isDate($0.createdAt, inSameDayAs: day) }
    }

    /// 연속으로 쓴 날 수. 오늘 아직 안 썼으면 어제부터 세.
    static func streak(_ all: [Entry], today: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(all.map { calendar.startOfDay(for: $0.createdAt) })
        var day = calendar.startOfDay(for: today)
        if !days.contains(day), let yesterday = calendar.date(byAdding: .day, value: -1, to: day) {
            day = yesterday
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    /// 그날의 대표 줄: 테이프 붙인 줄, 없으면 마지막에 쓴 줄. 가린 줄은 빼.
    static func representative(of dayEntries: [Entry]) -> Entry? {
        let visible = dayEntries.filter { $0.style != .masked }
        return visible.first { $0.style == .taped }
            ?? visible.max { $0.createdAt < $1.createdAt }
    }

    /// 지난 날짜에 몰아 쓸 때 저장할 시각. 그날 날짜 + 지금 시:분:초.
    /// 오늘이면 그냥 지금이야.
    static func moment(on day: Date, now: Date = .now, calendar: Calendar = .current) -> Date {
        if calendar.isDate(day, inSameDayAs: now) { return now }
        let time = calendar.dateComponents([.hour, .minute, .second], from: now)
        return calendar.date(
            bySettingHour: time.hour ?? 12, minute: time.minute ?? 0, second: time.second ?? 0, of: day
        ) ?? day
    }

    /// 그 달에 테이프 붙인 날 수.
    static func tapedDays(_ all: [Entry], inMonthOf month: Date, calendar: Calendar = .current) -> Int {
        let days = all
            .filter { $0.style == .taped && calendar.isDate($0.createdAt, equalTo: month, toGranularity: .month) }
            .map { calendar.startOfDay(for: $0.createdAt) }
        return Set(days).count
    }
}

extension Date {
    /// "19:42" 같은 24시간 표기.
    var hhmm: String {
        formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(Locale(identifier: "en_GB")))
    }
}
