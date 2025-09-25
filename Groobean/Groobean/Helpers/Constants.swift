//
//  Constants.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI

// MARK: - 프로젝트 상수 관리
public struct Constants {
    // MARK: - 색상
    struct Colors {
        // 앱 메인 색상
        static let primaryColor = Color("#B6F89A")
        // 앱 배경 색상
        static let backgroundColor = Color(.white)
        // 앱 텍스트 색상
        static let textColor = Color("#333333")
        // 앱 tint 색상
        static let tintColor = Color("#333333")
        // 연회색
        static let lightGrayColor = Color("#777777")
        // 빨간색
        static let redColor = Color("#FF6666")
        
        private init() {}
    }
    
    // MARK: - 이미지
    struct Images {
        // 콩돌이 이미지
        static let mainImage = Image("kongdol")
        
        private init() {}
    }
    
    // MARK: - 글꼴
    struct Fonts {
        
        private init() {}
    }
    
    // MARK: - 크기
    struct Sizes {
        // 외곽선 두께
        static let borderLineWidth: CGFloat = 1
        
        private init() {}
    }
    
    // MARK: - 여백
    struct Spacing {
        
        private init() {}
    }
    
    // MARK: - 곡률
    struct CornerRadius {
        // 텍스트필드 곡률
        static let textField: CGFloat = 10
        // 박스 형태 블럭 곡률
        static let block: CGFloat = 17
        // 박스 내 작은 버튼 곡률
        static let smallButton: CGFloat = 5
        // 좌우로 긴 버튼 곡률
        static let longButton: CGFloat = 15
        
        private init() {}
    }
    
    // MARK: - 아이콘
    struct Icons {
        // 뒤로 가기 버튼 등 일괄적으로 관리할 아이콘 이미지 저장
        static let boardActive = Image("button_board_active_kr")
        static let boardInactive = Image("button_board_inactive_kr")
        
        static let planActive = Image("button_plan_active_kr")
        static let planInactive = Image("button_plan_inactive_kr")
        
        static let attendActive = Image("button_attend_active_kr")
        static let attendInactive = Image("button_attend_inactive_kr")
        
        static let goalActive = Image("button_goal_active_kr")
        static let goalInactive = Image("button_goal_inactive_kr")
        
        static let profileActive = Image("button_profile_active_kr")
        static let profileInactive = Image("button_profile_inactive_kr")
        
        // 출석 탭 출석하기 버튼
        static let checkAttendanceButton = Image(systemName: "checkmark.circle.fill")
        
        private init() {}
    }
    
    private init() {}
    
    // MARK: - 커스텀 Shape
    struct RoundedCornerShape: Shape {
        // ScheduleListView의 초록색 박스 부분 곡률 관련
        // 원하는 모서리만 raidus 적용
        var radius: CGFloat = 30 // 곡률 정도
        var corners: UIRectCorner = .allCorners // 어떤 모서리를 둥글게 할지
        
        func path(in rect: CGRect) -> Path {
            let path = UIBezierPath( // UIKit 클래스 UIBezierPath : 곡선, 도형, 라운드 사각형 등 그래픽 경로를 정의하는 클래스
                roundedRect: rect,//기준 사각형
                byRoundingCorners: corners, //둥글게 할 모서리 지정
                cornerRadii: CGSize(width: radius, height: radius) // 반지름
            )
            return Path(path.cgPath) // // SwiftUI의 Path로 변환해서 반환
        }
    }

}
