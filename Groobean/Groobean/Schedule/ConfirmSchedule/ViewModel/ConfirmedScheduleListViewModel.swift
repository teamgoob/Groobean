//
//  ConfirmedScheduleViewModel.swift
//  Groobean
//
//  Created by kaeun on 10/19/25.
//
//Firestore에서 여러 확정일정을 구독하고 관리하는 상태/로직 관리 클래스

import Foundation
import Combine
import FirebaseFirestore
import os

@MainActor
final class ConfirmedScheduleListViewModel: ObservableObject {
    
    @Published var confirmedSchedules: [ConfirmedScheduleModel] = []
    @Published var loadErrorMessage: String?

    // 현재 리스너 상태 및 중복 구독 방지용 그룹ID
    @Published private(set) var isListening: Bool = false
    private var currentGroupId: String?

    // 저장소는 구현체가 아닌 프로토콜에 의존 (의존성 주입)
    private let repository: ConfirmedScheduleRepositoryType
    // 운영 로깅 (print 대신 Logger 사용)
    private let log = Logger(subsystem: "com.song.Groobean", category: "ConfirmedVM")

    // 기본값은 실제 구현, 테스트에서는 모킹 저장소를 주입
    init(repository: ConfirmedScheduleRepositoryType = ConfirmedScheduleRepository.shared) {
        self.repository = repository
    }

    // 선택된 그룹이 바뀔 때마다 리스너 재시작
    func bind(groupId: String) {
        // 공백/빈 문자열 방어
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty else {
            log.debug("[bind] 빈 groupId → 리스너 해제 및 목록 초기화")
            confirmedSchedules = []
            repository.stopListening()
            isListening = false
            currentGroupId = nil
            return
        }

        // 동일 그룹으로 이미 구독 중이면 재바인딩 생략(중복 구독 방지)
        if isListening, currentGroupId == gid {
            log.debug("[bind] 동일 groupId(\(gid))로 이미 구독 중 → 스킵")
            return
        }

        // 기존 리스너 정리 후 새 구독 시작
        repository.stopListening()
        currentGroupId = gid

        log.debug("[bind] 확정일정 리스너 시작: groupId=\(gid)")
        repository.startListeningConfirmedSchedules(
            groupId: gid,
            onChange: { [weak self] items in
                Task { @MainActor in
                    self?.confirmedSchedules = items
                    self?.isListening = true
                }
            },
            onError: { [weak self] error in
                Task { @MainActor in
                    self?.loadErrorMessage = error.localizedDescription
                    self?.isListening = false
                }
            }
        )
    }

    func stop() {
        log.debug("[stop] 확정일정 리스너 해제")
        repository.stopListening()
        isListening = false
        currentGroupId = nil
    }
}
