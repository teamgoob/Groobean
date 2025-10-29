//
//  ScheduleListViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI
import FirebaseFirestore
//조율일정 쪽의 목록 상태, 삭제, 확정 이동, 실시간 리스너 구독
final class ScheduleListViewModel: ObservableObject {
    
    // 목록 데이터는 ViewModel이 영속
    @Published var pendingSchedules: [PendingScheduleModel] = []

    // 선택 탭도 보존
    @Published var selectedTab: ScheduleSegmentedCategory = .pending

    // 필요한 경우 행들의 didVote 결과를 캐싱해 재계산을 줄일 수 있음
    @Published var didVoteCache: [UUID: Bool] = [:]

    // 저장소는 구현체가 아닌 프로토콜에 의존 (의존성 주입)
    private let repository: ScheduleRepositoryType

    // 기본값은 실제 구현을 사용하고, 테스트에서는 모킹 저장소를 주입
    init(repository: ScheduleRepositoryType = ScheduleRepository.shared) {
        self.repository = repository
    }
    
    @MainActor
    func switchToConfirmedTab() {
        selectedTab = .confirmed
    }
    

    
    // 설명: 조율 → 확정 이동 비즈니스 로직
    // 왜: 확정 완료 후 리스트/탭 갱신을 중앙에서 처리
@MainActor
    func confirmPendingSchedule(with payload: ConfirmedSchedulePayload) async {
        do {
            // 예시) 저장소에 실제 이동 로직 위임
            try await repository.movePendingToConfirmed(payload: payload)
            
            // 확정 탭으로 전환 (Swift 6에서 UI 상태 변경은 MainActor 보장)
            selectedTab = .confirmed
        } catch {
            print("[confirmPendingSchedule] error: \(error)")
        }
    }
    
    // 설명: Swift 6에서 EnvironmentObject 상태를 안전하게 변경
    // MARK: - 삭제 관련 메서드
    /// 조율 일정 단건 삭제 (통합 Repository 경유)
    /// - 왜: 삭제 경로/보조 데이터 정리를 Repository 한 곳에서 일관 처리
    /// - 어디: groups/{groupId}/pendingSchedules/{documentId} + (Repository 내부의 투표/집계 정리 포함)
    @MainActor
    func deleteOne(_ schedule: PendingScheduleModel, groupId: String) async {
        // Firestore 문서 삭제 (조율일정 컬렉션)
        await repository.delete(
            groupId: groupId,
            documentId: schedule.documentId,
            in: ScheduleRepository.ScheduleCollection.pending
        )
        // 실시간 리스너가 꺼져 있는 경우에만 로컬 목록에서 제거
        // 주의: 본 뷰모델은 `isListening`이 계산 프로퍼티(리스너 존재 여부)로 제공됨
        if !isListening {
            withAnimation {
                pendingSchedules.removeAll { $0.documentId == schedule.documentId }
            }
        }
    }
    
    
    
    
    // MARK: - 실시간 리스너 (schedules) 관리
    // Firestore 리스너 핸들
    private var schedulesListener: ListenerRegistration?

    /// 외부에서 현재 리스닝 여부 확인용
    var isListening: Bool { schedulesListener != nil }

    /// 그룹 ID 기반 실시간 구독 시작
    @MainActor
    func startListening(groupId: String) {
        // 그룹 ID가 비어 있으면 리스너 해제 및 목록 초기화
        guard !groupId.isEmpty else {
            self.pendingSchedules = []
            schedulesListener?.remove()
            schedulesListener = nil
            return
        }
        // 기존 리스너 해제
        schedulesListener?.remove()
        schedulesListener = nil

        let query = Firestore.firestore()
            .collection("groups").document(groupId)
            .collection("pendingSchedules")
            .order(by: "voteStartDate", descending: false)

        // 실시간 구독 시작
        schedulesListener = query.addSnapshotListener { [weak self] snapshot, error in
            if let error = error {
                print("🔥 schedules listener error: \(error)")
            }
            guard let docs = snapshot?.documents else {
                DispatchQueue.main.async { self?.pendingSchedules = [] }
                return
            }
            let items = docs.compactMap { PendingScheduleModel.fromSnapshot($0) }
            DispatchQueue.main.async { self?.pendingSchedules = items }
        }
    }

    /// 실시간 구독 중단
    @MainActor
    func stopListening() {
        schedulesListener?.remove()
        schedulesListener = nil
    }
}
