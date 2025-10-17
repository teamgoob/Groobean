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
                    GroupInvitationCellView(invitationData: invitation, refresh: viewModel.loadGroupInvitations, showToastMessage: viewModel.showToastMessage)
                }
            }
        }
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 페이지 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("그룹 초대 목록")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // 토스트 메세지 추가
        .toastMessage(isPresented: $viewModel.showToast, message: $viewModel.toastMessageString)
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
