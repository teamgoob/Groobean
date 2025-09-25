//
//  GroupInvitationListView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/5.
//

import SwiftUI

// MARK: - 사용자한테 온 그룹 초대 목록을 표시하는 뷰
struct GroupInvitationListView: View {
    var body: some View {
        VStack {
            // 뷰 제목
            Text("그룹 초대 목록")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(Constants.Colors.textColor)
                .padding(8)
            
            // 그룹 초대 리스트
            ScrollView(showsIndicators: true) {
                // 그룹 초대가 없는 경우
                if false {
                    VStack {
                        Text("도착한 그룹 초대가 없습니다.")
                            .font(.title2)
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding()
                        Constants.Images.mainImage
                            .resizable()
                            .logoImageStyle(margin: 160)
                    }
                } else {
                    ForEach(0..<5) { _ in
                        GroupInvitationCellView()
                    }
                }
            }
        }
        .background(Constants.Colors.backgroundColor)
        .customBackButton()
    }
}

#Preview {
    GroupInvitationListView()
}
