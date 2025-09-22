//
//  AttendanceCalendarModalData.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/21.
//

import Foundation

// MARK: - AttendanceCalendarModalData 구조체
// 달력 내 특정 날짜에 출석한 멤버 정보 저장
struct AttendanceCalendarModalData: Identifiable {
    // 사용자 ID
    let id: String
    // 사용자 이름
    var name: String
    // 사용자 별명 (지정 시)
    var nickname: String?
    // 사용자 프로필 이미지
    var profileImageUrl: String?
    
    // UserData 타입을 입력 받는 생성자
    init(userData: UserData) {
        self.id = userData.id
        self.name = userData.name
        // 사용자의 별명은 현재 선택된 그룹 정보에서 가져옴
        self.nickname = GroupManager.shared.currentGroupData?.members[userData.id]
        self.profileImageUrl = userData.profileImageUrl
    }
    
    // 전체 속성을 입력 받는 생성자
    init(id: String, name: String, nickname: String? = nil, profileImageUrl: String? = nil) {
        self.id = id
        self.name = name
        self.nickname = nickname
        self.profileImageUrl = profileImageUrl
    }
}

extension AttendanceCalendarModalData {
    // 달력 모달에 표시할 샘플 데이터
    static let sampleData: [AttendanceCalendarModalData] = [
        AttendanceCalendarModalData(id: "1234567890", name: "Kongdol"),
        AttendanceCalendarModalData(id: "0987654321", name: "Kongsoon"),
        AttendanceCalendarModalData(id: "1122334455", name: "Kongsick")
    ]
}
