//
//  ScheduleVotingViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/5/25.
//

import SwiftUI

// MARK: - ViewModel
final class ScheduleVotingViewModel: ObservableObject {
    // 선택된 15분 단위 슬롯 집합
    @Published var selected: Set<TimeSlot> = []
    
    // 24시간, 1시간 = 2칸(30분) 기준
    let hours: [Int] = Array(0..<24)
    let quartersPerHour: Int = VoteSlotConfig.segmentsPerHour   // ← 전역 설정 사용
        
    
    // 시간 라벨 표시용 포맷 (오전/오후 h시)
    func labelForHour(_ hour: Int) -> String {
        // 오전/오후 표기 및 12시간제 변환
        let period = hour < 12 ? "오전" : "오후"
        let h12 = hour % 12 == 0 ? 12 : hour % 12
        return "\(period) \(h12)시"
    }
    
    // 셀 선택 토글
    func toggle(hour: Int, quarter: Int) {
        let slot = TimeSlot(hour: hour, quarter: quarter)
        if selected.contains(slot) {
            selected.remove(slot)
        } else {
            selected.insert(slot)
        }
    }
    
    // 선택 여부 조회
    func isSelected(hour: Int, quarter: Int) -> Bool {
        selected.contains(TimeSlot(hour: hour, quarter: quarter))
    }
    
    // 특정 슬롯의 선형 인덱스 변환
        func linearIndex(of slot: TimeSlot) -> Int {
            slot.hour * VoteSlotConfig.segmentsPerHour + slot.quarter
        }
    
    // 선형 인덱스에서 슬롯 복원
        func slot(fromLinear index: Int) -> TimeSlot {
            let h = index / VoteSlotConfig.segmentsPerHour
            let q = index % VoteSlotConfig.segmentsPerHour
            return TimeSlot(hour: h, quarter: q)
        }
    
    // 선택 상태 강제 지정 (드래그 페인팅에 활용)
    func set(_ slot: TimeSlot, isSelected: Bool) {
        if isSelected {
            selected.insert(slot)
        } else {
            selected.remove(slot)
        }
    }
    
    // 모든 선택 해제
    func clearAll() {
        selected.removeAll()
    }
}
