//
//  ProfileViewModel.swift
//  Groobean
//
//  Created by 박선린 on 8/7/25.
//

import SwiftUI
import FirebaseFirestore
import FirebaseStorage
import PhotosUI

enum isMyProfile {
    case myProfile
    case notMyProfile
}

@MainActor
@Observable
class ProfileViewModel: ProfanityValidatable {
    // 사용자가 이미지 선택 시, 데이터를 변환하는 함수
    var userData: Binding<UserData?> {
        didSet {
            do {
                self.checkChangeValue = try checkChangeData()
            } catch {
                    print("사용자 아이디 불러오기 실패로 함수 중단")
            }
        }
    }
    var isMyProfile: isMyProfile
    
    var draftUserDataProfileImageUrl: String? {
        didSet {
            do {
                self.checkChangeValue = try checkChangeData()
            } catch {
                    print("사용자 아이디 불러오기 실패로 함수 중단")
            }
        }
    }
    var newNickName: String

    var newBio: String {
        didSet {
            do {
                self.checkChangeValue = try checkChangeData()
            } catch {
                    print("사용자 아이디 불러오기 실패로 함수 중단")
            }
        }
    }

    // 에러 처리 관련 프로퍼티들
    var errorMessage: String?
    var showError = false

    // 프로필 이미지 관련 프로퍼티들
    var selectedItem: PhotosPickerItem?  {  // 사용자가 선택한 이미지 항목
        didSet {
            do {
                self.checkChangeValue = try checkChangeData()
            } catch {
                    print("사용자 아이디 불러오기 실패로 함수 중단")
            }
        }
    }
    var profileImage: Image?              // SwiftUI에서 사용할 이미지
    var uiImage: UIImage?                 // UIKit에서 사용할 이미지 (Firebase 업로드용)
    
    var updateComplete: Bool = false
    var checkChangeValue = false
    
    init(userData: Binding<UserData?>, isMyProfile: isMyProfile) {
        self.userData = userData
        self.newBio = userData.wrappedValue?.bio ?? ""
        self.isMyProfile = isMyProfile
        self.draftUserDataProfileImageUrl = userData.wrappedValue?.profileImageUrl
        self.newNickName = GroupManager.shared.currentGroupData?.members[userData.wrappedValue?.id ?? ""] ?? ""
    }
    
    // 사용자가 이미지 선택 시, 데이터를 변환하는 함수
    func convertImage(item: PhotosPickerItem? ) async {
        guard let imageSlection = await ImageManager.convertImage(item: item) else { return }
                self.profileImage = imageSlection.image
                self.uiImage = imageSlection.uiImage
    }
    
    func checkisMyProfile() -> Bool {
        if isMyProfile == .myProfile {
            return true
        } else {
            return false
        }
    }
    
    // 변경사항 체크
    func checkChangeData() throws -> Bool {
        if !newBio.isBlank {
            if userData.wrappedValue?.bio != newBio { return true }
        }
        if newBio.isBlank { if userData.wrappedValue?.bio != nil { return true} }
        if selectedItem != nil { return true }
        if draftUserDataProfileImageUrl != userData.wrappedValue?.profileImageUrl {
            return true
        } else {
            return false
        }
    }
    
    func updateUserDatawithFirebase() async -> Bool {
        // 비속어 검증 (변경사항 체크보다 먼저 실행) - 프로토콜 메서드 사용
        var validations: [(text: String, fieldName: String)] = []

        if !newBio.isBlank {
            validations.append((newBio, "소개글"))
        }
        if !newNickName.isEmpty {
            validations.append((newNickName, "닉네임"))
        }

        guard await validateMultipleProfanity(validations) else {
            return false
        }

        print("변경사항 체크")
        do {
            guard try checkChangeData() else { return false }
        } catch {
            print("사용자 아이디 불러오기 실패로 함수 중단")
            return false
        }

        print("변경사항 있음")
        print("유저 데이터 원본 가드렛바인딩 시작")
        guard let userData = userData.wrappedValue else { return false }
        print("유저 데이터 원본 가드렛바인딩 성공")

        print("새로운 유저데이터 객체 생성")
        var newUserData = UserData(
            id: userData.id,
            email: userData.email,
            name: userData.name,
            groupIds: AuthManager.shared.currentUserData?.groupIds ?? [],
            selectedGroupId: AuthManager.shared.currentUserData?.selectedGroupId
        )

        if newBio.isBlank {
            newUserData.bio = nil
        } else {
            newUserData.bio = newBio
        }
        
        print("uiImage 유무 체크(새로 선택한 사진)")
        if let uiImage {
            print("이미지 변경 확인")
            newUserData.profileImageUrl = await ImageManager.uploadImage(uiImage: uiImage, path: .profile)
        } else {
            print("새로운 사진 없음 -> 기존 사진 주소 사용")
            newUserData.profileImageUrl = draftUserDataProfileImageUrl
        }
        do {
            // Firebase Firestore의 users 컬렉션에 UserId를 키 값으로 사용자 세부 정보 저장
            let encodedUserData = try Firestore.Encoder().encode(newUserData)
            try await Firestore.firestore().collection("users").document(newUserData.id).setData(encodedUserData)
            print("체크7")
            
            // 이전 이미지 스토리지에서 삭제
            if let oldImageURLString = userData.profileImageUrl {
                deleteImageFromURL(urlString: oldImageURLString)
            }
            self.draftUserDataProfileImageUrl = newUserData.profileImageUrl
            AuthManager.shared.currentUserData?.bio = newUserData.bio
            AuthManager.shared.currentUserData?.profileImageUrl = newUserData.profileImageUrl
            
            self.userData.wrappedValue = newUserData
            self.selectedItem = nil
            self.profileImage = nil
            self.uiImage = nil
            print("끝")
            do {
                self.checkChangeValue = try checkChangeData()
            } catch {
                print("사용자 아이디 불러오기 실패로 함수 중단")
            }
//            updateComplete.toggle()
            return true
        } catch {
            // Firebase Firestore 사용자 정보 업로드 실패 시
            print("DEBUG: Failed to upload user data with error \(error.localizedDescription)")
            return false
        }
    }
    
    func cancel() {
        self.newBio = userData.wrappedValue?.bio ?? ""
        self.selectedItem = nil
        self.profileImage = nil
        self.uiImage = nil
        
        self.draftUserDataProfileImageUrl = userData.wrappedValue?.profileImageUrl
    }
    
    // MARK: - firestore에 존재하는 이미지 url로 삭제
    func deleteImageFromURL(urlString: String) {
        let ref = Storage.storage().reference(forURL: urlString)
        print("Bucket:", ref.bucket)
        print("FullPath:", ref.fullPath)  // 여기에 실제 경로가 찍혀야 함 (예: profile/59C4...B506.jpg)
        
        ref.delete { error in
            if let error = error {
                print("삭제 실패:", error.localizedDescription)
            } else {
                print("삭제 성공")
            }
        }
    }
    
    
    // MARK: - 사용자의 selectedGroup이 변경 되었을 때
    func changeSelectedGroup() {
        self.userData.wrappedValue?.selectedGroupId = AuthManager.shared.currentUserData?.selectedGroupId
    }
}
