//
//  GoalModel.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import Foundation

struct UserGoalProgressModel: Identifiable, Hashable, Codable {
    let id: String          // Goal ID
    let userId: String
    let groupId: String
    var completedItems: Array<String>
    
    init(goalId: String, userId: String, groupId: String,completedItems: Array<String> = []) {
        self.id = goalId
        self.userId = userId
        self.groupId = groupId
        self.completedItems = completedItems
    }
}

extension UserGoalProgressModel {
    static var dummy1 = UserGoalProgressModel(goalId: "임시값", userId: "임시값", groupId: "임시값")
}
