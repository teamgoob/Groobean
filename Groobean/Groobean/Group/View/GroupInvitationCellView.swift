//
//  GroupInvitationCellView.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/12.
//

import SwiftUI

// MARK: - 그룹 초대 셀 뷰
// 사용자에게 온 그룹 초대 표시
struct GroupInvitationCellView: View {
    var body: some View {
        HStack {
            // 초대를 보낸 사용자 프로필 이미지
            // 프로필 이미지가 설정된 경우, 이미지 표시
            // 설정되지 않은 경우, 기본 이미지 표시
            Constants.Images.mainImage
                .resizable()
                .frame(width: 25, height: 25)
                .clipShape(Circle())
            // 초대를 보낸 사용자 이름
            // 별명을 설정한 경우, 별명 표시
            // 설정하지 않은 경우, 이름 표시
            Text("콩돌이")
            Spacer()
            
            // 그룹 이름 표시
            Text("TeamGroobean")
            Spacer()
            
            // 초대 수락 버튼
            Button {
                // 초대 수락 기능 구현
            } label: {
                Image(systemName: "checkmark.circle")
                    .resizable()
                    .foregroundStyle(Constants.Colors.primaryColor)
                    .frame(width: 20, height: 20)
            }
            
            // 초대 삭제 버튼
            Button {
                // 초대 삭제 기능 구현
            } label: {
                Image(systemName: "xmark.circle")
                    .resizable()
                    .foregroundStyle(Color.red.opacity(0.7))
                    .frame(width: 20, height: 20)
            }
        }
        .padding()
        .background(Constants.Colors.backgroundColor)
        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}

#Preview {
    GroupInvitationCellView()
}
