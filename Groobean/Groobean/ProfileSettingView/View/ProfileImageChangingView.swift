//
//  ProfileImageChangingView.swift
//  Groobean
//
//  Created by 박선린 on 7/30/25.
//

import SwiftUI
import PhotosUI

/* 남은 작업
 디자인이 너무 구림 대안 필요
 프로필 변경은 사진, 이름, 별명, 한줄소개 다 묶는게 어떨지
 ViewModel 필요
 
*/
struct ProfileImageChangingView: View {
    
    @State private var newNickname: String = ""
    @State private var new: String = ""
    
    var body: some View {
        
        VStack {
            ZStack {
                VStack {
                    Image("kongdol")
                        .resizable()
                        .frame(width: 112, height: 112)
                        
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Spacer()
                        Image(systemName: "plus.circle.fill")
                            .resizable()
                            .frame(width: 35, height: 35)
                    }
                    .background(Color.clear)
                    .frame(maxWidth: .infinity)
                    .padding()
                    
                    Spacer()
                }
                
            }
            .frame(maxWidth: .infinity)
            .frame(height: 400)
            .background(Constants.Colors.primaryColor.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 40)
            .padding(.vertical, 20)
            .padding(.bottom, 20)
            
            
            VStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("닉네임 변경")
                        .font(.system(size: 15))
                    HStack {
                        TextField("변경할 닉네임을 입력해주세요.", text: $newNickname)
                            .padding(6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Constants.Colors.primaryColor, lineWidth: 3)
                            )
                            .onChange(of: newNickname) {
                                // 완성된 문자열 기준으로 글자 수 제한 (유니코드 그래프 클러스터 단위)
                                let limited = String(newNickname.prefix(6)) //6글자 제한
                                if newNickname != limited {
                                    newNickname = limited
                                }
                            }
                        
                        Button {
                            // 중복 검사
                        } label: {
                            Text("변경")
                                .foregroundColor(.black)
                                .padding(6)
                                .background(Constants.Colors.primaryColor)
                                .clipShape(RoundedRectangle(cornerSize: CGSize(width: 10, height: 10)))
                            
                        }
                        .padding(.leading, 10)
                    }
                }
                
                VStack(alignment: .leading, spacing: 5) {
                    Text("소개글 변경")
                        .font(.system(size: 15))
                    HStack {
                        TextField("본인 소개를 입력해주세요.", text: $new)
                            .padding(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Constants.Colors.primaryColor, lineWidth: 3)
                            )
                            .onChange(of: new) {
                                // 완성된 문자열 기준으로 글자 수 제한 (유니코드 그래프 클러스터 단위)
                                let limited = String(new.prefix(50)) //6글자 제한
                                if new != limited {
                                    new = limited
                                }
                            }
                    }
                }
            }
            .padding(.horizontal)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
        }
    }
}

#Preview {
    ProfileImageChangingView()
}
