////
////  NotificationPayload.swift
////  Groobean
////
////  Created by 문주성 on 2025/9/19.
////
//
//import Foundation
//
//// MARK: - Remote Notification Payload Models
///**
// * 서버에서 전송되는 Push Notification 페이로드 데이터 모델들
// *
// * Firebase Cloud Messaging을 통해 전송되는 알림의 구조화된 데이터를 정의
// * 각 알림 타입별로 필요한 정보들을 포함
// */
//
//// MARK: - Base Notification Payload
//struct NotificationPayload: Codable {
//    let type: AppNotificationType
//    let title: String
//    let body: String
//    let data: NotificationData
//    let timestamp: Date
//    let notificationId: String
//
//    private enum CodingKeys: String, CodingKey {
//        case type, title, body, data, timestamp
//        case notificationId = "notification_id"
//    }
//
//    init(from decoder: Decoder) throws {
//        let container = try decoder.container(keyedBy: CodingKeys.self)
//
//        let typeString = try container.decode(String.self, forKey: .type)
//        guard let notificationType = AppNotificationType(rawValue: typeString) else {
//            throw DecodingError.dataCorruptedError(forKey: .type, in: container, debugDescription: "Invalid notification type")
//        }
//        self.type = notificationType
//
//        self.title = try container.decode(String.self, forKey: .title)
//        self.body = try container.decode(String.self, forKey: .body)
//        self.data = try container.decode(NotificationData.self, forKey: .data)
//        self.timestamp = try container.decode(Date.self, forKey: .timestamp)
//        self.notificationId = try container.decode(String.self, forKey: .notificationId)
//    }
//
//    func encode(to encoder: Encoder) throws {
//        var container = encoder.container(keyedBy: CodingKeys.self)
//        try container.encode(type.rawValue, forKey: .type)
//        try container.encode(title, forKey: .title)
//        try container.encode(body, forKey: .body)
//        try container.encode(data, forKey: .data)
//        try container.encode(timestamp, forKey: .timestamp)
//        try container.encode(notificationId, forKey: .notificationId)
//    }
//}
//
//// MARK: - Notification Data Container
///**
// * 알림 타입별 추가 데이터를 담는 컨테이너
// * 각 알림 타입에 따라 다른 구조의 데이터를 포함
// */
//struct NotificationData: Codable {
//    // 공통 데이터
//    let groupId: String?
//    let userId: String?
//
//    // 그룹 초대 관련
//    let inviteData: GroupInviteData?
//
//    // 댓글 관련
//    let commentData: CommentNotificationData?
//
//    // 게시글 관련
//    let postData: PostNotificationData?
//
//    // 일정 관련
//    let scheduleData: ScheduleNotificationData?
//
//    private enum CodingKeys: String, CodingKey {
//        case groupId = "group_id"
//        case userId = "user_id"
//        case inviteData = "invite_data"
//        case commentData = "comment_data"
//        case postData = "post_data"
//        case scheduleData = "schedule_data"
//    }
//}
//
//// MARK: - Group Invite Notification Data
//struct GroupInviteData: Codable {
//    let inviteId: String
//    let groupName: String
//    let inviterName: String
//    let inviterUserId: String
//    let message: String?
//
//    private enum CodingKeys: String, CodingKey {
//        case inviteId = "invite_id"
//        case groupName = "group_name"
//        case inviterName = "inviter_name"
//        case inviterUserId = "inviter_user_id"
//        case message
//    }
//}
//
//// MARK: - Comment Notification Data
//struct CommentNotificationData: Codable {
//    let postId: String
//    let postTitle: String
//    let commentId: String
//    let commenterName: String
//    let commenterUserId: String
//    let commentContent: String
//    let isReply: Bool
//    let parentCommentId: String?
//
//    private enum CodingKeys: String, CodingKey {
//        case postId = "post_id"
//        case postTitle = "post_title"
//        case commentId = "comment_id"
//        case commenterName = "commenter_name"
//        case commenterUserId = "commenter_user_id"
//        case commentContent = "comment_content"
//        case isReply = "is_reply"
//        case parentCommentId = "parent_comment_id"
//    }
//}
//
//// MARK: - Post Notification Data
//struct PostNotificationData: Codable {
//    let postId: String
//    let postTitle: String
//    let authorName: String
//    let authorUserId: String
//    let category: String
//    let excerpt: String
//
//    private enum CodingKeys: String, CodingKey {
//        case postId = "post_id"
//        case postTitle = "post_title"
//        case authorName = "author_name"
//        case authorUserId = "author_user_id"
//        case category
//        case excerpt
//    }
//}
//
//// MARK: - Schedule Notification Data
//struct ScheduleNotificationData: Codable {
//    let scheduleId: String
//    let scheduleTitle: String
//    let schedulerName: String
//    let schedulerUserId: String
//    let scheduleType: String // "creation" or "confirmation"
//    let scheduledDate: Date?
//    let location: String?
//
//    private enum CodingKeys: String, CodingKey {
//        case scheduleId = "schedule_id"
//        case scheduleTitle = "schedule_title"
//        case schedulerName = "scheduler_name"
//        case schedulerUserId = "scheduler_user_id"
//        case scheduleType = "schedule_type"
//        case scheduledDate = "scheduled_date"
//        case location
//    }
//}
//
//// MARK: - Notification Action Types
///**
// * 알림을 탭했을 때 수행할 액션 타입들
// */
//enum NotificationAction: String, CaseIterable {
//    case openPost = "open_post"
//    case openComment = "open_comment"
//    case openSchedule = "open_schedule"
//    case openGroupInvite = "open_group_invite"
//    case openProfile = "open_profile"
//    case openHome = "open_home"
//
//    var targetView: String {
//        switch self {
//        case .openPost:
//            return "BoardDetailView"
//        case .openComment:
//            return "BoardDetailView"
//        case .openSchedule:
//            return "ScheduleDetailView"
//        case .openGroupInvite:
//            return "GroupInviteView"
//        case .openProfile:
//            return "ProfileView"
//        case .openHome:
//            return "MainTabView"
//        }
//    }
//}
//
//// MARK: - Convenience Extensions
//extension NotificationPayload {
//
//    /// 알림 페이로드에서 적절한 액션 추출
//    var action: NotificationAction {
//        switch type {
//        case .comments:
//            return .openComment
//        case .newPosts:
//            return .openPost
//        case .groupInvite:
//            return .openGroupInvite
//        case .scheduleCreation, .scheduleConfirmation:
//            return .openSchedule
//        }
//    }
//
//    /// 네비게이션을 위한 식별자 추출
//    var navigationId: String? {
//        switch type {
//        case .comments:
//            return data.commentData?.postId
//        case .newPosts:
//            return data.postData?.postId
//        case .groupInvite:
//            return data.inviteData?.inviteId
//        case .scheduleCreation, .scheduleConfirmation:
//            return data.scheduleData?.scheduleId
//        }
//    }
//
//    /// 사용자에게 표시할 요약 정보
//    var displaySummary: String {
//        switch type {
//        case .comments:
//            if let commentData = data.commentData {
//                return "\(commentData.commenterName)님이 '\(commentData.postTitle)'에 댓글을 남겼습니다."
//            }
//            return body
//
//        case .newPosts:
//            if let postData = data.postData {
//                return "\(postData.authorName)님이 새 게시글 '\(postData.postTitle)'을 작성했습니다."
//            }
//            return body
//
//        case .groupInvite:
//            if let inviteData = data.inviteData {
//                return "\(inviteData.inviterName)님이 '\(inviteData.groupName)' 그룹에 초대했습니다."
//            }
//            return body
//
//        case .scheduleCreation:
//            if let scheduleData = data.scheduleData {
//                return "\(scheduleData.schedulerName)님이 새 일정 '\(scheduleData.scheduleTitle)'을 생성했습니다."
//            }
//            return body
//
//        case .scheduleConfirmation:
//            if let scheduleData = data.scheduleData {
//                return "일정 '\(scheduleData.scheduleTitle)'이 확정되었습니다."
//            }
//            return body
//        }
//    }
//}
//
//// MARK: - JSON Parsing Helpers
//extension NotificationPayload {
//
//    /// userInfo Dictionary에서 NotificationPayload 생성
//    static func from(userInfo: [AnyHashable: Any]) -> NotificationPayload? {
//        do {
//            // userInfo를 JSON Data로 변환
//            let jsonData = try JSONSerialization.data(withJSONObject: userInfo)
//
//            // ISO8601 날짜 형식을 위한 DateFormatter 설정
//            let decoder = JSONDecoder()
//            decoder.dateDecodingStrategy = .iso8601
//
//            // NotificationPayload로 디코딩
//            let payload = try decoder.decode(NotificationPayload.self, from: jsonData)
//            return payload
//
//        } catch {
//            print("❌ 알림 페이로드 파싱 실패: \(error)")
//            return nil
//        }
//    }
//
//    /// 디버깅용 JSON 문자열 생성
//    func toJSONString() -> String? {
//        do {
//            let encoder = JSONEncoder()
//            encoder.dateEncodingStrategy = .iso8601
//            encoder.outputFormatting = .prettyPrinted
//
//            let jsonData = try encoder.encode(self)
//            return String(data: jsonData, encoding: .utf8)
//        } catch {
//            print("❌ JSON 변환 실패: \(error)")
//            return nil
//        }
//    }
//}
