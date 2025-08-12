//
//  ScheduleListView.swift
//  Groobean
//
//  Created by 김가은 on 8/7/25.
//


import SwiftUI
import UIKit

struct ScheduleListView: View {
    @State private var selectedTab : ScheduleCategory = .pending
    
    var body: some View {
        NavigationStack {
            VStack {
                VStack(spacing: 16) {
                    // 상단 헤더 "일정"
                    headerView
                    // 고정된 확정 일정 -> 나중에 확정일정 뷰 만들고 수정할 예정
                    fixedScheduleCard
                    
                }
                .padding(.horizontal, 32)
                .background(Color(Constants.Colors.primaryColor))
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                .ignoresSafeArea(edges: .top)
                
                // 일정 토글
                tabSelector
                    .padding(.horizontal, 27)
                
                // 아래 일정 카드 목록
                ScrollView {
                    VStack(spacing: 16) {
                        // 일정 카드 리스트
                        ForEach(mockPendingSchedules.filter { $0.tab == selectedTab }) { schedule in
                            PendingScheduleListView(schedule: schedule)
                        }
                    }
                    .padding(.horizontal, 27)
                }
            }
            .overlay(
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        NavigationLink(destination: PendingScheduleDetailView()) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Constants.Colors.primaryColor)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 80) // 하단 네비게이션 위에 위치
                        
                        
                        
                        
                    }
                }
            )
            .background(Color.white)
        }
    }
    
    // MARK: - 헤더의 "일정"
    var headerView: some View {
        VStack {
            Spacer().frame(height: 45)
            Text("일정")
                .font(.title2)
                .foregroundColor(Constants.Colors.textColor)

        }
        .padding()
        .background(Color(Constants.Colors.primaryColor))
    }
    // MARK: - 상단(수정중):가장 임박한 일정의 확정일정 카드뷰
    var fixedScheduleCard: some View {
        VStack{
            HStack {
                Image(systemName: "book.fill")
                    .foregroundColor(Constants.Colors.textColor)
                VStack(alignment: .leading, spacing: 4) {
                    Text("기초강의 노트 정리 스터디")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(Constants.Colors.textColor)
                    HStack {
                        Image(systemName: "video")
                        Text("2025.07.28 월   09:00~13:00")
                            .font(.caption)
                    }
                    .foregroundColor(.gray)
                }
                Spacer()
            }
            .padding()
            .background(Color.white)
            .cornerRadius(Constants.CornerRadius.block)
            .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
        }
        .padding(.bottom,20)
        .background(.gray)
    }

    // MARK: - 확정일정 조율일정 토글 탭바
    var tabSelector: some View {
        Picker("일정 타입", selection: $selectedTab) {
            ForEach(ScheduleCategory.allCases, id: \.self) { category in
                Text(category.title)
                    .tag(category)
            }
        }
        .pickerStyle(.segmented)
        .onAppear {
            let ap = UISegmentedControl.appearance()
//            ap.backgroundColor = UIColor(Constants.Colors.primaryColor.opacity(0.5))
            ap.backgroundColor = UIColor(red: 182/255.0, green: 248/255.0, blue: 154/255.0, alpha: 1.0)
            ap.selectedSegmentTintColor = .white

            

        }
    }
}



// MARK: - Mock Data

let mockPendingSchedules: [PendingSchedule] = [
    PendingSchedule(icon: "exclamationmark", title: "기초강의 노트 정리 스터디", subtitle: "2025.07.28 월", tab: .pending, style: .votePending),
    PendingSchedule(icon: "checkmark", title: "기초강의 노트 발표 스터디", subtitle: "투표 마감일 입니다.", tab: .pending, style: .voted)
]
// MARK: - Mock Data - confirmed

let mockConfirmedSchedules = 0

// MARK: - UIImage Extension

extension UIImage {
    convenience init?(color: UIColor, size: CGSize = CGSize(width: 1, height: 1)) {
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        color.setFill()
        UIRectFill(CGRect(origin: .zero, size: size))
        let img = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        guard let cg = img?.cgImage else { return nil }
        self.init(cgImage: cg)
    }
}


#Preview {
    ScheduleListView()
}
