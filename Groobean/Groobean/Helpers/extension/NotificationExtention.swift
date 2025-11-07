//
//  File.swift
//  Groobean
//
//  Created by kaeun on 10/3/25.
//

import Foundation


extension Notification.Name {
    // 투표 집계 변경 시(서버/리스너 반영)
    static let votesDidChange = Notification.Name("VotesDidChange")
    // 내 투표 제출 직후 셀 즉시 갱신용
    static let didSubmitVotes = Notification.Name("didSubmitVotes")
}

extension Notification.Name {
    /// 사용자가 일정 확정을 완료했을 때 포스트되는 노티
    static let didConfirmSchedule = Notification.Name("didConfirmSchedule")
}
