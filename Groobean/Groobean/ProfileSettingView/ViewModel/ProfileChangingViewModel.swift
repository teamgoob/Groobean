//
//  ProfileSettingViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/7/25.
//

import SwiftUI
import PhotosUI

@Observable
class ProfileChangingViewModel {
    // 사용자가 이미지 선택 시, 데이터를 변환하는 함수
    var userData: UserData?

    var newNickName = ""
    var newBio = ""
    
    // 프로필 이미지 관련 프로퍼티들
    var selectedItem: PhotosPickerItem?   // 사용자가 선택한 이미지 항목
    var profileImage: Image?              // SwiftUI에서 사용할 이미지
    var uiImage: UIImage?                 // UIKit에서 사용할 이미지 (Firebase 업로드용)
    
    // 뷰모델 초기화 시, 현재 로그인한 유저 정보로 기본값 채우기
    init() {
//        self.userData = AuthManager.shared.currentUserData
//        let tempUser = AuthManager.shared.currentUserData
//        self.newNickName = tempUser?.nickname ?? ""
//        self.newBio = tempUser?.bio ?? ""
        self.userData = UserData.dummys[4]
    }
    
    // 사용자가 이미지 선택 시, 데이터를 변환하는 함수
    func convertImage(item: PhotosPickerItem? ) async {
        guard let imageSlection = await ImageManager.convertImage(item: item) else { return }
                self.profileImage = imageSlection.image
                self.uiImage = imageSlection.uiImage
    }
    
    // MARK: TestCode - 닉네임 변경 테스트 함수
    func testChangeNickName() {
        if userData?.nickname != newNickName {
            userData?.nickname = newNickName
        }
    }
}
