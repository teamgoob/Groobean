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
    
    // 네비게이션 루트 복귀를 위한 경로 상태 (NavigationStack과 연동)
    @State private var path = NavigationPath()

    @State private var isShowingDetailView = false
    
    // 디테일 화면 전환용 상태 (체브론 제거를 위해 수동 네비게이션)
    @State private var selectedScheduleForPush: PendingScheduleModel? = nil
    // 확정 일정 디테일 전환용 상태 (확정은 모델이 다름)
    @State private var selectedConfirmedForPush: ConfirmedScheduleModel? = nil
    
    // 탭 선택값에 따른 필터링 결과 (타입 추론 안정화를 위해 간단한 표현으로 유지)
    private var filteredSchedules: [PendingScheduleModel] {
        listVM.pendingSchedules.filter { $0.tabRaw == listVM.selectedTab }
    }
    
    private func handleDeleteConfirmed(_ indexSet: IndexSet) {
        let snapshot = confirmedVM.confirmedSchedules
        let targets: [ConfirmedScheduleModel] = indexSet.compactMap { idx in
            guard snapshot.indices.contains(idx) else { return nil }
            return snapshot[idx]
        }
        Task {
            for item in targets {
                // 삭제 책임을 파사드로 위임 (ViewModel에서 직접 Firestore 접근 금지)
                await ScheduleFacade.shared.delete(
                    groupId: currentGroupId,
                    documentId: item.documentId,
                    in: ScheduleFacade.ScheduleCollection.confirmed
                )
            }
        }
    }
    
    private func onPendingDeleteRow(_ item: PendingScheduleModel) {
        let gid = self.currentGroupId   // 캡처 단순화
        Task { await self.listVM.deleteOne(item, groupId: gid) }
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
                    AnyView(PendingScheduleDetailScreen(schedule: s))
                } else {
                    AnyView(EmptyView())
                }
            }
        }
    }
    
    var body: some View {
        
        NavigationStack(path: $path) {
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
                ConfirmedScheduleListView(
                    items: confirmedVM.confirmedSchedules,
                    refreshTick: refreshTick,
                    onTap: { item in
                        // 확정 일정 선택 → 확정 디테일로 이동
                        selectedConfirmedForPush = item
                        isShowingDetailView = true
                    },
                    onDeleteRow: { item in
                        // 스와이프 삭제 액션 → 확정 일정 삭제
                        Task {
                            // 삭제 책임을 파사드로 위임 (확정 일정 삭제)
                            await ScheduleFacade.shared.delete(
                                groupId: currentGroupId,
                                documentId: item.documentId,
                                in: ScheduleFacade.ScheduleCollection.confirmed
                            )
                        }
                    },
                    onDeleteIndices: { indexSet in
                        // 편집 모드 다중 삭제
                        handleDeleteConfirmed(indexSet)
                    }
                )
                
            } else {

                // 조율 탭: 기존 펜딩 리스트 (PendingScheduleModel만 렌더링)
                PendingScheduleListView(
                    items: filteredSchedules,
                    refreshTick: refreshTick,
                    onTap: { item in
                        // 조율 일정 선택 → 상세로 이동
                        selectedScheduleForPush = item
                        isShowingDetailView = true
                    },
                    onDeleteRow: onPendingDeleteRow
                )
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
                    await listVM.confirmPendingSchedule(with: payload) // 비동기 이동 수행
                    listVM.switchToConfirmedTab()                      // 동기 전환 (selectedTab만 변경)
                    refreshTick &+= 1                                  // 리스트 강제 갱신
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
            // 확정 완료 후 루트 리스트로 복귀 (ConfirmScheduleView → 노티 수신)
            .onReceive(NotificationCenter.default.publisher(for: .popToMainList)) { _ in
                // 네비게이션 스택을 루트로 복원
                path.removeAll()
                // 필요 시 기본 탭으로 전환 (확정 탭 예시)
                // listVM.selectedTab = .confirmed
            }
        }
    }
}
