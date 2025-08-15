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
    @Namespace private var tabNamespace
    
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
                .padding(.bottom,-50)
                // 일정 토글
                tabSelector
                    .padding(.horizontal, 27)
                
                // 아래 일정 카드 목록
                ScrollView {
                    VStack(spacing: 16) {
                        // 일정 카드 리스트
                        ForEach(mockPendingSchedules.filter { $0.tab == selectedTab }) { schedule in
                            PendingScheduleListView(schedule: schedule)
                                .contentTransition(.identity)
                        }
                    }
                    .padding(.horizontal, 27)
                    .padding(.top, 20)
                }
                .transaction { t in
                    t.animation = nil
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
        .padding(.top,20)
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
        .padding(.bottom,35)
    }
    
    //    // MARK: - 확정일정 조율일정 토글 탭바
    //    var tabSelector: some View {
    //        Picker("일정 타입", selection: $selectedTab) {
    //            ForEach(ScheduleCategory.allCases, id: \.self) { category in
    //                Text(category.title)
    //                    .tag(category)
    //            }
    //        }
    //        .pickerStyle(.segmented)
    //        .onAppear {
    //            let ap = UISegmentedControl.appearance()
    ////            ap.backgroundColor = UIColor(Constants.Colors.primaryColor.opacity(0.5))
    //            ap.backgroundColor = UIColor(red: 182/255.0, green: 248/255.0, blue: 154/255.0, alpha: 1.0)
    //            ap.selectedSegmentTintColor = .white
    //
    //
    //
    //        }
    //    }
    
    
    // MARK: - 확정일정 조율일정 토글 탭바
    var tabSelector: some View {
        let cornerRadius: CGFloat = 10
        
        return ZStack(alignment: .leading) {
            // 좌우 움직이는 흰색 배경 캡슐
            GeometryReader { geometry in
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.white)
                    .frame(width: geometry.size.width / CGFloat(ScheduleCategory.allCases.count), height: 36)
                    .offset(x: geometry.size.width / CGFloat(ScheduleCategory.allCases.count) * CGFloat(selectedTab.index))
                    .matchedGeometryEffect(id: "tabCapsule", in: tabNamespace)
                    .animation(.easeInOut(duration: 0.3), value: selectedTab)
            }
            .frame(height: 36)
            
            HStack(spacing: 0) {
                ForEach(ScheduleCategory.allCases, id: \.self) { tab in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedTab = tab
                        }
                    }) {
                        Text(tab.rawValue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 36)
                            .foregroundColor(Constants.Colors.textColor)
                    }
                }
            }
        }
        .padding(2)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color("#B6F89A"))
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .padding(.top, 8)
    }
    
    
}



// MARK: - Mock Data

let mockPendingSchedules: [PendingSchedule] = [
    PendingSchedule(icon: "exclamationmark", title: "기초강의 노트 정리 스터디", subtitle: "2025.07.28 월", tab: .pending, style: .votePending),
    PendingSchedule(icon: "checkmark", title: "기초강의 노트 발표 스터디", subtitle: "투표 마감일 입니다.", tab: .pending, style: .voted)
]
// MARK: - Mock Data - confirmed

let mockConfirmedSchedules = 0



#Preview {
    ScheduleListView()
}
