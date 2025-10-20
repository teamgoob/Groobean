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
    // 한국어: 투표 시간 선택 풀스크린 시트를 제어
    @State private var isPresentingVotePicker = false
    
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
                        voteTapped: { isPresentingVotePicker = true }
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
            .customBackButton(title: "조율 중인 일정", color: Constants.Colors.primaryColor)
            //스와이프-뒤로 제스처 활성화
            .background(EnableSwipeBack())
            .toolbarBackground(
                Color(Constants.Colors.tintColor)
            )
            .toolbarBackground(.visible, for: .navigationBar)
//            .hideFloatingTabBar(forNow: false , forNext: true)
            //탭바 숨김
            .hideFloatingTabBarStacked()

        }
    }

// MARK: - 분리된 타임리스트 섹션(타입체커 부하 감소)
private struct TimeListSection: View {
    let date: Date
    let counts: [TimeSlot: Int]
    let mySel: Set<TimeSlot>
    let voters: [TimeSlot: [String]]
    let voteTapped: () -> Void
    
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
                // 한국어: 확인 버튼 탭 시 처리 (분기/await를 함수처럼 나눠 타입체커 부담 경감)
                _ = Task {
                    guard let day = selected else { return }
                    let dayKey = Calendar.current.startOfDay(for: day)

                    //API가 Set<TimeSlot>을 기대하므로 변환 없이 그대로 전달
                    await vm.saveMyVotes(for: schedule, date: dayKey, slots: slots)

                    // 내 투표 직후: 낙관적 갱신으로 즉시 내 아바타 반영 + 한 번 더 서버에서 최신화
                    await vm.applyOptimisticMyAvatar(for: dayKey, slots: slots)
                    await vm.reloadVotersBySlot(for: dayKey)

                    // 그룹별로 집계/리스트를 갱신하기 위해 groupId를 함께 전달
                    NotificationCenter.default.post(
                        name: .didSubmitVotes,
                        object: nil,
                        userInfo: [
                            "scheduleId": schedule.documentId,
                            "groupId": AuthManager.shared.currentUserData?.selectedGroupId ?? "" // 그룹 식별자도 함께 전송
                        ]
                    )

                    // 3) 집계 재조회
                    await vm.loadAggregates(for: schedule)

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

// MARK: - 플로팅 "투표하기" 버튼
struct FloatingVoteButton: View {
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Spacer()
                Text("투표하기")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 24)
            .background(
                // 한국어: 둥근 사각형 배경 + 그림자(플로팅 느낌)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(Constants.Colors.tintColor))
            )
            .foregroundColor(Constants.Colors.primaryColor)
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
            .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
        }
        .padding()

        // 접근성: 명확한 힌트 제공
        .accessibilityLabel("투표하기")
        .accessibilityAddTraits(.isButton)
    }
}
