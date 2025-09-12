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
struct ScheduleVotingResultView: View {
    // 외부에서 조율일정(PendingSchedule) 인스턴스를 받아와야 함
    private let schedule: PendingSchedule
    @StateObject private var vm: PendingScheduleVotingVM

    // 선택된 날짜 (칩을 누르면 해당 날짜의 24시간 리스트를 바로 아래에 표시)
    @State private var selected: Date?
    // 한국어: 투표 시간 선택 풀스크린 시트를 제어
    @State private var isPresentingVotePicker = false

    // 한국어: 이니셜라이저에서 schedule을 주입받고, ViewModel을 생성
    init(schedule: PendingSchedule) {
        self.schedule = schedule
        _vm = StateObject(wrappedValue: PendingScheduleVotingVM(schedule: schedule))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 상단 제목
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
                                // 한국어: 칩을 누르면 선택만 하고, 아래에 바로 24시간 리스트를 표시
                                selected = date
                            }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }

            // MARK: - 선택된 날짜의 24시간 리스트를 인라인으로 표시
            if let selected {
                // 리스트는 화면을 가득 채우고, 버튼은 우측 하단에 플로팅(오버레이)으로 표시
                ZStack(alignment: .bottomTrailing) {
                    InlineTimeList(date: selected)
                        .id(selected) // 날짜가 바뀔 때 인스턴스를 재생성하여 스크롤/상태를 초기화
                        .padding(.top, 4)
                        .frame(maxHeight: .infinity, alignment: .top) // 여백 없이 하단까지 꽉 채우기

                    FloatingVoteButton {
                        // 선택한 일정에 대한 ScheduleVotingView를 풀스크린 모달로 표시
                        isPresentingVotePicker = true
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 16) // 안전 영역 여백
                }
                .frame(maxHeight: .infinity) // 부모가 허용하는 범위에서 최대 확장
            }

            Spacer(minLength: 0)
        }
        .onAppear {
            // 한국어: 최초 진입 시 첫 날짜를 자동 선택하여 24시간 리스트를 바로 보여줌
            if selected == nil { selected = vm.dates.first }
        }
        .onChange(of: vm.dates) { _, newValue in
            // 한국어: 날짜 목록이 갱신되면 첫 날짜로 선택 동기화
            if let first = newValue.first { selected = first }
        }
        .sheet(isPresented: $isPresentingVotePicker) {
            // 선택한 일정에 대한 하프 모달(시트) 표시
            NavigationStack {
                // 네비게이션 스택으로 감싸 툴바(확인 버튼)와 타이틀 노출
                ScheduleVotingView(schedule: schedule)
                    .navigationTitle("투표")
                    .navigationBarTitleDisplayMode(.inline)
            }
            // 시트 높이: 중간/큰 두 단계 제공(기본은 중간)
            .presentationDetents([.large])
            .presentationDragIndicator(.visible) // 드래그 인디케이터 노출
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

// MARK: - 인라인 24시간 리스트 (모달 없이 바로 표시)
private struct InlineTimeList: View {
    let date: Date

    var body: some View {
        // Identity reset은 부모에서 .id(date)로 처리하므로 이곳에서는 별도 id 불필요
        VStack(spacing: 0) {
            Divider()

            ScrollViewReader { proxy in
                // 24시간 리스트 (더미)
                ScrollView(showsIndicators: true) {
                    LazyVStack(spacing: 10) {
                        ForEach(0..<24, id: \.self) { h in
                            VStack(spacing: 0) {
                                // 한국어: 상단 라벨 + 디바이더를 한 줄로 구성하여, 시간 텍스트와 선의 y축을 일치시킴
                                HStack(spacing: 8) {
                                    Text(InlineTimeList.hourLabel(for: h, on: date))
                                        .font(.callout)
                                        .foregroundStyle(.secondary)
                                        .frame(width: 64, alignment: .leading)
                                        .alignmentGuide(.firstTextBaseline) { d in d[.firstTextBaseline] }

                                    // 라벨 오른쪽부터 이어지는 얇은 선 (시작 기준선과 정렬)
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundStyle(Color.secondary.opacity(0.25))
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)

                                // 한국어: 시간 블록(컨텐츠 영역). 필요 시 가용도/선택 UI가 들어갈 자리
                                HStack {
                                    Spacer(minLength: 64) // 라벨 영역 시각적 여백과 수평 정렬 유지
                                }
                                .padding(.horizontal, 16)
                                .padding(.bottom, 8)
                            }
                            .id("hour_\(h)")
                        }
                    }
                    .padding(.vertical, 12)
                }
                .frame(maxHeight: .infinity) // 스크롤뷰가 남는 공간을 채우도록
                .onAppear {
                    // 한국어: 오늘이면 현재 시간 근처로 스크롤
                    if Calendar.current.isDateInToday(date) {
                        let hr = Calendar.current.component(.hour, from: Date())
                        withAnimation(nil) { proxy.scrollTo("hour_\(max(0, min(23, hr-1)))", anchor: .top) }
                    }
                }
                .onChange(of: date) { _, newDate in
                    // 날짜가 변경될 때 스크롤 위치를 적절히 갱신
                    if Calendar.current.isDateInToday(newDate) {
                        // 오늘이면 현재 시간 근처로 이동
                        let hr = Calendar.current.component(.hour, from: Date())
                        withAnimation(nil) {
                            proxy.scrollTo("hour_\(max(0, min(23, hr-1)))", anchor: .top)
                        }
                    } else {
                        // 오늘이 아니면 리스트 맨 위로 이동
                        withAnimation(nil) {
                            proxy.scrollTo("hour_0", anchor: .top)
                        }
                    }
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top) // 컨테이너도 가능한 크게
    }

    // 한국어: "오전/오후 h시" 형태 라벨 생성 헬퍼
    fileprivate static let hourFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "a h시"
        return f
    }()

    fileprivate static func hourLabel(for hour: Int, on baseDate: Date) -> String {
        let cal = Calendar.current
        let date = cal.date(bySettingHour: hour, minute: 0, second: 0, of: baseDate) ?? baseDate
        return hourFormatter.string(from: date)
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

// MARK: - 투표 시간 선택 뷰 (일간 타임라인 + 슬롯 선택)
private struct VoteTimePickerView: View {
    let date: Date

    // 레이아웃 상수
    private let hourHeight: CGFloat = 60          // 1시간 높이
    private let labelWidth: CGFloat = 64          // 좌측 라벨 폭
    private let hPadding: CGFloat = 16            // 좌우 패딩
    private let segmentsPerHour: Int = 4          // 15분 단위로 4칸

    // 한국어: 선택된 슬롯(0..<(24*segmentsPerHour)) 저장
    @State private var selectedSlots: Set<Int> = []

    // 현재 시간 표시 여부
    private var isToday: Bool { Calendar.current.isDateInToday(date) }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: true) {
                    LazyVStack(spacing: 0) {
                        ForEach(0..<24, id: \.self) { h in
                            HourRow(hour: h,
                                    baseDate: date,
                                    hourHeight: hourHeight,
                                    labelWidth: labelWidth,
                                    hPadding: hPadding,
                                    segmentsPerHour: segmentsPerHour,
                                    selectedSlots: $selectedSlots)
                                .id("hour_\(h)")
                        }
                    }
                }
                .onAppear {
                    // 한국어: 오늘이면 현재 시간 근처로 스크롤
                    if isToday {
                        let hr = Calendar.current.component(.hour, from: Date())
                        withAnimation(nil) { proxy.scrollTo("hour_\(max(0, min(23, hr-1)))", anchor: .top) }
                    }
                }
            }

            // 플로팅 완료 버튼
            CompleteVoteButton {
                // 한국어: 선택된 슬롯을 저장/전달하는 로직 연결 위치
                // 현재는 닫기만 수행
                dismiss()
            }
            .padding(.trailing, 20)
            .padding(.bottom, 20)
        }
        .ignoresSafeArea(edges: .bottom)
        .background(Color(UIColor.systemBackground))
        .toolbar(.hidden, for: .navigationBar)
    }

    // 한국어: 뷰 디스미스
    @Environment(\ .dismiss) private var dismiss
}

// 시간 1시간 블록(좌 라벨 + 슬롯 영역 + 보조선)
private struct HourRow: View {
    let hour: Int
    let baseDate: Date
    let hourHeight: CGFloat
    let labelWidth: CGFloat
    let hPadding: CGFloat
    let segmentsPerHour: Int
    @Binding var selectedSlots: Set<Int>

    private var slotHeight: CGFloat { hourHeight / CGFloat(segmentsPerHour) }

    var body: some View {
        VStack(spacing: 0) {
            // 라벨 + 상단 기준선
            HStack(spacing: 8) {
                Text(InlineTimeList.hourLabel(for: hour, on: baseDate))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(width: labelWidth, alignment: .leading)

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.secondary.opacity(0.25))
            }
            .padding(.horizontal, hPadding)

            // 슬롯 영역 (세로 스택, spacing 0으로 연결)
            ZStack(alignment: .topLeading) {
                // 보조선: 각 슬롯 경계에 얇은 선 (점선 느낌)
                VStack(spacing: 0) {
                    ForEach(0..<segmentsPerHour+1, id: \.self) { idx in
                        Rectangle()
                            .fill(Color.secondary.opacity(idx == 0 ? 0.08 : 0.16))
                            .frame(height: 1)
                            .frame(maxWidth: .infinity)
                            .opacity(idx == 0 ? 1 : 1)
                            .offset(x: hPadding + labelWidth + 8) // 라벨 다음부터
                        Spacer().frame(height: idx == segmentsPerHour ? 0 : slotHeight - 1)
                    }
                }

                // 터치 가능한 슬롯들 (연속 선택 시 둥근 박스가 이어져 보이도록 spacing 0)
                VStack(spacing: 0) {
                    ForEach(0..<segmentsPerHour, id: \.self) { s in
                        let globalIndex = hour * segmentsPerHour + s

                        // 선택 배경
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(selectedSlots.contains(globalIndex) ? Color.gray.opacity(0.35) : Color.clear)
                            .frame(height: slotHeight)
                            .contentShape(Rectangle()) // 탭 영역 크게
                            .onTapGesture {
                                // 한국어: 한 칸당 한 번 터치로 토글
                                if selectedSlots.contains(globalIndex) {
                                    selectedSlots.remove(globalIndex)
                                } else {
                                    selectedSlots.insert(globalIndex)
                                }
                            }
                    }
                }
                .padding(.horizontal, hPadding)
                .padding(.leading, labelWidth + 8) // 라벨 영역 비우기
            }
            .frame(height: hourHeight)
        }
    }
}

// 완료하기 플로팅 버튼 (투표하기와 동일 톤)
private struct CompleteVoteButton: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill").imageScale(.large)
                Text("완료하기").font(.headline).fontWeight(.semibold)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.accentColor.opacity(0.95)))
            .foregroundStyle(Color(UIColor.systemBackground))
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
            .shadow(color: .black.opacity(0.08), radius: 2, x: 0, y: 1)
        }
        .accessibilityLabel("완료하기")
        .accessibilityAddTraits(.isButton)
    }
}
