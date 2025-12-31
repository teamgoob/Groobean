//
//  DeleteAccountViewModel.swift
//  Groobean
//
//  Created by 박선린 on 10/1/25.
//
import Foundation
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

@Observable
class DeleteAccountViewModel {
    var isLoading: Bool = true
    
    var groupDatas: [GroupData] = []
    var isOwnerGroups: [GroupData] = []
    var ownerOnlyGroups: [GroupData] = []
    
    var email = ""
    var password = ""
    var isIdentityVerificationView = false
    func onAppear() {
        Task {
            isLoading = true
            self.groupDatas.removeAll()
            self.isOwnerGroups.removeAll()
            await loadGroupData()
            checkGroupOwner()
            isLoading = false
        }
    }
    
    // 특정 그룹 데이터 호출 메서드
    func loadGroupData() async {
        let groupsId = AuthManager.shared.currentUserData?.groupIds ?? []
        let db = Firestore.firestore()
        for groupId in groupsId {
            do {
                let document = try await db.collection("groups")
                    .document(groupId)
                    .getDocument()
                self.groupDatas.append(try document.data(as: GroupData.self))
            } catch {
                print("DEBUG: Failed to load current group data with error \(error.localizedDescription)")
            }
        }
    }
    
    func checkGroupOwner() {
        guard let userId = AuthManager.shared.currentUser?.uid else { return }
        for groupData in groupDatas {
             if groupData.ownerId == userId {
                 if groupData.members.count > 1 {
                     self.isOwnerGroups.append(groupData)
                 }
                 if groupData.members.count == 1, groupData.ownerId == userId {
                     self.ownerOnlyGroups.append(groupData)
                 }
            }
        }
        dump(ownerOnlyGroups)
    }
    
    func reauthenticateCurrentUser(completion: @escaping (Result<Void, Error>) -> Void) {
        // 1) 현재 로그인 사용자 가져오기
        guard let user = AuthManager.shared.currentUser else {
            completion(.failure(NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "로그인된 사용자가 없습니다."])))
            return
        }
        
        // 2) 이메일/비밀번호 자격 증명 생성
        let credential = EmailAuthProvider.credential(withEmail: self.email, password: self.password)
        
        // 3) 재인증 시도 (여기서 비밀번호가 맞는지 검증됨)
        user.reauthenticate(with: credential) { _, error in
            if let error = error {
                // 비밀번호 불일치, 사용자 없음, 과도한 요청 등의 케이스가 여기로 떨어짐
                completion(.failure(error))
            } else {
                // 재인증 성공 → 비밀번호가 맞음
                completion(.success(()))
            }
        }
    }
    func deleteAccount() {
        guard let user = Auth.auth().currentUser else { return }
        
        // 1) 자격 증명 생성
        let credential = EmailAuthProvider.credential(withEmail: self.email, password: self.password)
        
        // 2) 재인증
        user.reauthenticate(with: credential) { _, error in
            if let error = error {
                print("재인증 실패: \(error.localizedDescription)")
                return
            }
            
            print("재인증 성공 ✅")
            
            // 3) 계정 삭제
            user.delete { error in
                if let error = error {
                    print("계정 삭제 실패: \(error.localizedDescription)")
                } else {
                    print("계정 삭제 성공 ✅")
                }
            }
        }
    }
    
    @MainActor
    func deleteAccountAndUserDataChange() async {
        DeleteAccountManager.shared.showSheet = true
        DeleteAccountManager.shared.isDeletedAccount = false
        
        for groupData in ownerOnlyGroups {
            await GroupManager.shared.deleteGroup(with: groupData.id)
            print(groupData.name + "그룹 삭제 완료")
        }
        deleteAccount() // firestore Auth에 등록된 계정 삭제
        
        // 스토리지에 있는 이미지 삭제
        if let userDataImageURL = AuthManager.shared.currentUserData?.profileImageUrl {
            deleteImageFromURL(urlString: userDataImageURL)
        }
        await allGroupChangeUserNicknameAndChagingUserData()
        AuthManager.shared.currentUserData = nil
        AuthManager.shared.currentUser = nil
        
        DeleteAccountManager.shared.isDeletedAccount = true
    }
    
    // MARK: - Firestore 사용자가 속한 모든 그룹 데이터에 존재하는 닉네임 변경 메서드
    func allGroupChangeUserNicknameAndChagingUserData() async {
        guard let userId = AuthManager.shared.currentUser?.uid else { return }
        for groupData in groupDatas {
            await changeUserNickname(userId: userId ,groupId: groupData.id)
        }
        let userData = UserData(id: userId, email: "deleted@Groobean.com", name: "탈퇴회원", bio: "탈퇴회원입니다.")
        do {
            // Firebase Firestore의 users 컬렉션에 UserId를 키 값으로 사용자 세부 정보 저장
            let encodedUserData = try Firestore.Encoder().encode(userData)
            try await Firestore.firestore().collection("users").document(userData.id).setData(encodedUserData)
        } catch {
            // Firebase Firestore 사용자 정보 업로드 실패 시
            print("DEBUG: Failed to upload user data with error \(error.localizedDescription)")
        }
        
    }
    
    func changeUserNickname(userId: String, groupId: String) async {
//        guard let currentUserData = AuthManager.shared.currentUserData else { return }
        let db = Firestore.firestore()
        let doc = db.collection("groups").document(groupId)
        
        do {
            try await doc.updateData(["members.\(userId)": "탈퇴회원"])
        } catch {
            print("Debug: Failed to update nickname with error \(error.localizedDescription)")
        }
    }
    // firebase storage에 등록된 사진 삭제
    func deleteImageFromURL(urlString: String) {
        let ref = Storage.storage().reference(forURL: urlString)
        print("Bucket:", ref.bucket)
        print("FullPath:", ref.fullPath)  // 여기에 실제 경로가 찍혀야 함 (예: profile/59C4...B506.jpg)
        
        ref.delete { error in
            if let error = error {
                print("삭제 실패:", error.localizedDescription)
            } else {
                print("삭제 성공")
            }
        }
    }
    
}
