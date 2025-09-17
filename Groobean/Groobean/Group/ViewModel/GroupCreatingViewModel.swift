//
//  GroupCreatingViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/9/18.
//

import Foundation

// MARK: - 그룹 생성 뷰 모델
// 그룹 생성에 필요한 정보 저장 및 그룹 생성 메서드 정의
@Observable
final class GroupCreatingViewModel {
    // 그룹 이름
    var groupName: String = ""
    // 그룹 설명
    var groupDescription: String = ""
    // 그룹 이름 글자 수 제한
    let nameLengthLimit = 15
    // 그룹 설명 글자 수 제한
    let descriptionLengthLimit = 60
    // 그룹 생성 토스트 메세지 표시 여부
    var showToastSuccessful: Bool = false
    // 그룹 생성 불가 토스트 메세지 표시 여부
    var showToastDisabled: Bool = false
    
    func createGroup() async {
        await GroupManager.shared.createNewGroup(name: groupName, description: groupDescription)
    }
}
