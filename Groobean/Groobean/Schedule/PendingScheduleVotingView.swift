//
//  PendingScheduleVotingView.swift
//  Groobean
//
//  Created by kaeun on 8/29/25.
//

import SwiftUI

// MARK: - ViewModel (MVVM)
final class PendingScheduleVotingVM: ObservableObject {
    // 표시할 날짜들 (하루 단위로 정규화 + 중복 제거 + 오름차순)
    @Published var dates: [Date] = []

    init(schedule: PendingSchedule) {
        // 한국어: 시/분이 다른 동일 날짜가 여러 개 들어올 수 있어 '하루' 기준으로 통합
        let cal = Calendar.current
        let normalized = schedule.expectedDates.map { cal.startOfDay(for: $0) }
        let unique = Array(Set(normalized))
        self.dates = unique.sorted()
    }
}

// MARK: - View
struct PendingScheduleVotingView: View {
    // 외부에서 조율일정(PendingSchedule) 인스턴스를 받아와야 함
    private let schedule: PendingSchedule
    @StateObject private var vm: PendingScheduleVotingVM

    // 패널 표시/오프셋/칩 영역 하단 Y 좌표
    @State private var isPanelPresented: Bool = false
    @State private var panelDragOffset: CGFloat = 0 // 드래그 중 임시 오프셋(+는 아래로)
    @State private var chipsBottomY: CGFloat = 0 // 뷰 좌표계에서 칩 영역의 하단

    // 선택 상태(선택 UI가 필요 없다면 제거 가능)
    @State private var selected: Date?
    
    // 최초 진입 시 자동 오픈 여부 (칩을 누르지 않아도 첫 날짜 패널 열기)
    @State private var shouldAutoOpenFirstDate: Bool = true

    // 한국어: 이니셜라이저에서 schedule을 주입받고, ViewModel을 생성
    init(schedule: PendingSchedule) {
        self.schedule = schedule
        _vm = StateObject(wrappedValue: PendingScheduleVotingVM(schedule: schedule))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                // 메인 콘텐츠
                VStack(alignment: .leading, spacing: 0) {
                    // 상단 제목 (필요시 제거)
                    Text(schedule.title)
                        .font(.title3.weight(.semibold))
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    // MARK: - 예정일자 가로 스크롤 (요일 + 월.일)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(vm.dates, id: \.self) { date in
                                DateChip(date: date, isSelected: selected == date)
                                    .onTapGesture {
                                        // 날짜 선택 & 패널 오픈
                                        selected = date
                                        withAnimation(.interactiveSpring(response: 0.35, dampingFraction: 0.9)) {
                                            isPanelPresented = true
                                            panelDragOffset = 0
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        // 칩 영역의 하단 Y 좌표 측정
                        .background(
                            GeometryReader { chipGeo in
                                Color.clear
                                    .onAppear {
                                        chipsBottomY = chipGeo.frame(in: .named("VotingViewCS")).maxY
                                    }
                                    .onChange(of: chipGeo.size) { _, _ in
                                        chipsBottomY = chipGeo.frame(in: .named("VotingViewCS")).maxY
                                    }
                            }
                        )
                    }

                    Spacer(minLength: 0)
                }
                .coordinateSpace(name: "VotingViewCS")

                // 커스텀 바텀 패널 (오버레이)
                if let selected {
                    BottomTimePanel(
                        date: selected,
                        availableHeight: max(0, geo.size.height - chipsBottomY)
                    )
                    .offset(y: (isPanelPresented ? chipsBottomY : geo.size.height) + panelDragOffset)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                // 아래로 끄는 동안만 오프셋 증가
                                panelDragOffset = max(0, value.translation.height)
                            }
                            .onEnded { value in
                                let velocity = value.predictedEndTranslation.height
                                let shouldClose = value.translation.height > 120 || velocity > 240
                                withAnimation(.interactiveSpring(response: 0.3, dampingFraction: 0.85)) {
                                    if shouldClose {
                                        isPanelPresented = false
                                    }
                                    panelDragOffset = 0
                                }
                            }
                    )
                    .transition(.move(edge: .bottom))
                }
                // 플로팅 "투표하기" 버튼 (모달이 떠 있을 때만 표시)
                if isPanelPresented {
                    FloatingVoteButton {
                        // TODO: 투표 확정 액션 연결 (선택된 날짜/시간 바인딩 후 네트워크/저장 처리)
                    }
                    // 하단 안전영역을 고려하여 여백 추가
                    .padding(.trailing, 20)
                    .padding(.bottom, max(geo.safeAreaInsets.bottom, 16) + 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .zIndex(3) // 패널 위로
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // 한국어: 최초 진입 시 첫 날짜를 선택하고, 칩 측정이 끝나면 자동으로 패널을 열도록 플래그 설정
            if selected == nil { selected = vm.dates.first }
            shouldAutoOpenFirstDate = true
        }
        .onChange(of: chipsBottomY) { _, _ in
            // 한국어: 칩 위치 계산 완료 후 자동 오픈 (뒤 화면 말림 없이 패널만 위로)
            guard shouldAutoOpenFirstDate, !vm.dates.isEmpty else { return }
            withAnimation(.interactiveSpring(response: 0.35, dampingFraction: 0.9)) {
                isPanelPresented = true
                panelDragOffset = 0
            }
            shouldAutoOpenFirstDate = false
        }
        .onChange(of: vm.dates) { _, newValue in
            // 한국어: 날짜 목록이 바뀌면 첫 날짜로 선택 갱신 및 자동 오픈 준비
            if let first = newValue.first { selected = first }
            shouldAutoOpenFirstDate = true
        }
    }
}

// MARK: - 날짜 칩 (요일 + 월.일)
private struct DateChip: View {
    let date: Date
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            // 한국어: 요일 (예: 수, 목)
            Text(date.weekdayKOR)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? Color.primary : .secondary)

            // 한국어: 월.일 (예: 08.29)
            Text(date.MMdd)
                .font(.system(size: 18, weight: .semibold))
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.primary.opacity(0.12) : Color.clear)
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.primary : Color.secondary.opacity(0.6), lineWidth: 1.5)
                )
        }
    }
}

// MARK: - Date 포맷 확장
private extension Date {
    // 한국어 요일 (수, 목 등)
    var weekdayKOR: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "E" // 요일 축약
        return f.string(from: self)
    }

    // 08.29 형식
    var MMdd: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "MM.dd"
        return f.string(from: self)
    }
}

// MARK: - 하단 시간 패널(커스텀 모달 오버레이)
private struct BottomTimePanel: View {
    let date: Date
    let availableHeight: CGFloat // chipsBottomY 이후부터 바닥까지 높이

    var body: some View {
        VStack(spacing: 0) {
            // 드래그 핸들
            Capsule()
                .fill(Color.secondary.opacity(0.35))
                .frame(width: 44, height: 5)
                .padding(.top, 8)
                .padding(.bottom, 8)

            // 제목
            Text("\(date.MMdd) 시간 선택")
                .font(.headline)
                .padding(.bottom, 8)

            Divider()

            // 24시간 리스트 (더미)
            ScrollView(showsIndicators: true) {
                LazyVStack(spacing: 10) {
                    ForEach(0..<24, id: \.self) { h in
                        HStack {
                            Text(String(format: "%02d:00", h))
                                .font(.callout)
                                .foregroundStyle(.secondary)
                                .frame(width: 64, alignment: .leading)
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green.opacity(0.2))
                                .frame(height: 40)
                                .overlay(
                                    HStack {
                                        Text("가용 +3")
                                            .font(.subheadline.weight(.semibold))
                                        Spacer()
                                    }
                                    .padding(.horizontal, 12)
                                )
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: availableHeight) // 칩 바로 아래까지 채우기
        .background(
            // 뒤화면이 말려들어가는 효과 방지: 단순 불투명(또는 반투명) 배경만 사용
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(UIColor.systemBackground))
        )
    }
}

// MARK: - 플로팅 "투표하기" 버튼
private struct FloatingVoteButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .imageScale(.large)
                Text("투표하기")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .background(
                // 한국어: 둥근 사각형 배경 + 그림자(플로팅 느낌)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.accentColor.opacity(0.95))
            )
            .foregroundStyle(Color(UIColor.systemBackground))
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
            .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
        }
        // 접근성: 명확한 힌트 제공
        .accessibilityLabel("투표하기")
        .accessibilityAddTraits(.isButton)
    }
}
