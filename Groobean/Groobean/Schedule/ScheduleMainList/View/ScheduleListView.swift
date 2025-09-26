//
//  ScheduleListView.swift
//  Groobean
//
//  Created by 김가은 on 8/7/25.
//


import SwiftUI
import UIKit
import FirebaseFirestore

struct ScheduleListView: View {
    
    // 리스트 리프레시 트리거 (노티 수신 시 증가시켜 강제 리빌드)
    @State private var refreshTick: Int = 0

    // 리스트/탭 상태는 상위에서 주입한 ViewModel이 보유
    @EnvironmentObject private var listVM: ScheduleListViewModel // 상위 루트에서 .environmentObject(listVM)로 주입 필요

    @Namespace private var tabNamespace
    @State private var pendingListener: ListenerRegistration? = nil
    
//    // 문제 파트 소유의 문제인가?
//    @State private var pendingSchedules: [PendingSchedule] = []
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
                ScheduleSegmentedTabSelector(selection: $listVM.selectedTab)                //                    .padding(.top, 5)
                    .padding(.horizontal, 20)
                
                
                // 커스텀 카드 디자인 유지 + 스와이프 삭제를 위한 List 전환
                List {
                    let filtered = listVM.pendingSchedules.filter { $0.tab == listVM.selectedTab }
                    ForEach(filtered) { schedule in
                        ScheduleRow(
                            schedule: schedule,
                            refreshTick: refreshTick,
                            onTap: {
                                selectedScheduleForPush = schedule
                                isShowingDetailView = true
                            },
                            onDelete: {
                                // 삭제는 서버/레포지토리에서 처리해야 함. (여기서 로컬 배열만 건드리면 리스너에 의해 되돌아갈 수 있음)
                            }
                        )
                    }
                }
                // 리스트 기본 크롬(배경/구분선)을 숨겨 커스텀 카드 디자인 유지
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .listRowSeparator(.hidden)
                .listSectionSeparator(.hidden, edges: .all) // 리스트 섹션 구분선까지 숨김
                .listRowSeparatorTint(.clear) // 구분선 틴트 컬러까지 제거
                .id(refreshTick) // 노티 수신 시 리스트 강제 리빌드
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
            .onReceive(NotificationCenter.default.publisher(for: .votesDidChange)) { _ in
                // 투표 집계 변경됨 → 리스트 갱신
                refreshTick &+= 1
            }
            // +버튼 띄우는 플로팅 액션 버튼
            .overlay(
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        // 문제 파트
                        NavigationLink(destination: PendingScheduleAddView()) {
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
                        .padding(.bottom, 150) // 하단 네비게이션 위에 위치
                    }
                }
            )
            .background(Color.white)
            .onAppear {
                // 일부 iOS 버전에서 List 구분선이 남는 현상 대응 (UIKit 브리지)
                UITableView.appearance().separatorStyle = .none
                UITableView.appearance().separatorColor = .clear
                
                // Firestore 실시간 리스너로 조율일정 자동 갱신
                if pendingListener == nil {
                    let col = Firestore.firestore().collection("pendingSchedules")
                    // 필요 시 groupId로 필터: .whereField("groupId", isEqualTo: currentGroupId)
                    pendingListener = col
                        .order(by: "voteStartDate", descending: false)
                        .addSnapshotListener { snapshot, error in
                            guard let docs = snapshot?.documents else { return }
                            let items = docs.compactMap { PendingSchedule.fromSnapshot($0) }
                            listVM.pendingSchedules = items
                        }
                }
            }
            .onDisappear {
                pendingListener?.remove()
                pendingListener = nil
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




// 노티피케이션 이름 확장: 투표 집계 변경 시 사용
extension Notification.Name {
    static let votesDidChange = Notification.Name("VotesDidChange")
}


//#Preview {
//    ScheduleListView()
//}
