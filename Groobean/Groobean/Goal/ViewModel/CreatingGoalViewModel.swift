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
    
//    func addGoalItem(sectionIndex: Int) {
//        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
//            self.goalSection[sectionIndex].items.append(GoalItem(title: ""))
//        }
//    }
    func addGoalItem(sectionId: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            if let idx = goalSection.firstIndex(where: { $0.id == sectionId }) {
                goalSection[idx].items.append(GoalItem(title: ""))
            }
        }
    }
    
    func deleteGoalItem(sectionId: String, itemId: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            if let idx = goalSection.firstIndex(where: { $0.id == sectionId }), let itemidx = goalSection[idx].items.firstIndex(where: { $0.id == itemId}) {
                goalSection[idx].items.remove(at: itemidx)
            }
        }
    }
    
    func addSection() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            self.goalSection.append(GoalSections(title: "", items: [GoalItem(title: "")]))
        }
    }
    
    func deleteSection(sectionId id: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            if let idx = goalSection.firstIndex(where: { $0.id == id }) {
                self.goalSection.remove(at: idx)
            }
        }
    }
    
    // MARK: - 배열에 있는 아이템의 갯수를 구하는 메서드
    func itemCount() -> Int {
         let count = self.goalSection.reduce(into: 0) { result, section in
            result += section.items.count
        }
        return count
    }
    // MARK: - 생성한 모델을 firestore에 올리는 메서드
    func createGoal()  {
        let goal = Goal(title: goalTitle, items: self.goalSection, sectionItemCount: itemCount())
        Task {
            await GoalManager.shared.uploadGoalData(groupId: GoalManager.shared.testGroupID, goal: goal)
        }
    }
}
