//
//  ReportModel.swift
//  Groobean
//
//  Created on 2025-11-19.
//

import Foundation
import FirebaseFirestore

// MARK: - Report Reason
enum ReportReason: String, Codable, CaseIterable {
    case spam = "스팸"
    case abusive = "욕설/비방"
    case inappropriate = "부적절한 콘텐츠"
    case misleading = "허위 정보"
    case harassment = "괴롭힘"
    case other = "기타"

    var description: String {
        return self.rawValue
    }

    var detailDescription: String {
        switch self {
        case .spam:
            return "도배, 홍보, 광고성 게시물"
        case .abusive:
            return "욕설, 비방, 혐오 표현"
        case .inappropriate:
            return "선정적이거나 폭력적인 콘텐츠"
        case .misleading:
            return "거짓 정보 또는 사기성 게시물"
        case .harassment:
            return "특정인에 대한 괴롭힘"
        case .other:
            return "기타 사유"
        }
    }
}

// MARK: - Report Target Type
enum ReportTargetType: String, Codable {
    case post = "게시글"
    case comment = "댓글"

    var description: String {
        return self.rawValue
    }
}

// MARK: - Report Status
enum ReportStatus: String, Codable {
    case pending = "대기중"
    case reviewed = "검토완료"
    case resolved = "조치완료"
    case dismissed = "기각"

    var description: String {
        return self.rawValue
    }
}

// MARK: - Report Model
struct ReportModel: Identifiable, Codable, Equatable {
    let id: String
    let reportID: String
    let reporterUid: String
    let targetType: ReportTargetType
    let targetID: String
    let postID: String
    let reason: ReportReason
    let additionalInfo: String?
    let timestamp: Date
    var status: ReportStatus
    let groupId: String

    // 신고 대상 작성자 UID (관리 편의를 위해)
    let targetOwnerUid: String?

    enum CodingKeys: String, CodingKey {
        case id
        case reportID
        case reporterUid
        case targetType
        case targetID
        case postID
        case reason
        case additionalInfo
        case timestamp
        case status
        case groupId
        case targetOwnerUid
    }

    init(
        id: String = UUID().uuidString,
        reportID: String = UUID().uuidString,
        reporterUid: String,
        targetType: ReportTargetType,
        targetID: String,
        postID: String,
        reason: ReportReason,
        additionalInfo: String? = nil,
        timestamp: Date = Date(),
        status: ReportStatus = .pending,
        groupId: String,
        targetOwnerUid: String? = nil
    ) {
        self.id = id
        self.reportID = reportID
        self.reporterUid = reporterUid
        self.targetType = targetType
        self.targetID = targetID
        self.postID = postID
        self.reason = reason
        self.additionalInfo = additionalInfo
        self.timestamp = timestamp
        self.status = status
        self.groupId = groupId
        self.targetOwnerUid = targetOwnerUid
    }

    // Firestore 변환을 위한 딕셔너리
    var dictionary: [String: Any] {
        var dict: [String: Any] = [
            "reportID": reportID,
            "reporterUid": reporterUid,
            "targetType": targetType.rawValue,
            "targetID": targetID,
            "postID": postID,
            "reason": reason.rawValue,
            "timestamp": Timestamp(date: timestamp),
            "status": status.rawValue,
            "groupId": groupId
        ]

        if let additionalInfo = additionalInfo {
            dict["additionalInfo"] = additionalInfo
        }

        if let targetOwnerUid = targetOwnerUid {
            dict["targetOwnerUid"] = targetOwnerUid
        }

        return dict
    }
}
