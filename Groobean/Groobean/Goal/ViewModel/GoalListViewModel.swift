//
//  Manager.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//
import SwiftUI
import FirebaseFirestore


@MainActor
@Observable
class GoalListViewModel {
    var goals: [Goal] = [] {
        didSet {
            print("goals의 값이 변경되었습니다. 현재 갯수: \(goals.count)")
        }
    }
    
    var isLoading: Bool = false              // 로딩 인디케이터 표시 여부
    var errorMessage: String? = nil          // 사용자용 에러 메시지
    
    init () {
        fetchGroupGoals()
    }
    
    // MARK: - 그룹이 가진 목표들을 가져오고, 실패시 에러메세지를 분기처리 후 화면에 띄울 메세지 저장하는 메서드
    func fetchGroupGoals() {
        Task {
            isLoading = true
            defer { isLoading = false }
            
            let result = await GoalManager.shared.fetchGroupGoals(forGroupID: GoalManager.shared.testGroupID) // 매니저 호출
            
            switch result {                       // Result로 분기 처리
            case .success(let goals):           // 성공 케이스
                self.goals = goals               // 데이터 상태 갱신
                self.errorMessage = nil           // 에러 메시지 제거
                
            case .failure(let error):             // 실패 케이스
                self.goals = []                   // 필요 시 초기화
                // 에러 종류에 따라 if/switch로 세밀 분기
                switch error {
                case .permissionDenied:
                    self.errorMessage = "읽기 권한이 없습니다. 관리자에게 문의하세요."
                case .decodingFailed:
                    self.errorMessage = "데이터 형식이 올바르지 않습니다. 앱을 업데이트하거나 관리자에게 문의하세요."
                case .network:
                    self.errorMessage = "네트워크 오류가 발생했습니다. 잠시 후 다시 시도해주세요."
                }
            }
        }
    }
    
    // MARK: - 활성화/비활성화 필터링 
    func checkisActive(isActive: Bool, goal: [Goal]) async ->  [Goal] {
        return goal.filter { $0.isActive == isActive }
    }
    
}

