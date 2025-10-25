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
    
    // 오너 확인
    var isOwner: Bool = false
    // 싱글톤 구현을 위한 private initializer
    private init() {}
    
    // MARK: - 초기 그룹 선택 및 그룹 정보 불러오기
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
            
            // MARK: TestCode - 테스트코드입니다.
            isOwner = currentUserData.id == currentGroupData!.ownerId
        } catch {
            print("DEBUG: Failed to load current group data with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 그룹 변경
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
        
        // 로컬에 저장 중인 그룹 정보를 바뀐 그룹에 대한 정보로 변경
        await self.loadCurrentGroupData()

        // 그룹 변경을 다른 화면들에 알림
        NotificationCenter.default.post(name: NSNotification.Name("SelectedGroupIdChanged"), object: nil)
    }
    
    // MARK: - 새로운 그룹 생성하기
    func createNewGroup(name: String, description: String) async {
        // 현재 사용자 정보 불러오기
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        // 현재 사용자 ID 저장
        let userId = currentUserData.id
        let userName = currentUserData.name
        let db = Firestore.firestore()
        // 도큐먼트 레퍼런스의 도큐먼트 ID를 이용해 그룹 ID 생성
        let docRef = db.collection("groups").document()
        // 입력 받은 데이터를 이용하여 그룹 데이터 생성
        let groupData = GroupData(id: docRef.documentID, name: name, ownerId: userId, members: [userId: userName], description: description, createdAt: Date())
        do {
            // 1. 파이어베이스에 그룹 정보 저장
            try docRef.setData(from: groupData)
            // 2. 로컬에 저장된 현재 그룹 정보 변경
            self.currentGroupData = groupData
            // 3. 로컬에 저장된 사용자의 그룹 목록 변경
            AuthManager.shared.currentUserData?.groupIds.append(groupData.id)
            // 4. 로컬에 저장된 사용자의 현재 선택 그룹 변경
            AuthManager.shared.currentUserData?.selectedGroupId = groupData.id
            guard let uploadUserData = AuthManager.shared.currentUserData else { return }
            // 5. 파이어베이스의 사용자 정보 수정
            try db.collection("users")
                .document(userId)
                .setData(from: uploadUserData, merge: true)
        } catch {
            print("DEBUG: Failed to create new group with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - Firestore 그룹 데이터에 존재하는 닉네임 변경 메서드
    func changeUserNickname(nickname: String) async {
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        guard let selectedGroupId = currentUserData.selectedGroupId else { return }
        let db = Firestore.firestore()
        let doc = db.collection("groups").document(selectedGroupId)
        
        do {
            // 예: members[userId] = true 로 설정
            // 파이어스토어에서 그룹내 사용자 닉네임 업데이트
            try await doc.updateData(["members.\(currentUserData.id)": nickname])
            
            // 로컬에 받은 그룹 데이터 수정
            GroupManager.shared.currentGroupData?.members[currentUserData.id] = nickname
        } catch {
            print("Debug: Failed to update nickname with error \(error.localizedDescription)")
        }
    }

    // MARK: - 그룹 초대
    // 현재 사용자가 받은 그룹 초대 목록 불러오기
    func fetchGroupInvitations() async -> [GroupInvitationCellData] {
        // 현재 사용자 ID
        guard let currentUserData = AuthManager.shared.currentUserData else { return [] }
        let userId = currentUserData.id
        let db = Firestore.firestore()
        do {
            // group-invitations 컬렉션에서 현재 사용자에게 보낸 초대만 날짜 순으로 정렬해서 가져오기
            let snapshot = try await db.collection("group-invitations")
                .whereField("inviteeId", isEqualTo: userId)
                .order(by: "date", descending: true)
                .getDocuments()
            
            var invitations: [GroupInvitationCellData] = []
            for document in snapshot.documents {
                // 파이어베이스에 저장된 데이터 GroupInvitationData로 변환
                let invitationData = try document.data(as: GroupInvitationData.self)
                // 저장된 그룹 ID를 이용해 그룹 정보 불러오기
                guard let groupData = await loadGroupData(for: invitationData.groupId) else { continue }
                // 저장된 초대한 사람 ID를 이용해 사용자 정보 불러오기
                guard let inviterData = await AuthManager.shared.loadUserData(userId: invitationData.inviterId) else { continue }
                // 불러온 정보들을 이용해 GroupInvitationCellData 생성 후 배열에 추가
                invitations.append(GroupInvitationCellData(id: groupData.id, groupName: groupData.name, inviterProfileImageUrl: inviterData.profileImageUrl, inviterName: inviterData.name, date: invitationData.date))
            }
            
            // 완성된 배열 반환
            return invitations
        } catch {
            print("DEBUG: Failed to fetch group invitations with error \(error.localizedDescription)")
            return []
        }
    }
    
    // 그룹 초대 수락하기
    func acceptGroupInvitation(for groupId: String) async {
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        let userId = currentUserData.id
        let db = Firestore.firestore()
        let groupRef = db.collection("groups").document(groupId)
        
        do {
            // 1. 파이어베이스 그룹 정보에 사용자 추가
            try await groupRef.updateData([
                "members.\(userId)": "\(currentUserData.name)"
            ])
            
            // 2. 로컬에 저장된 사용자의 그룹 목록에 새 그룹 추가
            AuthManager.shared.currentUserData?.groupIds.append(groupId)
            
            // 3. 파이어베이스의 사용자 정보 수정
            guard let uploadUserData = AuthManager.shared.currentUserData else { return }
            try db.collection("users")
                .document(userId)
                .setData(from: uploadUserData, merge: true)
            
            // 기존 그룹이 없는 경우 수락한 그룹을 선택
            if  AuthManager.shared.currentUserData?.groupIds.count == 1 {
                await changeSelectedGroupId(to: groupId)
            }
            
            // 4. 파이어베이스의 그룹 초대 도큐먼트 삭제
            let snapshot = try await db.collection("group-invitations")
                .whereField("inviteeId", isEqualTo: userId)
                .whereField("groupId", isEqualTo: groupId)
                .getDocuments()
            snapshot.documents.forEach { $0.reference.delete() }
        } catch {
            print("DEBUG: Failed to accept group invitation with error \(error.localizedDescription)")
        }
    }
    
    // 그룹 초대 거절하기
    func rejectGroupInvitation(for groupId: String) async {
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        let userId = currentUserData.id
        let db = Firestore.firestore()
        
        do {
            // 파이어베이스의 그룹 초대 도큐먼트 삭제
            let snapshot = try await db.collection("group-invitations")
                .whereField("inviteeId", isEqualTo: userId)
                .whereField("groupId", isEqualTo: groupId)
                .getDocuments()
            snapshot.documents.forEach { $0.reference.delete() }
        } catch {
            print("DEBUG: Failed to reject group invitation with error \(error.localizedDescription)")
        }
    }
    
    // 해당 이메일을 사용하는 사용자가 존재하는지 확인하는 메서드
    func checkUserExist(with email: String) async -> Bool {
        let db = Firestore.firestore()
        do {
            let querySnapshot = try await db.collection("users").whereField("email", isEqualTo: email).getDocuments()
            return !querySnapshot.isEmpty
        } catch {
            print("DEBUG: Failed to check email existence with error \(error.localizedDescription)")
            return false
        }
    }
    
    // 해당 이메일을 사용하는 사용자 정보를 반환하는 메서드
    func getUserData(with email: String) async -> UserData? {
        let db = Firestore.firestore()
        do {
            let querySnapshot = try await db.collection("users").whereField("email", isEqualTo: email).getDocuments()
            guard let userDataDocument = querySnapshot.documents.first else { return nil }
            let userData = try userDataDocument.data(as: UserData.self)
            return userData
        } catch {
            print("DEBUG: Failed to get user data from email with error \(error.localizedDescription)")
            return nil
        }
    }
    
    // 특정 사용자가 그룹에 속해 있는지 확인하는 메서드
    func isUserInGroup(_ userId: String, in groupId: String) async -> Bool {
        let db = Firestore.firestore()
        do {
            let groupDocument = try await db.collection("groups").document(groupId).getDocument()
            let groupData = try groupDocument.data(as: GroupData.self)
            return groupData.members.keys.contains(userId)
        } catch {
            print("DEBUG: Failed to check user in group with error \(error.localizedDescription)")
            return false
        }
    }

    // 특정 사용자에게 보낸 초대가 존재하는지 확인하는 메서드
    func isInvitationSent(to userId: String, from groupId: String) async -> Bool {
        let db = Firestore.firestore()
        do {
            let snapshot = try await db.collection("group-invitations")
                .whereField("inviteeId", isEqualTo: userId)
                .whereField("groupId", isEqualTo: groupId)
                .getDocuments()
            return !snapshot.isEmpty
        } catch {
            print("DEBUG: Failed to check invitation existence with error \(error.localizedDescription)")
            return false
        }
    }
    
    // 특정 사용자를 그룹에 초대하는 메서드
    func sendInvitation(to userId: String, from groupId: String) async {
        let db = Firestore.firestore()
        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        do {
            let docRef = db.collection("group-invitations").document()
            // 입력 받은 데이터를 이용하여 그룹 데이터 생성
            let invitationData = GroupInvitationData(groupId: groupId, inviterId: currentUserData.id, inviteeId: userId, date: Date())
            // 파이어베이스에 초대 정보 저장
            try docRef.setData(from: invitationData)

            // 그룹 초대 알림 전송 (비동기로 실행하여 초대 전송 응답 속도에 영향 없도록)
            Task {
                // 그룹 정보 가져오기
                guard let groupData = await loadGroupData(for: groupId) else {
                    print("❌ 그룹 초대 알림 전송 실패: 그룹 정보를 찾을 수 없음")
                    return
                }

                // 표시 이름 가져오기 (별명 우선, 없으면 본명)
                let displayName: String
                if let nickname = groupData.members[currentUserData.id] {
                    displayName = nickname  // 별명 사용
                } else {
                    displayName = currentUserData.name  // 본명 사용
                }

                do {
                    let _ = try await NotificationAPI.shared.sendGroupInviteNotification(
                        inviteId: docRef.documentID,
                        groupName: groupData.name,
                        inviterName: displayName,
                        targetUserId: userId
                    )
                    print("✅ 그룹 초대 알림 전송 완료")
                } catch {
                    print("❌ 그룹 초대 알림 전송 실패: \(error)")
                }
            }
        } catch {
            print("DEBUG: Failed to send invitation with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 그룹 삭제
    func deleteGroup(with groupId: String) async {
        let db = Firestore.firestore()
        do {
            // 1. 그룹 하위 컬렉션 삭제 - 출석, 게시글, 목표, 일정 정보 삭제
            // 출석 정보 삭제
            let snapshotForAttendance = try await db.collection("groups")
                .document(groupId)
                .collection("attendance")
                .getDocuments()
            snapshotForAttendance.documents.forEach { $0.reference.delete() }
            
            // 게시판 정보 삭제
            let snapshotForPosts = try await db.collection("groups")
                .document(groupId)
                .collection("posts")
                .getDocuments()
            snapshotForPosts.documents.forEach { $0.reference.delete() }
            
            // 댓글 정보 삭제
            let snapshotForComments = try await db.collection("groups")
                .document(groupId)
                .collection("comments")
                .getDocuments()
            snapshotForComments.documents.forEach { $0.reference.delete() }
            
            // 그룹 목표 정보 삭제
            let snapshotForGroupGoals = try await db.collection("groups")
                .document(groupId)
                .collection("groupGoals")
                .getDocuments()
            snapshotForGroupGoals.documents.forEach { $0.reference.delete() }
            
            // MARK: - 구조 수정 필요 ⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬇️⬆️
            // 목표 달성 정보 삭제
            let snapshotForGoalProgress = try await db.collection("groups")
                .document(groupId)
                .collection("UserGoalProgress")
                .getDocuments()
            
            // 각 도큐먼트의 하위 컬렉션인 UsersGoalData의 도큐먼트 먼저 삭제, 이후 각 도큐먼트 삭제
            for document in snapshotForGoalProgress.documents {
                let snapshot = try await db.collection("groups").document(groupId).collection("UserGoalProgress").document(document.documentID).collection("UsersGoalData").getDocuments()
                print("UserGoalData 삭제 중1")
                for doc in snapshot.documents {
                    try await doc.reference.delete()
                }
                print("UserGoalData 삭제 중2")
                // UserGoalProgress 컬렉션 하위 도큐먼트 삭제
                try await document.reference.delete()
                print("UserGoalData 삭제 완료")
            }
            
            // 조율 중인 일정 정보 삭제
            let snapshotForPendingSchedules = try await db.collection("groups")
                .document(groupId)
                .collection("pendingSchedules")
                .getDocuments()
            print("조율 일정 삭제 시작")
            
            // 각 도큐먼트의 하위 컬렉션인 voteAggregates, votes의 도큐먼트 먼저 삭제, 이후 각 도큐먼트 삭제
            for document in snapshotForPendingSchedules.documents {
                // voteAggregates 컬렉션 하위 도큐먼트 삭제
                let snapshotForVoteAggregates = try await db.collection("groups").document(groupId).collection("pendingSchedules").document(document.documentID).collection("voteAggregates").getDocuments()
                for voteAggregate in snapshotForVoteAggregates.documents {
                    try await voteAggregate.reference.delete()
                }
                // votes 컬렉션 하위 members 컬렉션의 도큐먼트 삭제
                let snapshotForVotes = try await db.collection("groups").document(groupId).collection("pendingSchedules").document(document.documentID).collection("votes").getDocuments()
                for doc in snapshotForVotes.documents {
                    let snapshotForMembers = try await db.collection("groups").document(groupId).collection("pendingSchedules").document(document.documentID).collection("votes").document(doc.documentID).collection("members").getDocuments()
                    for member in snapshotForMembers.documents {
                        try await member.reference.delete()
                    }
                    // votes 컬렉션 하위 도큐먼트 삭제
                    try await doc.reference.delete()
                }
                // pendingSchedules 컬렉션 하위 도큐먼트 삭제
                try await document.reference.delete()
                print("조율 일정 삭제 중")
            }
            print("조율 일정 삭제 완료")
            
            // MARK: - 구조 수정 필요 ⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️⬆️
            // 확정된 일정 정보 삭제
            let snapshotForConfirmedSchedules = try await db.collection("groups")
                .document(groupId)
                .collection("confirmedSchedules")
                .getDocuments()
            snapshotForConfirmedSchedules.documents.forEach { $0.reference.delete() }
            
            // 해당 그룹에서 보낸 그룹 초대 정보 삭제
            let snapshotForGroupInvitations = try await db.collection("group-invitations")
                .whereField("groupId", isEqualTo: groupId)
                .getDocuments()
            snapshotForGroupInvitations.documents.forEach { $0.reference.delete() }
        
            
            // 2. 모든 멤버의 그룹 목록에서 그룹 삭제
            guard let groupData = await loadGroupData(for: groupId) else { return }
            let members = Array(groupData.members.keys)
            members.forEach {
                let docRef = db.collection("users").document($0)
                docRef.updateData([
                    "groupIds": FieldValue.arrayRemove([groupId])
                ])
            }
            // 3. 그룹 정보 삭제
            try await db.collection("groups").document(groupId).delete()
            
            // 4. 로컬 사용자 정보 업데이트
            await AuthManager.shared.loadCurrentUserData()
            
            // 5. 남은 그룹이 있다면 남은 그룹 중 첫 번째 그룹으로 선택 그룹 변경
            guard let currentUserData = AuthManager.shared.currentUserData else { return }
            if !currentUserData.groupIds.isEmpty {
                await changeSelectedGroupId(to: currentUserData.groupIds[0])
            } else {
                // 남은 그룹이 없으면, 로컬과 서버 상의 선택 그룹 제거
                AuthManager.shared.currentUserData?.selectedGroupId = nil
                try await db.collection("users").document(currentUserData.id).updateData(["selectedGroupId": FieldValue.delete()])
            }
        } catch {
            print("DEBUG: Failed to delete group with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 그룹 탈퇴
    func leaveGroup(with groupId: String) async {
        let db = Firestore.firestore()
        do {
            // 1. 그룹 정보에서 사용자 정보 삭제
            guard let userData = AuthManager.shared.currentUserData else { return }
            try await db.collection("groups").document(groupId).updateData(["members.\(userData.id)": FieldValue.delete()])
            
            // 2. 사용자 정보에서 그룹 정보 삭제
            try await db.collection("users").document(userData.id).updateData([
                "groupIds": FieldValue.arrayRemove([groupId])
            ])
            
            // 3. 로컬 사용자 정보 업데이트
            await AuthManager.shared.loadCurrentUserData()
            
            // 4. 남은 그룹이 있다면 남은 그룹 중 첫 번째 그룹으로 선택 그룹 변경
            guard let currentUserData = AuthManager.shared.currentUserData else { return }
            if !currentUserData.groupIds.isEmpty {
                await changeSelectedGroupId(to: currentUserData.groupIds[0])
            } else {
                // 남은 그룹이 없으면, 로컬과 서버 상의 선택 그룹 제거
                AuthManager.shared.currentUserData?.selectedGroupId = nil
                try await db.collection("users").document(currentUserData.id).updateData(["selectedGroupId": FieldValue.delete()])
            }
            
        } catch {
            print("DEBUG: Failed to leave group with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 그룹 내 별명 설정
    func setNickname(to nickname: String, in groupId: String) async {
        let db = Firestore.firestore()
        do {
            // 1. 파이어베이스 그룹 정보 내 별명 변경
            guard let userData = AuthManager.shared.currentUserData else { return }
            try await db.collection("groups").document(groupId).updateData(["members.\(userData.id)" : nickname])
            // 2. 설정한 그룹이 현재 선택한 그룹일 경우 로컬의 그룹 정보 업데이트
            if AuthManager.shared.currentUserData?.selectedGroupId == groupId {
                await loadCurrentGroupData()
            }
        } catch {
            print("DEBUG: Failed to set Nickname with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 그룹 정보 변경
    // 그룹 정보를 변경하는 메서드
    func updateGroupData(with newGroupData: GroupData, in groupId: String) async {
        let db = Firestore.firestore()
        do {
            // 1. 파이어베이스에 저장된 그룹 정보 수정
            try db.collection("groups").document(groupId).setData(from: newGroupData, merge: true)
            // 2. 정보를 변경한 그룹이 현재 선택한 그룹인 경우, 로컬에 저장된 현재 그룹 정보 변경
            if self.currentGroupData?.id == groupId {
                self.currentGroupData = newGroupData
            }
        } catch {
            print("DEBUG: Failed to update Group Data with error \(error.localizedDescription)")
        }
    }
    
    // MARK: - 그룹 멤버 관리
    // GroupMemberManagingData 형태로 그룹 멤버 목록을 불러오는 메서드
    func getMemberList(in groupId: String) async -> [GroupMemberManagingData] {
        let db = Firestore.firestore()
        do {
            // 그룹 정보 불러오기
            let groupData = try await db.collection("groups")
                .document(groupId)
                .getDocument()
                .data(as: GroupData.self)
            // 반환할 배열
            var memberList: [GroupMemberManagingData] = []
            // 그룹 멤버 정보를 가공하여 반환할 배열 생성
            for userId in groupData.members.keys {
                guard userId != groupData.ownerId else { continue }
                guard let userData = await AuthManager.shared.loadUserData(userId: userId) else { continue }
                memberList.append(GroupMemberManagingData(id: userId, profileImageUrl: userData.profileImageUrl, nickname: groupData.members[userId] ?? userData.name))
            }
            return memberList
        } catch {
            print("DEBUG: Failed to get member list with error \(error.localizedDescription)")
            return []
        }
    }
    
    // 멤버 추방하기
    func removeMember(from groupId: String, userId: String) async {
        let db = Firestore.firestore()
        do {
            // 1. 파이어베이스 그룹 정보 내 멤버 삭제
            try await db.collection("groups").document(groupId).updateData([
                "members.\(userId)": FieldValue.delete()
            ])
            // 2. 해당 멤버 정보 내 그룹 삭제
            try await db.collection("users").document(userId).updateData([
                "groupIds": FieldValue.arrayRemove([groupId])
            ])
            let userData = try await db.collection("users").document(userId).getDocument().data(as: UserData.self)
            // 추방하는 그룹이 해당 멤버가 선택 중인 그룹인 경우 선택 중인 그룹을 nil로 변경
            if userData.selectedGroupId == groupId {
                try await db.collection("users").document(userId).updateData([
                    "selectedGroupId": FieldValue.delete()
                ])
            }
            // 3. 멤버를 추방한 그룹이 현재 선택한 그룹인 경우, 로컬에 저장된 현재 그룹 정보 변경
            if currentGroupData?.id == groupId {
                await loadCurrentGroupData()
            }
        } catch {
            print("DEBUG: Failed to remove member from group with error \(error.localizedDescription)")
        }
    }
}
