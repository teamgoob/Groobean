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
    
    // MARK: - 테스트용
    let testGroupID = "TeamGroobean"
    let groupMembers: [String] = ["vBz2kMIbk8QPu9d0A1RcPKk9pE32",
                                  "fHiNXwYwgbTBCTnbMQLNK1BPPaS2",
                                  "JaK86mDDYMeXyYAQKcCaAMOjznX2",
                                  "KRVXIfGAypVJPOrFK5n0gaJ4jf03",
                                  "YgW7mzCSTGW4ZP1gf1OuFlS3p8l1",
                                  "gKs9MD1r0MO1A6hKdvPfAzMXWc83",
                                  "lGbRa4wodTTqjptFsNlBUg9Fhwo1"]
    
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
                .collection("UsersGoalData")
                .document(goalID)
                .setData(encoderData)
            
//                .collection("goals")
//                .document(groupID)
//                .collection("UserGoalProgress")
//                .document(userID)
//                .collection("UsersGoalData")
//                .document(goalID)
//                .setData(encoderData)
        } catch {
            print("업로드 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Read(UserGoalProgress): Firestore에서 특정 GOAL에 대한 사용자의 진행도를 가져오는 메서드
    func fetchUserGoalInfo(groupID: String, userID: String) async -> [UserGoalProgressModel]? {
        do {
            let documents = try await Firestore.firestore()
                .collection("groups")
                .document(groupID)
                .collection("UserGoalProgress")
                .document(userID)
                .collection("UsersGoalData")
                .getDocuments()
            var userData: [UserGoalProgressModel] = []  // 불러온 게시물(Post)들을 담을 빈 배열 생성

            for document in documents.documents {
                do {
                    let data: UserGoalProgressModel = try document.data(as: UserGoalProgressModel.self) // Goal구조체로 디코딩
                    userData.append(data)  // 디코딩된 Post 객체를 배열에 추가
                } catch {
                    return nil    // 디코딩 실패면 즉시 실패 반환
                }
            }
            return userData
        } catch {
            return nil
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
                .collection("UsersGoalData")
                .document(goalID)
            try await ref.updateData(["completedItems": progressItemArray])
            print("강의 목록업데이트 성공")
        } catch {
            print("업데이트 실패: \(error.localizedDescription)")
        }
    }

    // MARK: - Delete: Firestore에서 특정 GOAL에 대한 사용자의 진행도를 가져오는 메서드
    func deleteUserProgressData(groupID: String, userID: String, goalID: String) async {
        do {
            let ref = Firestore.firestore()
                .collection("groups")
                .document(groupID)
                .collection("UserGoalProgress")
                .document(userID)
                .collection("UsersGoalData")
                .document(goalID)
            try await ref.delete()
        } catch {
            print("사용자별(그룹원) 목표 진행도 삭제 완료")
        }
    }
    
    // MARK: - Read: 특정 목표에 대한 그룹원들의 진행 목록을 가져오는 메서드
    func fetchMemberProgressQuery(groupID: String, goalID: String) async -> [UserGoalProgressModel]? {
        let db = Firestore.firestore()
        
        let query: Query = db.collectionGroup("UsersGoalData")
            .whereField("groupId", isEqualTo: groupID)
            .whereField("id", isEqualTo: goalID)
        do {
            let snapshot = try await query.getDocuments()

            let items: [UserGoalProgressModel] = snapshot.documents.compactMap { doc in
                do {
                    return try doc.data(as: UserGoalProgressModel.self)
                } catch {
                    // 디코딩 실패 문서를 로깅하고 스킵 (개발 중 확인용)
                    print("Decoding failed for docID=\(doc.documentID): \(error)")
                    return nil
                }
            }
            return items
        } catch {
            return nil
        }
    }
    
//    func fetchMembersData(groupID: String) async -> [UserData] {
//        let snapshot = try await Firestore.firestore()
//            .collection("users")
//            .whereField(FieldPath.documentID(), in: ids)   // ⬅️ id가 uid1 OR uid2 OR uid3
//            .getDocuments()
//        
//    }
}
