//
//  ScheduleListView.swift
//  Groobean
//
//  Created by 김가은 on 8/7/25.
//

//조율일정과 확정일정을 한 탭 구조에서 전환해 보여주는 상위 컨테이너 뷰

import SwiftUI
import UIKit
import FirebaseFirestore

struct ScheduleListView: View {
    
    // 리스트 리프레시 트리거 (노티 수신 시 증가시켜 강제 리빌드)
    @State private var refreshTick: Int = 0
    
    // 리스트/탭 상태는 상위에서 주입한 ViewModel이 보유
    @EnvironmentObject private var listVM: ScheduleListViewModel // 상위 루트에서 .environmentObject(listVM)로 주입 필요
    @StateObject private var confirmedVM = ConfirmedScheduleListViewModel()
    
    // 현재 로그인 사용자의 선택된 그룹 ID (AuthManager의 currentUserData를 미러링)
    @State private var currentGroupId: String = ""
    
    // 선택된 그룹 ID를 계산 프로퍼티로 노출하여 onChange 표현을 단순화
    private var selectedGroupId: String { AuthManager.shared.currentUserData?.selectedGroupId ?? "" }
    
    @Namespace private var tabNamespace
    
    
    @State private var isShowingDetailView = false
    
    // 디테일 화면 전환용 상태 (체브론 제거를 위해 수동 네비게이션)
    @State private var selectedScheduleForPush: PendingScheduleModel? = nil
    // 확정 일정 디테일 전환용 상태 (확정은 모델이 다름)
    @State private var selectedConfirmedForPush: ConfirmedScheduleModel? = nil
    
    // 탭 선택값에 따른 필터링 결과 (타입 추론 안정화를 위해 간단한 표현으로 유지)
    private var filteredSchedules: [PendingScheduleModel] {
        listVM.pendingSchedules.filter { $0.tab == listVM.selectedTab }
    }
    
//    // 삭제 : 뷰에서 호출 → Repository로 위임
//    @MainActor
//    func deleteSchedule(_ schedule: PendingScheduleModel, groupId: String) async {
//        await ScheduleRepository.shared.deletePendingSchedule(
//            groupId,
//            groupId: schedule.documentId
//        )
//    }
    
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
                    // Firestore 접근은 Repository에서 수행
                    await ScheduleRepository.shared.deleteSchedule(schedule, groupId: currentGroupId)
                }
            }
        )
    }
    
    // 확정 탭 전용 카드 Row를 한 줄로 호출하기 위한 헬퍼
    @ViewBuilder
    private func confirmedRowView(for schedule: ConfirmedScheduleModel) -> some View {
        ConfrimedScheduleRowView(
            title: schedule.title,
            icon: schedule.icon,               // Firestore에서 복원된 ScheduleIcon? (nil 허용)
            startAt: schedule.finalDate,       // 확정 시작 시각
            endAt: schedule.finalEndDate       // 확정 종료 시각(옵션)
        )
        .contentShape(Rectangle())             // 카드 전체 탭 영역 확장
        .onTapGesture {
            // 확정 일정 선택 → 확정 디테일로 이동
            selectedConfirmedForPush = schedule
            isShowingDetailView = true
        }
    }
    
    // 리스트 onDelete 처리 분리: ViewBuilder 복잡도 완화
    private func handleDelete(_ indexSet: IndexSet) {
        let snapshot = filteredSchedules
        let targets: [PendingScheduleModel] = indexSet.compactMap { idx in
            guard snapshot.indices.contains(idx) else { return nil }
            return snapshot[idx]
        }
        Task {
            for schedule in targets {
                print("[DEL] groups/\(currentGroupId)/schedules/\(schedule.documentId)")
                await ScheduleRepository.shared.deleteSchedule(schedule, groupId: currentGroupId)
            }
            if !listVM.isListening {
                withAnimation {
                    let targetIds = Set(targets.map { $0.documentId })
                    listVM.pendingSchedules.removeAll { targetIds.contains($0.documentId) }
                }
            }
        }
    }
    
    private func handleDeleteConfirmed(_ indexSet: IndexSet) {
        let snapshot = confirmedVM.confirmedSchedules
        let targets: [ConfirmedScheduleModel] = indexSet.compactMap { idx in
            guard snapshot.indices.contains(idx) else { return nil }
            return snapshot[idx]
        }
        Task {
            for item in targets {
                await confirmedVM.deleteConfirmed(
                    documentId: item.documentId,
                    groupId: currentGroupId
                )
            }
        }
    }
    
    
    // 상세 화면 라우팅 전용 뷰: 분기 로직을 한 곳으로 모아 타입 추론 난이도를 낮춤
    private struct ScheduleDetailRouter: View {
        let selectedTab: ScheduleSegmentedCategory
        let pending: PendingScheduleModel?
        let confirmed: ConfirmedScheduleModel?
        var body: some View {
            Group { // 분기별 서로 다른 뷰 타입을 AnyView로 지워서 ViewBuilder 제네릭 폭발 방지
                if selectedTab == .confirmed, let c = confirmed {
                    AnyView(ConfirmedScheduleDetailView(model: c))
                } else if let s = pending {
                    AnyView(PendingScheduleDetailView(viewModel: .init(schedule: s)))
                } else {
                    AnyView(EmptyView())
                }
            }
        }
    }
    
    var body: some View {
        
        VStack(spacing: 0) {
            VStack(spacing: 16) {
                // 임박한 확정일정
                ConfirmedNextCardView(
                    schedules: confirmedVM.confirmedSchedules,
                    onTap: { model in
                        // 카드 탭 시 상세로 이동 + 확정 탭 전환 (기존 동작 유지)
                        selectedConfirmedForPush = model
                        isShowingDetailView = true
                        listVM.selectedTab = .confirmed
                    }
                )
            }
            .padding(.horizontal, 32)
            .padding(.top, 120)
            .padding(.bottom,5)
            .background(Color(Constants.Colors.primaryColor))
            .clipShape(Constants.RoundedCornerShape(radius: Constants.CornerRadius.block, corners: [.bottomLeft, .bottomRight]))
            
            // 일정 세그먼트 토글
            ScheduleSegmentedTabSelector(selection: $listVM.selectedTab)
                .padding(.horizontal, 16)   // 좌우 여백
                .padding(.top, 8)           // 상단 여백
                .padding(.bottom, 4)        // 하단 여백
            
            
            // 커스텀 카드 디자인 유지 + 스와이프 삭제를 위한 List 전환
            if listVM.selectedTab == .confirmed {
                // 확정 탭: 확정일정 전용 리스트 (ConfirmedScheduleModel만 렌더링)
                List {
                    ForEach(confirmedVM.confirmedSchedules, id: \.documentId) { item in
                        ConfirmedScheduleRow(
                            schedule: item,
                            onTap: {
                                // 확정 일정 선택 → 확정 디테일로 이동
                                selectedConfirmedForPush = item
                                isShowingDetailView = true
                            },
                            onDelete: {
                                // 스와이프 삭제 액션 → 확정 일정 삭제
                                Task {
                                    await confirmedVM.deleteConfirmed(
                                        documentId: item.documentId,
                                        groupId: currentGroupId
                                    )
                                }
                            }
                        )
                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20)) // 행 좌우 여백/행간 통일
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    .onDelete(perform: handleDeleteConfirmed)
                    
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .listRowSeparator(.hidden)
                .listSectionSeparator(.hidden, edges: .all)
                .listRowSeparatorTint(.clear)
                .id(refreshTick)
                
            } else {
                // 조율 탭: 기존 펜딩 리스트 (PendingScheduleModel만 렌더링)
                List {
                    ForEach(filteredSchedules, id: \.documentId) { schedule in
                        scheduleRowView(for: schedule)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                    }
                    .onDelete(perform: handleDelete)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .listRowSeparator(.hidden)
                .listSectionSeparator(.hidden, edges: .all)
                .listRowSeparatorTint(.clear)
                .id(refreshTick)
            }
        }
        .navigationDestination(isPresented: $isShowingDetailView) {
            ScheduleDetailRouter(
                selectedTab: listVM.selectedTab,
                pending: selectedScheduleForPush,
                confirmed: selectedConfirmedForPush
            )
        }
        .ignoresSafeArea(edges: .top)
        
        //  ConfirmedScheduleView에서 보낸 확정 완료 노티 수신
        // 페이로드를 받아 Firestore에서 조율→확정 이동(뷰모델) 후, 탭을 확정으로 전환하고 리스트 리빌드
        .onReceive(NotificationCenter.default.publisher(for: .didConfirmSchedule)) { note in
            guard let payload = note.object as? ConfirmedSchedulePayload else { return }
            Task {
                await listVM.confirmPendingSchedule(with: payload)
                await listVM.switchToConfirmedTab()
                refreshTick &+= 1
            }
        }
        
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
        .navigationBarTitleDisplayMode(.inline)
        // +버튼 띄우는 플로팅 액션 버튼
        .overlay(
            FloatingPlusSpeedDial(
                label1: "조율할 일정 만들기",
                dest1: { AnyView(PendingScheduleAddView(groupId: currentGroupId)) },
                label2: "바로 확정된 약속 만들기",
                dest2: {
                    AnyView(DirectConfirmScheduleView(
                        pendingDocumentId: "",
                        initialTitle: "",
                        expectedDates: [],
                        initialContent: ""   // 부모 조율문서 없음 → 빈 문자열로 전달
                    ))
                }, // 필요 시 목적지 변경
                size: 56,
                trailing: 20,
                bottom: 150
            )
        )
        .background(Color.white)
        .onAppear {
            // 일부 iOS 버전에서 List 구분선이 남는 현상 대응 (UIKit 브리지)
            UITableView.appearance().separatorStyle = .none
            UITableView.appearance().separatorColor = .clear
            
            let seeded = (AuthManager.shared.currentUserData?.selectedGroupId ?? "")
            currentGroupId = seeded
            
            confirmedVM.bind(groupId: currentGroupId) // 확정일정 리스너 시작
            
            // 화면 진입 시 현재 그룹의 세부 정보(GroupData)도 동기화
            Task {
                await GroupManager.shared.loadCurrentGroupData()
            }
            
            //화면 진입 시, 선택된 그룹 하위 컬렉션을 실시간 구독
            //실시간 구독은 뷰모델에서 관리
            listVM.startListening(groupId: currentGroupId)
        }
        .onDisappear {
            listVM.stopListening()
            confirmedVM.stop() // 확정일정 리스너 해제
        }
        
        .onChange(of: selectedGroupId) { oldId, newId in
            if oldId == newId { return }
            currentGroupId = newId
            listVM.startListening(groupId: newId)
            confirmedVM.bind(groupId: newId)
        }
    }
}

struct ConfirmedScheduleRow: View {
    let schedule: ConfirmedScheduleModel
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        // 기존 확정 카드 디자인 재사용
        ConfrimedScheduleRowView(
            title: schedule.title,
            icon: schedule.icon,
            startAt: schedule.finalDate,
            endAt: schedule.finalEndDate
        )
        // 카드 전면을 제스처 영역으로 지정
        .contentShape(Rectangle())
        // 탭 시 디테일로 이동
        .onTapGesture { onTap() }
        // 스와이프 삭제(커스텀 색상)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button {
                onDelete()
            } label: {
                Text("삭제")
                    .font(.system(size: 16, weight: .semibold))
            }
            .tint(Color(Constants.Colors.redColor)) // 삭제 버튼 배경색 커스터마이징
        }
    }
}
