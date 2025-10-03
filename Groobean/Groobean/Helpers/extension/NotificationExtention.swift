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

