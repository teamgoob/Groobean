//
//  ReportManager.swift
//  Groobean
//
//  Created on 2025-11-19.
//

import Foundation
import FirebaseFirestore

enum ReportError: Error, LocalizedError {
    case permissionDenied
    case decodingFailed
    case network
    case reportNotFound
    case invalidData
    case duplicateReport
    case unknown

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "권한이 없습니다."
        case .decodingFailed:
            return "데이터를 불러오는 중 오류가 발생했습니다."
        case .network:
            return "네트워크 오류가 발생했습니다."
        case .reportNotFound:
            return "신고 내역을 찾을 수 없습니다."
        case .invalidData:
            return "잘못된 데이터입니다."
        case .duplicateReport:
            return "이미 신고한 내용입니다."
        case .unknown:
            return "알 수 없는 오류가 발생했습니다."
        }
    }
}

class ReportManager {
    static let shared = ReportManager()
    private let db = Firestore.firestore()

    private init() {}

    // MARK: - Submit Report
    /// 신고 제출
    func submitReport(report: ReportModel) async -> Result<ReportModel, ReportError> {
        do {
            // 중복 신고 체크
            let duplicateCheckResult = await checkDuplicateReport(
                groupId: report.groupId,
                reporterUid: report.reporterUid,
                targetType: report.targetType,
                targetID: report.targetID
            )

            switch duplicateCheckResult {
            case .success(let isDuplicate):
                if isDuplicate {
                    return .failure(.duplicateReport)
                }
            case .failure(let error):
                return .failure(error)
            }

            // 신고 저장
            let reportRef = db.collection("groups")
                .document(report.groupId)
                .collection("reports")
                .document(report.reportID)

            try await reportRef.setData(report.dictionary)

            return .success(report)
        } catch let error as NSError {
            if error.code == FirestoreErrorCode.permissionDenied.rawValue {
                return .failure(.permissionDenied)
            } else if error.code == FirestoreErrorCode.unavailable.rawValue {
                return .failure(.network)
            } else {
                print("Error submitting report: \(error.localizedDescription)")
                return .failure(.unknown)
            }
        }
    }

    // MARK: - Check Duplicate Report
    /// 중복 신고 체크 (같은 사용자가 같은 대상을 중복 신고하는지 확인)
    func checkDuplicateReport(
        groupId: String,
        reporterUid: String,
        targetType: ReportTargetType,
        targetID: String
    ) async -> Result<Bool, ReportError> {
        do {
            let snapshot = try await db.collection("groups")
                .document(groupId)
                .collection("reports")
                .whereField("reporterUid", isEqualTo: reporterUid)
                .whereField("targetType", isEqualTo: targetType.rawValue)
                .whereField("targetID", isEqualTo: targetID)
                .limit(to: 1)
                .getDocuments()

            return .success(!snapshot.documents.isEmpty)
        } catch let error as NSError {
            if error.code == FirestoreErrorCode.permissionDenied.rawValue {
                return .failure(.permissionDenied)
            } else if error.code == FirestoreErrorCode.unavailable.rawValue {
                return .failure(.network)
            } else {
                print("Error checking duplicate report: \(error.localizedDescription)")
                return .failure(.unknown)
            }
        }
    }

    // MARK: - Fetch Reports (Admin)
    /// 신고 목록 조회 (관리자용)
    func fetchReports(groupId: String, status: ReportStatus? = nil) async -> Result<[ReportModel], ReportError> {
        do {
            var query = db.collection("groups")
                .document(groupId)
                .collection("reports")
                .order(by: "timestamp", descending: true)

            if let status = status {
                query = query.whereField("status", isEqualTo: status.rawValue)
            }

            let snapshot = try await query.getDocuments()

            let reports: [ReportModel] = snapshot.documents.compactMap { document in
                do {
                    let data = document.data()

                    // Timestamp를 Date로 변환
                    let timestamp = (data["timestamp"] as? Timestamp)?.dateValue() ?? Date()

                    return ReportModel(
                        id: document.documentID,
                        reportID: data["reportID"] as? String ?? document.documentID,
                        reporterUid: data["reporterUid"] as? String ?? "",
                        targetType: ReportTargetType(rawValue: data["targetType"] as? String ?? "") ?? .post,
                        targetID: data["targetID"] as? String ?? "",
                        postID: data["postID"] as? String ?? "",
                        reason: ReportReason(rawValue: data["reason"] as? String ?? "") ?? .other,
                        additionalInfo: data["additionalInfo"] as? String,
                        timestamp: timestamp,
                        status: ReportStatus(rawValue: data["status"] as? String ?? "") ?? .pending,
                        groupId: data["groupId"] as? String ?? groupId,
                        targetOwnerUid: data["targetOwnerUid"] as? String
                    )
                } catch {
                    print("Error decoding report: \(error.localizedDescription)")
                    return nil
                }
            }

            return .success(reports)
        } catch let error as NSError {
            if error.code == FirestoreErrorCode.permissionDenied.rawValue {
                return .failure(.permissionDenied)
            } else if error.code == FirestoreErrorCode.unavailable.rawValue {
                return .failure(.network)
            } else {
                print("Error fetching reports: \(error.localizedDescription)")
                return .failure(.unknown)
            }
        }
    }

    // MARK: - Update Report Status (Admin)
    /// 신고 상태 업데이트 (관리자용)
    func updateReportStatus(
        groupId: String,
        reportID: String,
        status: ReportStatus
    ) async -> Result<Void, ReportError> {
        do {
            try await db.collection("groups")
                .document(groupId)
                .collection("reports")
                .document(reportID)
                .updateData([
                    "status": status.rawValue
                ])

            return .success(())
        } catch let error as NSError {
            if error.code == FirestoreErrorCode.permissionDenied.rawValue {
                return .failure(.permissionDenied)
            } else if error.code == FirestoreErrorCode.unavailable.rawValue {
                return .failure(.network)
            } else {
                print("Error updating report status: \(error.localizedDescription)")
                return .failure(.unknown)
            }
        }
    }
}
