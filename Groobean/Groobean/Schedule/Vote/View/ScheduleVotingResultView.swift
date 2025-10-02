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
    private let schedule: PendingSchedule
    @StateObject private var vm: ScheduleVotingResultViewModel
    
    // 선택된 날짜 (칩을 누르면 해당 날짜의 24시간 리스트를 바로 아래에 표시)
    @State private var selected: Date?
    // 한국어: 투표 시간 선택 풀스크린 시트를 제어
    @State private var isPresentingVotePicker = false
    
    // 한국어: 이니셜라이저에서 schedule을 주입받고, ViewModel을 생성
    init(schedule: PendingSchedule) {
        self.schedule = schedule
        _vm = StateObject(wrappedValue: ScheduleVotingResultViewModel(schedule: schedule))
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
                    // 리스트는 화면을 가득 채우고, 버튼은 하단 중앙에 플로팅(오버레이)으로 표시
                    ZStack(alignment: .bottom) {
                        // 선택된 날짜의 집계 맵과, 내가 선택한 슬롯(mySelectionsByDate)을 함께 내려줌
                        InlineTimeList(
                            date: selected,
                            counts: vm.voteCountsByDate[selected] ?? [:],
                            mySelection: vm.mySelectionsByDate[selected] ?? []
                        ) // 날짜가 바뀔 때 인스턴스를 재생성하여 스크롤/상태를 초기화
                        .id(selected)     // ← 추가
                        .padding(.top, 4)
                        .frame(maxHeight: .infinity, alignment: .top) // 여백 없이 하단까지 꽉 채우기

                        Button("투표하기") {
                            // 시트 표시: 선택한 일정에 대한 투표 화면으로 이동
                            isPresentingVotePicker = true
                        }
                        .floatingCapsuleStyle()
                        .padding()
                        .accessibilityLabel("투표하기")
                        .accessibilityAddTraits(.isButton)
                        
                    }
                    .frame(maxHeight: .infinity) // 부모가 허용하는 범위에서 최대 확장
                }
                
                Spacer(minLength: 0)
            }
            .onAppear {
                // 한국어: 최초 진입 시 첫 날짜를 자동 선택하여 24시간 리스트를 바로 보여줌
                if selected == nil { selected = vm.dates.first }
                Task { await vm.loadAggregates(for: schedule) }   // ← 집계 초기 로드
            }
            .onChange(of: vm.dates) { _, newValue in
                // 한국어: 날짜 목록이 갱신되면 첫 날짜로 선택 동기화
                if let first = newValue.first { selected = first }
            }
            .sheet(isPresented: $isPresentingVotePicker) {
                // 선택한 일정에 대한 하프 모달(시트) 표시
                NavigationStack {
                    // 네비게이션 스택으로 감싸 툴바(확인 버튼)와 타이틀 노출
                    ScheduleVotingView(schedule: schedule, selectedDate: selected,onConfirm: { slots in
                        Task {
                            guard let day = selected else { return }
                            let dayKey = Calendar.current.startOfDay(for: day)
                            
                            
                            // 1) 저장 + 로컬 하이라이트 반영 (VM에 집중)
                            await vm.saveMyVotes(for: schedule, date: dayKey, slots: slots)
                            
                            // 2) 집계 재조회
                            await vm.loadAggregates(for: schedule)
                            
                            // 3) 시트 닫기
                            await MainActor.run { isPresentingVotePicker = false }
                        }
                        // 시트 닫기
                        isPresentingVotePicker = false
                        Task { await vm.loadAggregates(for: schedule) }   // ← 내 투표 반영된 최신 집계 재조회
                    })
                    .navigationTitle("투표")
                    .navigationBarTitleDisplayMode(.inline)
                }
                // 시트 높이: 중간/큰 두 단계 제공(기본은 중간)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible) // 드래그 인디케이터 노출
            }
            .toolbar(.hidden, for: .tabBar)
            .customBackButton(title: "조율일정", color: Constants.Colors.primaryColor)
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
