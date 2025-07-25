//
//  ProfileView.swift
//  Groobean
//
//  Created by 문주성 on 7/25/25.
//


import SwiftUI

struct ProfileView: View {
    
    @StateObject private var viewModel: ProfileViewModel
    
    var user: UserModel?
        
    init(user: UserModel?, 
         followUserUseCase: FollowUserUseCaseProtocol = MockFollowUserUseCase(),
         signOutUseCase: SignOutUseCaseProtocol = MockSignOutUseCase(),
         appEventBus: EventBusProtocol = MockEventBus()) {
        self.user = user
        self._viewModel = StateObject(wrappedValue: ProfileViewModel(
            followUserUseCase: followUserUseCase,
            signOutUseCase: signOutUseCase,
            appEventBus: appEventBus
        ))
    }
    
    var body: some View {
        NavigationStack {
            ProfileViewContent(
                user: viewModel.user,
                isAuthUser: viewModel.isAuthUser,
                showEditProfile: $viewModel.showEditProfile,
                onFollowUserTapped: {
                    viewModel.followUser()
                }
            )
            .refreshable {
                loadData()
            }
            .sheet(isPresented: $viewModel.showEditProfile, onDismiss: {
                loadData()
            }, content: {
                EditProfileView()
            })
            .toolbar {
                if viewModel.isAuthUser {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            viewModel.showSignOutAlert.toggle()
                        } label: {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.black)
                                .imageScale(.small)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .padding(.horizontal)
            .modifier(LoadingAndErrorOverlayModifier(isLoading: $viewModel.isLoading, errorMessage: $viewModel.errorMessage))
            .onAppear {
                loadData()
            }
            .alert(isPresented: $viewModel.showSignOutAlert) {
                Alert(
                    title: Text("Are you sure?"),
                    message: Text("Do you really want to sign out?"),
                    primaryButton: .destructive(Text("Sign Out")) {
                        viewModel.signOut()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }
    
    private func loadData() {
        if let user = user {
            viewModel.loadUser(user: user)
        } else {
            viewModel.loadCurrentUser()
        }
    }
}

private struct ProfileViewContent: View {
    
    var user: UserModel?
    var isAuthUser: Bool
    @Binding var showEditProfile: Bool
    
    var onFollowUserTapped: (() -> Void)?
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                ProfileHeaderView(user: user)
                if isAuthUser {
                    Button {
                        showEditProfile.toggle()
                    } label: {
                        Text("Edit Profile")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                            .frame(width: 352, height: 32)
                            .background(.white)
                            .cornerRadius(8)
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            }
                    }
                } else {
                    Button {
                        onFollowUserTapped?()
                    } label: {
                        Text(user?.isFollowedByAuthUser ?? false ? "Following": "Follow")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(width: 352, height: 32)
                            .background(.black)
                            .cornerRadius(8)
                    }
                }
                
                if let user = user {
                    UserContentListView(user: user)
                }
            }
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // 현재 사용자 프로필 (본인)
            ProfileView(user: nil)
                .previewDisplayName("현재 사용자 프로필")
            
            // 다른 사용자 프로필 (팔로우 중)
            ProfileView(user: dev.otherUser)
                .previewDisplayName("다른 사용자 프로필 (팔로우 중)")
            
            // 다른 사용자 프로필 (팔로우 안함)
            ProfileView(user: dev.userWithNoBio)
                .previewDisplayName("다른 사용자 프로필 (팔로우 안함)")
            
            // 비공개 사용자 프로필
            ProfileView(user: dev.privateUser)
                .previewDisplayName("비공개 사용자 프로필")
        }
    }
}

// MARK: - Mock 구현체들
class MockFollowUserUseCase: FollowUserUseCaseProtocol {
    func execute(params: FollowUserParams) async throws -> Void {
        // 실제 구현에서는 네트워크 호출 등을 수행
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1초 지연
    }
}

class MockSignOutUseCase: SignOutUseCaseProtocol {
    func execute() async throws -> Void {
        // 실제 구현에서는 로그아웃 로직 수행
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5초 지연
    }
}

class MockEventBus: EventBusProtocol {
    func publish(event: AppEvent) {
        // 실제 구현에서는 이벤트를 구독자들에게 전파
        print("Event published: \(event)")
    }
}

// MARK: - 실제 구현체들 (나중에 실제 서비스로 교체 가능)
class RealFollowUserUseCase: FollowUserUseCaseProtocol {
    func execute(params: FollowUserParams) async throws -> Void {
        // 실제 API 호출 구현
        // 예: Firebase, REST API 등
    }
}

class RealSignOutUseCase: SignOutUseCaseProtocol {
    func execute() async throws -> Void {
        // 실제 로그아웃 구현
        // 예: Firebase Auth, Keychain 삭제 등
    }
}

class RealEventBus: EventBusProtocol {
    private var subscribers: [String: (AppEvent) -> Void] = [:]
    
    func publish(event: AppEvent) {
        subscribers.values.forEach { $0(event) }
    }
    
    func subscribe(id: String, handler: @escaping (AppEvent) -> Void) {
        subscribers[id] = handler
    }
    
    func unsubscribe(id: String) {
        subscribers.removeValue(forKey: id)
    }
}

// MARK: - 누락된 컴포넌트들의 기본 구현
struct ProfileHeaderView: View {
    let user: UserModel?
    
    var body: some View {
        VStack(spacing: 16) {
            CircularProfileImageView(profileImageUrl: user?.profileImageUrl, size: .xLarge)
            
            VStack(spacing: 8) {
                Text(user?.fullname ?? "Unknown User")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("@\(user?.username ?? "unknown")")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                if let bio = user?.bio, !bio.isEmpty {
                    Text(bio)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
            
            HStack(spacing: 40) {
                VStack {
                    Text("\(user?.followers.count ?? 0)")
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("Followers")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack {
                    Text("\(user?.following.count ?? 0)")
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("Following")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
    }
}

struct UserContentListView: View {
    let user: UserModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("User Content")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("사용자의 게시글, 활동 내역 등이 여기에 표시됩니다.")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding()
        }
    }
}

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("프로필 편집")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding()
                
                Text("프로필 편집 기능이 여기에 구현됩니다.")
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("취소") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("저장") {
                        // 저장 로직 구현
                        dismiss()
                    }
                }
            }
        }
    }
}

struct LoadingAndErrorOverlayModifier: ViewModifier {
    @Binding var isLoading: Bool
    @Binding var errorMessage: String?
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
            }
            
            if let errorMessage = errorMessage {
                VStack {
                    Spacer()
                    
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                        
                        Button("닫기") {
                            self.errorMessage = nil
                        }
                        .font(.caption)
                        .foregroundColor(.white)
                    }
                    .padding()
                    .background(Color.red.opacity(0.8))
                    .cornerRadius(8)
                    .padding()
                }
            }
        }
    }
}
