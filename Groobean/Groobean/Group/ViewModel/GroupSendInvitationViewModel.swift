//
//  GroupSendInvitationViewModel.swift
//  Groobean
//
//  Created by 최명수 on 2025/10/3.
//

import SwiftUI

// MARK: - 멤버 초대 뷰 모델
// 그룹에 멤버를 초대하기 위한 정보 및 관련 메서드 정의
@Observable
final class GroupSendInvitationViewModel {
    // 현재 설정 중인 그룹의 정보
    let groupSettingData: GroupSelectingData
    // 이메일 글자 수 제한
    let emailLengthLimit = 30
    // 초대하려는 사용자의 이메일
    var email: String = ""
    // 토스트 메세지 내용
    var toastMessageString: String = ""
    // 토스트 메세지 표시 여부
    var showToast: Bool = false
    
    init(groupSettingData: GroupSelectingData) {
        self.groupSettingData = groupSettingData
    }
    
    // 입력한 문자열을 토스트 메세지로 표시
    func showToastMessage(_ message: String) {
        withAnimation {
            self.showToast = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.toastMessageString = message
                self.showToast = true
            }
        }
    }
    
    // 초대 전송 버튼 입력 시 수행
    func sendInvitation() async {
        // 이메일을 입력했는지 확인
        guard !email.isEmpty else { return }
        // 해당 이메일을 사용하는 사용자가 존재하는지 확인
        guard await GroupManager.shared.checkUserExist(with: email) else {
            showToastMessage("존재하지 않는 이메일입니다.")
            return
        }
        // 해당 이메일을 사용하는 사용자 정보 저장
        guard let inviteeData = await GroupManager.shared.getUserData(with: email) else { return }
        // 해당 사용자가 이미 그룹에 속해 있는지 확인
        guard await !GroupManager.shared.isUserInGroup(inviteeData.id, in: groupSettingData.id) else {
            showToastMessage("\(inviteeData.name) 님은 이미 그룹에 속해 있습니다.")
            self.email = ""
            return
        }
        // 해당 사용자를 이미 초대했는지 확인
        guard await !GroupManager.shared.isInvitationSent(to: inviteeData.id, from: groupSettingData.id) else {
            showToastMessage("\(inviteeData.name) 님에게 이미 초대 요청을 보냈습니다.")
            self.email = ""
            return
        }
        // 해당 사용자에게 초대 전송하기
        await GroupManager.shared.sendInvitation(to: inviteeData.id, from: groupSettingData.id)
        showToastMessage("\(inviteeData.name) 님께 초대 요청을 보냈습니다.")
        self.email = ""
    }
}
