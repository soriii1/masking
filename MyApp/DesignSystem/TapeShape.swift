import SwiftUI

/// 양 끝이 톱니처럼 찢긴 마스킹테이프 모양.
/// Shape는 "path를 그리는 함수" 하나만 있으면 돼. RN에서 react-native-svg의 <Path d=…>를 코드로 짜는 느낌.
nonisolated struct TapeShape: Shape {
    var teeth = 4
    var depth: CGFloat = 3

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let step = rect.height / CGFloat(teeth)

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        // 오른쪽 끝: 위에서 아래로 톱니
        for i in 0..<teeth {
            let top = rect.minY + step * CGFloat(i)
            path.addLine(to: CGPoint(x: rect.maxX - depth, y: top + step / 2))
            path.addLine(to: CGPoint(x: rect.maxX, y: top + step))
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        // 왼쪽 끝: 아래에서 위로 톱니
        for i in 0..<teeth {
            let bottom = rect.maxY - step * CGFloat(i)
            path.addLine(to: CGPoint(x: rect.minX + depth, y: bottom - step / 2))
            path.addLine(to: CGPoint(x: rect.minX, y: bottom - step))
        }
        path.closeSubpath()
        return path
    }
}
