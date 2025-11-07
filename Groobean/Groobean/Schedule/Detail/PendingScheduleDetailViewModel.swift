//
//  PendingScheduleDetailViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI

// MARK: - ViewModel (읽기 전용)
// 이 화면은 "보기 전용"입니다. 외부에서 주입된 schedule을 화면 표시용 값으로만 가공
final class PendingScheduleDetailViewModel: ObservableObject {
    // 프로젝트 내 도메인 모델 (예: CoreData/Struct). 외부에서 주입되며 화면 간 전환 시 갱신될 수 있음
    @Published var schedule: PendingScheduleModel
    
    init(schedule: PendingScheduleModel) {
        self.schedule = schedule
    }
    
    /// 다른 문서로 이동하거나 상위에서 전달된 모델이 바뀔 때 뷰모델의 스케줄을 갱신
    /// - 왜: @StateObject 재사용 시 이전 문서의 createdByUid로 권한 판정되는 문제 방지
    func updateSchedule(_ new: PendingScheduleModel) {
        // 한글 주석: 변경된 모델로 교체하여 canShowBothButtons 등 계산 프로퍼티가 최신 값으로 동작
        self.schedule = new
    }
    @MainActor
    func updateScheduleAndRefresh(_ newSchedule: PendingScheduleModel) async {
        self.schedule = newSchedule
        await refreshFromServer()
    }
    
    // Firestore에서 최신 문서를 다시 불러와 schedule 갱신
    @MainActor
    func refreshFromServer() async {
        // 그룹 ID 추출 (사용자 선택 그룹 우선, 없으면 GroupManager)
        guard let gid = AuthManager.shared.currentUserData?.selectedGroupId ??
                        GroupManager.shared.currentGroupData?.id else {
            print("⚠️ [RefreshPending] groupId를 찾을 수 없음")
            return
        }

        // @DocumentID 는 옵셔널이므로 빈/누락 상태에서 서버 조회를 막아야 함
        guard let docId = schedule.documentId?.trimmingCharacters(in: .whitespacesAndNewlines),
              !docId.isEmpty else {
            print("⚠️ [RefreshPending] documentId 비어 있음 — 서버 조회 생략")
            return
        }

        do {
            // 서버에서 최신 문서를 가져옴
            if let latest = try await PendingScheduleRepository.shared
                .fetchPendingById(groupId: gid, documentId: docId) {
                
                // 서버 기준 creator가 다르면 교체 로그 출력
                if latest.createdByUid != schedule.createdByUid {
                    print("🟢 [RefreshPending] creator 교체:", schedule.createdByUid, "→", latest.createdByUid)
                }

                // 최신 문서로 교체
                self.schedule = latest
            } else {
                print("⚠️ [RefreshPending] 서버에서 문서를 찾을 수 없음:", docId)
            }
        } catch {
            print("⚠️ [RefreshPending] 서버 갱신 실패:", error)
        }
    }
    
    // MARK: - 읽기 전용 표시값들
    var titleText: String { schedule.title }
    
    // 예정일자들을 오름차순 정렬하여 문자열 배열로 변환
    var expectedDateStrings: [String] {
        schedule.expectedDates.sorted().map { DateFormatter.pendingSchedule.string(from: $0) }
    }
    
    // MARK: - 권한 판단 (ViewModel에서 캡슐화)
    /// 현재 로그인한 사용자 ID
    var currentUserId: String? {
        AuthManager.shared.currentUserData?.id
    }
    /// 현재 그룹 오너 ID
    var groupOwnerId: String? {
        GroupManager.shared.currentGroupData?.ownerId
    }
    /// 이 조율일정을 생성한 사용자 ID (앞뒤 공백 제거)
    var scheduleCreatorId: String {
        schedule.createdByUid.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    /// 두 버튼(확정/투표) 노출 조건: 그룹 리더 또는 생성자
    /// - 주의: 공백/개행/빈 문자열을 제거한 뒤 비교하여 오판정 방지
    var canShowBothButtons: Bool {
        let me = (currentUserId ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let owner = (groupOwnerId ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let creator = scheduleCreatorId

        // 현재 사용자 ID가 비어 있으면 권한 부여 불가
        guard !me.isEmpty else { return false }

        // 그룹 리더이거나 생성자인 경우에만 허용
        if !owner.isEmpty, me == owner { return true }
        if !creator.isEmpty, me == creator { return true }
        return false
    }

    
    // 투표 시작일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteStartText: String {
        // 모델이 Optional이 아니라면 guard-let 사용 불가이므로 바로 포맷팅
        DateFormatter.pendingSchedule.string(from: schedule.voteStartDate)
    }
    // 투표 마감일 (모델이 Date 비옵셔널일 때 바로 포맷)
    var voteEndText: String {
        DateFormatter.pendingSchedule.string(from: schedule.voteEndDate)
    }
    
    var descriptionText: String { schedule.description }
}
