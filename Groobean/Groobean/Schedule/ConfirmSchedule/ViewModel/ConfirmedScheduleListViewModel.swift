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
    // MARK: - 확정 일정 삭제
    @MainActor
    func deleteConfirmed(documentId: String, groupId: String) async {
        guard !documentId.isEmpty, !groupId.isEmpty else {
            print("[ConfirmedDelete] groupId 또는 documentId가 비어 있습니다.")
            return
        }

        do {
            let db = Firestore.firestore()
            try await db
                .collection("groups").document(groupId)
                .collection("confirmedSchedules")
                .document(documentId)
                .delete()

            // 실시간 리스너가 .removed 이벤트를 내려주므로
            // 여기서 confirmedSchedules 배열을 직접 수정할 필요는 없습니다.
            print("[ConfirmedDelete] ✅ 삭제 완료: \(documentId)")
        } catch {
            print("[ConfirmedDelete] ❌ 삭제 실패: \(error)")
        }
    }
}
