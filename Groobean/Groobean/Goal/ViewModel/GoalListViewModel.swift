//
//  Manager.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//
import SwiftUI
import FirebaseFirestore


@MainActor
@Observable
class GoalListViewModel {
    var goals: [Goal] = [] {
        didSet {
            print("goals의 값이 변경되었습니다. 현재 갯수: \(goals.count)")
        }
    }
    
    var userData: [UserGoalProgressModel] = [] {
        didSet {
            print("goals에 대한 유저 정보의 갯수가 변경되었습니다. 현재 갯수: \(userData.count)")
        }
    }
    
    var isLoading: Bool = false              // 로딩 인디케이터 표시 여부
    var errorMessage: String? = nil          // 사용자용 에러 메시지
    
    init () {
        afterGoalUpdate()
    }
    
    // 목표(골)업데이트시 실행해야 되는 메서드
    func afterGoalUpdate() {
        Task {
            await fetchGroupGoals()
            await fetchUserProgressData()
            await isUserDataCountMatchingGroupData()
        }
    }
    
    // 사용자 데이터 업데이트시 실행해야 되는 메서드
    func updateUserProgressAfterfunc() {
        Task {
            await fetchUserProgressData()
            await isUserDataCountMatchingGroupData()
        }
    }
    
    // MARK: - 새로고침 메서드
    func refresh() {
        Task {
            await fetchGroupGoals()
            await fetchUserProgressData()
            await isUserDataCountMatchingGroupData()
        }
    }
    
    // MARK: - 그룹이 가진 목표들을 가져오고, 실패시 에러메세지를 분기처리 후 화면에 띄울 메세지 저장하는 메서드
    func fetchGroupGoals() async {
            isLoading = true
            defer { isLoading = false }
            
        let result = await GoalManager.shared.fetchGroupGoals(forGroupID: AuthManager.shared.currentUserData?.selectedGroupId ?? "") // 매니저 호출
            
            switch result {                       // Result로 분기 처리
            case .success(let goals):           // 성공 케이스
                self.goals = goals               // 데이터 상태 갱신
                self.errorMessage = nil           // 에러 메시지 제거
                
            case .failure(let error):             // 실패 케이스
                self.goals = []                   // 필요 시 초기화
                // 에러 종류에 따라 if/switch로 세밀 분기
                switch error {
                case .permissionDenied:
                    self.errorMessage = "읽기 권한이 없습니다. 관리자에게 문의하세요."
                case .decodingFailed:
                    self.errorMessage = "데이터 형식이 올바르지 않습니다. 앱을 업데이트하거나 관리자에게 문의하세요."
                case .network:
                    self.errorMessage = "네트워크 오류가 발생했습니다. 잠시 후 다시 시도해주세요."
                }
            }
    }
    
    // MARK: - 그룹 목표의 진행목록을 저장한 사용자 데이터를 가져오는 메서드
    func fetchUserProgressData() async {
            guard let userID = AuthManager.shared.currentUser?.uid else { return }
            guard let selectedGroupId = AuthManager.shared.currentUserData?.selectedGroupId else { return }
            if let results = await GoalManager.shared.fetchUserGoalInfo(groupID: selectedGroupId, userID: userID) {
                self.userData = results
                print("떰프")
                dump(results)
                print("떰프")
            } else {
                print("❌ 유저 진행 데이터가 없습니다.")
            }
    }
    
    // MARK: - Check: 그룹 목표와 목표와 관련된 사용자 데이터가 1대1 매칭이 되는지(빠진게 없는지 체크) -> 빠진게 있으면 생성 & 골 업데이트로 사라진 아이템이 진행도에 있다면 삭제
    func isUserDataCountMatchingGroupData() async {
        print("그룹 목표 및 사용자 데이터 매칭 함수 시작")
        guard let userID = AuthManager.shared.currentUser?.uid else { return }
        guard let selectedGroupId = AuthManager.shared.currentUserData?.selectedGroupId else { return }
        defer {print("그룹 목표 및 사용자 데이터 매칭 함수 종료")}
        
        var creatingCouont = 0
        var draftUserData: [UserGoalProgressModel] = []
        for goal in goals {
            for data in userData {
                if goal.id == data.id {
                    draftUserData.append(data)
                } else {
                    continue
                }
            }
            userData = draftUserData
        }
        for goal in goals {
            var matchCount = 0
            
            for data in userData {
                if goal.id == data.id { matchCount += 1}
            }
            
            if matchCount == 0 {
                print("\(goal.title)에 대한 사용자 진행도 없음, 생성 시작")
                await GoalManager.shared.createUserProgressData(
                    groupID: selectedGroupId,
                    userID: userID,
                    goalID: goal.id,
                    progressData: UserGoalProgressModel(goalId: goal.id, userId: userID, groupId: goal.groupId))
                print("\(goal.title)에 대한 사용자 진행도 생성 완료")
                creatingCouont += 1
            }
        }
        if creatingCouont > 0 {
            await fetchUserProgressData()
        }
        
        // 그룹 관리자가 세부 목표를 업데이트(삭제)한 경우 사용자가 완료한 세부 목표 배열에서 삭제하는 과정 - 필요한 이유: 랭킹 시스템이 완료 아이템 갯수로 판단하는데 영향
        for goal in goals {
            for dataIndex in userData.indices {
                if goal.id == userData[dataIndex].id {
                    if goal.sectionItemCount == userData[dataIndex].completedItems.count {
                        continue
                    } else {
                        var deletedCount = 0
                        var tempUserProgressData = userData[dataIndex].completedItems
                        var tempGoalItems: [String] = []
                        
                        for i in goal.sectionItems {
                            for item in i.items {
                                tempGoalItems.append(item.id)
                            }
                        }
                        
                        for i in tempUserProgressData.indices {
                            if !tempGoalItems.contains(tempUserProgressData[i]) {
                                tempUserProgressData.remove(at: i)
                                deletedCount = 1
                            }
                        }
                        if deletedCount > 0 {
                            await GoalManager.shared.updateUserProgressData(groupID: selectedGroupId, userID: userID , goalID: goal.id, progressItemArray: tempUserProgressData)
                            self.userData[dataIndex].completedItems = tempUserProgressData
                        }
                    }
                    
                } else {
                    continue
                }
            }
            
        }
    }
    
    // MARK: - 골데이터의 인덱스 받아 특정 골을 특정하고, 특정한 골에 매칭된 유저데이터의 인덱스값을 리턴
    func getGoalAndUserData(index: Int) -> Int? {
        for i in userData.indices {
            if userData[i].id == goals[index].id {
                return i
            }
        }
        print(userData.indices.description + "인디시스")
        print(goals.count)
        return nil
    }
    
    // MARK: - 골 데이터를 넣으면 해당 골에 대한 그룹의 세부 목표를 리턴하는 메서드
    func returnDetailGoal(goal: Goal) -> String? {
        for sectionItems in goal.sectionItems {
            for item in sectionItems.items {
                if item.id == goal.groupGoal {
                    return item.title
                } else {
                    continue
                }
            }
        }
        return nil
    }
    
    // 총 몇개를 받아야 그룹 목표가 존재하는 목표 세개를 받을 수 있는지 리턴하는 메서드
    func returnIsGroupGoalPrefix3Count() -> Int {
        var notNilCount = 0
        var nilCount = 0
        for goal in self.goals {
            if goal.groupGoal != nil {
             notNilCount += 1
            } else {
                nilCount += 1
            }
            if notNilCount == 3 {
                return notNilCount + nilCount
            }
        }
        return notNilCount + nilCount
    }
    func returnIsGroupGoalCount() -> Int {
        var count = 0
        
        for goal in self.goals {
            if goal.groupGoal != nil {
             count += 1
            } else {
                continue
            }
        }
        return count
    }
    
    // 그룹 목표가 있는 목표가 없는지 확인하는 메서드
    func isGroupGoalCehcking() -> Bool {
        for goal in goals {
            if goal.groupGoal != nil {
                return true
            } else {
                continue
            }
        }
        return false
    }
}

