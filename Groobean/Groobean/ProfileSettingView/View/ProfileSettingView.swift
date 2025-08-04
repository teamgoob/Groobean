//
//  ProfileView.swift
//  Groobean
//
//  Created by 박선린 on 7/28/25.
//

import SwiftUI


struct ProfileSettingView: View {
    
    var body: some View {
        NavigationStack {
            ScrollView {
                // 네비바 배경
                ZStack(alignment: .top) {
                    GeometryReader { geo in
                        Constants.Colors.primaryColor
                            .frame(height: max(0, geo.frame(in: .global).minY + 210))
                            .clipShape(Constants.RoundedCornerShape(radius: 14, corners: [.bottomLeft, .bottomRight]))
                            .offset(y: -geo.frame(in: .global).minY)
                    }
                    .frame(height: 0)
                    
                    VStack(spacing: 10) {
                        // 커스텀 네비바
                        Text("개인 프로필")
                            .font(.title3)
                            .foregroundStyle(Constants.Colors.textColor)
                            .bold()
                        ProfileView()
                            .padding(.top, 5)
                    }
                }
                .padding(.bottom, 30)
                
                // MARK: - 설정 리스트(스크롤뷰 사용으로 커스텀 구현)
                VStack(spacing: 32) {
                    // MARK: - 섹션 1
                    VStack(spacing: 8) {
                        Text("기본 설정")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.leading, 10)
                        
                        VStack(spacing: 1) {
                            NavigationLink {
                                ProfileImageChangingView()
                            } label: {
                                HStack {
                                    Text("프로필 사진 변경")
                                        .foregroundColor(.black)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                            
                            NavigationLink {
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("닉네임 변경")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                                                        
                            NavigationLink {
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("자기 소개 변경")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                            
                            NavigationLink {
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("그룹별 설정 변경")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                            
                            NavigationLink {
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("새로운 그룹 생성")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                        }
                        .background(Color(UIColor.systemGray5))
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5),style: StrokeStyle(lineWidth: 1)))
                        .padding(.horizontal)
                        
                    }
                    
                    
                    
                    
                    // MARK: - 섹션 2
                    VStack(spacing: 8) {
                        Text("앱 설정")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.leading, 10)
                        VStack(spacing: 1) {
                            NavigationLink {
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("앱 알림 설정")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                            
                            NavigationLink {
                                // MARK: [Note] - 웹뷰(PrivacyPolicyView())
//                                PrivacyPolicyView()
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("개인정보 처리방침")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                            
                            NavigationLink {
                                // MARK: [Note] - 웹뷰(FAQFeedbackView())
//                                FAQFeedbackView()
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("FAQ / 피드백")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                            
                            NavigationLink {
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("앱 정보")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                            
                            NavigationLink {
                                // MARK: [Note] - 웹뷰(NoticeView())
//                                NoticeView()
                                ProgressView()
                            } label: {
                                HStack {
                                    Text("공지사항")
                                        .foregroundColor(Constants.Colors.textColor)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(.white)
                            }
                        }
                        .background(Color(UIColor.systemGray5))
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5),style: StrokeStyle(lineWidth: 1)))
                        .padding(.horizontal)
                    }
                    
                    // MARK: - 섹션 3(로그아웃)
                    VStack(spacing: 1) {
                        NavigationLink {
                            ProgressView()
                        } label: {
                            HStack {
                                Text("로그아웃")
                                    .foregroundStyle(Constants.Colors.textColor)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(.white)
                        }
                    }
                    .background(Color(UIColor.systemGray5))
                    .cornerRadius(10)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5),style: StrokeStyle(lineWidth: 1)))
                    .padding(.top, 50)
                    .padding(.horizontal)
                    
                    // MARK: - 섹션 4(회원탈퇴)
                    VStack(spacing: 1) {
                        NavigationLink {
                            ProgressView()
                        } label: {
                            HStack {
                                Text("회원탈퇴")
                                    .foregroundStyle(.red)
                                    .fontWeight(.semibold)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(.white)
                        }
                    }
                    .background(Color(UIColor.systemGray5))
                    .cornerRadius(10)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5),style: StrokeStyle(lineWidth: 1)))
                    .padding(.horizontal)
                }
                .padding(.vertical, 20)
            }
        }
    }
}
    


#Preview {
    ProfileSettingView()
}



