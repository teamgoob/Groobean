//
//  ConfirmedScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 10/19/25.
//
//Firestore 리스너 관리

import Foundation
import FirebaseFirestore

// MARK: - 확정일정 저장소 프로토콜 (테스트/모킹 주입용)
protocol ConfirmedScheduleRepositoryType {
    func startListeningConfirmedSchedules(
        groupId: String,
        onChange: @escaping ([ConfirmedScheduleModel]) -> Void,
        onError: @escaping (Error) -> Void
    )
    func stopListening()
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date?,
        icon: ScheduleIcon?
    ) async throws
    func deleteConfirmed(documentId: String, groupId: String) async throws
}

final class ConfirmedScheduleRepository: ConfirmedScheduleRepositoryType {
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
    
    // 바로 확정 생성
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date? = nil,
        icon: ScheduleIcon? = nil
    ) async throws {
        let db = Firestore.firestore()
        let ref = db.collection("groups")
            .document(groupId)
            .collection("confirmedSchedules")
            .document()                  // 새 문서 ID 생성
        let docId = ref.documentID

        var payload: [String: Any] = [
            "id": docId,
            "groupId": groupId,
            "title": title,
            "description": description,
            "finalDate": Timestamp(date: finalDate),
            "status": "confirmed",
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        if let end = finalEndDate {
            payload["finalEndDate"] = Timestamp(date: end)
        }
        if let icon { payload["iconRaw"] = icon.rawValue }

        try await ref.setData(payload, merge: false)
    }
    
    // 확정 일정 삭제 (뷰모델에서 Firestore 직접 접근하지 않도록 저장소로 위임)
    func deleteConfirmed(documentId: String, groupId: String) async throws {
        guard !documentId.isEmpty, !groupId.isEmpty else {
            throw NSError(domain: "ConfirmedScheduleRepository", code: 400, userInfo: [NSLocalizedDescriptionKey: "groupId/documentId 비어 있음"])}
        let db = Firestore.firestore()
        try await db.collection("groups").document(groupId)
            .collection("confirmedSchedules").document(documentId)
            .delete()
    }
    
}
