//
//  GroupSendInvitationView.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/3.
//

import SwiftUI

// MARK: - 멤버 초대 뷰
// 그룹장이 다른 멤버를 초대하는 뷰
struct GroupSendInvitationView: View {
    @State var viewModel: GroupSendInvitationViewModel
    var body: some View {
        // 이메일 입력 텍스트필드
        // LargeTextFieldModifier 적용
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("멤버 초대")
                    .foregroundStyle(Constants.Colors.textColor)
                    .fontWeight(.bold)
                    .padding(.horizontal, 20)
                Text("초대할 멤버의 이메일을 입력하세요.")
                    .foregroundStyle(Constants.Colors.textColor)
                    .font(.caption)
                    .padding(.horizontal, 20)
                HStack {
                    TextField("", text: $viewModel.email)
                        .textInputAutocapitalization(.never)
                        .padding(12)
                    // 이메일 글자 수가 설정한 제한을 넘지 않도록 구현
                    // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                        .onChange(of: viewModel.email) { oldValue, newValue in
                            if newValue.count > viewModel.emailLengthLimit {
                                viewModel.email = String(newValue.prefix(viewModel.emailLengthLimit))
                            }
                        }
                    Button {
                        // 초대 전송
                        Task {
                            await viewModel.sendInvitation()
                        }
                    } label: {
                        // 초대 전송 버튼
                        Image(systemName: "paperplane")
                            .foregroundStyle(Constants.Colors.tintColor.opacity(0.7))
                            .padding(14)
                            .background(Constants.Colors.primaryColor)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField))
                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                    .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                .padding(.horizontal)
                Spacer()
            }
        }
        .padding(.top, 20)
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 페이지 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("\(viewModel.groupSettingData.name) 멤버 초대")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // 토스트 메세지 추가
        .toastMessage(isPresented: $viewModel.showToast, message: $viewModel.toastMessageString)
        // 커스텀 뒤로 가기 버튼
        .customBackButton()
        // 화면 빈 공간 터치 시 입력 키보드 내리기
        .hideKeyboardOnTap()
    }
}

#Preview {
    GroupSendInvitationView(viewModel: GroupSendInvitationViewModel(groupSettingData: GroupSelectingData(id: "TeamGroobean", name: "그루빈", isOwner: true)))
}
