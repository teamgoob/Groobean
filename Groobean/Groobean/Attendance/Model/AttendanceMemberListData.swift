//
//  AttendanceMemberListData.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/15.
//

import Foundation

// MARK: - AttendanceMemberListData 구조체
// 이번 달 그룹 출석 순위표 정보 저장
struct AttendanceMemberListData: Identifiable {
    // 사용자 ID
    let id: String
    // 사용자 이름
    var name: String
    // 사용자 별명 (지정 시)
    var nickname: String?
    // 사용자 프로필 이미지
    var profileImageUrl: String?
    // 사용자 출석일 수
    var attendanceCount: Int
    // 사용자 출석률 순위
    var rank: Int
    
    // UserData 타입을 입력 받는 생성자
    init(userData: UserData, attendanceCount: Int, rank: Int) {
        self.id = userData.id
        self.name = userData.name
        // 사용자의 별명은 현재 선택된 그룹 정보에서 가져옴
        self.nickname = GroupManager.shared.currentGroupData?.members[userData.id]
        self.profileImageUrl = userData.profileImageUrl
        self.attendanceCount = attendanceCount
        self.rank = rank
    }
    
    // 전체 속성을 입력 받는 생성자
    init(id: String, name: String, nickname: String? = nil, profileImageUrl: String? = nil, attendanceCount: Int, rank: Int) {
        self.id = id
        self.name = name
        self.nickname = nickname
        self.profileImageUrl = profileImageUrl
        self.attendanceCount = attendanceCount
        self.rank = rank
    }
}

extension AttendanceMemberListData {
    // 순위표 샘플 데이터
    static let sampleData: [AttendanceMemberListData] = [
        AttendanceMemberListData(id: "1234567890", name: "Kongdol", attendanceCount: 10, rank: 1),
        AttendanceMemberListData(id: "0987654321", name: "Kongsoon", attendanceCount: 9, rank: 2),
        AttendanceMemberListData(id: "1122334455", name: "Kongsick", attendanceCount: 8, rank: 33)
    ]
}
