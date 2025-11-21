//
//  ReportView.swift
//  Groobean
//
//  Created on 2025-11-19.
//

import SwiftUI

struct ReportView: View {
    // MARK: - Properties
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ReportViewModel()

    let groupId: String
    let targetType: ReportTargetType
    let targetID: String
    let postID: String
    let targetOwnerUid: String?

    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                Constants.Colors.backgroundColor
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    headerView

                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            // 안내 문구
                            descriptionView

                            // 신고 사유 선택
                            reportReasonsView

                            // 추가 정보 입력 (선택사항)
                            additionalInfoView
                        }
                        .padding()
                    }

                    // 신고하기 버튼
                    submitButton
                }
            }
            .navigationBarHidden(true)
            .alert("오류", isPresented: $viewModel.showError) {
                Button("확인") { }
            } message: {
                Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
            }
            .alert("신고 완료", isPresented: $viewModel.showSuccessAlert) {
                Button("확인") {
                    dismiss()
                }
            } message: {
                Text("신고되었습니다. 감사합니다.\n해당 내용은 확인 후 조치 예정입니다.")
            }
        }
    }

    // MARK: - Header View
    private var headerView: some View {
        HStack {
            Text("신고하기")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(Constants.Colors.textColor)

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title3)
                    .foregroundStyle(Constants.Colors.textColor)
            }
        }
        .padding()
        .background(Constants.Colors.backgroundColor)
    }

    // MARK: - Description View
    private var descriptionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(targetType.description) 신고")
                .font(.headline)
                .foregroundStyle(Constants.Colors.textColor)

            Text("부적절한 \(targetType.description)을 신고해주시면 검토 후 조치하겠습니다.")
                .font(.subheadline)
                .foregroundStyle(Constants.Colors.lightGrayColor)
        }
        .padding(.vertical, 8)
    }

    // MARK: - Report Reasons View
    private var reportReasonsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("신고 사유")
                .font(.headline)
                .foregroundStyle(Constants.Colors.textColor)

            VStack(spacing: 0) {
                ForEach(ReportReason.allCases, id: \.self) { reason in
                    reportReasonRow(reason: reason)

                    if reason != ReportReason.allCases.last {
                        Divider()
                            .padding(.leading)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }

    // MARK: - Report Reason Row
    private func reportReasonRow(reason: ReportReason) -> some View {
        Button {
            viewModel.selectedReason = reason
        } label: {
            HStack(alignment: .top, spacing: 12) {
                // Radio Button
                Image(systemName: viewModel.selectedReason == reason ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(viewModel.selectedReason == reason ? Constants.Colors.primaryColor : Color.gray.opacity(0.3))

                // Reason Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(reason.description)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundStyle(Constants.Colors.textColor)

                    Text(reason.detailDescription)
                        .font(.caption)
                        .foregroundStyle(Constants.Colors.lightGrayColor)
                }

                Spacer()
            }
            .padding()
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Additional Info View
    private var additionalInfoView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("추가 설명 (선택사항)")
                .font(.headline)
                .foregroundStyle(Constants.Colors.textColor)

            ZStack(alignment: .topLeading) {
                if viewModel.additionalInfo.isEmpty {
                    Text("추가 설명이 있으시면 입력해주세요.")
                        .font(.body)
                        .foregroundStyle(Constants.Colors.lightGrayColor.opacity(0.5))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 8)
                }

                TextEditor(text: $viewModel.additionalInfo)
                    .font(.body)
                    .foregroundStyle(Constants.Colors.textColor)
                    .frame(height: 100)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }

    // MARK: - Submit Button
    private var submitButton: some View {
        Button {
            Task {
                await viewModel.submitReport(
                    groupId: groupId,
                    targetType: targetType,
                    targetID: targetID,
                    postID: postID,
                    targetOwnerUid: targetOwnerUid
                )
            }
        } label: {
            if viewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: Constants.Colors.textColor))
                    .frame(maxWidth: .infinity)
            } else {
                Text("신고하기")
            }
        }
        .largeButtonStyle()
        .disabled(viewModel.isLoading || viewModel.isSubmitted)
        .padding(.bottom)
    }
}

// MARK: - Preview
#Preview {
    ReportView(
        groupId: "sampleGroupId",
        targetType: .post,
        targetID: "samplePostId",
        postID: "samplePostId",
        targetOwnerUid: "sampleOwnerId"
    )
}
