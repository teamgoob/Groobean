//
//  SwiftUIView.swift
//  Groobean
//
//  Created by 박선린 on 7/28/25.
//

import SwiftUI

struct ProfileView: View {
    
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
                        ProgressView()
                    } label: {
                        Image("kongdol")
                            .resizable()
                            .frame(width: 70, height: 70)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.black.opacity(0.3), lineWidth: 0.5))
                    }
                    
                    // MARK: - 닉네임, 이름
                    VStack(alignment: .leading) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("이순신") // 이름
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text("일이삼사오륙") // 별명 (강조)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(Constants.Colors.textColor)
                        }
                        .padding(.bottom)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // MARK: - 그룹 버튼
                    Button {
                        print("그룹 목록으로 이동")
                    } label: {
                        VStack(spacing: 2) {
                            Text("3")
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
                
                Text("죽기를 각오하면 살 것이고, 살고자 하면 죽을 것이다")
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
    ProfileView()
    
}
