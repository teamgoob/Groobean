//
//  ScheduleRepository.swift
//  Groobean
//
//  Created by kaeun on 10/20/25.
//

// MARK: - Facade 파일입니다.
import Foundation
import FirebaseFirestore

// MARK: - 저장소 프로토콜 (테스트/모킹 주입용)
// 왜: ViewModel이 프로토콜 타입에만 의존하면, 단위 테스트에서 모킹 저장소를 쉽게 교체할 수 있음
protocol ScheduleRepositoryType {
    // 조율 일정 생성 (생성자 UID 전달 포함)
    func createPendingSchedule(
        groupId: String,
        title: String,
        description: String,
        expectedDates: [Date],
        voteStartDate: Date,
        voteEndDate: Date,
        tabRaw: String,
        styleRaw: String,
        createdByUid: String
    ) async throws -> String

    // 조율 → 확정 이동
    func movePendingToConfirmed(payload: ConfirmedSchedulePayload) async throws

    // 바로 확정 생성
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date?,
        icon: ScheduleIcon?,
        createdByUid: String
    ) async throws

    // 일정 삭제(통합 API)
    func delete(groupId: String, documentId: String, in collection: ScheduleFacade.ScheduleCollection) async

    /// 조율 일정(pendingSchedules) 실시간 구독 시작
    /// - Returns: 리스너 해제용 핸들(ListenerRegistration)
    func startListeningPendingSchedules(
        groupId: String,
        onChange: @escaping ([PendingScheduleModel]) -> Void,
        onError: @escaping (Error) -> Void
    ) -> ListenerRegistration
    
    
}


final class ScheduleFacade {
    // 싱글톤은 유지하되, 테스트/모킹을 위해 생성자 주입도 허용
    static let shared = ScheduleFacade()

    // Firestore 인스턴스를 주입 가능하게 변경
    let db: Firestore

    private let confirmedRepo: ConfirmedScheduleRepositoryType
    private let pendingRepo: PendingScheduleRepositoryType

    // 왜: 단위 테스트에서 모킹 저장소/에뮬레이터를 주입하기 위함
    init(
        db: Firestore = Firestore.firestore(),
        confirmedRepo: ConfirmedScheduleRepositoryType = ConfirmedScheduleRepository.shared,
        pendingRepo: PendingScheduleRepositoryType = PendingScheduleRepository.shared
    ) {
        self.db = db
        self.confirmedRepo = confirmedRepo
        self.pendingRepo = pendingRepo
    }
    
    
    
    // MARK: - 공통 컬렉션 식별자 (조율/확정 공통 처리용)
    enum ScheduleCollection {
        case pending     // 조율일정
        case confirmed   // 확정일정

        // Firestore 컬렉션명 매핑
        var collectionName: String {
            switch self {
            case .pending:   return "pendingSchedules"
            case .confirmed: return "confirmedSchedules"
            }
        }
    }

    
    // MARK: - 조율일정 추가 얇은 위임
    // 설명: 통합 API → 도메인 저장소로 위임
    // 왜: 도메인 로직 일관성/테스트 용이성 확보, 호출부(DI) 단순화
    func createPendingSchedule(
        groupId: String,
        title: String,
        description: String,
        expectedDates: [Date],
        voteStartDate: Date,
        voteEndDate: Date,
        tabRaw: String,
        styleRaw: String,
        createdByUid: String
    ) async throws -> String {
        return try await pendingRepo.createPendingSchedule(
            groupId: groupId,
            title: title,
            description: description,
            expectedDates: expectedDates,
            voteStartDate: voteStartDate,
            voteEndDate: voteEndDate,
            tabRaw: tabRaw,
            styleRaw: styleRaw,
            createdByUid: createdByUid
        )
    }

    // MARK: - 바로 확정 생성  얇은 위임 : 의존성 역전(DI) 유지용 실제 구현은 확정일정 레포지토리에 있음
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date? = nil,
        icon: ScheduleIcon? = nil,
        createdByUid: String

    ) async throws {
        // 도메인 저장소로 위임: 권한 가드/알림 포함 구현은 ConfirmedScheduleRepository에서 단일 관리
        try await confirmedRepo.createConfirmedDirect(
            groupId: groupId,
            title: title,
            description: description,
            finalDate: finalDate,
            finalEndDate: finalEndDate,
            icon: icon,
            createdByUid: createdByUid

        )
    }

    
    // MARK: - 조율 → 확정 이동 얇은 위임
    func movePendingToConfirmed(payload: ConfirmedSchedulePayload) async throws {
    
        //  조율 → 확정 이동은 확정 도메인 저장소로 위임하여 권한/알림/정리를 한곳에서 관리
        //  파사드는 엔트리 포인트 역할만 수행하고, 비즈니스 로직은 도메인 저장소(Confirmed)로 응집
        try await confirmedRepo.moveFromPending(payload: payload)
    }
    
    // MARK: - 조율 일정 실시간 리스너
    /// 조율 일정 목록을 실시간으로 구독하고 변경사항을 콜백으로 전달
    /// - 왜: ViewModel에서 Firestore 직접 의존을 제거하고, 데이터 계층에서 실시간 구독을 응집하기 위함
    func startListeningPendingSchedules(
        groupId: String,
        onChange: @escaping ([PendingScheduleModel]) -> Void,
        onError: @escaping (Error) -> Void
    ) -> ListenerRegistration {
        //    groupId 공백 제거 후 검증
        let gid = groupId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !gid.isEmpty else {
            // 프로토콜 상 반드시 ListenerRegistration을 반환해야 하므로 더미 리스너 반환
            let dummy = db.collection("_invalid").document(UUID().uuidString)
            return dummy.addSnapshotListener { _, _ in }
        }

        // /groups/{groupId}/pendingSchedules 컬렉션을 실시간 구독
        let query = db.collection("groups")
            .document(gid)
            .collection(ScheduleCollection.pending.collectionName)
            .order(by: "voteStartDate", descending: false)

        return query.addSnapshotListener { snapshot, error in
            if let error = error {
                onError(error)
                return
            }

            let docs = snapshot?.documents ?? []
            let items = docs.compactMap { PendingScheduleModel.fromSnapshot($0) }
            onChange(items)
        }
    }

    // MARK: - 조율일정 삭제: 도메인 저장소로 위임
    /// 설명: 파사드에서 조율 삭제는 PendingScheduleRepository로 위임만 수행
    /// 왜: 관심사 분리(도메인별 로직 응집) + 테스트 용이성
    func deletePendingById(groupId: String, documentId: String) async {
        await pendingRepo.deletePendingById(groupId: groupId, documentId: documentId)
    }
    
    // MARK: - 일정 삭제(통합 API)
    @MainActor
    func delete(groupId: String, documentId: String, in collection: ScheduleCollection) async {
        guard !groupId.isEmpty, !documentId.isEmpty else {
            print("[ScheduleRepository] ❌ delete: groupId/documentId 비어 있음 (groupId: \(groupId), doc: \(documentId))")
            return
        }
        switch collection {
        case .pending:
            // 조율일정 삭제는 투표/집계 정리까지 포함
            await deletePendingById(groupId: groupId, documentId: documentId)
        case .confirmed:
            do {
                // 확정일정 삭제는 도메인 저장소로 위임 (권한 가드 포함)
                try await confirmedRepo.deleteConfirmed(documentId: documentId, groupId: groupId)
                print("[ScheduleRepository] ✅ delete(confirmed): /groups/\(groupId)/\(collection.collectionName)/\(documentId)")
            } catch {
                // 오류를 상위로 전파하지 않고 로그만 남김 (호출부는 UI 로직에 집중)
                print("[ScheduleRepository] ❌ delete(confirmed) 실패: \(error)")
            }
        }
    }
    
}



// MARK: - 프로토콜 적합 선언
extension ScheduleFacade: ScheduleRepositoryType {}
