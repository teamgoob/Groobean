//
//  GroupInvitationListViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/26.
//

import SwiftUI

// MARK: - 그룹 초대 목록 뷰 모델
// 그룹 초대 목록 저장 및 관련 메서드 정의
@Observable
final class GroupInvitationListViewModel {
    // 그룹 초대 셀 정보 배열
    var invitations: [GroupInvitationCellData] = []
    // 토스트 메세지 내용
    var toastMessageString: String = ""
    // 토스트 메세지 표시 여부
    var showToast: Bool = false
    
    // 그룹 초대 목록 불러오기
    func loadGroupInvitations() async {
        self.invitations = await GroupManager.shared.fetchGroupInvitations()
    }
    
    // 입력한 문자열을 토스트 메세지로 표시
    // GroupInvitationCellView에 전달하여 초대 수락 및 거절 시 호출
    func showToastMessage(_ message: String) {
        withAnimation {
            self.showToast = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.toastMessageString = message
                self.showToast = true
            }
        }
    }
}
