//
//  GroupData.swift
//  Groobean
//
//  Created by 박선린 on 8/5/25.
//

import Foundation

// MARK: - GroupData 구조체
// 유저 상세 정보 저장
struct GroupData: Codable, Identifiable {
    var id: String            // 그룹 고유 ID (Firebase의 documentID 등)
    var name: String          // 그룹 이름
    var ownerId: String       // 그룹을 만든 사용자 ID
    var members: [String]     // 사용자 ID 목록
    var description: String?  // 그룹 설명
    var createdAt: Date       // 생성일
    

    
    // MARK: - 프리뷰 및 테스트용 더미 데이터
    static let dummy = GroupData(
        id: UUID().uuidString,
        name: "iOS 개발자 그룹",
        ownerId: "user1",
        members: ["user1", "user2", "user3", "user4", "user5", "user6", "user7", "user8", "user9", "user10"],
        description: "SwiftUI 프로젝트를 함께하는 개발자 그룹입니다.",
        createdAt: Date()
    )
    

}
