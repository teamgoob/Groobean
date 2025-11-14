//
//  CreatingGoalViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/14/25.
//
import SwiftUI

@Observable
class CreatingGoalViewModel {
    var markupViewModel = MarkUpCreatingGoalViewModel()
    var goalTitle: String = ""
    var goalSection: [GoalSections] = [GoalSections(title: "", items: [GoalItem(title: "")])]
    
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
        if let selectedGroupId = AuthManager.shared.currentUserData?.selectedGroupId {
            let goal = Goal(title: goalTitle, groupId: selectedGroupId, items: self.goalSection, sectionItemCount: itemCount())
            Task {
                await GoalManager.shared.uploadGoalData(groupId: selectedGroupId, goal: goal)
                reset()
            }
        }
    }
    
    // 초기화
    func reset() {
        self.markupViewModel = MarkUpCreatingGoalViewModel()
        self.goalTitle = ""
        self.goalSection = [GoalSections(title: "", items: [GoalItem(title: "")])]
    }
    
    func convertInstance() {
        print("returnMarkupGoal 메서드 실행")
        guard let goal = markupViewModel.parsedGoal else { return }
        self.goalTitle = goal.title
        goalSection = goal.sectionItems
    }
    
    func convertMarkupGoal() {
        guard let selectedGroupId = AuthManager.shared.currentUserData?.selectedGroupId else { return }
        let goal = Goal(title: goalTitle, groupId: selectedGroupId, items: self.goalSection, sectionItemCount: itemCount())
        markupViewModel.inputText = MarkupGoalParser.makeMarkup(from: goal)
        
    }
    
    func goalSectionOrderChanging(section: GoalSections, option: GoalSectionOrderOption) {
        goalSection.enumerated().forEach { idx, sec in
            if sec.id == section.id {
                if option == .moveDown, idx < goalSection.count - 1 {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        goalSection.swapAt(idx, idx + 1)
                    }
                }
                
                if option == .moveUp, idx > 0 {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        goalSection.swapAt(idx, idx - 1)
                    }
                }
                
            }
        }
    }
    
    func goalSectionItemsOrderChanging(section: GoalSections, itemId: String, option: GoalSectionOrderOption) {
        goalSection.enumerated().forEach { idx, sec in
            if sec.id == section.id {
                sec.items.enumerated().forEach { itemIdx, item in
                    if item.id == itemId {
                        if option == .moveDown, itemIdx < sec.items.count - 1 {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                goalSection[idx].items.swapAt(itemIdx, itemIdx + 1)
                            }
                        }
                        if option == .moveUp, itemIdx > 0 {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                goalSection[idx].items.swapAt(itemIdx, itemIdx - 1)
                            }
                        }
                    }
                }
            }
        }
    }
    
    func isBlackCheck() -> Bool {
        if goalTitle.isBlank == true {
            return true
        }
        
        for section in goalSection {
            if section.title.isBlank == true {
                return true
            }
            
            for item in section.items {
                if item.title.isBlank == true {
                    return true
                }
            }
        }
        return false
    }
}

enum GoalSectionOrderOption {
    case moveUp
    case moveDown
}
