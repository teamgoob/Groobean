//
//  GroupInvitationListView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/5.
//

import SwiftUI

// MARK: - 사용자한테 온 그룹 초대 목록을 표시하는 뷰
struct GroupInvitationListView: View {
    @State var viewModel = GroupInvitationListViewModel()
    
    var body: some View {
        // 그룹 초대 리스트
        ScrollView(showsIndicators: true) {
            // 그룹 초대가 없는 경우
            if viewModel.invitations.isEmpty {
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
                ForEach(viewModel.invitations) { invitation in
                    GroupInvitationCellView(invitationData: invitation, refresh: viewModel.loadGroupInvitations)
                }
            }
        }
        .background(Constants.Colors.backgroundColor)
        // 뷰 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("그룹 초대 목록")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // 커스텀 뒤로 가기 버튼
        .customBackButton()
        // 뷰가 로드될 때 현재 사용자의 초대 목록 불러오기
        .task {
            await viewModel.loadGroupInvitations()
        }
    }
}

#Preview {
    GroupInvitationListView()
}
