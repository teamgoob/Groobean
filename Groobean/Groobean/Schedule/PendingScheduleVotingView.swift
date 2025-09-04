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

    // 선택된 날짜 (칩을 누르면 해당 날짜의 24시간 리스트를 바로 아래에 표시)
    @State private var selected: Date?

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
                        .padding(.top, 4)
                        .frame(maxHeight: .infinity, alignment: .top) // 여백 없이 하단까지 꽉 채우기

                    FloatingVoteButton {
                        // TODO: 투표 확정 액션 연결 (선택된 날짜/시간 바인딩 후 네트워크/저장 처리)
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
        VStack(spacing: 0) {
            Divider()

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
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.green.opacity(0.18))
                                    .frame(height: 40)
                                    .overlay(
                                        HStack {
                                            Text("가용 +3")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.primary)
                                                .frame(maxHeight: .infinity) // 부모 높이(40)에 맞게 늘어나도록

                                            Spacer()
                                        }
                                        .padding(.horizontal, 12)
                                    )
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 8)
                        }
                    }
                }
                .padding(.vertical, 12)
            }
            .frame(maxHeight: .infinity) // 스크롤뷰가 남는 공간을 채우도록
        }
        .frame(maxHeight: .infinity, alignment: .top) // 컨테이너도 가능한 크게
    }

    // 한국어: "오전/오후 h시" 형태 라벨 생성 헬퍼
    private static let hourFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "a h시"
        return f
    }()

    private static func hourLabel(for hour: Int, on baseDate: Date) -> String {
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
