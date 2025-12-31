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
            SettingItem(title: "FAQ/Feedback", destination: .faqFeedback),
        ]),
        
        // 앱 설정 섹션
        SettingSection(title: "기타 정보", items: [
            SettingItem(title: "앱 정보", destination: .appInfo),
            SettingItem(title: "개인정보 처리방침", destination: .privacyPolicy)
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

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    MiniProfileView(userData: $viewModel.userData, isMyProfile: .myProfile)
                        .padding(.top, 120)
                        .padding(.bottom, 36)
                        .padding(.horizontal)
                }
                .background(Constants.Colors.primaryColor)
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                ScrollView {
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
                    .background(Constants.Colors.backgroundColor)
                    .padding(.bottom, 110)
                    .padding(.top, 20)
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(Constants.Colors.primaryColor), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("프로필")
                        .font(.title2)
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
            // 화면 우측 상단에 그룹 초대 목록으로 이동하는 버튼 추가
            .groupInvitationBox()
            // 프로필 설정 뷰가 로드될 때 사용자의 그룹 초대 목록 업데이트
            .task {
                await GroupManager.shared.updateGroupInvitationList()
            }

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
                .tint(.black)
        case .privacyPolicy:
            PrivacyPolicyView()
                .tint(.black)
        case .appInfo:
            AppInfoView()
                .tint(.black)
        case .faqFeedback:
            FAQFeedbackView()
                .tint(.black)
        case .logout:
            EmptyView()
        case .deleteAccount:
            DeleteAccountView()
                .hideFloatingTabBar(forNow: false, forNext: false)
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
