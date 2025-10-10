//
//  ScheduleListViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI

final class ScheduleListViewModel: ObservableObject {
    
    // 목록 데이터는 ViewModel이 영속
    @Published var pendingSchedules: [PendingScheduleModel] = []

    // 선택 탭도 보존
    @Published var selectedTab: ScheduleSegmentedCategory = .pending

    // 필요한 경우 행들의 didVote 결과를 캐싱해 재계산을 줄일 수 있음
    @Published var didVoteCache: [UUID: Bool] = [:]
    
}
