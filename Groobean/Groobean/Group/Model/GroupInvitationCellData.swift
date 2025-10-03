//
//  GroupInvitationCellData.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/26.
//

import Foundation

// MARK: - GroupInvitationCellData 구조체
// 그룹 초대 목록에 표시할 정보를 저장하기 위한 구조체
struct GroupInvitationCellData: Identifiable {
    // 초대를 보낸 그룹 아이디
    let id: String
    // 초대를 보낸 그룹 이름
    let groupName: String
    // 초대를 보낸 사용자 프로필 이미지
    let inviterProfileImageUrl: String?
    // 초대를 보낸 사용자 이름
    let inviterName: String
    // 초대를 보낸 시점
    let date: Date
    
    // 초대 발송 시점으로부터의 상대적인 시간을 문자열로 변환하는 계산 속성
    var relativeTimeString: String {
        let timeIntervalSinceNow = Int(date.timeIntervalSinceNow)
        
        if timeIntervalSinceNow < 60 {
            return "방금 전"
        } else if timeIntervalSinceNow < 3600 {
            return "\(timeIntervalSinceNow / 60)분 전"
        } else if timeIntervalSinceNow < 86400 {
            return "\(timeIntervalSinceNow / 3600)시간 전"
        } else if timeIntervalSinceNow < 2592000 {
            return "\(timeIntervalSinceNow / 86400)일 전"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy년 MM월 dd일"
            return formatter.string(from: date)
        }
    }
}
