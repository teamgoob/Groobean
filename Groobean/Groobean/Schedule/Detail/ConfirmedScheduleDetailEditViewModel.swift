//
//  ConfirmedScheduleDetailEditViewModel.swift
//  Groobean
//
//  Created by kaeun on 11/10/25.
//

import SwiftUI

// 편집용 Draft 모델: 원본을 복사해 임시 보관
struct ConfirmedScheduleDraft {
    // 표시/도메인 필드
   var title: String
    var icon: ScheduleIcon?        // Firestore에는 String(rawValue)로 저장, 복원 시 Enum 매핑
    var finalDate: Date            // 확정 시작 시각
    var finalEndDate: Date?        // 확정 종료 시각(옵션)
    var description: String?       // 설명/메모(옵션)
    /// 생성자 UID
    var createdByUid: String?

}

// 편집 VM: 검증/저장 로직을 담당
final class ConfirmedScheduleEditViewModel: ObservableObject {
    @Published var draft: ConfirmedScheduleDraft
    @Published var isSaving = false
    @Published var errorMessage: String?

    private let repository: ConfirmedScheduleRepositoryType
    private let groupId: String
    private let documentId: String
    private let currentUid: String
    private let groupOwnerUid: String?

    init(model: ConfirmedScheduleModel,
         groupId: String,
         repository: ConfirmedScheduleRepositoryType,
         currentUid: String = AuthManager.shared.currentUserData?.id ?? "",
         groupOwnerUid: String? = GroupManager.shared.currentGroupData?.ownerId) {
        self.groupId = groupId
        self.documentId = model.documentId
        self.repository = repository
        self.currentUid = currentUid
        self.groupOwnerUid = groupOwnerUid
        self.draft = .init(
            title: model.title,
            icon: model.icon,
            finalDate: model.finalDate,
            finalEndDate: model.finalEndDate,
            description: model.description,
            createdByUid: model.createdByUid
        )
    }

    // 수정 권한 — 그룹 오너 또는 생성자만 가능
    var canEdit: Bool {
        // 현재 사용자 id가 비어있으면 권한 없음 처리
        guard !currentUid.isEmpty else { return false }
        if let owner = groupOwnerUid, owner == currentUid { return true }
        if let creator = draft.createdByUid, creator == currentUid { return true }
        return false
    }

    //  간단 검증 예시
    func validate() -> Bool {
        if draft.title.trimmingCharacters(in: .whitespaces).isEmpty {
            errorMessage = "제목을 입력해 주세요."
            return false
        }
        return true
    }

    @MainActor
    func save() async {
        // 권한 확인: 그룹 오너 또는 생성자만 저장 가능
        guard canEdit else {
            errorMessage = "수정 권한이 없습니다."
            return
        }
        guard validate() else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            try await repository.updateConfirmed(
                groupId: groupId,
                documentId: documentId,
                title: draft.title,
                description: draft.description,
                finalDate: draft.finalDate,
                finalEndDate: draft.finalEndDate,
                icon: draft.icon // 레포지토리가 아이콘 업데이트를 지원한다면 함께 전달
            )
        } catch {
            errorMessage = "저장에 실패했습니다. 잠시 후 다시 시도해 주세요."
        }
    }

    // MARK: - 확정일정 업데이트 (파라미터 기반)
    /// View에서 정제한 값을 전달받아 저장소에 반영하고, 로컬 draft를 동기화합니다.
    /// - 왜: 화면 단에서 계산/보정된 값을 그대로 저장하기 위해 별도 메서드를 제공
    /// - 권한: canEdit가 true여야 함(그룹 오너 또는 생성자)
    @MainActor
    func updateConfirmed(
        documentId: String,
        title: String,
        icon: ScheduleIcon?,
        finalDate: Date,
        finalEndDate: Date?,
        description: String?
    ) async {
        // 권한/검증
        guard canEdit else {
            errorMessage = "수정 권한이 없습니다."
            return
        }
        var newTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if newTitle.isEmpty { newTitle = draft.title } // 제목 비었으면 기존 유지

        isSaving = true
        defer { isSaving = false }
        do {
            // 저장소에 업데이트 위임
            try await repository.updateConfirmed(
                groupId: groupId,
                documentId: documentId,
                title: newTitle,
                description: description,
                finalDate: finalDate,
                finalEndDate: finalEndDate,
                icon: icon
            )

            // 원격 저장 성공 → 로컬 draft 동기화 (UI 즉시 반영)
            draft.title = newTitle
            draft.icon = icon
            draft.finalDate = finalDate
            draft.finalEndDate = finalEndDate
            draft.description = description

        } catch {
            // 실패 처리
            errorMessage = "저장에 실패했습니다. 잠시 후 다시 시도해 주세요."
            print("[ConfirmedScheduleEditVM.updateConfirmed] error: \(error)")
        }
    }

    // MARK: - 확정일정 업데이트 (현재 draft 저장)
    /// 현재 draft 값을 그대로 저장합니다. 외부에서 별도 파라미터를 전달하지 않을 때 사용합니다.
    @MainActor
    func updateConfirmedFromDraft() async {
        await updateConfirmed(
            documentId: documentId,
            title: draft.title,
            icon: draft.icon,
            finalDate: draft.finalDate,
            finalEndDate: draft.finalEndDate,
            description: draft.description
        )
    }
}
