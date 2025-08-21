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
    var nickname: String?
    var bio: String?
    var profileImageUrl: String?
    
    // 소속 그룹 ID 배열
    var groupIds: [String] = []
    // 현재 선택한 그룹 ID
    var selectedGroupId: String?
}

// MARK: - 프리뷰 및 테스트용 더미 데이터
extension UserData {
    static var dummy = UserData(
        id: "DummyUser1",
        email: "DummyUser1@email.com",
        name: "더미이름",
        nickname: "더미닉네임",
        bio: "저는 더미데이터 DummyUser1입니다",
        profileImageUrl: "https://encrypted-tbn0.gstatic.com/licensed-image?q=tbn:ANd9GcRbh_4VYsxhqhRadM0yQm_d8UDKHjaSphSEHfRzpm4JHHZ1sKnugbuc3qDZXdyczfYWG7fQGKFlLWP_69w",
        
        groupIds: ["DummyGroupId1", "DummyGroupId2", "DummyGroupId3","DummyGroupId4"]
    )
    
    static var dummys: [UserData] = [
        UserData(
            id: "DummyUser1",
            email: "DummyUser1@email.com",
            name: "더미이름",
            nickname: "더미닉네임",
            bio: "저는 더미데이터 DummyUser1입니다",
            profileImageUrl: "https://encrypted-tbn0.gstatic.com/licensed-image?q=tbn:ANd9GcRbh_4VYsxhqhRadM0yQm_d8UDKHjaSphSEHfRzpm4JHHZ1sKnugbuc3qDZXdyczfYWG7fQGKFlLWP_69w",
            groupIds: ["DummyGroupId1", "DummyGroupId2", "DummyGroupId3","DummyGroupId4"]),
        
        UserData(
            id: "DummyUser2",
            email: "DummyUser2@email.com",
            name: "더미이름2",
            nickname: "더미닉네임2",
            bio: "저는 더미데이터 DummyUser2입니다",
            profileImageUrl: "https://i.namu.wiki/i/y1Qupbxh_V56gjJM8Mg14eP1GoOFCojUIW_A1EzJfD2W9PPSoSiFB37tR2Juvr5YeOChoRtNUU9-Cu-NerSzfA.webp",
            groupIds: ["DummyGroupId1", "DummyGroupId2", "DummyGroupId3","DummyGroupId4"]),
        
        UserData(
            id: "DummyUser3",
            email: "DummyUser3@email.com",
            name: "더미이름3",
            nickname: "더미닉네임3",
            bio: "저는 더미데이터 DummyUser3입니다",
            profileImageUrl: "https://i.namu.wiki/i/im_3cPAJCYYHO0ZadoF6-Ncfnfj-M8O76vBnWBzrr93VoUKBeUBsJEKJdbSRp0N0SINtIOnWHz_cm_lsmDW9Bw.webp",
            groupIds: ["DummyGroupId1", "DummyGroupId2", "DummyGroupId3","DummyGroupId4"]),
        
        UserData(
            id: "DummyUser4",
            email: "DummyUser4@email.com",
            name: "더미이름4",
            nickname: "더미닉네임4",
            bio: "저는 더미데이터 DummyUser4입니다",
            profileImageUrl: "https://news.kbs.co.kr/data/news/2019/06/04/4214770_Sbn.jpg",
            groupIds: ["DummyGroupId1", "DummyGroupId2", "DummyGroupId3","DummyGroupId4"]),
        
        UserData(
            id: "DummyUser5",
            email: "DummyUser5@email.com",
            name: "더미이름5",
            nickname: "더미닉네임5",
            bio: "저는 더미데이터 DummyUser5입니다",
            groupIds: ["DummyGroupId1", "DummyGroupId2", "DummyGroupId3","DummyGroupId4"]),
    ]
}
