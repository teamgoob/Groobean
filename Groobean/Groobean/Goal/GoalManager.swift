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
    
    // MARK: - 생성한 목표를 Firestore에 올리는 메서드
    func uploadGoalData(groupId: String, goal: Goal) async {
        let goal: Goal = goal
        
        do {
            let encoderGoal = try Firestore.Encoder().encode(goal)

            try await Firestore.firestore()
                .collection("goals")
                .document(groupId)    // 그룹 아이디로 설정
                .collection("groupGoals")       // 그룹아이디 혹은 사용자 아이디, 처음생성하는 경우는 그룹아이디
                .document(goal.id)        // 테스트용
                .setData(encoderGoal)
                
            print("uploadGoalData 메서드 수행 완료 및 업로드 성공")
        } catch {
            // 4. 인코딩 또는 업로드 과정에서 에러가 발생하면 로그 출력
            print("⚠️ Firestore에 목표 템플릿 업로드 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Firestore에 존재하는 Goal을 제거하는메서드
    func deleteGoalData(groupId: String, goalId: String) async {
        do {
            try await Firestore.firestore()
                .collection("goals")
                .document(groupId)
                .collection("groupGoals")
                .document(goalId)
                .delete()
            print("deleteGoalData 메서드 수행 완료 및 삭제 성공")
        } catch {
            print("deleteGoalData 메서드 수행 실패 및 삭제 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 그룹 아이디를 통해 목표 리스트를 불러오는 메서드
    func fetchGroupGoals(forGroupID: String) async ->  Result<[Goal], GoalFetchError> {
        do {
            let documents = try await Firestore.firestore()
                .collection("goals")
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
    
    // MARK: - 특정 GOAL에 대한 사용자의 정보가 담긴 DocumentSnapshot을 가져오는 메서드,(변수에 담아서 .exists 나 .documents 사용 가능)
    func checkUserGoalInfo(groupID: String, userID: String, goalID: String) async -> DocumentSnapshot? {
        do {
            let document = try await Firestore.firestore()
                .collection("goals")
                .document(groupID)
                .collection("UserGoalProgress")
                .document(userID)
                .collection("UsersGoalData")
                .document(goalID)
                .getDocument()
                
            return document
        } catch {
            return nil
        }
    }
    
    // MARK: - 사용자가 강의를 완료, 또는 완료 취소 버튼을 누를 때 firebase 값을 변경하는 메서드
//    func toggleItemCompletion(userCompletedItems: Dictionary<String, Dictionary<String, String>>, groupID: String, userID: String, goalID: String, itemId: String) async {
//        do {
//            let documents = try await Firestore.firestore()
//                .collection("goals")
//                .document(groupID)
//                .collection("UserGoalProgress")
//                .document(userID)
//                .collection("UsersGoalData")
//                .whereField(goalID, isEqualTo: goalID)
//                .getDocuments()
//                .documents
//        } catch {
//                print("사용자의 완료 정보를 가져오는데 실패하였습니다.")
//        }
//    }
    
    
    
    

    
    
}
