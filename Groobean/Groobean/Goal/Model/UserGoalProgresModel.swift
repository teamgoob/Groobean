//
//  GoalModel.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import Foundation

struct UserGoalProgressModel: Identifiable, Hashable, Codable {
    let id: String
    var completedItems: Array<String>
    
    init(goalId: String, completedItems: Array<String> = []) {
        self.id = goalId
        self.completedItems = completedItems
    }
}

extension UserGoalProgressModel {
    static var dummy1 = UserGoalProgressModel(goalId: "임시값")
}
