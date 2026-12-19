import SwiftUI
import AppKit

// Figma "마스킹 v2" 변수 값 그대로. Light/Dark 두 값을 넣으면 시스템 모드에 맞춰 자동으로 바뀌어.
// RN의 useColorScheme()으로 분기하던 걸 색 자체가 알아서 해주는 느낌이야.

extension Color {
    nonisolated init(light: UInt32, dark: UInt32) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return nsColor(hex: isDark ? dark : light)
        })
    }
}

nonisolated private func nsColor(hex: UInt32) -> NSColor {
    NSColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: 1
    )
}

nonisolated enum Palette {
    static let paper   = Color(light: 0xF7F4EC, dark: 0x1C1B19)
    static let surface = Color(light: 0xFFFDF8, dark: 0x242320)
    static let ink     = Color(light: 0x1F1F1F, dark: 0xEDEAE2)
    static let pencil  = Color(light: 0x8A867D, dark: 0x8C887F)
    static let divider = Color(light: 0xE4DED0, dark: 0x3A3833)
}

extension TapeColor {
    /// Figma "형광펜/…" 변수. 다크모드는 밝은 글씨가 읽히게 어두운 값이야.
    nonisolated var color: Color {
        switch self {
        case .yellow: Color(light: 0xFFE14D, dark: 0x9C7F1A)
        case .mint:   Color(light: 0x9EEBC9, dark: 0x2F7A5C)
        case .pink:   Color(light: 0xFFB8D2, dark: 0x8E3D5C)
        case .sky:    Color(light: 0xA8D8FF, dark: 0x2F5F8A)
        case .purple: Color(light: 0xD4C2FF, dark: 0x5B4A8E)
        case .orange: Color(light: 0xFFC48A, dark: 0x94572A)
        }
    }
}
