//
//  TabBarItem.swift
//  Groobean
//
//  Created by 문주성 on 2025/9/19.
//

import SwiftUI

struct TabBarItem: View {
    let activeImage: String
    let inactiveImage: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(isSelected ? activeImage : inactiveImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 60, height: 60)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    HStack(spacing: 20) {
        TabBarItem(
            activeImage: "button_attend_active_kr",
            inactiveImage: "button_attend_inactive_kr",
            isSelected: true
        ) {}

        TabBarItem(
            activeImage: "button_board_active_kr",
            inactiveImage: "button_board_inactive_kr",
            isSelected: false
        ) {}
    }
    .padding()
    .background(Color.black.opacity(0.8))
    .cornerRadius(30)
}
