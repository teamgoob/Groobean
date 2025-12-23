//
//  DashedDivider.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

import SwiftUI


// 선만 그리는 Shape
struct DashedLine: Shape {
    var lineWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let centerY = lineWidth / 2
        // 왼쪽 끝 → 오른쪽 끝까지 직선
        path.move(to: CGPoint(x: 0, y: centerY))
        path.addLine(to: CGPoint(x: rect.width, y: centerY))
        return path
    }
}


struct DashedDivider: View {
    var color: Color = .gray.opacity(0.5) // 점선 색상
    var dash: [CGFloat] = [6,3]             // 점선 패턴
    var lineWidth: CGFloat = 1            // 선 굵기

    var body: some View {
        DashedLine(lineWidth: lineWidth)
            .stroke(style: StrokeStyle(lineWidth: lineWidth, dash: dash)) // 점선 스타일
            .foregroundStyle(color)                                       // 선 색상
            .frame(height: lineWidth)                                     // 높이 고정
    }
}

#Preview {
    DashedDivider()
}
