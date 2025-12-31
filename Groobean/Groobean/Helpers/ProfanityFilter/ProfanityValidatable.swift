//
//  ProfanityValidatable.swift
//  Groobean
//
//  비속어 검증을 위한 프로토콜
//

import Foundation

/// 비속어 검증 기능을 제공하는 프로토콜
/// 이 프로토콜을 채택하면 자동으로 비속어 검증 메서드를 사용할 수 있습니다.
///
/// @MainActor는 프로퍼티에만 적용하여 UI 업데이트는 메인 스레드에서,
/// 검증 로직은 백그라운드에서 실행되도록 최적화되었습니다.
protocol ProfanityValidatable: AnyObject {
    @MainActor var errorMessage: String? { get set }
    @MainActor var showError: Bool { get set }
}

extension ProfanityValidatable {
    /// 단일 텍스트 비속어 검증 (비동기 - 백그라운드 처리)
    /// - Parameters:
    ///   - text: 검증할 텍스트
    ///   - fieldName: 필드명 (예: "제목", "내용", "댓글", "소개글", "닉네임")
    ///   - trim: 공백 제거 여부 (기본값: true)
    /// - Returns: 검증 성공 시 true, 비속어 발견 시 false
    func validateProfanity(
        _ text: String,
        fieldName: String,
        trim: Bool = true
    ) async -> Bool {
        let content = trim ? text.trimmingCharacters(in: .whitespacesAndNewlines) : text

        guard !content.isEmpty else { return true }

        // 백그라운드에서 비속어 검증 수행 (CPU 작업)
        let containsProfanity = await Task.detached(priority: .userInitiated) {
            ProfanityFilter.shared.containsProfanity(content)
        }.value

        if containsProfanity {
            // UI 업데이트는 메인 스레드에서
            await MainActor.run {
                errorMessage = "\(fieldName)에 부적절한 언어가 포함되어 있습니다."
                showError = true
            }
            return false
        }

        return true
    }

    /// 여러 필드 동시 검증
    /// 첫 번째 실패한 필드에서 즉시 중단되고 해당 에러 메시지를 표시합니다.
    /// - Parameter validations: 검증할 (텍스트, 필드명) 배열
    /// - Returns: 모두 통과하면 true, 하나라도 실패하면 false
    func validateMultipleProfanity(
        _ validations: [(text: String, fieldName: String)]
    ) async -> Bool {
        for validation in validations {
            let isValid = await validateProfanity(validation.text, fieldName: validation.fieldName)
            if !isValid {
                return false // 첫 번째 실패 시 즉시 중단
            }
        }
        return true
    }

    /// 에러 상태 초기화
    /// showError를 false로, errorMessage를 nil로 설정합니다.
    @MainActor
    func clearProfanityError() {
        errorMessage = nil
        showError = false
    }
}
