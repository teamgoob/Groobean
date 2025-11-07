//
//  PendingScheduleAddFormViewModel.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

// PendingScheduleAddFormViewModel.swift
import SwiftUI
import Combine
import FirebaseFirestore

class PendingScheduleAddFormViewModel: ObservableObject {
    
    // 그룹 ID: 외부 주입 우선, 없으면 AuthManager의 현재 선택값 사용
    let groupId: String
    // 저장소는 구현체가 아닌 프로토콜 타입으로 보관 (의존성 주입)
    private let repository: ScheduleRepositoryType
    
    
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


    // 생성자: 메뉴에서 선택된 그룹 ID와 저장소를 주입 (기본은 실제 구현)
    init(groupId: String, repository: ScheduleRepositoryType = ScheduleFacade.shared) {
        // 외부에서 주입된 값이 우선. 비면 AuthManager의 현재 선택 그룹을 사용
        let authSelected = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
        self.groupId = groupId.isEmpty ? authSelected : groupId
        // 주입된 저장소 보관 (테스트에서는 모킹 저장소 전달 가능)
        self.repository = repository
        print("🧭 FormVM init groupId='\(self.groupId)'")   // 디버그 로그
    }
    

    
    // 폼 유효성: 제목과 예정일자 최소 1개 필수
    var isFormValid: Bool {
        // 공백 제거 후 비어있는지 검사 + 예정일자 배열 비어있는지 검사
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !expectedDates.isEmpty
    }
    
    // MARK: - 조율일정 추가 메서드 : 유효성검사할 뿐 실제로는 레포지토리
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
            
            // 생성된 문서 ID를 받아 알림 전송 등에 사용
            let docId = try await repository.createPendingSchedule(
                groupId: groupId,
                title: trimmed,
                description: description,
                expectedDates: expectedDates,
                voteStartDate: voteStartDate,
                voteEndDate: voteEndDate,
                tabRaw: tab.rawValue,
                styleRaw: style.rawValue,
                createdByUid: AuthManager.shared.currentUserData?.id ?? "unknown"            )

            // 조율일정 생성 알림 전송 (비동기로 실행하여 업로드 응답 속도에 영향 없도록)
            Task {
                // 현재 사용자 정보 가져오기
                guard let currentUserData = AuthManager.shared.currentUserData else {
                    print("❌ 조율일정 생성 알림 전송 실패: 사용자 정보 없음")
                    return
                }

                // 표시 이름 가져오기 (별명 우선, 없으면 본명)
                let displayName: String
                if let groupData = GroupManager.shared.currentGroupData,
                   let nickname = groupData.members[currentUserData.id] {
                    displayName = nickname  // 별명 사용
                } else {
                    displayName = currentUserData.name  // 본명 사용
                }

                // 그룹명 가져오기
                let groupData = await GroupManager.shared.loadGroupData(for: groupId)
                let groupName = groupData?.name ?? "그룹"

                do {
                    let _ = try await NotificationAPI.shared.sendScheduleCreationNotification(
                        scheduleId: docId,
                        scheduleTitle: trimmed,
                        schedulerName: displayName,
                        groupId: groupId,
                        groupName: groupName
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
