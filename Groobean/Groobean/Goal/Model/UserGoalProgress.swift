//
//  GoalModel.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import Foundation

struct UserGoalProgress: Identifiable, Hashable, Codable {
    let id: String
    var completedItems: Dictionary<String, Dictionary<String, String>> = [:]
    
    init(goalId: String) {
        self.id = goalId
    }
}
