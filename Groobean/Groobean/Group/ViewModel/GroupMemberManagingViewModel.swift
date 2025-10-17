//
//  GroupMemberManagingViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/10.
//

import Foundation

// MARK: - 그룹 멤버 관리 뷰 모델
// 그룹 멤버 관리에 필요한 정보 저장 및 그룹 멤버 관리 메서드 정의
@Observable
final class GroupMemberManagingViewModel {
    // 현재 설정 중인 그룹의 정보
    let groupSettingData: GroupSelectingData
    // 현재 그룹의 멤버 목록
    var groupMemberList: [GroupMemberManagingData] = []
    // alert 창 표시 여부
    var showAlert: Bool = false
    
    init(groupSettingData: GroupSelectingData) {
        self.groupSettingData = groupSettingData
        Task {
            // 멤버 목록 초기화
            self.groupMemberList = await GroupManager.shared.getMemberList(in: groupSettingData.id)
        }
    }
    
    // 멤버 추방하기
    func removeMember(_ memberId: String) async {
        // GroupManager의 removeMember 메서드를 호출
        await GroupManager.shared.removeMember(from: groupSettingData.id, userId: memberId)
        // 멤버 목록 초기화
        self.groupMemberList = await GroupManager.shared.getMemberList(in: groupSettingData.id)
    }
}
