//
//  Manager.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import FirebaseFirestore

// MARK: - 1) 도메인 에러 정의 (에러 원인별 분기용)
enum GoalFetchError: Error {
    case permissionDenied      // Firestore 보안규칙 차단
    case decodingFailed        // 디코딩 실패 (스키마 불일치 등)
    case network               // 네트워크/기타 일반 에러
}

class GoalManager {
    
    static let shared = GoalManager()
    private init () {}
    
    
    // MARK: - Create(Goal): 생성한 목표를 Firestore에 올리는 메서드
    func uploadGoalData(groupId: String, goal: Goal) async {
        let goal: Goal = goal
        
        do {
            let encoderGoal = try Firestore.Encoder().encode(goal)
            
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("groupGoals")
                .document(goal.id)
                .setData(encoderGoal)
            
            print("uploadGoalData 메서드 수행 완료 및 업로드 성공")
        } catch {
            // 4. 인코딩 또는 업로드 과정에서 에러가 발생하면 로그 출력
            print("⚠️ Firestore에 목표 템플릿 업로드 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Read(Goal): 그룹 아이디를 통해 목표 리스트를 불러오는 메서드
    func fetchGroupGoals(forGroupID: String) async ->  Result<[Goal], GoalFetchError> {
        do {
            let documents = try await Firestore.firestore()
                .collection("groups")
                .document(forGroupID)
                .collection("groupGoals")
                .order(by: "createdAt", descending: true)
                .getDocuments()
                .documents
            
            var goals: [Goal] = []  // 불러온 게시물(Post)들을 담을 빈 배열 생성
            
            
            for document in documents {
                do {
                    let goal: Goal = try document.data(as: Goal.self) // Goal구조체로 디코딩
                    goals.append(goal)  // 디코딩된 Post 객체를 배열에 추가
                } catch {
                    return .failure(.decodingFailed)    // 디코딩 실패면 즉시 실패 반환
                }
            }
            return .success(goals)
            
        } catch let nsErr as NSError {                  // Firestore SDK 에러 처리
            // Firestore 권한 에러 매핑
            if nsErr.domain == FirestoreErrorDomain,
               nsErr.code == FirestoreErrorCode.permissionDenied.rawValue {
                return .failure(.permissionDenied)      // 권한 에러 분기
            }
            return .failure(.network)                   // 그 외는 네트워크/일반 에러로 처리
        }
    }
    
    // MARK: - Update(Goal): Firestore에 존재하는 Goal을 업데이트하는 메서드(draft: 복사본, source: 원본)
    func updateGoalData(groupId: String, draftGoal: Goal, sourceGoal: Goal ) async {
        // 경로
        let ref = Firestore.firestore()
            .collection("groups")
            .document(groupId)
            .collection("groupGoals")
            .document(sourceGoal.id)
        
        do {
            try ref.setData(from: draftGoal)   // ✅ 가장 안전/간단 (Codable)
            print("setData(from:) 성공")
        } catch {
            print("setData(from:) 실패:", error.localizedDescription)
        }
    }
    
    // MARK: - Delete(Goal): Firestore에 존재하는 Goal을 제거하는 메서드
    func deleteGoalData(groupId: String, goalId: String) async {
        do {
            try await Firestore.firestore()
                .collection("groups")
                .document(groupId)
                .collection("groupGoals")
                .document(goalId)
                .delete()
            print("deleteGoalData 메서드 수행 완료 및 삭제 성공")
        } catch {
            print("deleteGoalData 메서드 수행 실패 및 삭제 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Create(UserGoalProgress): Firestore에서 특정 GOAL에 대한 사용자의 진행도를 만드는 메서드(없는 경우)
    func createUserProgressData(groupID: String, userID: String, goalID: String, progressData: UserGoalProgressModel) async {
        let data = progressData
        do {
            let encoderData = try Firestore.Encoder().encode(data)
            try await Firestore.firestore()
                .collection("groups")
                .document(groupID)
                .collection("UserGoalProgress")
                .document(userID)
                .setData([
                    goalID: encoderData,
                ], merge: true)
        } catch {
            print("업로드 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Read(UserGoalProgress): Firestore에서 특정 그룹에 대한 사용자의 진행도를 가져오는 메서드
    func fetchUserGoalInfo(groupID: String, userID: String) async -> [UserGoalProgressModel]? {
        // 1) 문서 레퍼런스 구성
        let ref = Firestore.firestore()
            .collection("groups")
            .document(groupID)
            .collection("UserGoalProgress")
            .document(userID)

        do {
            // 2) 스냅샷 가져오기
            let snap = try await ref.getDocument()

            // 3) 문서 존재 확인(없으면 빈 배열 반환)
            guard snap.exists else { return [] }

            // 4) 디버그용: 실제 원시 데이터 모양 확인 (지금 너가 올린 것처럼 출력됨)
            if let raw = snap.data() {
                print("Raw:", raw)
            }

            // 5) A 패턴 전용 래퍼로 디코드
            let root = try snap.data(as: RootMapBlock.self)

            // 6) 값들만 배열로 변환해서 반환 (정렬이 필요하면 여기서 정렬)
            let array = Array(root.map.values)
            return array
        } catch {
            // 7) 실패 시 상세 원인 출력 후 빈 배열 반환
            print("❌ 디코딩 실패:", decodingErrorString(error))
            return []
        }
    }
    
    // MARK: - Update: Firestore에서 특정 GOAL에 대한 사용자의 진행도를 업데이트하는 메서드
    func updateUserProgressData(groupID: String, userID: String, goalID: String, progressItemArray: Array<String>) async {
        do {
            let ref = Firestore.firestore()
                .collection("groups")
                .document(groupID)
                .collection("UserGoalProgress")
                .document(userID)
            
            try await ref.updateData(["\(goalID).completedItems": progressItemArray])
            print("강의 목록업데이트 성공")
        } catch {
            print("업데이트 실패: \(error.localizedDescription)")
        }
    }

    // MARK: - Delete: Firestore에서 특정 GOAL에 대한 사용자의 진행도를 삭제하는 메서드
    func deleteUserProgressData(groupID: String, userID: String, goalID: String) async {
        do {
            let ref = Firestore.firestore()
                .collection("groups")
                .document(groupID)
                .collection("UserGoalProgress")
                .document(userID)
            try await ref.updateData([goalID: FieldValue.delete()])
        } catch {
            print("사용자별(그룹원) 목표 진행도 삭제 실패")
        }
    }
    
    // MARK: - Read: 특정 목표에 대한 그룹원들의 진행 목록을 가져오는 메서드
    func fetchMemberProgressQuery(groupID: String, goalID: String) async -> [UserGoalProgressModel]? {
        guard let groupMembers = GroupManager.shared.currentGroupData?.members else { return nil }
        let groupMembersArray = Array(groupMembers.keys)
        var progressDataArray: [UserGoalProgressModel] = []
        
        for userID in groupMembersArray {
            if let progressData = await fetchUserGoalInfo(groupID: groupID, userID: userID) {
                progressData.forEach { (data) in
                    if data.id == goalID {
                        progressDataArray.append(data)
                    }
                }
            }
        }
        return progressDataArray
        
//        let db = Firestore.firestore()
//        let query: Query = db.collectionGroup("UserGoalProgress")
//            .whereField("groupId", isEqualTo: groupID)
//            .whereField("id", isEqualTo: goalID)
//        do {
//            let snapshot = try await query.getDocuments()
//
//            let items: [UserGoalProgressModel] = snapshot.documents.compactMap { doc in
//                do {
//                    return try doc.data(as: UserGoalProgressModel.self)
//                } catch {
//                    // 디코딩 실패 문서를 로깅하고 스킵 (개발 중 확인용)
//                    print("Decoding failed for docID=\(doc.documentID): \(error)")
//                    return nil
//                }
//            }
//            return items
//        } catch {
//            return nil
//        }
    }
    
    /// 디코딩 실패 원인(누락 키/타입 불일치)을 보기 좋게 출력하는 헬퍼
    private func decodingErrorString(_ error: Error) -> String {
        if let e = error as? DecodingError {
            switch e {
            case .typeMismatch(let type, let ctx):
                return "typeMismatch(\(type)) @ \(ctx.codingPath.map{$0.stringValue}.joined(separator: ".")) — \(ctx.debugDescription)"
            case .valueNotFound(let type, let ctx):
                return "valueNotFound(\(type)) @ \(ctx.codingPath.map{$0.stringValue}.joined(separator: ".")) — \(ctx.debugDescription)"
            case .keyNotFound(let key, let ctx):
                return "keyNotFound(\(key.stringValue)) @ \(ctx.codingPath.map{$0.stringValue}.joined(separator: ".")) — \(ctx.debugDescription)"
            case .dataCorrupted(let ctx):
                return "dataCorrupted @ \(ctx.codingPath.map{$0.stringValue}.joined(separator: ".")) — \(ctx.debugDescription)"
            @unknown default:
                return "unknown DecodingError"
            }
        }
        return "non-DecodingError: \(error.localizedDescription)"
    }
}
