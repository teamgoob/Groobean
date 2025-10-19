//
//  PendingScheduleFormViewModel.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

// PendingScheduleFormViewModel.swift
import SwiftUI
import Combine
import FirebaseFirestore

class PendingScheduleFormViewModel: ObservableObject {
    
    // 그룹 ID: 외부 주입 우선, 없으면 AuthManager의 현재 선택값 사용
    let groupId: String
    
    
    // 나머지 UI 바인딩 프로퍼티들
    @Published var title: String = ""
    @Published var expectedDates: [Date] = []
    @Published var voteStartDate: Date = Date()
    @Published var voteEndDate: Date = Date()
    @Published var description: String = ""
    @Published var tab: ScheduleSegmentedCategory = .pending
    @Published var style: ScheduleStyle = .votePending
    // 저장 상태 표시용
    @Published var isSaving: Bool = false
    @Published var saveError: String? = nil
    
    // 조율일정 리스트
    @Published var pendingSchedules: [PendingScheduleModel] = []


    // 생성자: 메뉴에서 선택된 그룹 ID를 주입
    init(groupId: String) {
        // 외부에서 주입된 값이 우선. 비면 AuthManager의 현재 선택 그룹을 사용
        let authSelected = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
        self.groupId = groupId.isEmpty ? authSelected : groupId
        print("🧭 FormVM init groupId='\(self.groupId)'")   // 디버그 로그
    }
    

    
    // 폼 유효성: 제목과 예정일자 최소 1개 필수
    var isFormValid: Bool {
        // 공백 제거 후 비어있는지 검사 + 예정일자 배열 비어있는지 검사
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !expectedDates.isEmpty
    }
    
    // 조율일정 추가 메서드 (작성 즉시 Firestore 업로드)
    @MainActor
    func addPendingSchedule() async -> Bool {
        // 간단 유효성 검사 (제목/예정일자 필수)
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            saveError = "제목을 입력해 주세요."
            return false
        }
        guard !expectedDates.isEmpty else {
            saveError = "예정일자를 최소 1개 이상 선택해 주세요."
            return false
        }
        
        // 앱 구조상 groupId는 항상 유효해야 함. 개발 단계에서만 점검
        assert(!groupId.isEmpty, "groupId가 비어 있습니다. 탭 진입 조건/주입 경로를 확인하세요.")

        isSaving = true
        defer { isSaving = false }

        do {
            // Firestore 업로드 로직 (그룹 컬렉션 + 루트 schedules 동시 저장)
            let db = Firestore.firestore()

            // 동일한 scheduleId를 두 경로에서 공유하기 위해 /schedules 문서 ID를 먼저 생성
            // 그룹 내부 schedules 컬렉션에 문서 생성
            let rootDoc = db.collection("groups")
                .document(groupId)
                .collection("schedules")
                .document()
            let docId = rootDoc.documentID

            // 서버 시간 사용(클라이언트 시간과 편차 방지)
            let nowServer = FieldValue.serverTimestamp()

            // 공통 페이로드 (그룹 리스트에 필요한 필드 중심)
            let groupPayload: [String: Any] = [
                "id": docId,                                 // 문서 ID 보관(앱 모델과 매칭)
                "groupId": groupId,                          // 그룹 식별자(쿼리 편의)
                "title": trimmed,                            // 제목
                "description": description,                  // 설명(빈 문자열 허용)
                "expectedDates": expectedDates.map { Timestamp(date: $0) },
                "voteStartDate": Timestamp(date: voteStartDate),
                "voteEndDate": Timestamp(date: voteEndDate),
                // 열거형은 rawValue로 저장
                "tabRaw": tab.rawValue,
                "styleRaw": style.rawValue,
                "createdAt": nowServer,                      // 생성 시각(서버 기준)
                "updatedAt": nowServer                       // 수정 시각(서버 기준)
            ]

            // (사용하지 않음) 루트 schedules 페이로드 — 모든 저장을 그룹 내부 /schedules 로 통일했으므로 필요 없다면 제거 가능
//            let rootPayload: [String: Any] = [
//                "id": docId,
//                "groupId": groupId,
//                "title": trimmed,
//                "createdAt": nowServer,
//                "updatedAt": nowServer
//            ]

            // 경로 레퍼런스 구성 (그룹 내부 스케줄 문서로 단일화)
            // 이유: 모든 읽기/쓰기를 /groups/{groupId}/schedules/{docId} 기준으로 통일하여 루트 /schedules 중복 생성을 방지
            let groupRef = db.collection("groups").document(groupId)
                .collection("schedules").document(docId)

            let batch = db.batch()
            // 그룹 내부 schedules 문서에만 저장 (단일 경로)
            batch.setData(groupPayload, forDocument: groupRef, merge: false)
            try await batch.commit()

            // 조율일정 생성 알림 전송 (비동기로 실행하여 업로드 응답 속도에 영향 없도록)
            Task {
                // 현재 사용자 정보 가져오기
                guard let currentUserData = AuthManager.shared.currentUserData else {
                    print("❌ 조율일정 생성 알림 전송 실패: 사용자 정보 없음")
                    return
                }

                do {
                    let _ = try await NotificationAPI.shared.sendScheduleCreationNotification(
                        scheduleId: docId,
                        scheduleTitle: trimmed,
                        schedulerName: currentUserData.name,
                        groupId: groupId
                    )
                    print("✅ 조율일정 생성 알림 전송 완료")
                } catch {
                    print("❌ 조율일정 생성 알림 전송 실패: \(error)")
                }
            }

            // 업로드 성공: 입력값 초기화(필요 시 유지할 값은 제거)
            title = ""
            description = ""
            expectedDates.removeAll()

            // 성공: 에러 메시지 초기화 후 true 반환
            saveError = nil
            return true
        } catch {
            // 실패: 사용자에게 노출할 에러 메시지 기록 후 false 반환
            saveError = "업로드에 실패했습니다: \(error.localizedDescription)"
            return false
        }
    }
    // MARK: - 예정일자 편의 메서드 (정렬/인덱스 보정 포함)
    /// 기존 인덱스 위치의 날짜를 변경하고, 정렬 후 새 인덱스를 반환합니다.
    @discardableResult
    func apply(date: Date, at index: Int) -> Int {
        guard expectedDates.indices.contains(index) else { return index }
        expectedDates[index] = date
        expectedDates.sort()
        return expectedDates.firstIndex(of: date) ?? index
    }

    /// 새 날짜를 추가하고, 정렬 후 해당 날짜의 인덱스를 반환합니다.
    @discardableResult
    func append(date: Date) -> Int {
        expectedDates.append(date)
        expectedDates.sort()
        return expectedDates.firstIndex(of: date) ?? max(0, expectedDates.count - 1)
    }
    
}
