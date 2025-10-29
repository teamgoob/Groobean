//
//  GroupInvitationCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/12.
//

import SwiftUI
import Kingfisher

// MARK: - 그룹 초대 셀 뷰
// 사용자에게 온 그룹 초대 표시
struct GroupInvitationCellView: View {
    let invitationData: GroupInvitationCellData
    let refresh: () async -> Void
    let showToastMessage: (String) -> Void
    
    var body: some View {
        VStack {
            // MARK: - 초대 정보
            // 초대를 보낸 그룹장 이름, 그룹 이름, 보낸 시간 등 초대 정보 표시
            HStack {
                // 초대를 보낸 사용자 프로필 이미지
                // 프로필 이미지가 설정된 경우, 이미지 표시
                // 설정되지 않은 경우, 기본 이미지 표시
                if let profileImageUrl = invitationData.inviterProfileImageUrl, let url = URL(string: profileImageUrl) {
                    KFImage(url)
                        .resizable()
                        .frame(width: 25, height: 25)
                        .clipShape(Circle())
                } else {
                    Constants.Images.mainImage
                        .resizable()
                        .frame(width: 25, height: 25)
                        .clipShape(Circle())
                }
                
                // 초대를 보낸 사용자 이름
                Text("\(invitationData.inviterName)")
                Spacer()
                
                // 그룹 이름 표시
                Text("\(invitationData.groupName)")
                Spacer()
                
                // 초대를 보낸 시점 표시
                Text("\(invitationData.relativeTimeString)")
                    .foregroundStyle(.secondary)
            }
            .padding()
            // MARK: - 초대 수락 및 거절 버튼
            HStack {
                // 초대 수락 버튼
                Button {
                    // 초대 수락 및 초대 목록 다시 불러오기
                    Task {
                        await GroupManager.shared.acceptGroupInvitation(for: invitationData.id)
                        // 그룹 매니저에 저장된 초대 목록 업데이트
                        await GroupManager.shared.updateGroupInvitationList()
                        // 그룹 매니저에 저장된 초대 목록으로 뷰 모델의 초대 목록 업데이트
                        await refresh()
                        // 초대 수락 토스트 메세지 표시
                        showToastMessage("\(invitationData.groupName) 초대 수락)")
                    }
                } label: {
                    HStack {
                        Spacer()
                        Image(systemName: "checkmark.circle")
                            .resizable()
                            .foregroundStyle(Constants.Colors.textColor.opacity(0.8))
                            .frame(width: 17, height: 17)
                        Text("초대 수락")
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding(.trailing, 10)
                        Spacer()
                    }
                    .padding(.vertical, 10)
                    .background(Constants.Colors.primaryColor.opacity(0.8))
                }
                
                // 초대 거절 버튼
                Button {
                    // 초대 거절 및 초대 목록 다시 불러오기
                    Task {
                        await GroupManager.shared.rejectGroupInvitation(for: invitationData.id)
                        // 그룹 매니저에 저장된 초대 목록 업데이트
                        await GroupManager.shared.updateGroupInvitationList()
                        // 그룹 매니저에 저장된 초대 목록으로 뷰 모델의 초대 목록 업데이트
                        await refresh()
                        // 초대 거절 토스트 메세지 표시
                        showToastMessage("\(invitationData.groupName) 초대 거절")
                    }
                } label: {
                    HStack {
                        Spacer()
                        Image(systemName: "xmark.circle")
                            .resizable()
                            .foregroundStyle(Constants.Colors.textColor.opacity(0.8))
                            .frame(width: 17, height: 17)
                        Text("초대 거절")
                            .foregroundStyle(Constants.Colors.textColor)
                            .padding(.trailing, 10)
                        Spacer()
                    }
                    .padding(.vertical, 10)
                    .background(Constants.Colors.redColor.opacity(0.8))
                }
            }
        }
        .background(Constants.Colors.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.block))
        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}

#Preview {
    GroupInvitationCellView(invitationData: GroupInvitationCellData(id: "TeamGroobean", groupName: "Groobean", inviterProfileImageUrl: nil, inviterName: "콩돌이", date: Date()), refresh: { }, showToastMessage: { _ in })
}
