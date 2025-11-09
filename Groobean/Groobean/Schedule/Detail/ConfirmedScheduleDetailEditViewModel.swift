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

    // 한국어 주석: 수정 권한 — 그룹 오너 또는 생성자만 가능
    var canEdit: Bool {
        // 현재 사용자 id가 비어있으면 권한 없음 처리
        guard !currentUid.isEmpty else { return false }
        if let owner = groupOwnerUid, owner == currentUid { return true }
        if let creator = draft.createdByUid, creator == currentUid { return true }
        return false
    }

    // 한국어 주석: 간단 검증 예시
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
}
