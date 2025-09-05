//
//  MarkupParserUtil.swift
//  Groobean
//
//  Created by 박선린 on 9/4/25.
//
import SwiftUI
// MARK: - 마크업 파서 유틸
enum MarkupGoalParser {
    
    /// 외부 진입점: 텍스트(메모장 입력) → Goal 생성
    /// - Parameters:
    ///   - text: 사용자가 붙여 넣은 마크업 텍스트
    ///   - groupId: 소속될 그룹 ID
    /// - Returns: 파싱된 Goal (유효한 ###가 없으면 nil)
    static func parseGoal(from text: String, groupId: String) -> Goal? {
        // 1) 줄 단위로 정규화 (윈도/맥 개행 모두 처리)
        let lines = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) } // 앞뒤 공백 제거
        
        // 2) 정규식 준비
        //    - ^(#{1,3})... 으로 해도 되지만, 역할별로 분리하는 게 가독성↑
        let h3 = try! NSRegularExpression(pattern: #"^#{3}\s*(.+)$"#) // ### 제목
        let h2 = try! NSRegularExpression(pattern: #"^#{2}\s*(.+)$"#) // ##  섹션
        let h1 = try! NSRegularExpression(pattern: #"^#{1}\s*(.+)$"#) // #   강의
        
        // 3) 상태 변수들
        var goalTitle: String?
        var sections: [GoalSections] = []
        var currentSectionIndex: Int? = nil  // 현재 작성 중인 섹션 인덱스
        
        // 4) 각 줄 스캔
        for line in lines {
            // 빈 줄은 스킵
            guard !line.isEmpty else { continue }
            
            if let title = match(line, with: h3) {
                // ### 최상위 목표 제목 (문서에서 처음 나오는 것만 사용)
                if goalTitle == nil {
                    goalTitle = cleanTitle(title) // 괄호 꼬리표 제거
                }
                continue
            }
            
            if let section = match(line, with: h2) {
                // ## 섹션 생성
                let title = cleanTitle(section)
                sections.append(GoalSections(title: title, items: []))
                currentSectionIndex = sections.indices.last
                continue
            }
            
            if let item = match(line, with: h1) {
                // # 강의 아이템
                let title = cleanTitle(item)
                
                // 섹션 선언이 없고 바로 강의가 나온 경우 → "기본 섹션" 자동 생성
                if currentSectionIndex == nil {
                    sections.append(GoalSections(title: "기본 섹션", items: []))
                    currentSectionIndex = sections.indices.last
                }
                
                if let idx = currentSectionIndex {
                    sections[idx].items.append(GoalItem(title: title))
                }
                continue
            }
            
            // 그 외 라인은 무시 (원하면 paragraph로 저장하도록 확장 가능)
        }
        
        // 5) 필수값 확인: goalTitle이 반드시 있어야 유효한 Goal로 간주
        guard let goalTitle else { return nil }
        
        // 6) 전체 아이템 수 계산
        let totalItemCount = sections.reduce(0) { $0 + $1.items.count }
        
        // 7) Goal 생성
        let goal = Goal(title: goalTitle,
                        groupId: groupId,
                        items: sections,
                        sectionItemCount: totalItemCount)
        return goal
    }
    
    // MARK: - 내부 유틸
    
    /// 정규식 1개 매칭으로 캡처 그룹 1개(제목 텍스트)만 뽑아오는 헬퍼
    private static func match(_ line: String, with regex: NSRegularExpression) -> String? {
        let range = NSRange(location: 0, length: line.utf16.count)
        guard let m = regex.firstMatch(in: line, options: [], range: range) else { return nil }
        guard m.numberOfRanges >= 2 else { return nil }
        let captured = (line as NSString).substring(with: m.range(at: 1))
        return captured.trimmingCharacters(in: .whitespaces)
    }
    
    /// "제목 (강의)" 같은 꼬리표를 제거해 순수 제목만 남겨주는 정리기
    /// - 규칙: 마지막 괄호 한 덩어리( ) 내부의 메모(강의/섹션n 등)를 제거
    /// - 예: "1번목표 제목(섹션1)" → "1번목표 제목"
    ///       "첫번째강의 제목(강의)" → "첫번째강의 제목"
    private static func cleanTitle(_ raw: String) -> String {
        // 마지막 괄호 블록만 제거하는 정규식
        //  - 공백 포함 허용: "제목 (강의)"
        //  - 여러 괄호가 있을 경우 마지막 것만 제거 (일반적으로 충분)
        let pattern = #"\s*\([^()]*\)\s*$"#
        if let re = try? NSRegularExpression(pattern: pattern) {
            let range = NSRange(location: 0, length: raw.utf16.count)
            let cleaned = re.stringByReplacingMatches(in: raw, options: [], range: range, withTemplate: "")
            return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return raw
    }
    
    // MARK: - Goal 모델을 마크업 텍스트(###/##/#)로 직렬화
    ///                   true  → 입력 예시와 동일한 형태로 내보냄
    ///                   false → 깨끗한 제목 텍스트만 내보냄
    static func makeMarkup(from goal: Goal, includeTags: Bool = false) -> String {
        var lines: [String] = []
        
        // 1) 최상위 목표 제목 (###)
        //    입력 예시와 동일하게 하려면 "(강의 제목)" 꼬리표를 붙임
        if includeTags {
            lines.append("### \(goal.title) (강의 제목)")
        } else {
            lines.append("### \(goal.title)")
        }
        
        // 2) 각 섹션(##)과 섹션 내 강의 항목(#)을 순서대로 직렬화
        for (idx, section) in goal.sectionItems.enumerated() {
            // 2-1) 섹션 제목(##)
            if includeTags {
                // "(섹션번호)" 꼬리표 포함 (예: (섹션1))
                lines.append("## \(section.title) (섹션\(idx + 1))")
            } else {
                lines.append("## \(section.title)")
            }
            
            // 2-2) 섹션 내 강의 항목(#)
            for item in section.items {
                if includeTags {
                    // 항목은 "(강의)" 꼬리표 포함
                    lines.append("# \(item.title) (강의)")
                } else {
                    lines.append("# \(item.title)")
                }
            }
        }
        
        // 3) 줄들을 개행으로 합쳐서 반환
        return lines.joined(separator: "\n")
    }
    
    /// (옵션) 내보낸 마크업을 클립보드로 복사하는 헬퍼
    static func copyToPasteboard(_ text: String) {
        UIPasteboard.general.string = text
    }
}
