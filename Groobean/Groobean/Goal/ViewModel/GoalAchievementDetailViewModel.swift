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
    var userProgressData: UserGoalProgressModel {
        didSet {
            isDataChanged()
        }
    }
    var copyProgressData: Binding<UserGoalProgressModel>{
        didSet {
            isDataChanged()
        }
    }
    
    var isDataChangedValue: Bool = false
    
    var showDeleteAlert = false
    init(goal: Goal, userProgressData: Binding<UserGoalProgressModel>) {
        self.goal = goal
        self.userProgressData = userProgressData.wrappedValue
        self.copyProgressData = userProgressData
        checkingGoalChaged()
    }
    
    // MARK: - 바뀐 값이 있는지 확인
    func isDataChanged() {
        // 바뀐 값이 있으면 true
        self.isDataChangedValue = copyProgressData.wrappedValue != userProgressData
    }
    
    // MARK: - 바뀐 값을 저장하지 않고 POP하기 전에 실행하는 메서드
    func cancelChangesUserProgressData() { userProgressData = copyProgressData.wrappedValue }
    
    
    // MARK: - 수강한 목차를 체크하거나 취소했을 때 동작
    func toggleItemCompletion(itemId: String) {
        if userProgressData.completedItems.contains(itemId) {
            if let index = userProgressData.completedItems.firstIndex(where: { $0 == itemId }) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    userProgressData.completedItems.remove(at: index)
                    print("강의 완료 취소로 전환")
                }
            }
        } else {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                userProgressData.completedItems.append(itemId)
                print("강의 완료로 전환")
            }
        }
    }
    
    // MARK: - 저장을 누르면 firestore에 있는 정보를 업데이트
    func updateUserProgressData() {
        isDataChanged()
        if self.isDataChangedValue { // 바뀐게 있는 경우만
            guard let userID = AuthManager.shared.currentUser?.uid else { return }
            Task {
                await GoalManager.shared.updateUserProgressData(groupID: GoalManager.shared.testGroupID, userID: userID,goalID: goal.id, progressItemArray: userProgressData.completedItems)
                self.copyProgressData.wrappedValue = self.userProgressData
                isDataChanged()
            }
        }
    }
    
    func deleteGoal() {
        // MARK: [Note] - 나중에 그룹 관리자인지 확인하는 메서드 필요
        // MARK: [Note] - 해당 골과 관련된 그룹원들의 진행도 도큐먼트 삭제 메서드 필요
        if 1 == 1 {
            for memberId in GoalManager.shared.groupMembers {
                Task {
                    await GoalManager.shared.deleteUserProgressData(groupID: GoalManager.shared.testGroupID, userID: memberId, goalID: goal.id)
                    print("골 관련 멤버 진행도 삭제 완료 | 멤버 아이디 \(memberId)")
                }
            }
            
            Task {
                await GoalManager.shared.deleteGoalData(groupId: goal.groupId, goalId: goal.id)
                print("골 삭제 완료 | 골 아이디 \(goal.id)")
            }
        }
    }
    
    func checkingGoalChaged() {
        var goalItemsArray: Array<String> = []
        var deleteItemsArray: Array<String> = []
        for i in goal.sectionItems {
            for i in i.items {
                goalItemsArray.append(i.id)
            }
        }
        
        for i in userProgressData.completedItems.indices {
            if !goalItemsArray.contains(userProgressData.completedItems[i]) {
                deleteItemsArray.append(userProgressData.completedItems[i])
                userProgressData.completedItems.remove(at: i)
            }
        }
        guard let userID = AuthManager.shared.currentUser?.uid else { return }
        Task {
            await GoalManager.shared.updateUserProgressData(groupID: GoalManager.shared.testGroupID, userID: userID,goalID: goal.id, progressItemArray: userProgressData.completedItems)
        }
        dump(deleteItemsArray)
    }
    
}
