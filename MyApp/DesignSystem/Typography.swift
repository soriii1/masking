import SwiftUI

/// Figma "v2/…" 텍스트 스타일. 글꼴 이름을 여기 한 곳만 바꾸면 앱 전체가 바뀌어.
/// Mac에 이 글꼴이 없으면 시스템 글꼴로 자동 대체돼.
nonisolated enum Typo {
    static let family = "Yoon Childfundkorea DaeHan"

    static let lineM     = Font.custom(family, size: 16)  // v2/Line M (입력칸)
    static let lineS     = Font.custom(family, size: 14)  // v2/Line S (기록 줄)
    static let uiTitle   = Font.custom(family, size: 13)  // v2/UI Title
    static let uiBody    = Font.custom(family, size: 12)  // v2/UI Body
    static let caption   = Font.custom(family, size: 11)  // v2/UI Caption
    static let sfCaption = Font.system(size: 11)          // 시간, 단축키 (SF Pro)
    static let sfBody    = Font.system(size: 12)
}
