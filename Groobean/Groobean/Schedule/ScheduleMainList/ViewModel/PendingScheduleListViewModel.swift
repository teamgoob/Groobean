//
//  File.swift
//  Groobean
//
//  Created by kaeun on 10/3/25.
//

import SwiftUI

// --------------------------
// ViewModel: 리스트 관리용
// --------------------------

// 리스트 전체를 관리하며, 특정 일정의 투표 상태를 갱신하면 UI에 반영되도록 함
final class PendingScheduleListViewModel: ObservableObject {
    @Published var schedules: [PendingScheduleModel] = []
    @Published var isListening: Bool = true

    // 저장소는 구현체가 아닌 프로토콜 타입으로 보관 (의존성 주입)
    private let repository: ScheduleRepositoryType

    // 기본값은 실제 구현을 사용하고, 테스트에서는 모킹 저장소를 주입
    init(repository: ScheduleRepositoryType = ScheduleFacade.shared) {
        self.repository = repository
    }
    
    // UUID 기반 갱신: 문서 ID가 UUID로 생성된 경우에 동작
    // 이유: Firestore 문서 ID 전략이 팀/환경에 따라 다를 수 있으므로 보조 API 제공
    // 특정 일정의 투표 상태를 완료로 갱신 (UUID 버전)
    func markVoted(scheduleID: UUID) {
        if let index = schedules.firstIndex(where: { $0.uuid == scheduleID }) {
            schedules[index].style = .voted  // 투표 완료 상태로 변경
        }
    }
    
    // 편의 오버로드: String → UUID 변환 후 동일 로직 수행
    // 주의: 문서 ID가 UUID 포맷이 아닌 경우 이 메서드는 아무 동작을 하지 않음
    func markVoted(scheduleID: String) {
        // 외부에서 String으로 넘어올 수 있는 경우를 대비해 안전 변환
        guard let uuid = UUID(uuidString: scheduleID) else { return }
        markVoted(scheduleID: uuid)
    }
    
    
    // MARK: - 삭제 관련 메서드
    @MainActor
    func deleteSchedules(at indexSet: IndexSet, from filtered: [PendingScheduleModel], groupId: String) async {
        let snapshot = filtered
        let targets: [PendingScheduleModel] = indexSet.compactMap { idx in
            guard snapshot.indices.contains(idx) else { return nil }
            return snapshot[idx]
        }

        // Firestore 문서 삭제
        for schedule in targets {
            // 실제 경로는 pendingSchedules (투표/집계 정리 포함)
            print("[DEL] groups/\(groupId)/pendingSchedules/\(schedule.documentId ?? "")")
            await repository.delete(
                groupId: groupId,
                documentId: schedule.documentId ?? "",
                in: ScheduleFacade.ScheduleCollection.pending
            )
        }

        // 실시간 리스너가 꺼져 있는 경우 로컬 배열에서도 삭제
        if !Task.isCancelled {
            if !isListening {
                withAnimation {
                    let targetIds = Set(targets.map { $0.documentId })
                    schedules.removeAll { targetIds.contains($0.documentId) }
                }
            }
        }
    }
}
