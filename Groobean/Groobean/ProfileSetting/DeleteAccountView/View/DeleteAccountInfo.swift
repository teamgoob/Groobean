//
//  DeleteAccountInfo.swift
//  Groobean
//
//  Created by 박선린 on 10/5/25.
//

import SwiftUI

struct DeleteAccountInfo: View {
    @Binding var identityVerificationView: Bool
    @Binding var showConfirmAlert: Bool
    var deleteAccountAndUserDataChange: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            // 안내 타이틀
            Text("회원 탈퇴 안내")
                .font(.title3)
                .bold()
                .padding(.bottom, 8)
            
            // 안내 문구
            Text("""
    회원 탈퇴 시 귀하의 개인정보(이메일, 이름, 프로필 사진 등)는 모두 삭제됩니다.
    
    다만 서비스의 안정성과 다른 사용자와의 기록 보존을 위해,
    귀하가 작성한 게시물·댓글·목표·일정 등은 삭제되지 않으며 작성자는 “탈퇴회원”으로 표시됩니다.
    """)
            .font(.body)
            .foregroundColor(.secondary)
            .lineSpacing(4)
            
            Divider()
            
            // 탈퇴 버튼
            Button(role: .destructive) {
                identityVerificationView = true
            } label: {
                Text("회원 탈퇴")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.headline)
                    .foregroundStyle(Constants.Colors.redColor)
                    .background(Constants.Colors.redColor.opacity(0.2))
                    .cornerRadius(Constants.CornerRadius.block)
            }
            .alert("정말 탈퇴하시겠습니까?", isPresented: $showConfirmAlert) {
                Button("탈퇴", role: .destructive) {
                    // 실제 탈퇴 로직 실행
                    print("계정 삭제 로직 실행")
                    deleteAccountAndUserDataChange()
                }
                Button("취소", role: .cancel) { }
            } message: {
                Text("탈퇴 후에는 계정을 복구할 수 없습니다.")
            }
        }
        .padding()
        .hideFloatingTabBarStacked()
    }
}

#Preview {
    DeleteAccountInfo(identityVerificationView:.constant(false), showConfirmAlert: .constant(false)) {
        print("프로뷰")
    }
}
