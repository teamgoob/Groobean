//
//  GroupData.swift
//  Groobean
//
//  Created by 박선린 on 8/5/25.
//

import Foundation

// MARK: - GroupData 구조체
// 유저 상세 정보 저장
struct GroupData: Codable, Identifiable, Equatable {
    var id: String            // 그룹 고유 ID (Firebase의 documentID 등)
    var name: String          // 그룹 이름
    var ownerId: String       // 그룹을 만든 사용자 ID
    var members: [String: String]     // 그룹 멤버 ID와 각 멤버의 그룹 내 별명을 저장하는 딕셔너리
    var description: String?  // 그룹 설명
    var createdAt: Date       // 생성일
}

// MARK: - 프리뷰 및 테스트용 더미 데이터
extension GroupData {
    static let dummy = GroupData(
        id: "DummyGroupId1",
        name: "더미그룹1",
        ownerId: "DummyUser1",
        members: ["JaK86mDDYMeXyYAQKcCaAMOjznX2": "JaK86mDDYMeXyYAQKcCaAMOjznX2",
                  "KRVXIfGAypVJPOrFK5n0gaJ4jf03": "KRVXIfGAypVJPOrFK5n0gaJ4jf03",
                  "fHiNXwYwgbTBCTnbMQLNK1BPPaS2": "fHiNXwYwgbTBCTnbMQLNK1BPPaS2",
                  "gKs9MD1r0MO1A6hKdvPfAzMXWc83": "gKs9MD1r0MO1A6hKdvPfAzMXWc83",
                  "vBz2kMIbk8QPu9d0A1RcPKk9pE32": "vBz2kMIbk8QPu9d0A1RcPKk9pE32"],
        description: "SwiftUI 프로젝트를 함께하는 개발자 그룹입니다.",
        createdAt: Date()
    )
    
    
    
    static let dummys: Dictionary<String, GroupData> = [
        "DummyGroupId1" : GroupData(
            id: "DummyGroupId1",
            name: "더미그룹1",
            ownerId: "DummyUser1",
            members: ["DummyUser1": "DummyUser1", "DummyUser2": "DummyUser2", "DummyUser3": "DummyUser3", "DummyUser4": "DummyUser4"],
            description: "SwiftUI 프로젝트를 함께하는 개발자 그룹입니다.",
            createdAt: Date()
        ),
        
        "DummyGroupId2" : GroupData(
            id: "DummyGroupId2",
            name: "더미그룹2",
            ownerId: "DummyUser1",
            members: ["DummyUser1": "DummyUser1", "DummyUser2": "DummyUser2", "DummyUser3": "DummyUser3", "DummyUser4": "DummyUser4"],
            description: "SwiftUI 프로젝트를 함께하는 개발자 그룹입니다.",
            createdAt: Date()
        ),
        
        "DummyGroupId3" : GroupData(
            id: "DummyGroupId3",
            name: "더미그룹3",
            ownerId: "DummyUser2",
            members: ["DummyUser1": "DummyUser1", "DummyUser2": "DummyUser2", "DummyUser3": "DummyUser3", "DummyUser4": "DummyUser4"],
            description: "SwiftUI 프로젝트를 함께하는 개발자 그룹입니다.",
            createdAt: Date()
        ),
        
        "DummyGroupId4" : GroupData(
            id: "DummyGroupId4",
            name: "더미그룹4",
            ownerId: "DummyUser2",
            members: ["DummyUser1": "DummyUser1", "DummyUser2": "DummyUser2", "DummyUser3": "DummyUser3", "DummyUser4": "DummyUser4"],
            description: "SwiftUI 프로젝트를 함께하는 개발자 그룹입니다.",
            createdAt: Date()
        )
    ]
}
