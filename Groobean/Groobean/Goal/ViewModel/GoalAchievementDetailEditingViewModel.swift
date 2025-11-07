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
    
    var updateGoalData: () -> Void
    var updateComplete: Bool = false
    init(goal: Binding<Goal>, updateGoalData: @escaping () -> Void) {
        self.draft = goal.wrappedValue
        self.source = goal
        self.updateGoalData = updateGoalData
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
        return self.draft != self.source.wrappedValue
    }
    // MARK: - 수정한 골을 Update
    func updateGoal()  {
        if self.draft != self.source.wrappedValue {    //수정해도 다른 경우만 업로드 진행
            itemCount()
            Task {
                print("뷰모델 Update 시작")
                await GoalManager.shared.updateGoalData(groupId: source.wrappedValue.groupId, draftGoal: draft, sourceGoal: source.wrappedValue)
                print("뷰모델 Update 성공")
                updateComplete.toggle()
            }
            self.source.wrappedValue = self.draft
            updateGoalData()
        }
    }
    
    func goalSectionOrderChanging(section: GoalSections, option: GoalSectionOrderOption) {
        draft.sectionItems.enumerated().forEach { idx, sec in
            if sec.id == section.id {
                if option == .moveDown, idx < draft.sectionItems.count - 1 {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        draft.sectionItems.swapAt(idx, idx + 1)
                    }
                }
                
                if option == .moveUp, idx > 0 {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        draft.sectionItems.swapAt(idx, idx - 1)
                    }
                }
                
            }
        }
    }
    
    func goalSectionItemsOrderChanging(section: GoalSections, itemId: String, option: GoalSectionOrderOption) {
        draft.sectionItems.enumerated().forEach { idx, sec in
            if sec.id == section.id {
                sec.items.enumerated().forEach { itemIdx, item in
                    if item.id == itemId {
                        if option == .moveDown, itemIdx < sec.items.count - 1 {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                draft.sectionItems[idx].items.swapAt(itemIdx, itemIdx + 1)
                            }
                        }
                        if option == .moveUp, itemIdx > 0 {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                draft.sectionItems[idx].items.swapAt(itemIdx, itemIdx - 1)
                            }
                        }
                    }
                }
            }
        }
    }
    

    
    // MARK: - 수정 취소
    func cancelUpdate() {
        self.draft = self.source.wrappedValue
    }
}
