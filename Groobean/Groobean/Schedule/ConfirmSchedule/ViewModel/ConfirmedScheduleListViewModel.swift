//
//  ConfirmedScheduleListViewModel.swift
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

        guard !groupId.isEmpty else {
            confirmedSchedules = []
            repository.stopListening()
            return
        }

        repository.startListeningConfirmedSchedules(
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
        repository.stopListening()
    }
    // MARK: - 확정 일정 삭제
    @MainActor
    func deleteConfirmed(documentId: String, groupId: String) async {
        guard !documentId.isEmpty, !groupId.isEmpty else {
            log.error("[ConfirmedDelete] groupId 또는 documentId 비어 있음")
            return
        }
        do {
            try await repository.deleteConfirmed(documentId: documentId, groupId: groupId)
            log.info("[ConfirmedDelete] 삭제 완료: \(documentId, privacy: .public)")
        } catch {
            log.error("[ConfirmedDelete] 삭제 실패: \(error.localizedDescription, privacy: .public)")
        }
    }
}
