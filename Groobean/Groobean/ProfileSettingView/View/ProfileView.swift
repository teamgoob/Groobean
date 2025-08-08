//
//  SwiftUIView.swift
//  Groobean
//
//  Created by 박선린 on 7/28/25.
//

import SwiftUI
import Kingfisher

struct ProfileView: View {
    @Binding var userData: UserData
    
    var body: some View {
        VStack {
            VStack(spacing: 8) {
                Text("기본 프로필")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
            VStack {
                
                HStack(spacing: 20) {
                    // MARK: - 프로필 사진 (원형 + 텍스트)
                    NavigationLink {
                        ProfileChangingView()
                    } label: {
                        if userData.profileImageUrl == nil {
                            Image("kongdol")
                            .resizable()
                            .frame(width: 70, height: 70)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.black.opacity(0.3), lineWidth: 0.5))
                        } else {
                            KFImage(URL(string: userData.profileImageUrl!))
                                .resizable()
                                .scaledToFill() // 또는 .scaledToFit()
                                .frame(width: 70, height: 70)
                                .clipShape(Circle())
                                
                        }
                            
                    }
                    
                    // MARK: - 닉네임, 이름
                    VStack(alignment: .leading) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(userData.name) // 이름
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text(userData.nickname ?? "") // 별명 (강조)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(Constants.Colors.textColor)
                        }
                        .padding(.bottom)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // MARK: - 그룹 버튼
                    NavigationLink {
                        GroupListView(userData: $userData)
                    } label: {
                        VStack(spacing: 2) {
                            Text(userData.groupIds.count.description)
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
                
                Text(userData.bio?.description ?? "")
                    .font(.footnote)
                    .foregroundColor(Constants.Colors.textColor)
                    .fixedSize(horizontal: false, vertical: true) // 줄바꿈 허용
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 5)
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
    ProfileView(userData: .constant(UserData.dummy))
    
}
