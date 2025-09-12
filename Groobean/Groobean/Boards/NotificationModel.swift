//
//  NotificationModel.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//

import Foundation

// MARK: - 알림 타입 정의
/**
 * 앱 내에서 발생할 수 있는 다양한 알림 이벤트의 타입을 정의
 * 게시판 활동과 사용자 간 상호작용에 따른 알림 분류
 */
enum NotificationType {
    /// 다른 사용자가 나를 팔로우했을 때 발생하는 알림
    case follow
    
    /// 내 게시글이 다른 사용자에 의해 리포스트(공유)되었을 때 발생하는 알림
    case repost
    
    /// 내 게시글이나 댓글에 다른 사용자가 좋아요를 눌렀을 때 발생하는 알림
    case like
    
    /// 내 게시글에 다른 사용자가 댓글을 달았을 때 발생하는 알림
    case comment
    
    /**
     * 문자열로부터 NotificationType을 초기화하는 생성자
     * 
     * Firestore나 서버에서 받아온 문자열 데이터를 enum 타입으로 변환할 때 사용
     * 잘못된 값이 들어와도 앱이 크래시되지 않도록 기본값(follow) 제공
     * 
     * - Parameter rawValue: 알림 타입을 나타내는 문자열 ("follow", "repost", "like", "comment")
     * - Returns: 해당하는 NotificationType, 매칭되지 않으면 .follow를 기본값으로 반환
     */
    init(rawValue: String) {
        switch rawValue.lowercased() {
        case "follow":
            self = .follow
        case "repost":
            self = .repost
        case "like":
            self = .like
        case "comment":
            self = .comment
        default:
            // 알 수 없는 타입의 경우 기본값으로 follow 사용
            // 향후 새로운 알림 타입이 추가되어도 앱이 안정적으로 동작하도록 보장
            self = .follow
        }
    }
}

// MARK: - 알림 데이터 모델
/**
 * 사용자에게 전달될 알림 정보를 담는 비즈니스 객체
 * 
 * 사용 용도:
 * - 푸시 알림 데이터 구조
 * - 앱 내 알림 센터 표시
 * - 알림 히스토리 관리
 * 
 * Identifiable 프로토콜 준수로 SwiftUI List에서 직접 사용 가능
 */
struct NotificationModel: Identifiable {
    /// 알림의 고유 식별자 (UUID 또는 Firestore document ID)
    let id: String
    
    /// 알림의 제목 (푸시 알림이나 알림 리스트에 표시되는 제목)
    let title: String
    
    /// 알림을 받는 대상 사용자 (알림의 소유자)
    let ownerUser: UserModel
    
    /// 알림을 발생시킨 사용자 (좋아요를 누르거나 댓글을 단 사용자)
    let byUser: UserModel
    
    /// 알림의 종류 (팔로우, 좋아요, 댓글 등)
    let type: NotificationType
    
    /// 알림에 대한 상세 메시지 내용
    let message: String
    
    /// 알림이 생성된 시간 (시간순 정렬이나 "몇 분 전" 표시에 사용)
    let timestamp: Date
    
    /// 사용자가 해당 알림을 읽었는지 여부 (읽지 않은 알림 표시용)
    var isRead: Bool
}
