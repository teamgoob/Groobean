//
//  CreatingGoalViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/14/25.
//
import SwiftUI
import Observation

@MainActor
@Observable
class GoalAchievementDetailEditingViewModel {
    var markupViewModel = MarkUpCreatingGoalViewModel()
    var draft: Goal
    
    @ObservationIgnored
    var source: Binding<Goal>   // 원본
    
    @ObservationIgnored
    var markupSource: String
    
    var updateGoalData: () -> Void
    init(goal: Binding<Goal>, updateGoalData: @escaping () -> Void) {
        self.draft = goal.wrappedValue
        self.source = goal
        self.updateGoalData = updateGoalData
        self.markupSource = MarkupGoalParser.makeMarkup(from: goal.wrappedValue)
    }
    
    func addGoalItem(sectionId: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            if let idx = draft.sectionItems.firstIndex(where: { $0.id == sectionId }) {
                draft.sectionItems[idx].items.append(GoalItem(title: ""))
                
            }
        }
    }
    
    func deleteGoalItem(sectionId: String, itemId: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            if let idx = draft.sectionItems.firstIndex(where: { $0.id == sectionId }), let itemidx = draft.sectionItems[idx].items.firstIndex(where: { $0.id == itemId}) {
                draft.sectionItems[idx].items.remove(at: itemidx)
            }
        }
    }
    
    func addSection() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            self.draft.sectionItems.append(GoalSections(title: "", items: [GoalItem(title: "")]))
        }
    }
    
    func deleteSection(sectionId id: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            if let idx = draft.sectionItems.firstIndex(where: { $0.id == id }) {
                self.draft.sectionItems.remove(at: idx)
            }
        }
    }
    
    // MARK: - 배열에 있는 아이템의 갯수를 구하는 메서드
    func itemCount() {
         let count = self.draft.sectionItems.reduce(into: 0) { result, section in
            result += section.items.count
        }
        self.draft.sectionItemCount = count
    }
    
    // MARK: - 바뀐 내용이 있는지 확인하는 메서드
    func isChanged() -> Bool { 
//        return self.draft != self.source.wrappedValue
        if self.draft.sectionItemCount != self.source.wrappedValue.sectionItemCount {
            return true
        }
        for i in 0..<self.draft.sectionItems.count {
            if self.draft.sectionItems[i].title != self.source.wrappedValue.sectionItems[i].title {
                return true
            }
        }
        if self.draft.title != self.source.wrappedValue.title {
            return true
        } else { return false }
        
    }
    // MARK: - 수정한 골을 Update
    func updateGoal()  {
        if self.draft != self.source.wrappedValue {    //수정해도 다른 경우만 업로드 진행
            itemCount()
            Task {
                print("뷰모델 Update 시작")
                await GoalManager.shared.updateGoalData(groupId: source.wrappedValue.groupId, draftGoal: draft, sourceGoal: source.wrappedValue)
                print("뷰모델 Update 성공")
            }
            self.source.wrappedValue = self.draft
            updateGoalData()
        }
    }
    
    
    // MARK: - 수정 취소
    func cancelUpdate() {
        self.draft = self.source.wrappedValue
    }
    
    func convertInstance() {
        guard let goal = markupViewModel.parsedGoal else { return }
        self.draft = goal
        self.draft.id = source.wrappedValue.id
        self.draft.createdAt = source.wrappedValue.createdAt
        itemCount()
        
    }
    
    func convertMarkupGoal() {
        markupViewModel.inputText = MarkupGoalParser.makeMarkup(from: draft)
        
    }
}
