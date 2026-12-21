import Foundation

/// 붙이기/가리기 규칙. 팝오버와 메인 창이 같이 써서 Shared에 둬.
/// RN에서 여러 화면이 import해서 쓰는 utils 함수 모음이랑 같아.
enum EntryActions {
    /// 붙이기: 하루 대표 테이프는 하나라서, 같은 날 다른 줄에 붙어 있던 테이프는 떼고 이 줄에 붙여.
    static func toggleTape(_ entry: Entry, among all: [Entry], color: TapeColor) {
        if entry.style == .taped {
            entry.style = .plain
            return
        }
        for other in EntryStats.entries(all, on: entry.createdAt) where other.style == .taped {
            other.style = .plain
        }
        entry.style = .taped
        entry.tapeColor = color
    }

    static func toggleMask(_ entry: Entry, color: TapeColor) {
        if entry.style == .masked {
            entry.style = .plain
        } else {
            entry.style = .masked
            entry.tapeColor = color
        }
    }
}
