//
//  GroupManager.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/17.
//

import SwiftUI
import FirebaseFirestore

// MARK: - GroupManager 클래스
// 현재 선택한 그룹의 정보 저장, 그룹 관련 메서드 정의
@Observable
final class GroupManager {
    // 싱글톤 구현
    static let shared = GroupManager()
    
    // 사용자가 선택한 그룹 ID를 통해 불러온 그룹 정보
    var currentGroupData: GroupData?
    
    // 싱글톤 구현을 위한 private initializer
    private init() {}
    
    
    // 사용자가 속한 그룹이 존재하지만 선택한 그룹이 없는 경우
    // 사용자가 속한 그룹 중 첫 번째 그룹을 선택
    func selectFirstGroupForCurrentGroup() async {
        // 현재 로그인된 사용자 정보 가져오기
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        // 현재 사용자가 선택 중인 그룹이 없는 경우
        if currentUserData.selectedGroupId == nil {
            let db = Firestore.firestore()
            // 사용자의 그룹 목록 중 첫 번째 그룹을 선택
            let groupIdToSelect = currentUserData.groupIds.first ?? "TeamGroobean"
            // 로컬 사용자 정보 중 선택 중인 그룹 정보 변경
            AuthManager.shared.currentUserData?.selectedGroupId = groupIdToSelect
            // 파이어베이스에 저장된 선택 중인 그룹 정보 변경
            do {
                try await db.collection("users")
                    .document(currentUserData.id)
                    .updateData(["selectedGroupId": groupIdToSelect])
            } catch {
                print("DEBUG: Failed to set selected group id with error \(error.localizedDescription)")
            }
        }
    }
    
    // 사용자가 선택한 그룹 정보 불러오기
    func loadCurrentGroupData() async {
        guard let currentUserData = AuthManager.shared.currentUserData, let groupId = currentUserData.selectedGroupId else { return }
        let db = Firestore.firestore()
        do {
            let document = try await db.collection("groups")
                .document(groupId)
                .getDocument()
            currentGroupData = try document.data(as: GroupData.self)
        } catch {
            print("DEBUG: Failed to load current group data with error \(error.localizedDescription)")
        }
    }
    
    // 특정 그룹의 정보 불러오기
    func loadGroupData(for groupId: String) async -> GroupData? {
        let db = Firestore.firestore()
        do {
            let document = try await db.collection("groups")
                .document(groupId)
                .getDocument()
            return try document.data(as: GroupData.self)
        } catch {
            print("DEBUG: Failed to load current group data with error \(error.localizedDescription)")
            return nil
        }
    }
    
    // 현재 선택 중인 그룹 변경하기
    func changeSelectedGroupId(to groupId: String) async {
        // 현재 로그인된 사용자 정보 가져오기
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        let db = Firestore.firestore()
        // 파이어베이스에 저장된 선택 중인 그룹 정보 변경
        do {
            try await db.collection("users")
                .document(currentUserData.id)
                .updateData(["selectedGroupId": groupId])
        } catch {
            print("DEBUG: Failed to update selected group id with error \(error.localizedDescription)")
        }
        // 로컬에 저장된 선택 중인 그룹 변경
        AuthManager.shared.currentUserData?.selectedGroupId = groupId
    }
}
