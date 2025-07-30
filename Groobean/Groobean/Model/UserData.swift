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
    var profileImageUrl: String?
    
    // 소속 그룹 관련 정보 필요
}
