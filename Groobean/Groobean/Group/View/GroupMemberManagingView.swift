//
//  GroupMemberManagingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/10.
//

import SwiftUI
import Kingfisher

// MARK: - 그룹 멤버 관리 뷰
// 그룹장이 그룹 멤버를 확인하고 관리하는 뷰
struct GroupMemberManagingView: View {
    @State var viewModel: GroupMemberManagingViewModel
    var body: some View {
        ScrollView {
            if viewModel.groupMemberList.isEmpty {
                VStack {
                    Text("그룹에 멤버가 없습니다.")
                        .font(.title2)
                        .foregroundStyle(Constants.Colors.textColor)
                        .padding()
                    Constants.Images.mainImage
                        .resizable()
                        .logoImageStyle(margin: 160)
                }
            } else {
                ForEach(viewModel.groupMemberList) { memberData in
                    HStack {
                        HStack {
                            // 프로필 이미지가 설정된 경우, 이미지 표시
                            // 설정되지 않은 경우, 기본 이미지 표시
                            if let profileImageUrl = memberData.profileImageUrl, let url = URL(string: profileImageUrl) {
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
                            // 그룹 내 별명 표시
                            Text("\(memberData.nickname)")
                            Spacer()
                        }
                        .padding()
                        .background(Constants.Colors.backgroundColor)
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.block).stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .padding(.horizontal)
                        
                        // 멤버 추방 버튼
                        Button {
                            // 멤버 추방 alert 창 표시
                            viewModel.showAlert = true
                        } label: {
                            Image(systemName: "trash.fill")
                                .foregroundStyle(Constants.Colors.backgroundColor)
                                .padding(12)
                                .background(Constants.Colors.redColor)
                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                                .padding(.trailing)
                        }
                        .alert("정말로 \(memberData.nickname) 님을 그룹에서 추방하시겠습니까?", isPresented: $viewModel.showAlert) {
                            Button("취소", role: .cancel) { }
                            Button("확인", role: .destructive) {
                                // 멤버 추방 메서드 호출
                                Task {
                                    await viewModel.removeMember(memberData.id)
                                }
                            }
                        } message: {
                            Text("다시 초대할 수 있습니다.")
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(.top, 20)
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 페이지 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("\(viewModel.groupSettingData.name) 멤버 관리")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // 커스텀 뒤로 가기 버튼
        .customBackButton()
    }
}

#Preview {
    GroupMemberManagingView(viewModel: GroupMemberManagingViewModel(groupSettingData: GroupSelectingData(id: "123", name: "그루빈", isOwner: true)))
}
