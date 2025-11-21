//
//  EULAView.swift
//  Groobean
//
//  Created by 최명수 on 2025/11/20.
//

import SwiftUI

// MARK: - 최종 사용자 라이선스 계약 동의 뷰
struct EULAView: View {
    @Environment(\.navigationPath) var path
    @State private var isKorean: Bool = true
    @State private var isAgreed: Bool = false

    // MARK: - EULA 제목
    private let titleKR: String = "최종 사용자 라이선스 이용 약관 (EULA)"
    private let titleEN: String = "End User License Agreement (EULA)"
    
    // MARK: - EULA 내용
    private let headerKR: String = "본 서비스는 사용자 생성 콘텐츠(User-Generated Content, 이하 “UGC”)를 포함하고 있으며, 건전한 커뮤니티 환경을 유지하기 위해"
    private let headerEN: String = "This service includes User-Generated Content (“UGC”). To maintain a safe and positive community environment,"
    private let highlightKR: String = "다음과 같은 무관용 정책을 적용합니다."
    private let highlightEN: String = "the following Zero-Tolerance Policy applies:"
    private let eulaKR = """
1. 무관용 원칙
불법적, 유해하거나 타인을 비방·괴롭히는 콘텐츠, 또는 악의적 목적의 활동에 대해서는 경고 없이 계정을 제한하거나 삭제할 수 있습니다.

2. 사용자 의무
사용자는 타인의 권리를 침해하거나 커뮤니티 가이드라인을 위반하는 콘텐츠를 게시해서는 안 됩니다.

3. 신고 및 차단 기능
사용자는 부적절한 콘텐츠나 사용자를 신고할 수 있으며, 필요 시 해당 사용자를 차단할 수 있습니다.

4. 모니터링 및 조치
서비스 제공자는 커뮤니티 안전을 위해 UGC를 모니터링할 수 있으며, 약관 위반 시 콘텐츠 삭제, 이용 제한, 계정 정지 등의 조치를 취할 수 있습니다.

5. 개정 및 동의
본 약관은 변경될 수 있으며, 서비스를 이용하는 것은 본 약관에 동의함을 의미합니다.
"""

    private let eulaEN = """
1. Zero-Tolerance Policy
Any illegal, harmful, abusive, harassing, or malicious behavior or content may result in immediate account restriction or removal without prior notice.

2. User Responsibilities
Users must not post content that violates the rights of others or breaches the community guidelines.

3. Reporting and Blocking
Users may report inappropriate content or users and may block users when necessary.

4. Monitoring and Enforcement
The service provider may monitor UGC to ensure community safety. Violations may result in content removal, feature limitations, or account suspension.

5. Modification and Acceptance
This agreement may be updated. Continued use of the service constitutes acceptance of the latest version of this agreement.
"""

    var body: some View {
        VStack {
            // 제목
            Text(isKorean ? titleKR : titleEN)
                .font(.title3)
                .fontWeight(.bold)
                .padding()
            
            // 언어 선택
            Picker("Language toggle", selection: $isKorean) {
                Text("한국어").tag(true)
                Text("English").tag(false)
            }
            .pickerStyle(.segmented)
            .onAppear {
                UISegmentedControl.appearance().backgroundColor = UIColor(Constants.Colors.primaryColor)
            }
            .padding(.horizontal)

            // EULA 약관 내용
            ScrollView {
                VStack {
                    Text(isKorean ? headerKR : headerEN)
                        .padding(.vertical, 8)
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(isKorean ? highlightKR : highlightEN)
                        .padding(.vertical, 8)
                        .font(.body)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(isKorean ? eulaKR : eulaEN)
                        .padding(.vertical, 8)
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
            }
            .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth))
            .padding(.horizontal)
            .padding(.vertical, 8)

            // 약관 동의 버튼
            HStack {
                Text(isKorean ? "약관에 동의합니다." : "I agree to the terms.")
                Spacer()
                Button {
                    isAgreed.toggle()
                } label: {
                    Image(systemName: isAgreed ? "checkmark.square" : "square")
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Constants.Colors.primaryColor)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical)
            
            // 계속하기 버튼
            Button {
                path.wrappedValue.append("signup")
            } label: {
                Text(isKorean ? "계속하기" : "Continue")
                    .floatingCapsuleStyle(background: isAgreed ? Constants.Colors.tintColor : Constants.Colors.lightGrayColor)
            }
            .disabled(!isAgreed)
            .padding()
        }
        .background(Constants.Colors.backgroundColor)
        // 네비게이션 바 색상 숨기기
        .toolbarBackground(.hidden, for: .navigationBar)
        // 뷰 제목 설정
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("EULA")
                    .font(.title2)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .customBackButton()
    }
}

#Preview {
    EULAView()
}
