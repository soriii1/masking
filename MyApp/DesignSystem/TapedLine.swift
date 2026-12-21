import SwiftUI

/// Figma "Taped Line" 컴포넌트. Plain / Taped / Masked 세 상태.
/// RN으로 치면 props 받는 재사용 컴포넌트야.
struct TapedLine: View {
    let text: String
    let style: EntryStyle
    let color: Color
    var font: Font = Typo.lineS
    var lineHeight: CGFloat = 21   // 14pt × 1.5

    /// 가린 줄을 눌렀을 때만 잠깐 보여줌. @State는 useState랑 같아.
    @State private var revealed = false

    private var isHidden: Bool { style == .masked && !revealed }

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .frame(height: lineHeight)
            .opacity(isHidden ? 0 : 1)
            .padding(.horizontal, 9)
            .padding(.vertical, 1)
            .background {
                if style != .plain {
                    TapeShape()
                        .fill(color.opacity(style == .masked ? 1 : 0.9))
                        .padding(.vertical, 2)
                }
            }
            .overlay(alignment: .leading) {
                if isHidden {
                    Text("가려둔 줄 · 눌러서 보기")
                        .font(Typo.caption)
                        .foregroundStyle(Palette.pencil)
                        .padding(.leading, 12)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if style == .masked { revealed.toggle() }
            }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 12) {
        TapedLine(text: "옥상에서 본 노을이 진짜 예뻤다", style: .taped, color: TapeColor.yellow.color)
        TapedLine(text: "자습 끝나고 먹은 컵라면", style: .plain, color: TapeColor.yellow.color)
        TapedLine(text: "비밀 한 줄", style: .masked, color: TapeColor.pink.color)
    }
    .padding()
    .background(Palette.surface)
}
