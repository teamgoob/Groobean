//
//  DashedDivider.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

import SwiftUI

struct DashedDivider: View {
    var color: Color = .gray.opacity(0.5)
    var dash: [CGFloat] = [5]
    var lineWidth: CGFloat = 1
    var horizontalPadding: CGFloat = 30
    
    var floatingButtonBackground: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color("#333333"))
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 2, y: 2)
    }

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width - horizontalPadding * 2
                path.move(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: width, y: 0))
            }
            .stroke(style: StrokeStyle(lineWidth: lineWidth, dash: dash))
            .foregroundColor(color)
            .frame(height: lineWidth)
            .padding(.horizontal, horizontalPadding)
        }
        .frame(height: lineWidth)
    }
}
#Preview {
    DashedDivider()
}
