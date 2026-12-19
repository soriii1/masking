import SwiftUI

/// 팝오버의 기록 한 줄. 마우스를 올리면 시간 대신 붙이기/가리기 버튼이 떠 (Figma "Line Row / Hover").
struct EntryRow: View {
    let entry: Entry
    let onTape: () -> Void
    let onMask: () -> Void

    @State private var hovering = false

    var body: some View {
        HStack(spacing: 6) {
            TapedLine(text: entry.text, style: entry.style, color: entry.tapeColor.color)
            Spacer(minLength: 0)
            if hovering {
                ActionChip(title: entry.style == .taped ? "떼기" : "붙이기", isPrimary: true, action: onTape)
                ActionChip(title: entry.style == .masked ? "보이기" : "가리기", isPrimary: false, action: onMask)
            } else {
                Text(entry.createdAt, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                    .font(Typo.sfCaption)
                    .foregroundStyle(Palette.pencil)
                    .environment(\.locale, Locale(identifier: "en_GB"))  // 24시간 "19:42" 표기
            }
        }
        .padding(.trailing, 6)
        .padding(.vertical, 3)
        .frame(minHeight: 29)
        .background(hovering ? Color.primary.opacity(0.05) : .clear, in: RoundedRectangle(cornerRadius: 6))
        .onHover { hovering = $0 }   // 웹의 onMouseEnter/onMouseLeave를 합친 것
    }
}

private struct ActionChip: View {
    let title: String
    let isPrimary: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typo.caption)
                .foregroundStyle(isPrimary ? Palette.ink : Palette.pencil)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Palette.divider, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
