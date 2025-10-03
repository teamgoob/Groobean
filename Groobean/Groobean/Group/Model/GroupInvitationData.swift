//
//  GroupInvitationData.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/26.
//

import Foundation

// MARK: - GroupInvitationData 구조체
// 그룹 초대 정보를 저장하기 위한 구조체
struct GroupInvitationData: Codable {
    // 초대를 보낸 그룹 아이디
    let groupId: String
    // 초대를 보낸 사용자 아이디
    let inviterId: String
    // 초대를 받은 사용자 아이디
    let inviteeId: String
    // 초대를 보낸 시점
    let date: Date
}
