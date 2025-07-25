//
//  ProfileViewModel.swift
//  Groobean
//
//  Created by 문주성 on 7/25/25.
//

import Foundation
import Combine

// MARK: - 프로토콜 정의
protocol FollowUserUseCaseProtocol {
    func execute(params: FollowUserParams) async throws -> Void
}

protocol SignOutUseCaseProtocol {
    func execute() async throws -> Void
}

protocol EventBusProtocol {
    func publish(event: AppEvent)
}

// MARK: - 파라미터 타입
struct FollowUserParams {
    let userId: String
}

// MARK: - 이벤트 타입
enum AppEvent {
    case loggedOut
}

// MARK: - 사용자 비즈니스 객체는 BoardViewModel.swift에 정의됨

// MARK: - 기본 사용자 뷰모델
class BaseUserViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var authUserId: String = ""
    
    func executeAsyncTask<T>(_ task: @escaping () async throws -> T, completion: @escaping (Result<T, Error>) -> Void) {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let result = try await task()
                await MainActor.run {
                    self.isLoading = false
                    completion(.success(result))
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    self.errorMessage = error.localizedDescription
                    completion(.failure(error))
                }
            }
        }
    }
    
    func loadCurrentUser() {
        // 기본 구현 - 하위 클래스에서 오버라이드
    }
    
    func onCurrentUserLoaded(user: UserModel) {
        self.authUserId = user.id
    }
}

// MARK: - 프로필 뷰모델
class ProfileViewModel: BaseUserViewModel {
    
    private let followUserUseCase: FollowUserUseCaseProtocol
    private let signOutUseCase: SignOutUseCaseProtocol
    private let appEventBus: EventBusProtocol
    
    @Published var showEditProfile = false
    @Published var isAuthUser = false
    @Published var user: UserModel? = nil
    @Published var showSignOutAlert = false
    
    init(followUserUseCase: FollowUserUseCaseProtocol, 
         signOutUseCase: SignOutUseCaseProtocol, 
         appEventBus: EventBusProtocol) {
        self.followUserUseCase = followUserUseCase
        self.signOutUseCase = signOutUseCase
        self.appEventBus = appEventBus
        super.init()
    }
    
    func loadUser(user: UserModel) {
        self.user = user
    }

    func signOut() {
        executeAsyncTask({
            return try await self.signOutUseCase.execute()
        }) { [weak self] (result: Result<Void, Error>) in
            guard let self = self else { return }
            self.onSignOutCompleted()
        }
    }
    
    func followUser() {
        if let userId = user?.id {
            executeAsyncTask {
                return try await self.followUserUseCase.execute(params: FollowUserParams(userId: userId))
            } completion: { [weak self] result in
                guard let self = self else { return }
                if case .success(_) = result {
                    self.onFollowUserCompleted()
                }
            }
        }
    }
    
    override func onCurrentUserLoaded(user: UserModel) {
        super.onCurrentUserLoaded(user: user)
        self.user = user
        self.isAuthUser = true
    }
    
    private func onSignOutCompleted() {
        self.appEventBus.publish(event: .loggedOut)
    }
    
    private func onFollowUserCompleted() {
        if var user = user {
            if user.isFollowedByAuthUser {
                user.isFollowedByAuthUser = false
                user.followers.removeAll(where: { $0 == authUserId })
            } else {
                user.isFollowedByAuthUser = true
                user.followers.append(authUserId)
            }
            self.user = user
        }
    }
}
