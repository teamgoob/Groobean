//
//  NetworkErrorView.swift
//  Groobean
//
//  Created by 최명수 on 2025/11/6.
//

import SwiftUI

// MARK: - 네트워크 에러 표시 화면
struct NetworkErrorView: View {
    var body: some View {
        VStack {
            // 콩돌이 이미지 표시
            // LogoImageModifier 적용
            Constants.Images.mainImage
                .resizable()
                .logoImageStyle(margin: 100)
                .background(Constants.Colors.backgroundColor)
            // 네트워크 연결 상태 텍스트 표시
            HStack {
                Image(systemName: "wifi.slash")
                    .font(.title3)
                    .foregroundStyle(Constants.Colors.lightGrayColor)
                Text("인터넷 연결이 없습니다.")
                    .font(.title3)
                    .foregroundStyle(Constants.Colors.textColor)
            }
            .padding(.top, 30)
        }
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarBackground(.hidden)
    }
}

#Preview {
    NetworkErrorView()
}
