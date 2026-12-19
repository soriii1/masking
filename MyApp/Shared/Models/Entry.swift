import Foundation
import SwiftData

/// 줄 하나의 상태. Figma "Taped Line" 컴포넌트의 State와 같아.
nonisolated enum EntryStyle: String, Codable, CaseIterable {
    case plain   // 그냥 쓴 줄
    case taped   // 테이프 붙인 줄 (그날 대표 한 줄)
    case masked  // 안 비치는 테이프로 가린 줄
}

/// 테이프 색 6가지. 색 값은 DesignSystem/Palette.swift에 있어.
nonisolated enum TapeColor: String, Codable, CaseIterable, Identifiable {
    case yellow, mint, pink, sky, purple, orange

    var id: String { rawValue }

    var name: String {
        switch self {
        case .yellow: "노랑"
        case .mint: "민트"
        case .pink: "분홍"
        case .sky: "하늘"
        case .purple: "보라"
        case .orange: "주황"
        }
    }
}

/// 기록 한 줄. @Model을 붙이면 SwiftData가 이 클래스를 DB 테이블처럼 저장해줘.
@Model
final class Entry {
    var text: String
    var createdAt: Date
    var styleRaw: String
    var tapeColorRaw: String

    init(text: String, createdAt: Date = .now) {
        self.text = text
        self.createdAt = createdAt
        self.styleRaw = EntryStyle.plain.rawValue
        self.tapeColorRaw = TapeColor.yellow.rawValue
    }

    /// DB엔 문자열로 저장하고, 코드에선 enum으로 다루기 위한 통로.
    var style: EntryStyle {
        get { EntryStyle(rawValue: styleRaw) ?? .plain }
        set { styleRaw = newValue.rawValue }
    }

    var tapeColor: TapeColor {
        get { TapeColor(rawValue: tapeColorRaw) ?? .yellow }
        set { tapeColorRaw = newValue.rawValue }
    }
}
