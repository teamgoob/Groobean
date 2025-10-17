//
//  GroupSelectingData.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/17.
//

import Foundation

// MARK: - GroupSelectingData 구조체
// 그룹 선택 리스트 한 칸에 표시될 데이터 저장
struct GroupSelectingData: Identifiable {
    // 해당 셀이 나타내는 그룹 ID
    let id: String
    // 해당 셀이 나타내는 그룹 이름
    var name: String
    // 사용자의 해당 그룹 그룹장 여부
    let isOwner: Bool
}

extension GroupSelectingData {
    // 그룹 목록 샘플 데이터
    static let sampleData: [GroupSelectingData] = [
        GroupSelectingData(id: "12345678", name: "팀 그루빈", isOwner: true),
        GroupSelectingData(id: "876543421", name: "러닝 크루빈", isOwner: false),
        GroupSelectingData(id: "24681357", name: "콩돌이 콩순이", isOwner: true)
    ]
}
