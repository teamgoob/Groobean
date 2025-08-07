//
//  ProfileImageChangingView.swift
//  Groobean
//
//  Created by 박선린 on 7/30/25.
//

import SwiftUI
import PhotosUI
import Kingfisher

struct ProfileChangingView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel = ProfileChangingViewModel()
    
    var body: some View {
        VStack {
            PhotosPicker(selection: $viewModel.selectedItem) {
                ZStack {
                    if let profileImage = viewModel.profileImage {
                        profileImage
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: 300)
                            .frame(maxHeight: 400)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    } else if let url = viewModel.userData?.profileImageUrl {
//                        let URLstring = URL(string: url)
                        KFImage(URL(string: url))
//                        KFImage(viewModel.userData?.profileImageUrl?.safeURL)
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
                    
                    
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Spacer()
                            
                            Image(systemName: "plus.circle.fill")
                                .resizable()
                                .foregroundStyle(.black)
                                .background(Color.clear)
                                .frame(width: 35, height: 35)
                        }
                        .background(Color.clear)
                        .frame(maxWidth: .infinity)
                        .padding()
                        
                        Spacer()
                    }
                    .background(Color.clear)    
                }
                .frame(maxWidth: 300)
                .frame(maxHeight: 400)
                .background(Constants.Colors.primaryColor.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal, 40)
                .padding(.vertical, 20)
                .padding(.bottom, 20)
            }
            .onChange(of: viewModel.selectedItem) { oldValue, newValue in
                Task {
                    await viewModel.convertImage(item: newValue)
                    UserData.dummys[4].profileImageUrl = UserData.dummys[0].profileImageUrl
                    dismiss()
                    
                }
            }
//            VStack(spacing: 40) {
//                VStack(alignment: .leading, spacing: 5) {
//                    Text("닉네임 변경")
//                        .font(.system(size: 15))
//                    HStack {
//                        TextField("변경할 닉네임을 입력해주세요.", text: $viewModel.newNickName)
//                            .frame(maxWidth: .infinity)
//                            .frame(height: 30)
//                            .padding(5)
//                            .overlay(
//                                RoundedRectangle(cornerRadius: 8)
//                                    .stroke(Constants.Colors.primaryColor, lineWidth: 5)
//                            )
//                            .onChange(of: $viewModel.newNickName) {
//                                // 완성된 문자열 기준으로 글자 수 제한 (유니코드 그래프 클러스터 단위)
//                                let limited = String($viewModel.newNickName.prefix(6)) //6글자 제한
//                                if $viewModel.newNickName != limited {
//                                    $viewModel.newNickName = limited
//                                }
//                            }
//                        
//                        Button {
//                            // 중복 검사
//                            viewModel.testChangeNickName()
//                        } label: {
//                            Text("변경")
//                                .foregroundColor(.black)
//                                .frame(minWidth:40)
//                                .frame(height: 30)
//                                .padding(5)
//                                .padding(.horizontal, 10)
//                                .background(Constants.Colors.primaryColor)
//                                .cornerRadius(5)
//                                
////                                .padding(.leading, 10)
//                        }
//                        
//                    }
//                }
//                
//                VStack(alignment: .leading, spacing: 5) {
//                    Text("소개글 변경")
//                        .font(.system(size: 15))
//                    HStack {
//                        TextField("본인 소개를 입력해주세요.", text: $viewModel.newBio)
//                            .frame(maxWidth: .infinity)
//                            .frame(height: 30)
//                            .padding(5)
//                            .overlay(
//                                RoundedRectangle(cornerRadius: 8)
//                                    .stroke(Constants.Colors.primaryColor, lineWidth: 5)
//                            )
//                    }
//                }
//            }
//            .padding(.horizontal)
//            .foregroundStyle(.secondary)
//            .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
        }
    }
    
}

#Preview {
//    ProfileChangingView(userData: .constant(UserData.dummys[0]))
    ProfileChangingView()
}
