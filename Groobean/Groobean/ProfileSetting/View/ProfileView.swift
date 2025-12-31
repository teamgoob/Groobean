//
//  ProfileView.swift
//  Groobean
//
//  Created by 박선린 on 7/30/25.
//

import SwiftUI
import PhotosUI
import Kingfisher

struct ProfileView: View {
    @Environment(\.dismiss) var dismiss
    @FocusState private var isFocused: Bool
    @State var showCancelAlert: Bool = false
    @State var showWaitingView: Bool = false
    @State var viewModel: ProfileViewModel
    @State var fullScreenBio: Bool = false
    
    init(userData: Binding<UserData?>, isMyProfile: isMyProfile) {
        self.viewModel = ProfileViewModel(userData: userData, isMyProfile: isMyProfile)
    }
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack {
                    if viewModel.isMyProfile == .notMyProfile {
                        VStack {
                            if let url = viewModel.userData.wrappedValue?.profileImageUrl {
                                KFImage(URL(string: url))
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: 300)
                                    .frame(maxHeight: 400)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                            } else {
                                Image("kongdol")
                                    .resizable()
                                    .frame(width: 112, height: 112)
                            }
                        }
                        .frame(maxWidth: 300, maxHeight: 400)
                        .frame(minWidth: 200 ,minHeight: 300)
                        .background(Constants.Colors.primaryColor.opacity(0.3))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal, 40)
                        .padding(.vertical, 20)
                        .padding(.bottom, 20)
                    } else {
                        ZStack {
                            if let profileImage = viewModel.profileImage {
                                profileImage
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: 300, maxHeight: 400)
                                    .frame(minWidth: 200 ,minHeight: 300)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                            } else if let url = viewModel.draftUserDataProfileImageUrl {
                                KFImage(URL(string: url))
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: 300, maxHeight: 400)
                                    .frame(minWidth: 200 ,minHeight: 300)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                            } else {
                                Image("kongdol")
                                    .resizable()
                                    .frame(width: 112, height: 112)
                            }
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Spacer()
                                    if viewModel.draftUserDataProfileImageUrl != nil || viewModel.selectedItem != nil {
                                        Button {
                                            withAnimation(.default){
                                                if viewModel.selectedItem != nil {
                                                    viewModel.selectedItem = nil
                                                    viewModel.profileImage = nil
                                                    viewModel.uiImage = nil
                                                } else {
                                                    viewModel.draftUserDataProfileImageUrl = nil
                                                }
                                            }
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                                .resizable()
                                                .foregroundStyle(Constants.Colors.redColor)
                                                .background(Color.clear)
                                                .frame(width: 35, height: 35)
                                        }
                                    }
                                    PhotosPicker(selection: $viewModel.selectedItem) {
                                        Image(systemName: "plus.circle.fill")
                                            .resizable()
                                            .foregroundStyle(.black)
                                            .background(Color.clear)
                                            .frame(width: 35, height: 35)
                                    }
                                    .onChange(of: viewModel.selectedItem) { oldValue, newValue in
                                        Task {
                                            await viewModel.convertImage(item: newValue)
                                        }
                                    }
                                }
                                .background(Color.clear)
                                .frame(maxWidth: .infinity)
                                .padding()
                                
                                Spacer()
                            }
                            .background(Color.clear)
                        }
                        .frame(maxWidth: 300, maxHeight: 400)
                        .frame(minWidth: 200 ,minHeight: 300)
                        .background(Constants.Colors.primaryColor.opacity(0.3))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal, 40)
                        .padding(.vertical, 20)
                        .padding(.bottom, 20)
                    }
                    VStack(spacing: 40) {
                        if viewModel.isMyProfile == .notMyProfile {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("닉네임")
                                    .font(.system(size: 13))
                                    .foregroundStyle(Constants.Colors.lightGrayColor)
                                    .background(Constants.Colors.backgroundColor)

                                Text(viewModel.newNickName)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .frame(height: 30)
                                    .padding(5)
                                    .padding(.horizontal, 5)
                                    .background(Constants.Colors.backgroundColor)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                                    )
                            }
                        } else if viewModel.isMyProfile == .myProfile {
                            VStack(alignment: .leading, spacing: 5) {
                                if let email = viewModel.userData.wrappedValue?.email, viewModel.isMyProfile == .myProfile {
                                    Text("이메일")
                                        .font(.system(size: 13))
                                        .foregroundStyle(Color(uiColor: .systemGray))
                                        .background(Constants.Colors.backgroundColor)
                                    Text(email)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .frame(height: 30)
                                        .padding(5)
                                        .padding(.horizontal, 5)
                                        .background(Constants.Colors.backgroundColor)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                                        )
                                }
                            }
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Text(viewModel.checkisMyProfile() ? "소개글 변경" : "소개글")
                                .font(.system(size: 13))
                                .foregroundStyle(Color(uiColor: .systemGray))
                                .background(Constants.Colors.backgroundColor)
                            VStack {
                                if  viewModel.isMyProfile == .notMyProfile {
                                    Button {
                                        fullScreenBio.toggle()
                                    } label: {
                                        HStack {
                                            Text(viewModel.newBio == "" ? "소개글이 없습니다." : viewModel.newBio)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .frame(height: 30)
                                                .padding(5)
                                                .padding(.horizontal, 5)
                                                .background(Constants.Colors.backgroundColor)
//                                                .frame(maxWidth: .infinity, alignment: .leading)
//                                                .frame(height: 30)
                                                .lineLimit(1)
                                                .foregroundStyle(viewModel.newBio == "" ? Constants.Colors.lightGrayColor : Constants.Colors.textColor)
//                                                .background(Constants.Colors.backgroundColor)
//                                                .padding(10)
//                                                .padding(.leading, 5)
                                            Text("자세히")
                                                .padding(5)
                                                .padding(.horizontal, 5)
                                                .font(.system(size: 13))
                                                .foregroundStyle(.black)
                                                .background(Constants.Colors.primaryColor)
                                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                                                .padding(.horizontal, 5)
                                        }
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                                        )
                                    }
                                } else {
                                    Button {
                                        fullScreenBio.toggle()
                                    } label: {
                                        HStack {
                                            Text(viewModel.newBio == "" ? "소개글이 없습니다." : viewModel.newBio)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .frame(height: 30)
                                                .padding(5)
                                                .padding(.horizontal, 5)
//                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .lineLimit(1)
                                                .foregroundStyle(viewModel.newBio == "" ? Constants.Colors.lightGrayColor : Constants.Colors.textColor)
                                                .background(Constants.Colors.backgroundColor)
//                                                .padding(.vertical, 10)
//                                                .padding(.leading, 10)
                                            Text("자세히")
                                                .padding(5)
                                                .padding(.horizontal, 5)
                                                .font(.system(size: 13))
                                                .foregroundStyle(.black)
                                                .background(Constants.Colors.primaryColor)
                                                .clipShape(RoundedRectangle(cornerRadius: Constants.CornerRadius.smallButton))
                                                .padding(.horizontal, 10)
                                        }
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                                        )
                                    }
                                }
                            }
                        }
                        
                    }
                    .background(Constants.Colors.backgroundColor)
                    .padding(.horizontal, 20)
                    
                    
                    Spacer()
                }
                .background(Constants.Colors.backgroundColor)
                .frame(maxHeight: .infinity)
                .padding(.bottom, 110)
                .onChange(of: AuthManager.shared.currentUserData?.selectedGroupId) {
                    viewModel.changeSelectedGroup()
                }
                .toastMessage(isPresented: $viewModel.updateComplete, message: .constant("프로필 업데이트 완료"))
            }
            .navigationBarBackButtonHidden()
//            .toolbarBackground(.visible, for: .navigationBar)
//            .toolbarBackground(Color(Constants.Colors.primaryColor), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color.white, for: .navigationBar)
            
            .toolbar {
                if !showWaitingView {
                    ToolbarItem(placement: .principal) {
                            Text(viewModel.isMyProfile == .myProfile ? "내 프로필" : viewModel.newNickName + "님의 프로필")
                                .foregroundStyle(Constants.Colors.textColor)
                    }
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            if viewModel.checkChangeValue {
                                showCancelAlert = true
                            } else {
                                dismiss()
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                                .foregroundStyle(.black)
                        }
                        .alert("변경사항", isPresented: $showCancelAlert) {
                            Button("저장 안함", role: .destructive) {
                                viewModel.cancel()
                                dismiss()
                            }
                            Button("취소", role: .cancel) {
                                print("취소 선택됨")
                            }
                        } message: {
                            Text("변경사항이 저장되지 않았습니다.")
                        }
                    }
                    if viewModel.isMyProfile != .notMyProfile {
                        if viewModel.checkChangeValue {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button {
                                    UIApplication.shared.hideKeyboard()
                                    Task{
                                        withAnimation(.default){
                                            showWaitingView = true
                                        }
                                        let success = await viewModel.updateUserDatawithFirebase()
                                        withAnimation(.default){
                                            showWaitingView = false
                                        }
                                        if success {
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                                withAnimation(.default){
                                                    viewModel.updateComplete = true
                                                }
                                            }
                                        }
                                    }
                                } label: {
                                    Text("저장")
                                        .foregroundStyle(Constants.Colors.textColor)
                                }
                            }
                        }
                    }
                }
            }
            .fullScreenCover(isPresented: $showWaitingView) {
                VStack {
                    Spacer()
                    Image("kongdol")
                        .resizable()
                        .frame(width: 140, height: 140)
                    ProgressView()
                    Text("업데이트 중...")
                        .padding()
                        .font(.caption)
                        .foregroundColor(.gray)
                    Spacer()
                }
            }
        }
        .background(EnableSwipeBack())
        .hideKeyboardOnTap()
        .hideFloatingTabBarStacked()
        .sheet(isPresented: $fullScreenBio) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image("kongdol")
                        .resizable()
                        .frame(width: 50, height: 50)
                    Text(viewModel.isMyProfile == .myProfile ? "나의 소개" : viewModel.newNickName + "님의 소개")
                        .font(.headline)
                }
                //                ScrollView {
                if viewModel.isMyProfile == .myProfile {
                    TextEditor(text: $viewModel.newBio)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(maxHeight: .infinity)
                        .padding(5)
                        .overlay(
                            RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                        )
                    
                    Button {
                        // 비속어 검증 (비동기 처리)
                        Task {
                            if !viewModel.newBio.isBlank {
                                let isValid = await viewModel.validateProfanity(viewModel.newBio, fieldName: "소개글")
                                if !isValid {
                                    return  // 검증 실패 시 Sheet 유지, Alert 자동 표시
                                }
                            }
                            fullScreenBio.toggle()  // 검증 성공 시 Sheet 닫기
                        }
                    } label: {
                        Text("완료")
                            .frame(maxWidth: .infinity)
                            .font(.caption)
                            .padding()
                            .background(Constants.Colors.primaryColor)
                            .foregroundStyle(.black)
                            .cornerRadius(Constants.CornerRadius.longButton)
                    }
                } else {
                    Divider()
                    ScrollView {
                        Text(viewModel.newBio)
                            .multilineTextAlignment(.leading)
                            .lineLimit(nil)                              //  무제한 줄
                            .fixedSize(horizontal: false, vertical: true) //  내용만큼 세로 확장
                            .frame(maxWidth: .infinity, alignment: .leading) //  줄바꿈할 유효 너비 제공
                            .padding(.horizontal, 2)                     // (옵션) 살짝 여백
                    }
                }
                
                
            }
            .hideKeyboardOnTap()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .frame(alignment: .leading)
            .padding()
            .presentationDetents([.medium, .large])
            .profanityAlert(
                isPresented: $viewModel.showError,
                message: viewModel.errorMessage
            )
        }
    }

}

#Preview {
    //    ProfileView(userData: AuthManager.shared.currentUserData!, isMyProfile: .notMyProfile)
}
