//
//  CreatingGoalViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/14/25.
//
import SwiftUI

@Observable
class CreatingGoalViewModel {
    var goalTitle: String = ""
    var goalSection: [GoalSections] = [GoalSections(title: "", items: [GoalItem(title: "")])]
    
    func addGoalItem(sectionIndex: Int) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            goalSection[sectionIndex].items.append(GoalItem(title: ""))
        }
    }
    
    func deleteGoalItem(sectionIndex: Int, itemIndex: Int) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            goalSection[sectionIndex].items.remove(at: itemIndex)
        }
    }
    
    func addSection() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            goalSection.append(GoalSections(title: "", items: [GoalItem(title: "")]))
        }
    }
    
    // MARK: - 생성한 모델을 firestore에 올리는 메서드
    func createGoal()  {
        let goal = Goal(title: goalTitle, items: self.goalSection)
        Task {
            await GoalManager.shared.uploadGoalData(groupId: GoalManager.shared.testGroupID, goal: goal)
        }
    }
}
