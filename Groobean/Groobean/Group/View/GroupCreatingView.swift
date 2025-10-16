//
//  GroupCreatingView.swift
//  Groobean
//
//  Created by 박선린 on 8/4/25.
//

import SwiftUI

// MARK: - 새로운 그룹을 생성하는 뷰
struct GroupCreatingView: View {
    // 뒤로 가기 기능
    @Environment(\.dismiss) var dismiss
    @State var viewModel = GroupCreatingViewModel()
    // 그룹 생성 후 이전 화면으로 돌아갈 때 수행할 메서드를 저장
    // nil인 경우 수행하지 않음
    var onDismiss: (() -> Void)?
    
    var body: some View {
        VStack {
            // 로고 이미지 표시
            Spacer()
            Constants.Images.mainImage
                .resizable()
                .logoImageStyle(margin: 128)
            Spacer()
            // 그룹 이름 입력 텍스트 필드
            // LargeTextFieldModifier 적용
            VStack(alignment: .leading) {
                Text("그룹 이름")
                    .padding(.horizontal, 20)
                TextField("그룹 이름 입력 (최대 \(viewModel.nameLengthLimit)자)", text: $viewModel.groupName)
                    .largeTextFieldStyle()
                    // 그룹 이름 글자 수가 설정한 제한을 넘지 않도록 구현
                    // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                    .onChange(of: viewModel.groupName) { oldValue, newValue in
                        if newValue.count > viewModel.nameLengthLimit {
                            viewModel.groupName = String(newValue.prefix(viewModel.nameLengthLimit))
                        }
                    }
                    
            }
            // 그룹 설명 입력 텍스트 에디터
            // ZStack으로 플레이스홀더 구현
            VStack(alignment: .leading) {
                Text("그룹 설명")
                    .padding(.horizontal, 20)
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $viewModel.groupDescription)
                        .frame(maxHeight: 200)
                        .padding(10)
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .padding(.horizontal)
                        // 그룹 설명 글자 수가 설정한 제한을 넘지 않도록 구현
                        // 제한을 넘을 경우 추가로 입력되는 내용 자르기
                        .onChange(of: viewModel.groupDescription) { oldValue, newValue in
                            if newValue.count > viewModel.descriptionLengthLimit {
                                viewModel.groupDescription = String(newValue.prefix(viewModel.descriptionLengthLimit))
                            }
                        }
                    
                    // 플레이스홀더
                    if viewModel.groupDescription.isEmpty {
                        Text("그룹 설명 입력 (최대 \(viewModel.descriptionLengthLimit)자)")
                            .foregroundColor(.secondary.opacity(0.5))
                            .padding(.horizontal, 29)
                            .padding(.top, 18)
                    }
                }
            }
            .padding(.top, 10)
            Spacer()
            // 그룹 생성하기 버튼
            // LargeButtonModifier 적용
            Button {
                Task {
                    // 그룹 이름을 입력하지 않은 경우
                    if viewModel.groupName.isEmpty {
                        // 그룹 이름 입력 토스트 메세지 출력
                        withAnimation {
                            // 기존 메세지 제거
                            viewModel.showToastDisabled = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                // 토스트 메세지 표시
                                viewModel.showToastDisabled = true
                            }
                        }
                    } else {
                        // 그룹 생성 및 해당 그룹 메인 탭 뷰로 이동
                        await viewModel.createGroup()
                        // 클로저를 전달 받은 경우 그룹 생성 완료 후 수행
                        onDismiss?()
                        // 뒤로 가기
                        dismiss()
                    }
                }
            } label: {
                Text("그룹 생성하기")
//                    .largeButtonStyle()
                    .floatingCapsuleStyle()
                    .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 커스텀 뒤로 가기 버튼
        .customBackButton()
        // 그룹 이름 입력 필요 토스트 메세지
        .toastMessage(isPresented: $viewModel.showToastDisabled, message: .constant("그룹 이름을 입력해주세요"))
        // 화면 빈 공간 터치 시 입력 키보드 내리기
        .hideKeyboardOnTap()
        // 뷰 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("새로운 그룹 생성하기")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    GroupCreatingView()
}
