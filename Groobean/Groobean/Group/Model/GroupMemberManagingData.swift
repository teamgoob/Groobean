//
//  GroupMemberManagingData.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/10.
//

import Foundation

// MARK: - GroupMemberManagingData 구조체
// 그룹 멤버 관리를 위한 멤버 정보를 저장하기 위한 구조체
struct GroupMemberManagingData: Identifiable {
    // 멤버 ID
    let id: String
    // 멤버 프로필 이미지 URL
    let profileImageUrl: String?
    // 멤버 별명
    let nickname: String
}
