//
//  BoardViewModel.swift
//  Groobean
//
//  Created by 문주성 on 7/23/25.
//

import Foundation

struct UserModel: Identifiable, Codable, Hashable {
    let id: String
    let fullname: String
    let email: String
    let username: String
    var profileImageUrl: String?
    var bio: String?
    var link: String?
    var followers: [String] = []
    var following: [String] = []
    var isPrivateProfile: Bool
    var isFollowedByAuthUser: Bool
}



struct GrooBeanModel: Identifiable, Codable {
    var id: String {
        return GrooBeanID
    }
    let GrooBeanID: String
    let ownerUid: String
    let caption: String
    let timestamp: Date
    var likes: Int
    var isLikedByAuthUser: Bool = false
    let user: UserModel?
}
