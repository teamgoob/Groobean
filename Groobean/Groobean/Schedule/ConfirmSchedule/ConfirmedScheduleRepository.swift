//
//  ConfirmedScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 10/19/25.
//
//Firestore 리스너 관리

import Foundation
import FirebaseFirestore

final class ConfirmedScheduleRepository {
    static let shared = ConfirmedScheduleRepository()
    private init() {}

    private var listener: ListenerRegistration?

    // 현재 그룹의 확정일정 컬렉션을 실시간 리스닝 시작
    func startListeningConfirmedSchedules(
        groupId: String,
        onChange: @escaping ([ConfirmedScheduleModel]) -> Void,
        onError: @escaping (Error) -> Void
    ) {
        stopListening()

        // Required Firestore index: collection "confirmedSchedules" with field "finalDate" (type: timestamp) ascending
        // /groups/{groupId}/confirmedSchedules 경로에서 finalDate 기준 정렬
        let ref = Firestore.firestore()
            .collection("groups").document(groupId)
            .collection("confirmedSchedules")
            .order(by: "finalDate", descending: false)

        listener = ref.addSnapshotListener { snapshot, error in
            if let error = error {
                onError(error)
                return
            }
            guard let docs = snapshot?.documents else {
                onChange([])
                return
            }

            // 스냅샷을 모델 배열로 변환
            let items = docs.compactMap { ConfirmedScheduleModel.fromSnapshot($0) }
            onChange(items)
        }
    }

    // 리스너 해제
    func stopListening() {
        listener?.remove()
        listener = nil
    }
}
