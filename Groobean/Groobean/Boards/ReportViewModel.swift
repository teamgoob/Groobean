//
//  ReportViewModel.swift
//  Groobean
//
//  Created on 2025-11-19.
//

import Foundation
import SwiftUI

@MainActor
class ReportViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedReason: ReportReason = .spam
    @Published var additionalInfo: String = ""
    @Published var isLoading: Bool = false
    @Published var showError: Bool = false
    @Published var errorMessage: String?
    @Published var showSuccessAlert: Bool = false
    @Published var isSubmitted: Bool = false

    // MARK: - Private Properties
    private let reportManager = ReportManager.shared
    private let authManager = AuthManager.shared

    // MARK: - Submit Report
    func submitReport(
        groupId: String,
        targetType: ReportTargetType,
        targetID: String,
        postID: String,
        targetOwnerUid: String?
    ) async {
        guard let currentUser = authManager.currentUser else {
            errorMessage = "로그인이 필요합니다."
            showError = true
            return
        }

        // 자기 자신의 게시글/댓글은 신고할 수 없음
        if let targetOwnerUid = targetOwnerUid, targetOwnerUid == currentUser.uid {
            errorMessage = "자신의 \(targetType.description)은 신고할 수 없습니다."
            showError = true
            return
        }

        isLoading = true

        let report = ReportModel(
            reporterUid: currentUser.uid,
            targetType: targetType,
            targetID: targetID,
            postID: postID,
            reason: selectedReason,
            additionalInfo: additionalInfo.isEmpty ? nil : additionalInfo,
            groupId: groupId,
            targetOwnerUid: targetOwnerUid
        )

        let result = await reportManager.submitReport(report: report)

        switch result {
        case .success:
            isLoading = false
            isSubmitted = true
            showSuccessAlert = true
        case .failure(let error):
            isLoading = false
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    // MARK: - Reset
    func reset() {
        selectedReason = .spam
        additionalInfo = ""
        isLoading = false
        showError = false
        errorMessage = nil
        showSuccessAlert = false
        isSubmitted = false
    }
}
