//
//  NextGoalSettingView.swift
//  Groobean
//
//  Created by 박선린 on 8/26/25.
//

import SwiftUI

@Observable
class NextGoalSettingViewModel {
    var goal: Goal {
        didSet {
            isDataChangedValue = isChanged()
        }
    }
    
    @ObservationIgnored
    var sourceGoal: Binding<Goal>
    var updateGoalData: () -> Void
    
    var isDataChangedValue = false
    var updateCompeleted: Bool = false
    init(goal: Binding<Goal>, updateGoalData: @escaping () -> Void) {
        self.goal = goal.wrappedValue
        self.sourceGoal = goal
        self.updateGoalData = updateGoalData
    }
    
    // MARK: - 바뀐 내용이 있는지 확인하는 메서드
    func isChanged() -> Bool {
        isDataChangedValue = self.goal != self.sourceGoal.wrappedValue
        return self.goal != self.sourceGoal.wrappedValue
    }
    
    func ChangeGroupGoal(itemId: String) {
        if goal.groupGoal == itemId {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                goal.groupGoal = nil
            }
        } else {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                goal.groupGoal = itemId
            }
        }
    }
    
    // MARK: - 수정한 골을 Update
    func updateGoal()  {
        if self.goal != self.sourceGoal.wrappedValue {    //수정해도 다른 경우만 업로드 진행
            Task {
                print("뷰모델 Update 시작")
                await GoalManager.shared.updateGoalData(groupId: sourceGoal.wrappedValue.groupId, draftGoal: goal, sourceGoal: sourceGoal.wrappedValue)
                updateCompeleted.toggle()
                print("뷰모델 Update 성공")
            }
            self.sourceGoal.wrappedValue = self.goal
            _ = isChanged()
            updateGoalData()
        }
    }
    // MARK: - 수정 취소
    func cancelUpdate() {
        self.goal = self.sourceGoal.wrappedValue
    }
}

