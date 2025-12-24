//
//  GroupInfoModifyingViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/10.
//

import Foundation

// MARK: - 그룹 정보 변경 뷰 모델
// 그룹 정보 변경에 필요한 정보 저장 및 그룹 정보 변경 메서드 정의
@Observable
final class GroupInfoModifyingViewModel {
    // 현재 그룹 정보
    var currentGroupData: GroupData = GroupData(id: "", name: "", ownerId: "", members: [:], description: "", createdAt: Date())
    // 새로운 그룹 이름
    var newGroupName: String = ""
    // 새로운 그룹 설명
    var newGroupDescription: String = ""
    // 그룹 이름 글자 수 제한
    let nameLengthLimit = 15
    // 그룹 설명 글자 수 제한
    let descriptionLengthLimit = 60
    // 그룹 생성 불가 토스트 메세지 표시 여부
    var showToast: Bool = false
    
    init(currentGroupId: String) {
        Task {
            self.currentGroupData = await GroupManager.shared.loadGroupData(for: currentGroupId) ?? GroupData(id: "", name: "", ownerId: "", members: [:], description: "", createdAt: Date())
            self.newGroupName = self.currentGroupData.name
            if let description = self.currentGroupData.description {
                self.newGroupDescription = description
            }
        }
    }
    
    // 새로운 그룹 정보로 변경하여 저장하기
    func saveNewGroupInfo() async {
        if !newGroupName.isEmpty, !newGroupDescription.isEmpty {
            if newGroupName.count <= nameLengthLimit, newGroupDescription.count <= descriptionLengthLimit {
                await GroupManager.shared.updateGroupData(with: GroupData(id: currentGroupData.id, name: newGroupName, ownerId: currentGroupData.ownerId, members: currentGroupData.members, description: newGroupDescription, createdAt: currentGroupData.createdAt), in: currentGroupData.id)
            }
        }
    }
}
