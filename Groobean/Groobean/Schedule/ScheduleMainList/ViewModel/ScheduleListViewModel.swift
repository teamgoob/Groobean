//
//  ScheduleListViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI
import FirebaseFirestore

final class ScheduleListViewModel: ObservableObject {
    
    // 목록 데이터는 ViewModel이 영속
    @Published var pendingSchedules: [PendingScheduleModel] = []

    // 선택 탭도 보존
    @Published var selectedTab: ScheduleSegmentedCategory = .pending

    // 필요한 경우 행들의 didVote 결과를 캐싱해 재계산을 줄일 수 있음
    @Published var didVoteCache: [UUID: Bool] = [:]
    
    // MARK: - Firestore 삭제 헬퍼
    @MainActor
        func deleteSchedule(_ schedule: PendingScheduleModel, groupId: String) async {
            // 문서 ID 확인
            let documentId = schedule.documentId
            guard !documentId.isEmpty else {
                print("[삭제 실패] 문서 ID가 비어 있음: \(schedule)")
                return
            }
            guard !groupId.isEmpty else {
                print("[삭제 실패] groupId가 비어 있음")
                return
            }

            do {
                let db = Firestore.firestore()
                try await db
                    .collection("groups").document(groupId)
                    .collection("schedules")
                    .document(documentId)
                    .delete()

                // 주석: 실시간 리스너가 .removed 이벤트를 내려주므로 로컬 수정 불필요
            } catch {
                print("[삭제 실패] id=\(documentId), error=\(error)")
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
            .collection("schedules")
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
