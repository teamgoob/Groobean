//
//  GroupNicknameSettingViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/3.
//

import Foundation

// MARK: - 그룹 별명 설정 뷰 모델
// 그룹 별명 설정을 위한 정보 저장 및 관련 메서드 정의
@MainActor
@Observable
final class GroupNicknameSettingViewModel: ProfanityValidatable {
    // 현재 설정 중인 그룹의 정보
    let groupSettingData: GroupSelectingData
    // 별명 글자 수 제한
    let nicknameLengthLimit = 10
    // 사용자의 현재 그룹 내 별명
    var currentNickname: String = ""
    // 사용자의 새로운 별명
    var newNickname: String = ""

    // 에러 처리 관련 프로퍼티들
    var errorMessage: String?
    var showError = false

    init(groupSettingData: GroupSelectingData) {
        self.groupSettingData = groupSettingData
        Task {
            await getCurrentNickname()
        }
    }
    
    // 현재 별명 설정하기
    func getCurrentNickname() async {
        guard let userData = AuthManager.shared.currentUserData, let groupData = await GroupManager.shared.loadGroupData(for: groupSettingData.id) else { return }
        guard let nickname = groupData.members[userData.id] else { return }
        self.currentNickname = nickname
    }
    
    // 새로운 별명 저장하기
    func saveNickname() async {
        // 비속어 검증 - 프로토콜 메서드 사용 (백그라운드 처리)
        let trimmedNickname = newNickname.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedNickname.isEmpty {
            let isValid = await validateProfanity(trimmedNickname, fieldName: "닉네임")
            guard isValid else {
                return
            }
        }

        await GroupManager.shared.setNickname(to: newNickname, in: groupSettingData.id)
    }
}
