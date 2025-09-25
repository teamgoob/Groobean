//
//  GroupInvitationListViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/26.
//

import Foundation

// MARK: - 그룹 초대 목록 뷰 모델
// 그룹 초대 목록 저장 및 관련 메서드 정의
@Observable
final class GroupInvitationListViewModel {
    // 그룹 초대 셀 정보 배열
    var invitations: [GroupInvitationCellData] = []
    
    // 그룹 초대 목록 불러오기
    func loadGroupInvitations() async {
        self.invitations = await GroupManager.shared.fetchGroupInvitations()
    }
}
