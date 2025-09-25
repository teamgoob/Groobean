//
//  GroupSelectingMenuViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/17.
//

import SwiftUI

// MARK: - 그룹 선택 목록 뷰 모델
// 사용자가 속한 그룹 목록 정보 저장
@Observable
final class GroupSelectingMenuViewModel {
    // 목록에 표시할 그룹 정보들을 저장하는 배열
    var groupDataList: [GroupSelectingData] = []
    // 그룹 선택 메뉴 표시 여부
    var showMenu = false
    // 그룹 생성 완료 토스트 메세지 표시 여부
    var showToastForGroupCreation: Bool = false
    // 그룹 변경 완료 토스트 메세지 표시 여부
    var showToastForGroupChange: Bool = false
    // 그룹 변경 완료 토스트 메세지 내용
    var toastMessageStringForGroupChange: String = "Team Groobean"
    
    // MARK: - 그룹 목록 표시 및 변경
    // 그룹 정보 배열 불러오기
    func loadGroupDataList() async {
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        groupDataList = []
        for groupId in currentUserData.groupIds {
            guard let groupData = await GroupManager.shared.loadGroupData(for: groupId) else { return }
            groupDataList.append(GroupSelectingData(id: groupId, name: groupData.name, isOwner: groupData.ownerId == currentUserData.id))
        }
    }
    
    // 선택 중인 그룹 변경하기
    func changeSelectedGroupId(to newGroupId: String) async {
        // 변경하려는 그룹이 현재 그룹과 다른 경우에 선택 중인 그룹 변경
        if newGroupId != AuthManager.shared.currentUserData?.selectedGroupId {
            await GroupManager.shared.changeSelectedGroupId(to: newGroupId)
        }
    }
    
    // MARK: - 그룹 선택 메뉴 표시
    // 그룹 선택 메뉴 열기
    func showMenuOn() {
        withAnimation {
            showMenu = true
        }
    }
    
    // 그룹 선택 메뉴 닫기
    func showMenuOff() {
        withAnimation {
            showMenu = false
        }
    }
    
    // 그룹 선택 메뉴 토글
    func showMenuToggle() {
        withAnimation {
            showMenu.toggle()
        }
    }
    
    // MARK: - 토스트 메세지 표시
    // 그룹 생성 완료 토스트 메세지 띄우기
    func showToastMessageForGroupCreation() {
        withAnimation {
            showToastForGroupCreation = true
        }
    }
    
    // 그룹 변경 완료 토스트 메세지 띄우기
    func showToastMessageForGroupChange() {
        withAnimation {
            showToastForGroupChange = true
        }
    }
}
