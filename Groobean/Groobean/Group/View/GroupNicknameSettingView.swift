//
//  GroupNicknameSettingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/3.
//

import SwiftUI

// MARK: - 그룹 내 별명 설정 뷰
// 사용자가 해당 그룹에서 사용할 별명을 설정하는 뷰
struct GroupNicknameSettingView: View {
    // 뒤로 가기 기능
    @Environment(\.dismiss) var dismiss
    @State var viewModel: GroupNicknameSettingViewModel
    
    var body: some View {
        // 별명 입력 텍스트필드
        // LargeTextFieldModifier 적용
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("별명")
                    .foregroundStyle(Constants.Colors.textColor)
                    .fontWeight(.bold)
                    .padding(.horizontal, 20)
                Text("현재 별명: \(viewModel.currentNickname)")
                    .foregroundStyle(Constants.Colors.textColor)
                    .font(.caption)
                    .padding(.horizontal, 20)
                TextField("변경할 별명을 입력하세요.", text: $viewModel.newNickname)
                    .largeTextFieldStyle()
                // 별명 글자 수가 설정한 제한을 넘지 않도록 구현
                // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                    .onChange(of: viewModel.newNickname) { oldValue, newValue in
                        if newValue.count > viewModel.nicknameLengthLimit {
                            viewModel.newNickname = String(newValue.prefix(viewModel.nicknameLengthLimit))
                        }
                    }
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
                Text("\(viewModel.groupSettingData.name) 별명 설정")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // 커스텀 뒤로 가기 버튼
        .customBackButton()
        // 저장 버튼
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("저장") {
                    // 새로운 별명으로 변경
                    Task {
                        await viewModel.saveNickname()
                        // 비속어 검증 실패 시 화면을 닫지 않음
                        if !viewModel.showError {
                            dismiss()
                        }
                    }
                }
                .disabled(viewModel.newNickname.isEmpty || viewModel.newNickname == viewModel.currentNickname)
            }
        }
        // 화면 빈 공간 터치 시 입력 키보드 내리기
        .hideKeyboardOnTap()
        // 비속어 필터 에러 알림
        .profanityAlert(
            isPresented: $viewModel.showError,
            message: viewModel.errorMessage
        )
    }
}

#Preview {
    GroupNicknameSettingView(viewModel: GroupNicknameSettingViewModel(groupSettingData: GroupSelectingData(id: "TeamGroobean", name: "그루빈", isOwner: true)))
}
