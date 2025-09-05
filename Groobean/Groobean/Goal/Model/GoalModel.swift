//
//  GoalModel.swift
//  Groobean
//
//  Created by 박선린 on 8/11/25.
//

import Foundation

// MARK: - 세부 목표 항목(체크 대상)
struct GoalItem: Identifiable, Hashable, Codable, Equatable {
    let id: String          // 항목 고유 ID
    var title: String       // 항목 제목 (예: "Xcode 설치")
    
    init(title: String) {
        self.id = UUID().uuidString
        self.title = title
    }
}

// MARK: - 세부 목표 섹션
struct GoalSections: Identifiable, Hashable, Codable, Equatable {
    let id: String          // 섹션 고유 ID
    var title: String       // 섹션 제목 (예: "iOS 개발의 시작")
    var items: [GoalItem]   // 상세 목표 항목들
    
    init(title: String, items: [GoalItem]) {
        self.id = UUID().uuidString
        self.title = title
        self.items = items
    }
}

// MARK: - 목표(리스트 셀에 노출)
struct Goal: Identifiable, Hashable, Codable, Equatable {
    var id: String              // 목표 템플릿 고유 ID
    let groupId: String         // 그룹 고유 ID
    var title: String           // 목표 제목 (예: "섹션1")
    var sectionItems: [GoalSections] // 상세 목표 항목들
    var sectionItemCount: Int   // 아이템(강의 갯수)
    var groupGoal: String?      // 해당 골에서 그룹 목표치 설정(아이템아이디)
    var createdAt: Date         // 생성일
    
    
    init(id: String = UUID().uuidString, title: String, groupId: String, items: [GoalSections], sectionItemCount: Int, createdAt: Date = Date()) {
        self.id = id
        self.groupId = groupId
        self.title = title
        self.sectionItems = items
        self.sectionItemCount = sectionItemCount
        self.createdAt = createdAt
    }
}

extension Goal{
    static var goalDummy1 = Goal(title: "iOS 개발 입문하기-더미데이터입니다", groupId: "임시 값인 그룹아이디", items: [
        GoalSections(title: "iOS 개발 준비", items: [GoalItem(title: "Xcode 설치"), GoalItem(title: "UIKit 학습하기"), GoalItem(title: "SwiftUI 학습하기")]),
        GoalSections(title: "iOS 앱 만들어보기1", items: [GoalItem(title: "스토리보드를 사용한 UI 구현"), GoalItem(title: "Code로 UI 구현")]),
                                                        GoalSections(title: "iOS 앱 만들어보기2", items: [GoalItem(title: "SwiftUI로 UI 구현해보기"), GoalItem(title: "Property Wrapper란?")])
    ], sectionItemCount: 7)
    
    static var goalDummy2 = Goal(title: "Dummy2-더미데이터입니다", groupId: "임시 값인 그룹아이디", items: [
        GoalSections(title: "iOS 개발 준비", items: [GoalItem(title: "Xcode 설치"), GoalItem(title: "UIKit 학습하기"), GoalItem(title: "SwiftUI 학습하기")]),
        GoalSections(title: "iOS 앱 만들어보기1", items: [GoalItem(title: "스토리보드를 사용한 UI 구현"), GoalItem(title: "Code로 UI 구현")]),
                                                        GoalSections(title: "iOS 앱 만들어보기2", items: [GoalItem(title: "SwiftUI로 UI 구현해보기"), GoalItem(title: "Property Wrapper란?")])
    ], sectionItemCount: 7)
    static var goalDummy3 = Goal(title: "Dummy3-더미데이터입니다", groupId: "임시 값인 그룹아이디", items: [
        GoalSections(title: "iOS 개발 준비", items: [GoalItem(title: "Xcode 설치"), GoalItem(title: "UIKit 학습하기"), GoalItem(title: "SwiftUI 학습하기")]),
        GoalSections(title: "iOS 앱 만들어보기1", items: [GoalItem(title: "스토리보드를 사용한 UI 구현"), GoalItem(title: "Code로 UI 구현")]),
                                                        GoalSections(title: "iOS 앱 만들어보기2", items: [GoalItem(title: "SwiftUI로 UI 구현해보기"), GoalItem(title: "Property Wrapper란?")])
    ], sectionItemCount: 7)
    static var goalDummy4 = Goal(title: "Dummy4-더미데이터입니다", groupId: "임시 값인 그룹아이디", items: [
        GoalSections(title: "iOS 개발 준비", items: [GoalItem(title: "Xcode 설치"), GoalItem(title: "UIKit 학습하기"), GoalItem(title: "SwiftUI 학습하기")]),
        GoalSections(title: "iOS 앱 만들어보기1", items: [GoalItem(title: "스토리보드를 사용한 UI 구현"), GoalItem(title: "Code로 UI 구현")]),
                                                        GoalSections(title: "iOS 앱 만들어보기2", items: [GoalItem(title: "SwiftUI로 UI 구현해보기"), GoalItem(title: "Property Wrapper란?")])
    ], sectionItemCount: 7)
}


