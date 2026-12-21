import SwiftUI
import AppKit

/// ⋯ 버튼 메뉴 (Figma "Menu"). 지금은 테이프 색이랑 종료만.
/// 무늬, 이번 달 저장, 설정은 해당 단계에서 붙일 거야.
struct TapeMenu: View {
    // @Binding은 부모의 state를 받아서 같이 고치는 것. RN에서 value + onChange props를 한 번에 넘기는 느낌.
    @Binding var selection: TapeColor
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("테이프 색")
                .font(Typo.caption)
                .foregroundStyle(Palette.pencil)
                .padding(.leading, 9)
                .padding(.top, 4)
                .padding(.bottom, 2)

            HStack(spacing: 4) {
                ForEach(TapeColor.allCases) { color in
                    Button { selection = color } label: {
                        TapeShape(teeth: 3, depth: 2.5)
                            .fill(color.color)
                            .frame(width: 28, height: 16)
                            .frame(width: 36, height: 26)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Palette.ink, lineWidth: selection == color ? 1.5 : 0)
                            )
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(color.name)
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 2)
            .padding(.bottom, 4)

            Rectangle()
                .fill(Palette.divider)
                .frame(height: 1)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)

            Button { AppWindow.openMain(openWindow) } label: {
                HStack {
                    Text("메인 창 열기").font(Typo.uiBody).foregroundStyle(Palette.ink)
                    Spacer()
                    Text("⌘O").font(Typo.sfBody).foregroundStyle(Palette.pencil)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut("o")

            Rectangle()
                .fill(Palette.divider)
                .frame(height: 1)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)

            Button { NSApplication.shared.terminate(nil) } label: {
                HStack {
                    Text("마스킹 종료").font(Typo.uiBody).foregroundStyle(Palette.ink)
                    Spacer()
                    Text("⌘Q").font(Typo.sfBody).foregroundStyle(Palette.pencil)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut("q")
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 6)
        .frame(width: 248)
        .background(Palette.surface)
    }
}
