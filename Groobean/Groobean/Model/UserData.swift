//
//  UserData.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/29.
//

import Foundation

// MARK: - UserData 구조체
// 유저 상세 정보 저장
struct UserData: Codable, Identifiable {
    let id: String
    let email: String
    var name: String
    var nickname: String
    var bio: String?
    var profileImageUrl: String?
    
    // 소속 그룹 관련 정보 필요
    var groupIds: [String] = []
    
    
    // MARK: - 프리뷰 및 테스트용 더미 데이터
    static let dummy = UserData(
        id: "더미 아이디",
        email: "더미@email.com",
        name: "더미이름",
        nickname: "더미닉네임",
        bio: "저는 더미데이터입니다",
        profileImageUrl: "https://encrypted-tbn0.gstatic.com/licensed-image?q=tbn:ANd9GcRbh_4VYsxhqhRadM0yQm_d8UDKHjaSphSEHfRzpm4JHHZ1sKnugbuc3qDZXdyczfYWG7fQGKFlLWP_69w",
        
        groupIds: ["그룹아이디1", "그룹아이디2", "그룹아이디3","그룹아이디4", "그룹아이디5", "그룹아이디6", "그룹아이디7", "그룹아이디8", "그룹아이디9", "그룹아이디10"]
    )
}
