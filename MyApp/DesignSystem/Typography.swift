import SwiftUI
import CoreText

/// Figma "v2/…" 텍스트 스타일. 글꼴 이름을 여기 한 곳만 바꾸면 앱 전체가 바뀌어.
/// 글꼴 파일은 Resources/Fonts/에 있고, 앱 시작할 때 registerBundledFonts()로 등록해.
nonisolated enum Typo {
    /// .ttf 안의 PostScript 이름. Font.custom엔 이 이름을 넣는 게 제일 확실해.
    static let family = "YoonChildfundkoreaDaeHan"

    /// 앱에 같이 넣은 .ttf/.otf를 이 앱 안에서만 쓸 수 있게 등록.
    /// RN에서 react-native.config.js에 assets 폰트 등록하는 단계랑 같은 역할이야.
    static func registerBundledFonts() {
        let urls = ["ttf", "otf"].flatMap { Bundle.main.urls(forResourcesWithExtension: $0, subdirectory: nil) ?? [] }
        for url in urls {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    static let display   = Font.custom(family, size: 34)  // 메인 창 "12월"
    static let lineL     = Font.custom(family, size: 20)  // 메인 창 대표 줄
    static let lineM     = Font.custom(family, size: 16)  // v2/Line M (입력칸)
    static let lineS     = Font.custom(family, size: 14)  // v2/Line S (기록 줄)
    static let uiTitle   = Font.custom(family, size: 13)  // v2/UI Title
    static let uiBody    = Font.custom(family, size: 12)  // v2/UI Body
    static let caption   = Font.custom(family, size: 11)  // v2/UI Caption
    static let sfCaption = Font.system(size: 11)          // 시간, 단축키 (SF Pro)
    static let sfBody    = Font.system(size: 12)
    static let sfDay     = Font.system(size: 14)          // 캘린더 날짜 숫자
}
