//
//  GroupCreatingView.swift
//  Groobean
//
//  Created by 박선린 on 8/4/25.
//

import SwiftUI

// MARK: - 새로운 그룹을 생성하는 뷰
struct GroupCreatingView: View {
    // 텍스트 에디터 내용 저장을 위한 임시 상태 값
    @State var textEditorContent: String = ""
    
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
                TextField("그룹 이름 입력", text: .constant(""))
                    .largeTextFieldStyle()
            }
            // 그룹 설명 입력 텍스트 에디터
            // ZStack으로 플레이스홀더 구현
            VStack(alignment: .leading) {
                Text("그룹 설명")
                    .padding(.horizontal, 20)
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $textEditorContent)
                        .frame(maxHeight: 200)
                        .padding(10)
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
                        .padding(.horizontal)
                    
                    // 플레이스홀더
                    if textEditorContent.isEmpty {
                        Text("그룹 설명 입력")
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
                // 그룹 생성 기능
                // 멤버 초대 화면으로 이동
            } label: {
                Text("그룹 생성하기")
                    .largeButtonStyle()
            }
        }
        .padding(.vertical)
        .customBackButton()
    }
}

#Preview {
    GroupCreatingView()
}
