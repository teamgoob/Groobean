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
}

