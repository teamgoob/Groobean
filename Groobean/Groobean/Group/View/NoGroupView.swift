//
//  NoGroupView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/5.
//

import SwiftUI

// MARK: - 사용자가 속한 그룹이 없을 때 표시되는 뷰
// GroupCreatingView, GroupInvitationListView로 이동 가능
struct NoGroupView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Constants.Images.mainImage
                    .resizable()
                    .logoImageStyle(margin: 128)
                Text("현재 속한 그룹이 없습니다.")
                    .font(.headline)
                    .padding()
                
                // GroupCreatingView()로 이동하는 버튼
                NavigationLink {
                    GroupCreatingView()
                } label: {
                    Text("그룹 생성")
                        .font(.headline)
                        .foregroundColor(Constants.Colors.textColor)
                        .background(Constants.Colors.backgroundColor)
                        .padding(10)
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField).stroke(Constants.Colors.textColor, lineWidth: Constants.Sizes.borderLineWidth))
                }
            }
            .background(Constants.Colors.backgroundColor)
            // 네비게이션 바 색상 숨기기
            .toolbarBackground(.hidden, for: .navigationBar)
            // 우측 상단에 프로필 설정 버튼 추가
            .profileSettingButton()
        }
    }
}

#Preview {
    NoGroupView()
}
