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
    
    
    @State private var pendingSchedules: [PendingSchedule] = []
    @State private var isShowingDetailView = false
    
    // 디테일 화면 전환용 상태 (체브론 제거를 위해 수동 네비게이션)
    @State private var selectedScheduleForPush: PendingSchedule? = nil
    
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
                .padding(.bottom,5)
                .background(Color(Constants.Colors.primaryColor))
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                
                // 일정 토글
                ScheduleSegmentedTabSelector(selection: $selectedTab)
                //                    .padding(.top, 5)
                    .padding(.horizontal, 20)
                
                
                // 커스텀 카드 디자인 유지 + 스와이프 삭제를 위한 List 전환
                List {
                    let filtered = pendingSchedules.filter { $0.tab == selectedTab }
                    ForEach(Array(filtered.enumerated()), id: \.element.id) { idx, schedule in
                        // 기존 카드 UI 그대로 사용 (체브론 제거: 커스텀 탭으로 전환)
                        PendingScheduleListView(schedule: schedule)
                        // 스와이프 삭제 액션 (끝까지 밀면 바로 삭제)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    // 선택된 항목을 원본 배열에서 제거
                                    pendingSchedules.removeAll { $0.id == schedule.id }
                                } label: {
                                    Label("삭제", systemImage: "trash")
                                }
                            }
                        // 셀 탭 시 디테일로 수동 네비게이션 (체브론 없음)
                            .contentShape(Rectangle()) // 탭 영역 확장
                            .onTapGesture {
                                // 항목 선택 시 선택 상태 저장 후 Bool 기반 전환 (iOS 16+ 권장 API)
                                selectedScheduleForPush = schedule
                                isShowingDetailView = true
                            }
                            .buttonStyle(PlainButtonStyle()) // 네비게이션 링크 기본 스타일 제거로 카드 레이아웃 유지
                        // 리스트 행 좌우 여백/행간을 수동 지정해 기존 ScrollView 때의 패딩을 재현
                            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 8, trailing: 20))
                        // 카드의 라운드/그림자가 잘 보이도록 리스트 행 배경을 투명 처리
                            .listRowBackground(Color.clear)
                        // 행 단위 구분선까지 확실히 숨김 (iOS 버전별 글리치 방지)
                            .listRowSeparator(.hidden)
                    }
                    // (선택) 편집 모드의 일괄 삭제 지원. 필요 없으면 이 블록 삭제 가능
                    .onDelete { offsets in
                        let filtered = pendingSchedules.filter { $0.tab == selectedTab }
                        let idsToDelete = offsets.map { filtered[$0].id }
                        pendingSchedules.removeAll { idsToDelete.contains($0.id) }
                    }
                }
                // 리스트 기본 크롬(배경/구분선)을 숨겨 커스텀 카드 디자인 유지
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .listRowSeparator(.hidden)
                .listSectionSeparator(.hidden, edges: .all) // 리스트 섹션 구분선까지 숨김
                .listRowSeparatorTint(.clear) // 구분선 틴트 컬러까지 제거
                // iOS 16+ 권장 네비게이션 API: Bool 바인딩 기반 목적지 매핑 (Identifiable 요구 없음)
                // Identifiable 요구로 인한 컴파일 에러 예방용 안전장치
                .navigationDestination(isPresented: $isShowingDetailView) {
                    if let s = selectedScheduleForPush {
                        PendingScheduleDetailView(viewModel: .init(schedule: s))
                    } else {
                        // 안전장치: 선택이 없을 때 빈 뷰
                        EmptyView()
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
            // +버튼 띄우는 플로팅 액션 버튼
            .overlay(
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        NavigationLink(destination:
                                        PendingScheduleAddView(onAdd: { newSchedule in
                            pendingSchedules.append(newSchedule)
                        })
                        ) {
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
            .onAppear {
                // 일부 iOS 버전에서 List 구분선이 남는 현상 대응 (UIKit 브리지)
                UITableView.appearance().separatorStyle = .none
                UITableView.appearance().separatorColor = .clear
            }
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
    
}


//#Preview {
//    ScheduleListView()
//}
