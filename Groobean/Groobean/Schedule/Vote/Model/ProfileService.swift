import Foundation
import FirebaseFirestore

/*
 ProfileService.swift
 --------------------
 이 파일은 사용자 프로필 이미지 URL을 비동기적으로 가져오고 캐싱하는 서비스를 구현합니다.
 Firebase Firestore에서 프로필 URL을 조회하고, 중복 네트워크 요청을 줄이기 위해 캐싱 기능을 제공합니다.
 또한 프로필 변경 시 알림 기능을 위한 Notification.Name 확장도 포함하고 있습니다.
*/

// MARK: - Repository 프로토콜
/// 사용자 프로필 URL을 가져오는 기능을 추상화한 프로토콜입니다.
/// 다양한 저장소(Firestore, Mock 등)에서 구현할 수 있도록 정의합니다.
public protocol ProfileRepository {
    /// 주어진 사용자 ID(uid)에 해당하는 프로필 이미지 URL을 비동기적으로 조회합니다.
    /// - Parameter uid: 사용자 고유 식별자
    /// - Returns: 프로필 이미지 URL 문자열 또는 nil (없을 경우)
    /// - Throws: 네트워크 오류 등 조회 실패 시 예외 발생 가능
    func fetchProfileURL(uid: String) async throws -> String?
}

// MARK: - Firestore 구현체
/// Firebase Firestore를 이용해 ProfileRepository 프로토콜을 구현한 클래스입니다.
/// Firestore의 "users" 컬렉션에서 uid 문서의 "profileImageUrl" 필드를 조회합니다.
public final class FirestoreProfileRepository: ProfileRepository {
    private let db = Firestore.firestore() // Firestore 인스턴스 초기화
    
    public init() {}
    
    /// Firestore에서 uid에 해당하는 프로필 이미지 URL을 비동기적으로 가져옵니다.
    /// - Parameter uid: 사용자 고유 식별자
    /// - Returns: 프로필 이미지 URL 문자열 또는 nil (없거나 빈 문자열인 경우)
    /// - Throws: Firestore 문서 조회 실패 시 예외 발생
    public func fetchProfileURL(uid: String) async throws -> String? {
        let snap = try await db.collection("users").document(uid).getDocument() // Firestore 문서 비동기 조회
        let raw = snap.data()?["profileImageUrl"] as? String // "profileImageUrl" 필드 추출
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) // 공백 제거
        return (trimmed?.isEmpty == true) ? nil : trimmed // 빈 문자열이면 nil 반환, 아니면 URL 반환
    }
}

// MARK: - 캐싱 서비스 (Swift 6 async-safe: actor로 동시성 보호)
/// 프로필 URL을 캐싱하여 중복 네트워크 요청을 줄이고, 동시성 안전성을 보장하는 actor 기반 서비스입니다.
/// 캐시된 데이터가 없으면 Repository를 통해 Firestore에서 데이터를 조회합니다.
public actor ProfileService {
    public static let shared = ProfileService() // 싱글톤 인스턴스 제공
    
    private let repo: ProfileRepository // 프로필 URL 조회용 저장소
    private var cache: [String: String] = [:] // uid별 프로필 URL 캐시 딕셔너리
    
    /// 초기화 메서드, 기본 저장소는 FirestoreProfileRepository 사용
    /// - Parameter repo: ProfileRepository 구현체 (기본값 FirestoreProfileRepository)
    public init(repo: ProfileRepository = FirestoreProfileRepository()) {
        self.repo = repo
    }
    
    /// uid에 해당하는 프로필 이미지 URL을 비동기적으로 반환합니다.
    /// 캐시에 존재하면 캐시된 값을 즉시 반환하고, 없으면 저장소에서 조회 후 캐시에 저장합니다.
    /// - Parameter uid: 사용자 고유 식별자
    /// - Returns: 프로필 이미지 URL 문자열 또는 nil (없을 경우)
    public func url(for uid: String) async -> String? {
        if let cached = cache[uid] { return cached } // 캐시된 값이 있으면 즉시 반환
        
        do {
            let fetched = try await repo.fetchProfileURL(uid: uid) // 저장소에서 프로필 URL 비동기 조회
            if let u = fetched, !u.isEmpty {
                cache[uid] = u // 유효한 URL이면 캐시에 저장
            }
            return fetched // 조회 결과 반환 (URL 또는 nil)
        } catch {
            // 조회 실패 시 에러 로그 출력 후 nil 반환
            print("⚠️ [ProfileService] fetch fail uid=\(uid):", error)
            return nil
        }
    }
    
    /// 특정 uid에 대한 캐시를 무효화(삭제)합니다.
    /// - Parameter uid: 무효화할 사용자 고유 식별자
    public func invalidate(uid: String) {
        cache.removeValue(forKey: uid) // 캐시에서 해당 uid 제거
    }
    
    /// 모든 캐시 데이터를 삭제합니다.
    public func clearAll() {
        cache.removeAll() // 캐시 딕셔너리 초기화
    }
}

// MARK: - 프로필 변경 알림 (선택 사용)
/// 프로필 변경 시 사용할 수 있는 Notification.Name 확장입니다.
/// 앱 내에서 프로필 업데이트 알림을 전달할 때 사용합니다.
public extension Notification.Name {
    /// 프로필이 업데이트 되었음을 알리는 Notification 이름
    static let didUpdateProfile = Notification.Name("didUpdateProfile")
}
