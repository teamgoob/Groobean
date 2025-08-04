//
//  PreviewProvider.swift
//  Groobean
//
//  Created by 문주성 on 7/24/25.
//


import SwiftUI

extension PreviewProvider {
    
    static var dev: DeveloperPreview {
        return DeveloperPreview.shared
    }
    
}

class DeveloperPreview {
    static let shared = DeveloperPreview()
    
    let user = UserModel(id: NSUUID().uuidString, fullname: "Sergio Sánchez", email: "dreamsoftware92@gmail.com", username: "ssanchez", isPrivateProfile: false, isFollowedByAuthUser: false)
    
    let thread = GrooBeanModel(GrooBeanID: "123456567", ownerUid: "123", caption: "This is a test thread", timestamp: Date(), likes: 0, user: UserModel(id: NSUUID().uuidString, fullname: "Sergio Sánchez", email: "dreamsoftware92@gmail.com", username: "ssanchez", isPrivateProfile: false, isFollowedByAuthUser: false))
    
    let notification = NotificationModel(
            id: "notif123",
            title: "New Follower",
            ownerUser: UserModel(id: NSUUID().uuidString, fullname: "Sergio Sánchez", email: "dreamsoftware92@gmail.com", username: "ssanchez", isPrivateProfile: false, isFollowedByAuthUser: false),
            byUser: UserModel(id: NSUUID().uuidString, fullname: "Sergio Sánchez", email: "dreamsoftware92@gmail.com", username: "ssanchez", isPrivateProfile: false, isFollowedByAuthUser: false),
            type: .follow,
            message: "Jane Smith started following you.",
            timestamp: Date(),
            isRead: false
        )
    
    // MARK: - ProfileView를 위한 더미 데이터
    let currentUser = UserModel(
        id: "current-user-id",
        fullname: "김철수",
        email: "kim@example.com",
        username: "kimchulsoo",
        profileImageUrl: "https://example.com/profile1.jpg",
        bio: "안녕하세요! 저는 iOS 개발자입니다. Swift와 UIKit을 좋아해요. 🚀",
        link: "https://github.com/kimchulsoo",
        followers: ["follower1", "follower2", "follower3"],
        following: ["following1", "following2"],
        isPrivateProfile: false,
        isFollowedByAuthUser: false
    )
    
    let otherUser = UserModel(
        id: "other-user-id",
        fullname: "이영희",
        email: "lee@example.com",
        username: "leeyounghee",
        profileImageUrl: "https://example.com/profile2.jpg",
        bio: "디자이너입니다. UI/UX 디자인에 관심이 많아요! 🎨",
        link: "https://dribbble.com/leeyounghee",
        followers: ["follower4", "follower5"],
        following: ["following3"],
        isPrivateProfile: false,
        isFollowedByAuthUser: true
    )
    
    let privateUser = UserModel(
        id: "private-user-id",
        fullname: "박민수",
        email: "park@example.com",
        username: "parkminsu",
        profileImageUrl: "https://example.com/profile3.jpg",
        bio: "비공개 계정입니다.",
        link: nil,
        followers: [],
        following: [],
        isPrivateProfile: true,
        isFollowedByAuthUser: false
    )
    
    let userWithNoBio = UserModel(
        id: "no-bio-user-id",
        fullname: "최지영",
        email: "choi@example.com",
        username: "choijiyeong",
        profileImageUrl: nil,
        bio: nil,
        link: nil,
        followers: [],
        following: [],
        isPrivateProfile: false,
        isFollowedByAuthUser: false
    )
}

