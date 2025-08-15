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
    var isPrivateProfile: Bool
    var isFollowedByAuthUser: Bool
}

// MARK: - 글(Post) 모델
struct PostModel: Identifiable, Codable {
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
}

// MARK: - 댓글(Comment) 모델
struct CommentModel: Identifiable, Codable {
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
}

// MARK: - 기존 호환성을 위한 GrooBeanModel (PostModel의 별칭)
typealias GrooBeanModel = PostModel
