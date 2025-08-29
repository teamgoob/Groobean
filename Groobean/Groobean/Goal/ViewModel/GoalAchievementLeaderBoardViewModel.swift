//
//  GoalAchievementLeaderBoardViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/25/25.
//


import Foundation

enum lodingState {
    case loading
    case loaded
}

// MARK: - 강의 진도 랭킹 뷰모델
@Observable
class GoalAchievementLeaderBoardViewModel {
    
    var goal: Goal
    var membersProgressData: [UserGoalProgressModel]?
    var ranked: [UserGoalProgressModel] = []
    
    var loadingState: lodingState = .loaded
    
    init(goal: Goal) {
        self.goal = goal
    }
    
    func reload() async {
        loadingState = .loading
        
        await fetchMemberProgressQuery()
        loadGroupLeaderboard()
        
        loadingState = .loaded
    }
    
    // 멤버별 강의와 완료한 아이템 목록 배열 쿼리 메서드
    func fetchMemberProgressQuery() async {
            self.membersProgressData = await GoalManager.shared.fetchMemberProgressQuery(groupID: goal.groupId, goalID: goal.id)
        dump(self.membersProgressData)
    }
    
    // 강의를 많이 들은 순서대로 배열에 저장
    func loadGroupLeaderboard() {
        if let members = membersProgressData {
            self.ranked = members.sorted { $0.completedItems.count > $1.completedItems.count }
        }
    }
    
    // 각 멤버별 정보를 가져오는 메서드
//    func fetchMembersData() async -> [UserData] {
//        
//    }
}

