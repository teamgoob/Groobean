//
//  DirectConfirmScheduleViewModel.swift
//  Groobean
//
//  Created by kaeun on 11/7/25.
//

import Foundation

// MARK: - 확정 일정 ViewModel
// 설명: View가 직접 저장소에 의존하지 않도록 중간 계층을 둠(MVVM).
// 왜: 테스트/유지보수 용이, 파사드(ScheduleFacade)를 통한 도메인 위임 일원화.
@MainActor
final class ConfirmedScheduleViewModel: ObservableObject {
    // 파사드(일정 도메인 단일 창구) 프로토콜에만 의존
    private let repository: ScheduleRepositoryType

    // 주입 가능: 기본은 실제 구현(ScheduleFacade.shared), 테스트 시 모킹 주입
    init(repository: ScheduleRepositoryType = ScheduleFacade.shared) {
        self.repository = repository
    }

    /// 바로 확정 생성(조율 없이 확정 일정 직접 추가)
    /// - Parameters:
    ///   - groupId: 그룹 ID (/groups/{groupId})
    ///   - title: 확정 제목
    ///   - description: 확정 메모/내용
    ///   - finalDate: 확정 시작 시각(필수)
    ///   - finalEndDate: 확정 종료 시각(옵션)
    ///   - icon: 일정 성격 아이콘(옵션)
    /// - 왜: View에서 Firestore/권한 로직을 몰라도 되도록 VM → 파사드로 위임
    func createConfirmedDirect(
        groupId: String,
        title: String,
        description: String,
        finalDate: Date,
        finalEndDate: Date? = nil,
        icon: ScheduleIcon? = nil,
        createdByUid: String

    ) async throws {
        // 실제 비즈니스 로직은 저장소(파사드→확정 레포)가 처리
        try await repository.createConfirmedDirect(
            groupId: groupId,
            title: title,
            description: description,
            finalDate: finalDate,
            finalEndDate: finalEndDate,
            icon: icon,
            createdByUid: createdByUid
        )
    }
}
