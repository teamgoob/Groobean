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

//struct UserGoalProgressBlockModel: Hashable, Codable {
struct RootMapBlock: Hashable, Codable {    
//    let id: String
//    var userGoalProgresses: [String:UserGoalProgressModel] //[UserGoalProgressModel]
    let map: [String: UserGoalProgressModel]
    
    /// 동적 키를 읽기 위한 코딩키
        struct DynamicCodingKeys: CodingKey {
            var stringValue: String
            init?(stringValue: String) { self.stringValue = stringValue }
            var intValue: Int? { nil }
            init?(intValue: Int) { return nil }
        }

        /// 커스텀 디코딩: 루트의 모든 키(= goalID)를 순회하며 값 디코드
        init(from decoder: Decoder) throws {
            // 루트 컨테이너를 동적 키로 연다
            let container = try decoder.container(keyedBy: DynamicCodingKeys.self)
            // 임시 딕셔너리 생성
            var tmp: [String: UserGoalProgressModel] = [:]
            // 존재하는 모든 키(= goalID)를 순회
            for key in container.allKeys {
                // 해당 키의 값을 UserGoalProgressModel로 디코드
                let value = try container.decode(UserGoalProgressModel.self, forKey: key)
                // 딕셔너리에 (goalID, 모델)로 저장
                tmp[key.stringValue] = value
            }
            // 최종 map에 할당
            self.map = tmp
        }
}

extension UserGoalProgressModel {
    static var dummy1 = UserGoalProgressModel(goalId: "임시값", userId: "임시값", groupId: "임시값")
}
