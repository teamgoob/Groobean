//
//  GoalAchievementDetailViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/12/25.
//

import SwiftUI
import FirebaseFirestore

@Observable
class GoalAchievementDetailViewModel {
    var goal: Goal
    var userCompletedItems: [String: [String: Bool]] = [:]
    
    var showDeleteAlert = false
    init(goal: Goal) {
        self.goal = goal
    }
    
    func fetchUserCompletedItems() async {
        
    }
    
    func toggleItemCompletion(goalId: String, sectionId: String, itemId: String) async {
        
        
    }
    
    func deleteGoal(){
        // MARK: [Note] - 나중에 그룹 관리자인지 확인하는 메서드 필요
        Task {
            await GoalManager.shared.deleteGoalData(groupId: goal.groupId, goalId: goal.id)
        }
    }
}
