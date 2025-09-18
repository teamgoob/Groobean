//
//  SwiftUIView.swift
//  Groobean
//
//  Created by 박선린 on 7/28/25.
//

import SwiftUI
import Kingfisher

struct MiniProfileView: View {
    @Binding var userData: UserData?
    let isMyProfile: isMyProfile
    
    var body: some View {
        NavigationLink {
            ProfileView(userData: $userData, isMyProfile: self.isMyProfile)
        } label: {
            VStack(spacing: 8) {
                VStack {
                    HStack(spacing: 20) {
                        if let profileImageUrl = userData?.profileImageUrl {
                            KFImage(URL(string: profileImageUrl))
                                .resizable()
                                .scaledToFill() // 또는 .scaledToFit()
                                .frame(width: 70, height: 70)
                                .clipShape(Circle())
                        } else {
                            Image("kongdol")
                                .resizable()
                                .frame(width: 70, height: 70)
                                .background(Constants.Colors.primaryColor.opacity(0.3))
                                .clipShape(Circle())
                        }
                        
                        // MARK: - 닉네임, 이름
                        VStack(alignment: .leading) {
                            VStack(alignment: .leading, spacing: 2) {
                                if let userData {
                                    Text(userData.name) // 이름
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                    Text(userData.nickname == nil ? userData.name : (userData.nickname! == "" ? userData.name : userData.nickname!))
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundStyle(Constants.Colors.textColor)
                                } else {
                                    Text("사용자 정보를 불러올 수 없습니다.")
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundStyle(Constants.Colors.textColor)
                                }
                                
                                
                            }
                            .padding(.bottom)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // MARK: - 그룹 버튼
                        NavigationLink {
                            GroupListView(userData: $userData)
                        } label: {
                            VStack(spacing: 2) {
                                Text(userData?.groupIds.count.description ?? "0")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                                Text("그룹")
                                    .font(.caption)
                                    .foregroundColor(Constants.Colors.textColor)
                            }
                            .frame(width: 30, height: 40)
                            
                        }
                        .padding(.horizontal, 20)
                        
                        
                    }
                    if let userData {
                        Text(userData.bio == nil ? "소개글이 비어있습니다." : (userData.bio?.description == "" ? "소개글이 비어있습니다." : userData.bio!.description))
                            .font(.system(size: 14))
                            .foregroundColor(Constants.Colors.textColor)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 5)
                    }
                }
                .padding()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .background(RoundedRectangle(cornerRadius: 12).stroke(Constants.Colors.primaryColor, lineWidth: 3))
                .padding(.horizontal)
            }
        }
        
    }
}

#Preview {
    MiniProfileView(userData: .constant(UserData.dummy), isMyProfile: .myProfile)
    
}
