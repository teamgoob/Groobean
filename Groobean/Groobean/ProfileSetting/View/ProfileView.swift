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
                        VStack(alignment: .leading, spacing: 5) {
                            Text(viewModel.checkisMyProfile() ? "닉네임 변경" : "닉네임")
                                .font(.system(size: 15))
                                .foregroundStyle(Constants.Colors.lightGrayColor)
                            HStack {
                                TextField(viewModel.checkisMyProfile() ? "변경할 닉네임을 입력해주세요." : "비어있습니다.", text: $viewModel.newNickName)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 30)
                                    .padding(5)
                                    .padding(.horizontal, 5)
                                    .disabled(viewModel.checkisMyProfile() ? false : true)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                            .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                                    )
                                    .onChange(of: viewModel.newNickName) {
                                        // 완성된 문자열 기준으로 글자 수 제한 (유니코드 그래프 클러스터 단위)
                                        let limited = String(viewModel.newNickName.prefix(6)) //6글자 제한
                                        if viewModel.newNickName != limited {
                                            viewModel.newNickName = limited
                                        }
                                    }
                                
                                Button {
                                    // MARK: TestCode - 중복 검사 코드 필요
                                    // 중복 검사
                                    viewModel.testChangeNickName()
                                } label: {
                                    if viewModel.checkisMyProfile() == true {
                                        Text("변경")
                                            .foregroundColor(.black)
                                            .frame(minWidth:40)
                                            .frame(height: 35)
                                            .padding(5)
                                            .padding(.horizontal, 10)
                                            .background(Constants.Colors.primaryColor)
                                            .cornerRadius(5)
                                    }
                                }
                            }
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Text(viewModel.checkisMyProfile() ? "소개글 변경" : "소개글")
                                .font(.system(size: 15))
                                .foregroundStyle(Color(uiColor: .systemGray))
                            HStack {
                                if  viewModel.isMyProfile == .notMyProfile {
                                    Text(viewModel.newBio == "" ? "소개글이 없습니다." : viewModel.newBio)
                                        .frame(minHeight: 30)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .frame(maxHeight: .infinity)
                                        .foregroundStyle(viewModel.newBio == "" ? Constants.Colors.lightGrayColor : Constants.Colors.textColor)
                                        .padding(10)
                                        .padding(.horizontal, 5)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                                        )
                                } else {
                                    TextEditor(text: $viewModel.newBio)
                                        .frame(minHeight: 28)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .frame(maxHeight: .infinity)
                                        .padding(5)
                                        .disabled(viewModel.checkisMyProfile() ? false : true)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Constants.CornerRadius.textField)
                                                .stroke(Constants.Colors.primaryColor, lineWidth: Constants.Sizes.borderLineWidth)
                                        )
                                }
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            
                        }
                        
                    }
                    .padding(.horizontal, 20)
                    
                    
                    Spacer()
                }
                .padding(.bottom, 110)
                .toastMessage(isPresented: $viewModel.updateComplete, message: "프로필 업데이트 완료")
            }
            .navigationBarBackButtonHidden()
            .toolbar {
                if !showWaitingView {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            if viewModel.checkChangeData() {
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
                                        await viewModel.updateUserDatawithFirebase()
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                            withAnimation(.default){
                                                showWaitingView = false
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
            
            if showWaitingView {
                VStack {
                    ProgressView()
                        .scaleEffect(2)
                    Text("업데이트 중...")
                        .padding()
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Constants.Colors.lightGrayColor.opacity(0.8))
            }
        }
        .background(EnableSwipeBack())
        .hideKeyboardOnTap()
        .toastMessage(isPresented: $viewModel.updateComplete, message: "프로필 업데이트 완료")
    }
    
}

#Preview {
//    ProfileView(userData: AuthManager.shared.currentUserData!, isMyProfile: .notMyProfile)
}
