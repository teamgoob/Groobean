//
//  BoardViewModel.swift
//  Groobean
//
//  Created by 문주성 on 7/23/25.
//

import Foundation

struct UserModel: Identifiable, Codable, Hashable {
    let id: String
    let email: String
    let username: String
    var profileImageUrl: String?
    var bio: String?
    var link: String?
    var isPrivateProfile: Bool = false
    var isFollowedByAuthUser: Bool = false
    var groupIds: [String]? // Firebase 데이터에서 발견된 필드

    // Firebase 필드명 매핑을 위한 CodingKeys
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case email = "email"
        case username = "name" // Firebase에서는 "name"으로 저장됨
        case profileImageUrl = "profileImageUrl"
        case bio = "bio"
        case link = "link"
        case isPrivateProfile = "isPrivateProfile"
        case isFollowedByAuthUser = "isFollowedByAuthUser"
        case groupIds = "groupIds"
    }
}

// MARK: - 글(Post) 모델
struct PostModel: Identifiable, Codable, Equatable {
    var id: String {
        return postID
    }
    let postID: String
    let ownerUid: String
    let title: String
    let caption: String
    let timestamp: Date
    var likes: Int
    var isLikedByAuthUser: Bool = false
    var likedByUsers: [String] = [] // 좋아요를 누른 사용자들의 UID 배열
    let user: UserModel?

    // Firebase 연동을 위한 추가 필드들
    var commentCount: Int = 0 // 댓글 수

    // 🆕 추가 필드들
    var viewCount: Int = 0
    var isEdited: Bool = false
    var editedAt: Date?
    var imageUrls: [String]?
    var tags: [String]?
    var category: String = "일반"
    var isPinned: Bool = false
    var isLocked: Bool = false
    var groupId: String // 그룹 ID

    // Firebase 필드명 매핑을 위한 CodingKeys
    enum CodingKeys: String, CodingKey {
        case postID = "postID"
        case ownerUid = "ownerUid"
        case title = "title"
        case caption = "caption"
        case timestamp = "timestamp"
        case likes = "likes"
        case isLikedByAuthUser = "isLikedByAuthUser"
        case likedByUsers = "likedByUsers"
        case user = "user"
        case commentCount = "commentCount"
        case viewCount = "viewCount"
        case isEdited = "isEdited"
        case editedAt = "editedAt"
        case imageUrls = "imageUrls"
        case tags = "tags"
        case category = "category"
        case isPinned = "isPinned"
        case isLocked = "isLocked"
        case groupId = "groupId"
    }

}

// MARK: - 댓글(Comment) 모델
struct CommentModel: Identifiable, Codable, Equatable {
    var id: String {
        return commentID
    }
    let commentID: String
    let postID: String // 어떤 글에 달린 댓글인지
    let ownerUid: String
    let content: String
    let timestamp: Date
    var likes: Int
    var isLikedByAuthUser: Bool = false
    var likedByUsers: [String] = [] // 좋아요를 누른 사용자들의 UID 배열
    let user: UserModel?
    
    // 🆕 추가 필드들
    var isEdited: Bool = false
    var editedAt: Date?
    var parentCommentID: String? // 대댓글용
    var replyCount: Int = 0
    var groupId: String
    
    // 답글 관련 새 필드들
    var replyToUsername: String? // 답글 대상 사용자 닉네임
    var replyToUserId: String? // 답글 대상 사용자 ID
    var imageUrls: [String]? // 댓글 첨부 이미지들
    
    // Firebase 필드명 매핑을 위한 CodingKeys
    enum CodingKeys: String, CodingKey {
        case commentID = "commentID"
        case postID = "postID"
        case ownerUid = "ownerUid"
        case content = "content"
        case timestamp = "timestamp"
        case likes = "likes"
        case isLikedByAuthUser = "isLikedByAuthUser"
        case likedByUsers = "likedByUsers"
        case user = "user"
        case isEdited = "isEdited"
        case editedAt = "editedAt"
        case parentCommentID = "parentCommentID"
        case replyCount = "replyCount"
        case groupId = "groupId"
        case replyToUsername = "replyToUsername"
        case replyToUserId = "replyToUserId"
        case imageUrls = "imageUrls"
    }
}

// MARK: - 기존 호환성을 위한 GrooBeanModel (PostModel의 별칭)
typealias GrooBeanModel = PostModel
