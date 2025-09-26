//
//  CustomFloatingTabView.swift
//  Groobean
//
//  Created by 문주성 on 2025/9/19.
//

import SwiftUI

struct CustomFloatingTabView: View {
    @Binding var selectedTab: Int

    private let tabItems = [
        ("button_attend_active_kr", "button_attend_inactive_kr"),     // 0: 출석
        ("button_board_active_kr", "button_board_inactive_kr"),       // 1: 게시판
        ("button_goal_active_kr", "button_goal_inactive_kr"),         // 2: 목표
        ("button_plan_active_kr", "button_plan_inactive_kr"),         // 3: 일정
        ("button_profile_active_kr", "button_profile_inactive_kr")    // 4: 프로필
    ]
    
    var body: some View {
        HStack {
            ForEach(0..<tabItems.count, id: \.self) { index in
                TabBarItem(
                    activeImage: tabItems[index].0,
                    inactiveImage: tabItems[index].1,
                    isSelected: selectedTab == index
                )
                {
                    selectedTab = index
                }
                if index < tabItems.count - 1 {
                                        Spacer()
                                    }
            }
            
        }
        .padding(10)
        .background(Constants.Colors.tintColor.opacity(0.8))
        .cornerRadius(40)
        .shadow(color: Constants.Colors.tintColor.opacity(0.3), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 20)
        
        //        .padding(.horizontal, 16)
        //        .padding(.vertical, 12)
        //        .background(Color.black.opacity(0.8))
        //        .cornerRadius(30)
        //        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
        //        .padding(.horizontal, 20)
        //        .padding(.bottom, -12)
    }
    
}

#Preview {
    @Previewable @State var selectedTab = 0

    return VStack {
        Spacer()
        CustomFloatingTabView(selectedTab: $selectedTab)
    }
    .background(Color.gray.opacity(0.1))
}
