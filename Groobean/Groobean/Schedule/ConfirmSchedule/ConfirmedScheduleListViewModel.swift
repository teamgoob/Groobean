//
//  ConfirmedScheduleListViewModel.swift
//  Groobean
//
//  Created by kaeun on 10/19/25.
//
//Firestore에서 여러 확정일정을 구독하고 관리하는 상태/로직 관리 클래스

import Foundation
import Combine

@MainActor
final class ConfirmedScheduleListViewModel: ObservableObject {
    @Published var confirmedSchedules: [ConfirmedScheduleModel] = []
    @Published var loadErrorMessage: String?

    // 선택된 그룹이 바뀔 때마다 리스너 재시작
    func bind(groupId: String) {
        guard !groupId.isEmpty else {
            confirmedSchedules = []
            ConfirmedScheduleRepository.shared.stopListening()
            return
        }

        ConfirmedScheduleRepository.shared.startListeningConfirmedSchedules(
            groupId: groupId,
            onChange: { [weak self] items in
                Task { @MainActor in
                    self?.confirmedSchedules = items
                }
            },
            onError: { [weak self] error in
                Task { @MainActor in
                    self?.loadErrorMessage = error.localizedDescription
                }
            }
        )
    }

    func stop() {
        ConfirmedScheduleRepository.shared.stopListening()
    }
}
