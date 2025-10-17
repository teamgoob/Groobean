//
//  GroupInfoModifyingView.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/10.
//

import SwiftUI

// MARK: - 그룹 정보 변경 뷰
// 해당 그룹의 정보를 변경하는 뷰
struct GroupInfoModifyingView: View {
    // 뒤로 가기 기능
    @Environment(\.dismiss) var dismiss
    @State var viewModel: GroupInfoModifyingViewModel
    var body: some View {
        ScrollView {
            // 그룹 이름 입력 텍스트필드
            // LargeTextFieldModifier 적용
            VStack(alignment: .leading, spacing: 8) {
                Text("그룹 이름")
                    .foregroundStyle(Constants.Colors.textColor)
                    .fontWeight(.bold)
                    .padding(.horizontal, 20)
                Text("현재 이름: \(viewModel.currentGroupData.name)")
                    .foregroundStyle(Constants.Colors.textColor)
                    .font(.caption)
                    .padding(.horizontal, 20)
                TextField("변경할 이름을 입력하세요.", text: $viewModel.newGroupName)
                    .largeTextFieldStyle()
                // 그룹 이름 글자 수가 설정한 제한을 넘지 않도록 구현
                // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                    .onChange(of: viewModel.newGroupName) { oldValue, newValue in
                        if newValue.count > viewModel.nameLengthLimit {
                            viewModel.newGroupName = String(newValue.prefix(viewModel.nameLengthLimit))
                        }
                    }
            }
            
            // 그룹 설명 입력 텍스트필드
            // LargeTextFieldModifier 적용
            VStack(alignment: .leading, spacing: 8) {
                Text("그룹 설명")
                    .foregroundStyle(Constants.Colors.textColor)
                    .fontWeight(.bold)
                    .padding(.horizontal, 20)
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $viewModel.newGroupDescription)
                        .frame(minHeight: 200)
                        .padding(10)
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .padding(.horizontal)
                    // 그룹 설명 글자 수가 설정한 제한을 넘지 않도록 구현
                    // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                        .onChange(of: viewModel.newGroupDescription) { oldValue, newValue in
                            if newValue.count > viewModel.descriptionLengthLimit {
                                viewModel.newGroupDescription = String(newValue.prefix(viewModel.descriptionLengthLimit))
                            }
                        }
                    
                    // 플레이스홀더
                    if viewModel.newGroupDescription.isEmpty {
                        Text("그룹 설명 입력 (최대 \(viewModel.descriptionLengthLimit)자)")
                            .foregroundColor(.secondary.opacity(0.5))
                            .padding(.horizontal, 29)
                            .padding(.top, 18)
                    }
                }
                Spacer()
            }
            .padding(.top, 10)
        }
        .padding(.top, 20)
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 페이지 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("\(viewModel.currentGroupData.name) 정보 변경")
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
                    // 새로운 그룹 정보로 변경
                    Task {
                        await viewModel.saveNewGroupInfo()
                        // 뒤로 가기
                        dismiss()
                    }
                }
                .disabled(viewModel.newGroupName.isEmpty && viewModel.newGroupDescription.isEmpty)
            }
        }
        // 화면 빈 공간 터치 시 입력 키보드 내리기
        .hideKeyboardOnTap()
    }
}

#Preview {
    GroupInfoModifyingView(viewModel: GroupInfoModifyingViewModel(currentGroupId: "12345678"))
}
