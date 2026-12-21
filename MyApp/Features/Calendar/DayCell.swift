import SwiftUI

/// Figma "Day Cell v2". 날짜 숫자 + 아래 표시(테이프 / 점 / 회색 줄).
struct DayCell: View {
    /// enum에 값을 같이 담을 수 있어(associated value). TS의 { kind: "tape", color } 유니언 타입이랑 비슷해.
    enum Mark {
        case tape(TapeColor)  // 붙인 줄 있는 날
        case dot              // 쓰기만 한 날
        case none             // 안 쓴 날
    }

    let day: Int
    let mark: Mark
    let isSelected: Bool
    let isFuture: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text("\(day)")
                .font(Typo.sfDay.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isFuture ? Palette.pencil : Palette.ink)
            indicator
                .frame(height: 6)
        }
        .frame(width: 44, height: 48)
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: 10).stroke(Palette.ink, lineWidth: 1.5)
            }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var indicator: some View {
        switch mark {
        case .tape(let color):
            TapeShape(teeth: 2, depth: 1.5)
                .fill(color.color)
                .frame(width: 22, height: 6)
        case .dot:
            Circle().fill(Palette.pencil).frame(width: 3, height: 3)
        case .none:
            Capsule().fill(Palette.divider).frame(width: 18, height: 2)
        }
    }
}

#Preview {
    HStack {
        DayCell(day: 16, mark: .tape(.yellow), isSelected: false, isFuture: false)
        DayCell(day: 16, mark: .dot, isSelected: false, isFuture: false)
        DayCell(day: 16, mark: .tape(.yellow), isSelected: true, isFuture: false)
        DayCell(day: 16, mark: .none, isSelected: false, isFuture: true)
    }
    .padding()
    .background(Palette.surface)
}
