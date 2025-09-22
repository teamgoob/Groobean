//
//  ScheduleListView.swift
//  Groobean
//
//  Created by 김가은 on 8/7/25.
//


import SwiftUI
import UIKit

final class ScheduleRowVM: ObservableObject {
    @Published var didVote: Bool = false
    
    private let repository: ScheduleVoteRepository
    private let scheduleId: UUID
    // 날짜 배열 전체 중 하나라도 내가 투표했는지 확인하기 위해 보관
    private let dates: [Date]
    
    init(scheduleId: UUID, dates: [Date], repository: ScheduleVoteRepository = InMemoryVoteRepository.shared) {
        self.scheduleId = scheduleId
        // 날짜는 하루 단위로 정규화해서 키 일치 보장
        self.dates = dates.map { Calendar.current.startOfDay(for: $0) }
        self.repository = repository
    }
    
    @MainActor
    func load() async {
        for day in dates {
            let mine = await repository.fetchMyVotes(scheduleId: scheduleId, date: day)
            if !mine.isEmpty {
                self.didVote = true
                return
            }
        }
        self.didVote = false
    }
}

struct ScheduleListView: View {
    // 리스트 리프레시 트리거 (노티 수신 시 증가시켜 강제 리빌드)
    @State private var refreshTick: Int = 0

    @State private var selectedTab : ScheduleCategory = .pending
    @Namespace private var tabNamespace
    
    // 문제 파트 소유의 문제인가?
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
                    ForEach(filtered) { schedule in
                        ScheduleRow(
                            schedule: schedule,
                            refreshTick: refreshTick,
                            onTap: {
                                selectedScheduleForPush = schedule
                                isShowingDetailView = true
                            },
                            onDelete: {
                                pendingSchedules.removeAll { $0.id == schedule.id }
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


// 개별 행 뷰: 내부에서 @StateObject를 보유해 타입체킹 복잡도를 낮춤
private struct ScheduleRow: View {
    let schedule: PendingSchedule
    let refreshTick: Int
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @StateObject private var rowVM: ScheduleRowVM
    
    init(schedule: PendingSchedule, refreshTick: Int, onTap: @escaping () -> Void, onDelete: @escaping () -> Void) {
        self.schedule = schedule
        self.refreshTick = refreshTick
        self.onTap = onTap
        self.onDelete = onDelete
        // 날짜 배열 전체 전달(하루 단위 정규화는 VM에서 수행)
        _rowVM = StateObject(wrappedValue: ScheduleRowVM(scheduleId: schedule.id, dates: schedule.expectedDates))
    }
    
    var body: some View {
        PendingScheduleListView(schedule: schedule, didVote: rowVM.didVote)
            // 탭/스와이프 제스처가 전체 카드 영역에서 동작하도록 히트영역 지정
            .contentShape(Rectangle())
            // 셀 탭 시 디테일로 수동 네비게이션 (체브론 없음)
            .onTapGesture { onTap() }
            // iOS가 기본 "Delete" 텍스트로 대체하지 않도록 텍스트 전용 버튼 사용
            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                Button("삭제", role: .destructive) { onDelete() }
            }
            // 리스트 행 좌우 여백/행간을 수동 지정해 기존 ScrollView 때의 패딩을 재현
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 8, trailing: 20))
            // 카드의 라운드/그림자가 잘 보이도록 리스트 행 배경을 투명 처리
            .listRowBackground(Color.clear)
            // 행 단위 구분선까지 확실히 숨김 (iOS 버전별 글리치 방지)
            .listRowSeparator(.hidden)
            // 노티 수신 시 각 셀도 강제로 재생성하여 내부 상태/표시를 갱신
            .id("\(schedule.id)_\(refreshTick)")
            // 보일 때 내 투표 여부 로드
            .task { await rowVM.load() }
    }
}


// 노티피케이션 이름 확장: 투표 집계 변경 시 사용
extension Notification.Name {
    static let votesDidChange = Notification.Name("VotesDidChange")
}


//#Preview {
//    ScheduleListView()
//}
