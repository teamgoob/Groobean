//
//  ProfileSettingView.swift
//  Groobean
//
//  Created by 박선린 on 7/28/25.
//

import SwiftUI


struct ProfileSettingView: View {
    // MARK: [Note] - ViewModel 구현 후 수정 필요
    @State var viewModel = ProfileSettingViewModel(userData: AuthManager.shared.currentUserData)
    
    @State private var showLogoutAlert = false
    
    private var sections: [SettingSection] {[
        // 기본 설정 섹션
//        SettingSection(title: "기본 설정", items: [
//            SettingItem(title: "그룹별 설정 변경", destination: .groupSetting),
//            SettingItem(title: "새로운 그룹 생성", destination: .createGroup)
//        ]),
        
        // 앱 설정 섹션
        SettingSection(title: "앱 설정", items: [
            SettingItem(title: "알림 설정", destination: .notificationSetting),
            SettingItem(title: "서비스 공지사항", destination: .notice),
            SettingItem(title: "개인정보 처리방침", destination: .privacyPolicy),
            SettingItem(title: "앱 정보", destination: .appInfo),
            SettingItem(title: "FAQ/Feedback", destination: .faqFeedback),
        ]),
        
        // 로그아웃
        SettingSection(title: "", items: [
            SettingItem(title: "로그아웃", destination: .logout)
        ]),
        
        // 회원탈퇴
        SettingSection(title: "", items: [
            SettingItem(title: "회원탈퇴", destination: .deleteAccount)
        ])
    ]}
    
    var headerView: some View {
        VStack {
            Spacer().frame(height: 45)
            Text("일정")
                .font(.title2)
                .foregroundColor(Constants.Colors.textColor)
            
        }
        .padding()
        .padding(.top,20)
        .background(Color(Constants.Colors.primaryColor))
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                // 고무줄 네비게이션바
                ZStack(alignment: .top) {
                    GeometryReader { geo in
                        Constants.Colors.primaryColor
                            .frame(height: max(0, geo.frame(in: .global).minY + 285))
                            .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                            .offset(y: -geo.frame(in: .global).minY)
                    }
                    .frame(height: 0)
                    
                    VStack(spacing: 10) {
                        // 커스텀 네비바
                        HStack {
                            Spacer()
                            Text("프로필")
                                .font(.title2)
                                .foregroundStyle(Constants.Colors.textColor)
                                .padding()
                                .padding(.leading, 23)
                            
                            Spacer()
                            // 그룹 초대 목록으로 이동하는 버튼
                            NavigationLink {
                                GroupInvitationListView()
                            } label: {
                                Image(systemName: "tray")
                                    .resizable()
                                    .tint(Constants.Colors.tintColor)
                                    .scaledToFit()
                                    .frame(width: 23)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 60)

                        MiniProfileView(userData: $viewModel.userData, isMyProfile: .myProfile)
                            .padding(.top, 5)
                            .padding(.bottom, 20)
                    }
                }
                .padding(.bottom,20)
                
                // MARK: - 설정 리스트(스크롤뷰 사용으로 커스텀 구현)
                VStack(spacing: 8) {
                    ForEach(sections) { section in
                        VStack(spacing: 1) {
                            ForEach(section.items) { item in
                                if item.title == "로그아웃" {
                                    Button {
                                        showLogoutAlert = true
                                    } label: {
                                        HStack {
                                            
                                            Text(item.title)
                                                .foregroundColor(Constants.Colors.textColor)
                                            Spacer()
                                            
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.gray)
                                        }
                                        .padding()
                                        .background(Constants.Colors.backgroundColor)
                                        .alert("로그아웃", isPresented: $showLogoutAlert) {
                                            Button("로그아웃", role: .destructive) {
                                                Task {
                                                    print("로그아웃 처리 실행")
                                                    await AuthManager.shared.signOut()
                                                    print("로그아웃 처리 성공")
                                                }
                                            }
                                            Button("취소", role: .cancel) {
                                                print("취소 선택됨")
                                            }
                                        } message: {
                                            Text("로그아웃 하시겠습니까?")
                                        }
                                    }
                                } else {
                                    let destinationView = viewFor(item.destination)
                                    NavigationLink {
                                        destinationView
                                    } label: {
                                        HStack {
                                            if item.title == "회원탈퇴" {
                                                Text(item.title)
                                                    .foregroundColor(Constants.Colors.redColor)
                                            } else {
                                                Text(item.title)
                                                    .foregroundColor(Constants.Colors.textColor)
                                            }
                                            
                                            Spacer()
                                            
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.gray)
                                        }
                                        .padding()
                                        .background(Constants.Colors.backgroundColor)
                                    }
                                }
                            }
                        }
                        .background(Color(UIColor.systemGray5))
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(UIColor.systemGray5),style: StrokeStyle(lineWidth: 1)))
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
                .padding(.bottom, 110)
            }

            .ignoresSafeArea(edges: .top)
//            .toolbarBackground(.blue, for: .navigationBar)
            // 스크롤할 때도 항상 유지
            .toolbarBackground(.hidden, for: .navigationBar)

            // 화면 우측 상단에 그룹 초대 목록으로 이동하는 버튼 추가
//            .groupInvitationBox()

        }
        .tint(.black)
    }
    
    @ViewBuilder
    private func viewFor(_ destination: SettingDestination) -> some View {
        
        switch destination {
        case .profileChanging:
            ProfileView(userData: $viewModel.userData, isMyProfile: .myProfile)
        //case .groupSetting:
            //GroupListView(userData: $viewModel.userData)
        //case .createGroup:
            //GroupCreatingView()
        case .notificationSetting:
            NoticeSettingView()
        case .notice:
            NoticeView()
        case .privacyPolicy:
            PrivacyPolicyView()
        case .appInfo:
            ProgressView()
        case .faqFeedback:
            FAQFeedbackView()
        case .logout:
            EmptyView()
        case .deleteAccount:
            ProgressView()
        }
    }
}

// MARK: - 해당 파일에서만 사용하는 열거형, 구조체 (SettingDestination, SettingItem, SettingSection)
// 리스트에서 각 셀마다 넘어갈 뷰를 직접 가지지 않고 enum으로 처리
private enum SettingDestination: String, Identifiable {
    case profileChanging
    //case groupSetting
    //case createGroup
    case notificationSetting
    case notice
    case appInfo
    case faqFeedback
    case privacyPolicy
    case logout
    case deleteAccount
    
    var id: String { self.rawValue }
    
}

// 각 셀 마다 넘어갈 뷰를 enum타입으로 가지고 셀의 제목을 가지기 위한 구조체
private struct SettingItem: Identifiable {
    let id = UUID()         //foreach 사용을 위한 id 프로퍼티
    let title: String
    let destination: SettingDestination
}

// 설정 리스트를 섹션 별로 분리하기 위한 구조체
private struct SettingSection: Identifiable {
    let id = UUID()         // foreach 사용을 위한 id 프로퍼티
    let title: String
    let items: [SettingItem]
}

#Preview {
    ProfileSettingView()
}
