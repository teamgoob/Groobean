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

    // 현재 로그인 사용자의 선택된 그룹 ID (AuthManager의 currentUserData를 미러링)
    @State private var currentGroupId: String = ""
    
    @Namespace private var tabNamespace
    
    //뷰모델이 관리
//    @State private var pendingListener: ListenerRegistration? = nil
    
    @State private var isShowingDetailView = false
    
    // 디테일 화면 전환용 상태 (체브론 제거를 위해 수동 네비게이션)
    @State private var selectedScheduleForPush: PendingScheduleModel? = nil

    // 탭 선택값에 따른 필터링 결과를 미리 계산하여 타입체커 부담을 줄임
    private var filteredSchedules: [PendingScheduleModel] {
        listVM.pendingSchedules.filter { $0.tab == listVM.selectedTab }
    }

    // 행 뷰를 별도 함수로 분리해 제네릭 중첩을 완화
    @ViewBuilder
    private func scheduleRowView(for schedule: PendingScheduleModel) -> some View {
        ScheduleRow(
            schedule: schedule,
            refreshTick: refreshTick,
            onTap: {
                selectedScheduleForPush = schedule
                isShowingDetailView = true
            },
            onDelete: {
                // 서버(Firestore) 문서 삭제를 수행. 로컬 배열 수정은 하지 않음 (리스너가 반영분을 내려줌)
                // 삭제 시 스냅샷 리스너가 내려주는 변경에만 의존하여 로컬 배열을 수정하지 않는 이유: 이중 삭제/레이스 방지
                Task {
                       // 실제 데이터 삭제는 뷰모델로 위임
                       await listVM.deleteSchedule(schedule, groupId: currentGroupId)
                   }
            }
        )
    }
    
    var body: some View {

            VStack {
                VStack(spacing: 16) {

                    // 고정된 확정 일정 -> 나중에 확정일정 뷰 만들고 수정할 예정
                    fixedScheduleCard
                    
                }
                .padding(.horizontal, 32)
                .padding(.top, 120)
                .padding(.bottom,5)
                .background(Color(Constants.Colors.primaryColor))
                .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
                
                // 일정 토글
                ScheduleSegmentedTabSelector(selection: $listVM.selectedTab)                //                    .padding(.top, 5)
                    .padding(.horizontal)
                
                
                // 커스텀 카드 디자인 유지 + 스와이프 삭제를 위한 List 전환
                List {
                    ForEach(filteredSchedules, id: \.documentId) { schedule in
                        scheduleRowView(for: schedule)
                    }
                    .onDelete { indexSet in
                        // 선택 시점의 스냅샷을 기반으로 안전하게 대상 문서를 뽑아낸다 (필터가 바뀌어도 인덱스 안전)
                        let snapshot = filteredSchedules
                        let targets: [PendingScheduleModel] = indexSet.compactMap { idx in
                            guard snapshot.indices.contains(idx) else { return nil }
                            return snapshot[idx]
                        }

                        // Firestore 문서 삭제: 서버만 삭제하고, 리스트는 리스너의 .removed 이벤트로 반영
                        // 리스너가 없을 때(예: 일시적 해제) 대비하여 로컬 삭제 폴백도 제공
                        Task {
                            for schedule in targets {
                                // 경로 확인용 디버그 로그
                                print("[DEL] groups/\(currentGroupId)/schedules/\(schedule.documentId)")
                                await listVM.deleteSchedule(schedule, groupId: currentGroupId)
                            }

                            // 폴백: 실시간 리스너가 없는 경우(또는 일시 지연) 로컬에서도 제거해 UI를 즉시 반영
                            if !listVM.isListening {
                                withAnimation {
                                    let targetIds = Set(targets.map { $0.documentId })
                                    listVM.pendingSchedules.removeAll { targetIds.contains($0.documentId) }
                                }
                            }
                        }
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
            // 페이지 제목 설정
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("일정")
                        .font(.title2)
                        .foregroundStyle(Constants.Colors.textColor)
                }
            }
            // +버튼 띄우는 플로팅 액션 버튼
            .overlay(
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        
                        NavigationLink(destination: PendingScheduleAddView(groupId: currentGroupId)) {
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
//                // 네비게이션 타이틀을 조금 아래로 내리기 위한 전역 Appearance 조정 (이 화면 진입 시 적용)
//                do {
//                    let appearance = UINavigationBarAppearance()
//                    appearance.configureWithOpaqueBackground()
//                    // 상단 바 배경을 앱 브랜드 컬러로 설정
//                    appearance.backgroundColor = UIColor(Constants.Colors.primaryColor)
//                    // 타이틀 텍스트 속성(색상/폰트)
//                    appearance.titleTextAttributes = [
//                        .foregroundColor: UIColor(Constants.Colors.textColor),
//                        .font: UIFont.systemFont(ofSize: 20, weight: .semibold)
//                    ]
//                    // ✅ 타이틀 수직 위치를 8pt 아래로 이동 (음수면 위로 이동)
//                    appearance.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 8)
//                    // 큰 타이틀을 사용하는 화면 대비(현재는 inline이지만 안전하게 지정)
//                    appearance.largeTitleTextAttributes = [
//                        .foregroundColor: UIColor(Constants.Colors.textColor),
//                        .font: UIFont.systemFont(ofSize: 34, weight: .bold)
//                    ]
//                    let navBar = UINavigationBar.appearance()
//                    navBar.standardAppearance = appearance
//                    navBar.scrollEdgeAppearance = appearance
//                    navBar.compactAppearance = appearance
//                }
                // 일부 iOS 버전에서 List 구분선이 남는 현상 대응 (UIKit 브리지)
                UITableView.appearance().separatorStyle = .none
                UITableView.appearance().separatorColor = .clear
                
                let seeded = (AuthManager.shared.currentUserData?.selectedGroupId ?? "")
                currentGroupId = seeded
                
                // 한국어: 화면 진입 시 현재 그룹의 세부 정보(GroupData)도 동기화
                Task {
                    await GroupManager.shared.loadCurrentGroupData()
                }
                
                //화면 진입 시, 선택된 그룹 하위 컬렉션을 실시간 구독
                //실시간 구독은 뷰모델에서 관리
                listVM.startListening(groupId: currentGroupId)
            }
            .onDisappear {
                listVM.stopListening()
            }

            .onChange(of: (AuthManager.shared.currentUserData?.selectedGroupId ?? ""), initial: false) { oldId, newId in
                // 한국어: 값이 동일하면 불필요한 리스너 재구성을 건너뜀
                if oldId == newId { return }
                // 최신 값 보관
                currentGroupId = newId

                // 뷰모델 리스너 재시작
                listVM.startListening(groupId: newId)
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
