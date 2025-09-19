//
//  VoteSlotConfig.swift
//  Groobean
//
//  Created by kaeun on 9/15/25.
//

import Foundation

/// 시간 슬롯 전역 설정 (한 곳에서만 수정)
enum VoteSlotConfig {
    /// 시간당 칸 수 (30분 단위 → 2칸)
    static let segmentsPerHour: Int = 2
    /// 한 칸(슬롯) 당 분 (30분)
    static let minutesPerSegment: Int = 30
}
