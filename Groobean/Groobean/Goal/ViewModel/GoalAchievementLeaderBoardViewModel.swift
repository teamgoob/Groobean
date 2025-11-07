//
//  GoalAchievementLeaderBoardViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/25/25.
//


import Foundation
import Firebase
enum lodingState {
    case loading
    case loaded
}

struct GoalRankedMemberModel: Identifiable {
    let id: String
    let userData: UserData
    let userProgress: UserGoalProgressModel
    var rank: Int
    
    init (userId: String, userData: UserData, userProgress: UserGoalProgressModel, rank: Int) {
        self.id = userId
        self.userData = userData
        self.userProgress = userProgress
        self.rank = rank
    }
}

// MARK: - 강의 진도 랭킹 뷰모델
@Observable
class GoalAchievementLeaderBoardViewModel {
    var goal: Goal
    var membersProgressData: [UserGoalProgressModel]?
    var rankData: [GoalRankedMemberModel] = []
    
    var groupGoalPercentage: Double = 0.0
    var groupGoalIndex: Int = 0
    var unitPercentage: Double = 0.0
    var goalItemCount : Int = 0
    
    var loadingState: lodingState = .loaded
    
    init(goal: Goal) {
        self.goal = goal
    }
    
    func reload() async {
        loadingState = .loading
        getGoalPercentage()
        await fetchMemberProgressQuery()
        await fetchMembersData()
        loadingState = .loaded
    }
    
    // 멤버별 강의와 완료한 아이템 목록 배열 쿼리 메서드
    func fetchMemberProgressQuery() async {
            self.membersProgressData = await GoalManager.shared.fetchMemberProgressQuery(groupID: goal.groupId, goalID: goal.id)
    }
    
    // 각 멤버별 정보를 가져오는 메서드
    func fetchMembersData() async {
        print("membersProgressData 확인")
        guard let membersProgressData else {
            print("membersProgressData 없음")
            return
        }
        dump(membersProgressData)
        print("membersProgressData 있음")

        // 강의를 많이 들은 순서로 배열에 저장
        let ranked = membersProgressData.sorted { $0.completedItems.count > $1.completedItems.count }
        
        var membersAndRankData: [GoalRankedMemberModel] = []
        
        var rankNumber = 1
        
        for member in ranked {
            do {
                // 유저 id를 이용하여 사용자 세부 정보 불러오기
                let userData = try await Firestore.firestore().collection("users").document(member.userId).getDocument(as: UserData.self)
                
                membersAndRankData.append(GoalRankedMemberModel(userId: userData.id ,userData: userData, userProgress: member, rank: rankNumber))
                rankNumber += 1
            } catch {
                print("DEBUG: Failed to load user data with error \(error.localizedDescription)")
            }
        }
         
        for i in 0..<membersAndRankData.count {
            if i == 0 {
                membersAndRankData[i].rank = 1
            } else {
                if membersAndRankData[i].userProgress.completedItems.count ==
                    membersAndRankData[i-1].userProgress.completedItems.count {
                    membersAndRankData[i].rank = membersAndRankData[i-1].rank
                } else {
                    membersAndRankData[i].rank = i + 1
                }
            }
        }
        self.rankData = membersAndRankData
    }
    
    func getGoalPercentage() {
        var goalItemArry: [GoalItem] = []   // 세부목표 아이템들을 받을 배열
        var goalItemCounting: Int = 0          // 아이템 갯수
        var groupGoalItemIndex: Int = 0     // goalItemArry에 그룹의 목표가 들어있는 아이템 인덱스값
        
        for section in goal.sectionItems {
            for i in section.items {
                goalItemArry.append(i)
                if self.goal.groupGoal != nil && self.goal.groupGoal == i.id {
                    groupGoalItemIndex += goalItemCounting
                    self.groupGoalIndex = groupGoalItemIndex
                }
                goalItemCounting += 1
            }
        }
        self.unitPercentage = 100.0 / Double(goalItemCounting)  // 한개의 아이템당 가지는 비율
        self.goalItemCount = goalItemCounting
        self.groupGoalPercentage = unitPercentage * Double(groupGoalItemIndex + 1)
    }
}

