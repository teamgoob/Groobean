//
//  NotificationAPI.swift
//  Groobean
//
//  Created by 문주성 on 2025/9/19.
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseFunctions

// MARK: - API Response Models
struct NotificationAPIResponse {
    let success: Bool
    let message: String
    let data: [String: String]?

    init(success: Bool, message: String, data: [String: String]? = nil) {
        self.success = success
        self.message = message
        self.data = data
    }
}

// MARK: - Notification API Error
enum NotificationAPIError: Error, LocalizedError {
    case invalidRequest
    case unauthorized
    case serverError(String)
    case networkError
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidRequest:
            return "잘못된 요청입니다."
        case .unauthorized:
            return "권한이 없습니다."
        case .serverError(let message):
            return "서버 오류: \(message)"
        case .networkError:
            return "네트워크 연결을 확인해주세요."
        case .decodingError:
            return "데이터 처리 중 오류가 발생했습니다."
        }
    }
}

// MARK: - Notification API Service
/**
 * 서버와 알림 관련 API 통신을 담당하는 서비스
 *
 * 주요 기능:
 * - 알림 설정 서버 동기화
 * - 푸시 알림 전송 요청
 * - 알림 히스토리 서버 조회
 * - 알림 읽음 상태 서버 동기화
 */
class NotificationAPI {

    // MARK: - Properties
    static let shared = NotificationAPI()

    private let db = Firestore.firestore()
    private let functions = Functions.functions()

    private init() {}

    // MARK: - Device Token Management

    /// 디바이스 토큰을 서버에 등록
    func registerDeviceToken(_ token: String, userId: String) async throws -> NotificationAPIResponse {
        let data: [String: Any] = [
            "userId": userId,
            "deviceToken": token,
            "platform": "ios",
            "timestamp": FieldValue.serverTimestamp()
        ]

        let callable = functions.httpsCallable("registerDeviceToken")

        do {
            let result = try await callable.call(data)
            let response = try parseResponse(result.data)
            return response
        } catch {
            throw NotificationAPIError.serverError(error.localizedDescription)
        }
    }

    /// 디바이스 토큰 해제
    func unregisterDeviceToken(userId: String) async throws -> NotificationAPIResponse {
        let data: [String: Any] = [
            "userId": userId
        ]

        let callable = functions.httpsCallable("unregisterDeviceToken")

        do {
            let result = try await callable.call(data)
            let response = try parseResponse(result.data)
            return response
        } catch {
            throw NotificationAPIError.serverError(error.localizedDescription)
        }
    }

    // MARK: - Notification Settings Sync

    /// 알림 설정을 서버에 동기화
    func syncNotificationSettings(_ settings: NotificationSettings, userId: String) async throws -> NotificationAPIResponse {
        let data: [String: Any] = [
            "userId": userId,
            "settings": [
                "isAllEnabled": settings.isAllEnabled,
                "groupInvite": settings.groupInvite,
                "comments": settings.comments,
                "newPosts": settings.newPosts,
                "scheduleCreation": settings.scheduleCreation,
                "scheduleConfirmation": settings.scheduleConfirmation
            ],
            "timestamp": FieldValue.serverTimestamp()
        ]

        let callable = functions.httpsCallable("syncNotificationSettings")

        do {
            let result = try await callable.call(data)
            let response = try parseResponse(result.data)
            return response
        } catch {
            throw NotificationAPIError.serverError(error.localizedDescription)
        }
    }

    /// 서버에서 알림 설정 조회
    func fetchNotificationSettings(userId: String) async throws -> NotificationSettings {
        do {
            // 디바이스 고유 ID 가져오기 (PushNotificationService와 동일한 ID 사용)
            let deviceId = getStableDeviceId()

            // 서브컬렉션에서 조회: userNotificationSettings/{userId}/devices/{deviceId}
            let document = try await db.collection("userNotificationSettings")
                .document(userId)
                .collection("devices")
                .document(deviceId)
                .getDocument()

            guard let data = document.data() else {
                // 설정이 없으면 기본값 반환
                return NotificationSettings()
            }

            let settings = NotificationSettings(
                isAllEnabled: data["isAllEnabled"] as? Bool ?? false,
                groupInvite: data["groupInvite"] as? Bool ?? false,
                comments: data["comments"] as? Bool ?? false,
                newPosts: data["newPosts"] as? Bool ?? false,
                scheduleCreation: data["scheduleCreation"] as? Bool ?? false,
                scheduleConfirmation: data["scheduleConfirmation"] as? Bool ?? false
            )

            return settings
        } catch {
            throw NotificationAPIError.serverError(error.localizedDescription)
        }
    }

    // MARK: - Push Notification Sending

    /// 댓글 알림 전송 요청
    func sendCommentNotification(
        postId: String,
        postTitle: String,
        commentContent: String,
        commenterName: String,
        postAuthorId: String,
        groupId: String
    ) async throws -> NotificationAPIResponse {

        let data: [String: Any] = [
            "type": AppNotificationType.comments.rawValue,
            "targetUserId": postAuthorId,
            "data": [
                "postId": postId,
                "postTitle": postTitle,
                "commentContent": commentContent,
                "commenterName": commenterName,
                "groupId": groupId
            ]
        ]

        return try await sendNotification(data: data)
    }

    /// 새 게시글 알림 전송 요청
    func sendNewPostNotification(
        postId: String,
        postTitle: String,
        authorName: String,
        groupId: String
    ) async throws -> NotificationAPIResponse {

        let data: [String: Any] = [
            "type": AppNotificationType.newPosts.rawValue,
            "targetGroupId": groupId,
            "data": [
                "postId": postId,
                "postTitle": postTitle,
                "authorName": authorName,
                "groupId": groupId
            ]
        ]

        return try await sendNotification(data: data)
    }

    /// 그룹 초대 알림 전송 요청
    func sendGroupInviteNotification(
        inviteId: String,
        groupName: String,
        inviterName: String,
        targetUserId: String
    ) async throws -> NotificationAPIResponse {

        let data: [String: Any] = [
            "type": AppNotificationType.groupInvite.rawValue,
            "targetUserId": targetUserId,
            "data": [
                "inviteId": inviteId,
                "groupName": groupName,
                "inviterName": inviterName
            ]
        ]

        return try await sendNotification(data: data)
    }

    /// 일정 생성 알림 전송 요청
    func sendScheduleCreationNotification(
        scheduleId: String,
        scheduleTitle: String,
        schedulerName: String,
        groupId: String
    ) async throws -> NotificationAPIResponse {

        let data: [String: Any] = [
            "type": AppNotificationType.scheduleCreation.rawValue,
            "targetGroupId": groupId,
            "data": [
                "scheduleId": scheduleId,
                "scheduleTitle": scheduleTitle,
                "schedulerName": schedulerName,
                "groupId": groupId
            ]
        ]

        return try await sendNotification(data: data)
    }

    /// 일정 확정 알림 전송 요청
    func sendScheduleConfirmationNotification(
        scheduleId: String,
        scheduleTitle: String,
        confirmerName: String,
        groupId: String
    ) async throws -> NotificationAPIResponse {

        let data: [String: Any] = [
            "type": AppNotificationType.scheduleConfirmation.rawValue,
            "targetGroupId": groupId,
            "data": [
                "scheduleId": scheduleId,
                "scheduleTitle": scheduleTitle,
                "confirmerName": confirmerName,
                "groupId": groupId
            ]
        ]

        return try await sendNotification(data: data)
    }

    // MARK: - Notification History

    /// 사용자의 알림 히스토리 조회
    func fetchNotificationHistory(userId: String, limit: Int = 50) async throws -> [NotificationPayload] {
        do {
            let query = db.collection("notifications")
                .whereField("targetUserId", isEqualTo: userId)
                .order(by: "timestamp", descending: true)
                .limit(to: limit)

            let snapshot = try await query.getDocuments()

            let notifications: [NotificationPayload] = snapshot.documents.compactMap { document in
                let data = document.data()
                do {
                    let jsonData = try JSONSerialization.data(withJSONObject: data)
                    let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .custom { decoder in
                        let container = try decoder.singleValueContainer()
                        if let timestamp = try? container.decode(Timestamp.self) {
                            return timestamp.dateValue()
                        }
                        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date format")
                    }
                    return try decoder.decode(NotificationPayload.self, from: jsonData)
                } catch {
                    print("❌ 알림 히스토리 파싱 실패: \(error)")
                    return nil
                }
            }

            return notifications
        } catch {
            throw NotificationAPIError.serverError(error.localizedDescription)
        }
    }

    /// 알림 읽음 상태 업데이트
    func markNotificationAsRead(notificationId: String, userId: String) async throws -> NotificationAPIResponse {
        let data: [String: Any] = [
            "notificationId": notificationId,
            "userId": userId,
            "timestamp": FieldValue.serverTimestamp()
        ]

        let callable = functions.httpsCallable("markNotificationAsRead")

        do {
            let result = try await callable.call(data)
            let response = try parseResponse(result.data)
            return response
        } catch {
            throw NotificationAPIError.serverError(error.localizedDescription)
        }
    }

    // MARK: - Private Helper Methods

    // MARK: - Helper Methods

    /// 안정적인 디바이스 ID 가져오기 (PushNotificationService와 동일한 방식)
    private func getStableDeviceId() -> String {
        let deviceIdKey = "groobean_device_id"

        // 먼저 UserDefaults에 저장된 ID 확인
        if let cached = UserDefaults.standard.string(forKey: deviceIdKey) {
            return cached
        }

        // 없으면 새로 생성
        let newId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        UserDefaults.standard.set(newId, forKey: deviceIdKey)
        return newId
    }

    /// 공통 알림 전송 메서드
    private func sendNotification(data: [String: Any]) async throws -> NotificationAPIResponse {
        let callable = functions.httpsCallable("sendPushNotification")

        do {
            let result = try await callable.call(data)
            let response = try parseResponse(result.data)
            return response
        } catch {
            throw NotificationAPIError.serverError(error.localizedDescription)
        }
    }

    /// Firebase Functions 응답 파싱
    private func parseResponse(_ data: Any) throws -> NotificationAPIResponse {
        guard let responseDict = data as? [String: Any] else {
            throw NotificationAPIError.decodingError
        }

        let success = responseDict["success"] as? Bool ?? false
        let message = responseDict["message"] as? String ?? "Unknown error"
        let responseData = responseDict["data"] as? [String: String]

        return NotificationAPIResponse(success: success, message: message, data: responseData)
    }
}

// MARK: - Convenience Extensions
extension NotificationAPI {

    /// 빠른 댓글 알림 전송 (기존 BoardManager와 연동용)
    static func quickSendCommentNotification(
        from comment: CommentModel,
        to postAuthorId: String,
        groupId: String
    ) async {
        do {
            let _ = try await NotificationAPI.shared.sendCommentNotification(
                postId: comment.postID,
                postTitle: "게시글", // 실제로는 PostModel에서 가져와야 함
                commentContent: comment.content,
                commenterName: comment.user?.username ?? "익명 사용자",
                postAuthorId: postAuthorId,
                groupId: groupId
            )
            print("✅ 댓글 알림 전송 완료")
        } catch {
            print("❌ 댓글 알림 전송 실패: \(error)")
        }
    }

    /// 빠른 새 게시글 알림 전송
    static func quickSendNewPostNotification(
        from post: PostModel,
        groupId: String
    ) async {
        do {
            let _ = try await NotificationAPI.shared.sendNewPostNotification(
                postId: post.postID,
                postTitle: post.title,
                authorName: post.user?.username ?? "익명 사용자",
                groupId: groupId
            )
            print("✅ 새 게시글 알림 전송 완료")
        } catch {
            print("❌ 새 게시글 알림 전송 실패: \(error)")
        }
    }
}
