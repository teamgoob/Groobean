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
//    var horizontalPadding: CGFloat = 10   // 좌우 여백

    var body: some View {
        DashedLine(lineWidth: lineWidth)
            .stroke(style: StrokeStyle(lineWidth: lineWidth, dash: dash)) // 점선 스타일
            .foregroundStyle(color)                                       // 선 색상
            .frame(height: lineWidth)                                     // 높이 고정
//            .padding(.horizontal, horizontalPadding)                      // 좌우 여백
    }
}
//struct DashedDivider: View {
//    var color: Color = .gray.opacity(0.5)
//    var dash: [CGFloat] = [6,3]
//    var lineWidth: CGFloat = 1
//    var horizontalPadding: CGFloat = 10
//    
////    var floatingButtonBackground: some View {
////        RoundedRectangle(cornerRadius: 20)
////            .fill(Color("#333333"))
////            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 2, y: 2)
////    }
//
//    var body: some View {
//        GeometryReader { geometry in
//            Path { path in
//                let width = geometry.size.width        // 전체 가용 폭
//                let centerY = lineWidth / 2            // 선이 또렷하도록 중심선에 그리기
//                
//                path.move(to: CGPoint(x: 0, y: 0))
//                path.addLine(to: CGPoint(x: width, y: centerY))
//            }
//            .stroke(style: StrokeStyle(lineWidth: lineWidth, dash: dash))
//            .foregroundColor(color)
//            .frame(height: lineWidth)
//        }
//        .frame(height: lineWidth)
//    }
//}
#Preview {
    DashedDivider()
}
