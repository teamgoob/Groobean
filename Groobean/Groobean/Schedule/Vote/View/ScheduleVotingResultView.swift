//
//  PendingScheduleVotingView.swift
//  Groobean
//
//  Created by kaeun on 8/29/25.
//

import SwiftUI

// MARK: - View
struct ScheduleVotingResultView: View {
    // 외부에서 조율일정(PendingSchedule) 인스턴스를 받아와야 함
    private let schedule: PendingScheduleModel
    @StateObject private var vm: ScheduleVotingResultViewModel
    
    // 선택된 날짜 (칩을 누르면 해당 날짜의 24시간 리스트를 바로 아래에 표시)
    @State private var selected: Date?
    // 투표 시간 선택 풀스크린 시트를 제어
    @State private var isPresentingVotePicker = false
    // 투표 기간 종료 알림 노출 상태
    @State private var showVoteClosedAlert: Bool = false
    
    // 한국어: 이니셜라이저에서 schedule을 주입받고, ViewModel을 생성
    init(schedule: PendingScheduleModel) {
        self.schedule = schedule
        // 선택된 그룹 ID를 ViewModel에 주입하여 그룹별 경로(/groups/{groupId}/…)로 접근
        _vm = StateObject(wrappedValue: ScheduleVotingResultViewModel(
            schedule: schedule,
            groupId: AuthManager.shared.currentUserData?.selectedGroupId ?? ""   // 빈 값일 경우 상위에서 진입 차단 권장
        ))
    }
    
    var body: some View {
        
        
        VStack(spacing: 0) {
            // MARK: - 헤더(제목 + 날짜 칩) 영역만 색상 적용
            VStack(alignment: .leading, spacing: 0) {
                // 상단 제목
                Text(schedule.title)
                    .font(.title3.weight(.semibold))
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .foregroundColor(Constants.Colors.primaryColor)
                
                // MARK: - 예정일자 가로 스크롤 (요일 + 월.일)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(vm.dates, id: \.self) { date in
                            DateChip(date: date, isSelected: selected == date)
                                .onTapGesture {
                                    //칩을 누르면 선택만 하고, 아래에 바로 24시간 리스트를 표시
                                    selected = date
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
            .background(
                Color(Constants.Colors.tintColor)
                    .ignoresSafeArea(edges: .top)
            )

                
                // MARK: - 선택된 날짜의 24시간 리스트를 인라인으로 표시
                if let selected {
                    // 타입 명시로 타입체커 부담 완화
                    let counts: [TimeSlot: Int] = vm.voteCountsByDate[selected] ?? [:]
                    let mySel: Set<TimeSlot> = vm.mySelectionsByDate[selected] ?? []
                    let voters: [TimeSlot: [String]] = vm.votersBySlot(for: selected)
                    
                    TimeListSection(
                        date: selected,
                        counts: counts,
                        mySel: mySel,
                        voters: voters,
                        voteTapped: {
                            // 오늘과 마감일을 "날짜"로만 비교 (같은 날이면 투표 가능)
                            let cal = Calendar.current
                            let today = cal.startOfDay(for: Date())
                            let endDay = cal.startOfDay(for: schedule.voteEndDate)
                            let startDay = cal.startOfDay(for: schedule.voteStartDate)
                            
                            // 투표 기간 외에는 시트로 가지 않고 알림을 표시
                            if today < startDay || today > endDay {
                                showVoteClosedAlert = true
                            } else {
                                // 시트 오픈 전에 뷰모델에 식별자(gid/sid) 주입
                                let gid = AuthManager.shared.currentUserData?.selectedGroupId
                                    ?? GroupManager.shared.currentGroupData?.id
                                vm.setGroupIdIfNeeded(gid)
                                vm.setScheduleIdIfNeeded(schedule.documentId)

                                isPresentingVotePicker = true
                            }
                        }
                    )
                    .frame(maxHeight: .infinity)
                }
                
                Spacer(minLength: 0)
            }
            .onAppear {
                // 최초 진입 시 첫 날짜를 자동 선택하여 24시간 리스트를 바로 보여줌
                if selected == nil { selected = vm.dates.first }
            }
            // 선택된 날짜가 정해지면 해당 날짜만 증분 로딩 + 실시간 리스너 시작
            .task {
                if let day = selected {
                    await vm.ensureData(for: day)          // 최초 증분 로딩
                    await vm.reloadVotersBySlot(for: day)  // 아바타 최신화(1회 fetch)
                }
            }
            // 날짜가 바뀔 때: 기존 리스너 전체 해제 → 새 날짜만 증분 로딩 + 리스너 시작
            .onChange(of: selected) { oldValue, newValue in
                if let day = newValue {
                    Task {
                        await vm.ensureData(for: day)
                        await vm.reloadVotersBySlot(for: day)
                    }
                }
            }
            .onChange(of: vm.dates) { oldValue, newValue in
                // 날짜 목록이 갱신되면 첫 날짜로 선택 동기화
                if let first = newValue.first { selected = first }
            }
            .sheet(isPresented: $isPresentingVotePicker) {
                VoteSheet(
                    schedule: schedule,
                    selected: selected,
                    vm: vm,
                    isPresenting: $isPresentingVotePicker
                )
            }
            .toolbar(.hidden, for: .tabBar)
            .toolbarBackground(
                Color(Constants.Colors.tintColor)
            )
            .toolbarBackground(.visible, for: .navigationBar)
            .customBackButton(title: "조율 중인 일정", color: Constants.Colors.primaryColor, hideTabBar: true)
            .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: false) // 진입 시 숨김, 뒤로가도 복원책임 없음
        //스와이프-뒤로 제스처 활성화
            .background(EnableSwipeBack())
            .alert("투표할 수 없습니다", isPresented: $showVoteClosedAlert) {
                Button("확인") {}
            } message: {
                Text("투표 기간이 아닙니다.")
            }

        }
    }

// MARK: - 분리된 타임리스트 섹션(타입체커 부하 감소)
private struct TimeListSection: View {
    let date: Date
    let counts: [TimeSlot: Int]
    let mySel: Set<TimeSlot>
    let voters: [TimeSlot: [String]]
    let voteTapped: () -> Void
    
    // 선택된 날짜의 전체 투표 수(슬롯별 투표자 수의 합계)를 계산
    private var totalVotes: Int {
        voters.values.reduce(0) { partialResult, urls in
            partialResult + urls.count
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {

            InlineTimeList(
                date: date,
                counts: counts,
                mySelection: mySel,
                votersBySlot: voters
            )
            .id(date)
            .padding(.top, 4)
            .frame(maxHeight: .infinity, alignment: .top)
          
            Button("투표하기", action: voteTapped)
                .floatingCapsuleStyle()
                .padding()
                .accessibilityLabel("투표하기")
                .accessibilityAddTraits(.isButton)
        }
    }
}

// MARK: - 투표 픽커 시트 (타입체커 부담 완화용으로 분리)
private struct VoteSheet: View {
    let schedule: PendingScheduleModel
    let selected: Date?
    @ObservedObject var vm: ScheduleVotingResultViewModel
    @Binding var isPresenting: Bool

    var body: some View {
        NavigationStack {
            ScheduleVotingView(
                schedule: schedule,
                selectedDate: selected
            ) { (slots: Set<TimeSlot>) in
                // 한국어: 확인 버튼 탭 시 처리 (동일 VM 인스턴스 사용 + 중복 알림 제거)
                Task {
                    // 선택된 날짜가 없으면 종료
                    guard let day = selected else { return }
                    let dayKey = Calendar.current.startOfDay(for: day)

                    // 1) 저장 (VM 내부에서 gid/sid 가드 + didSubmitVotes 알림 전송까지 처리)
                    await vm.saveMyVotes(for: dayKey, slots: slots)

                    // 2) 낙관적 아바타 반영 후 서버에서 최신화
                    await vm.applyOptimisticMyAvatar(for: dayKey, slots: slots)
                    await vm.reloadVotersBySlot(for: dayKey)

                    // 3) 집계 재조회 (같은 날짜 기준)
                    await vm.loadAggregates(for: dayKey)

                    // 4) 시트 닫기
                    await MainActor.run { isPresenting = false }
                }
            }
            .navigationTitle("투표")
            .navigationBarTitleDisplayMode(.inline)
        }
        // 한국어: 시트 크기/드래그 인디케이터 설정
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
