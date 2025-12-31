//
// ProfanityFilter.swift
// Groobean
//
// 비속어 필터링 유틸리티
//
// 데이터 출처:
// - 다국어 비속어: korean-profanity-resources/slang.csv (4,240개 단어)
//   https://github.com/Tanat05/korean-profanity-resources
//

import Foundation

class ProfanityFilter {
    static let shared = ProfanityFilter()

    private var allProfanities: Set<String> = []
    private var profanitiesByLength: [Int: Set<String>] = [:]
    private var shortProfanities: Set<String> = [] // 3글자 이하 비속어

    // 캐시: 최근 검증 결과 저장 (최대 100개)
    private let validationCache: NSCache<NSString, NSNumber> = {
        let cache = NSCache<NSString, NSNumber>()
        cache.countLimit = 100
        return cache
    }()

    private init() {
        loadProfanityData()
    }

    // MARK: - Data Loading

    private func loadProfanityData() {
        guard let filePath = Bundle.main.path(forResource: "profanity-words", ofType: "txt") else {
            print("⚠️ 비속어 파일을 찾을 수 없습니다")
            print("Bundle.main.bundlePath: \(Bundle.main.bundlePath)")
            return
        }

        print("✅ 비속어 파일 찾음: \(filePath)")

        do {
            let content = try String(contentsOfFile: filePath, encoding: .utf8)
            let words = content.components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .map { $0.replacingOccurrences(of: "\"", with: "") } // CSV 따옴표 제거
                .map { $0.replacingOccurrences(of: ",", with: "") } // CSV 쉼표 제거
                .map { $0.lowercased() }
                .filter { !$0.isEmpty && $0 != "slang" } // 헤더 제거

            allProfanities = Set(words)

            // 길이별로 그룹화 (성능 최적화)
            for word in allProfanities {
                let length = word.count
                if profanitiesByLength[length] == nil {
                    profanitiesByLength[length] = Set<String>()
                }
                profanitiesByLength[length]?.insert(word)

                // 짧은 비속어 별도 저장 (부분 매칭용)
                if length <= 3 {
                    shortProfanities.insert(word)
                }
            }

            print("✅ ProfanityFilter 로드 완료: \(allProfanities.count)개 비속어")
            print("✅ 길이별 그룹: \(profanitiesByLength.keys.count)개, 짧은 비속어: \(shortProfanities.count)개")
        } catch {
            print("⚠️ 비속어 파일 로드 실패: \(error)")
        }
    }

    // MARK: - Public Methods

    /// 텍스트에 비속어가 포함되어 있는지 확인 (캐싱 + 최적화)
    /// - Parameter text: 확인할 텍스트
    /// - Returns: 비속어 포함 여부
    func containsProfanity(_ text: String) -> Bool {
        let normalizedText = text.lowercased()

        // 1. 캐시 확인
        let cacheKey = normalizedText as NSString
        if let cached = validationCache.object(forKey: cacheKey) {
            return cached.boolValue
        }

        // 2. 검증 수행
        let result = performValidation(normalizedText)

        // 3. 캐시 저장
        validationCache.setObject(NSNumber(value: result), forKey: cacheKey)

        return result
    }

    /// 실제 검증 로직 (최적화됨)
    private func performValidation(_ normalizedText: String) -> Bool {
        // 1. 전체 텍스트가 비속어인지 확인
        if allProfanities.contains(normalizedText) {
            return true
        }

        // 2. 공백 제거 버전도 확인 (예: "시 발" → "시발")
        let textWithoutSpaces = normalizedText.replacingOccurrences(of: " ", with: "")
        if allProfanities.contains(textWithoutSpaces) {
            return true
        }

        // 3. 텍스트를 단어로 분리해서 각 단어 확인 (길이별 그룹 활용)
        let words = normalizedText.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }

        for word in words {
            let wordLength = word.count
            // 해당 길이의 그룹에서만 검색 (O(1) 검색)
            if let group = profanitiesByLength[wordLength],
               group.contains(word) {
                return true
            }
        }

        // 4. 부분 매칭 (짧은 비속어만 - 성능 최적화)
        // 긴 비속어는 부분 매칭에서 제외하여 false positive 감소
        for profanity in shortProfanities {
            if normalizedText.contains(profanity) {
                return true
            }
        }

        return false
    }

    /// 텍스트에서 발견된 비속어 목록 반환
    /// - Parameter text: 확인할 텍스트
    /// - Returns: 발견된 비속어 배열
    func findProfanities(in text: String) -> [String] {
        var found: Set<String> = []
        let normalizedText = text.lowercased()

        // 1. 전체 텍스트 확인
        if allProfanities.contains(normalizedText) {
            found.insert(normalizedText)
        }

        // 2. 공백 제거 버전 확인
        let textWithoutSpaces = normalizedText.replacingOccurrences(of: " ", with: "")
        if allProfanities.contains(textWithoutSpaces) {
            found.insert(textWithoutSpaces)
        }

        // 3. 단어별 확인 (길이별 그룹 활용)
        let words = normalizedText.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }

        for word in words {
            let wordLength = word.count
            if let group = profanitiesByLength[wordLength],
               group.contains(word) {
                found.insert(word)
            }
        }

        // 4. 부분 매칭 (짧은 비속어만)
        for profanity in shortProfanities {
            if normalizedText.contains(profanity) {
                found.insert(profanity)
            }
        }

        return Array(found)
    }

    /// 현재 로드된 비속어 개수 반환
    func getProfanityCount() -> Int {
        return allProfanities.count
    }

    /// 캐시 초기화 (테스트용)
    func clearCache() {
        validationCache.removeAllObjects()
    }
}
