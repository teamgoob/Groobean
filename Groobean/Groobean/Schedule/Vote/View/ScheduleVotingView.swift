//
//  ScheduleVotingView.swift
//  Groobean
//
//  Created by kaeun on 9/5/25.
//

import SwiftUI


// MARK: - Model
struct TimeSlot: Hashable, Sendable {
    let hour: Int        // 0~23
    let quarter: Int     // 0..<(VoteSlotConfig.segmentsPerHour)  // ← 0..1 (30분 기준)
}
extension TimeSlot {
    // Dictionary → TimeSlot 변환
    static func fromDictionary(_ dict: [String: Any]) -> TimeSlot? {
        guard let hour = dict["hour"] as? Int,
              let quarter = dict["quarter"] as? Int else {
            return nil
        }
        return TimeSlot(hour: hour, quarter: quarter)
    }

    // TimeSlot → Dictionary 변환
    func toDictionary() -> [String: Any] {
        return [
            "hour": hour,
            "quarter": quarter
        ]
    }
}



// MARK: - Main View
struct ScheduleVotingView: View {
    @Environment(\.dismiss) private var dismiss   // 시트/모달 닫기
    @StateObject private var viewModel : ScheduleVotingViewModel
    
    // 드래그 멀티 선택 상태
    @State private var dragStart: TimeSlot? = nil       // 드래그 시작 슬롯
    @State private var dragLatest: TimeSlot? = nil      // 최근 갱신 슬롯
    @State private var isDragging: Bool = false         // 드래그 중 여부
    @State private var dragSelecting: Bool = true       // true면 선택, false면 해제 모드
    
    // 레이아웃 상수
    private let hourRowHeight: CGFloat = 100      // 1시간 높이
    private var quarterRowHeight: CGFloat { hourRowHeight / CGFloat(VoteSlotConfig.segmentsPerHour) } // 30분 높이
    private let timeRailWidth: CGFloat = 80      // 시간 텍스트 레일 폭
    private let gridColumnCount: Int = 1         // 일간 기준, 세로 그리드 1열(가로는 하루)
    // 화면 배율을 고려한 1픽셀 라인 두께(라이트/레티나 모두 픽셀 스냅)
    private let hourDividerHeight: CGFloat = 1 / UIScreen.main.scale
    
    // 외부에서 주입받아 사용할 데이터
    let schedule: PendingScheduleModel
    let selectedDate: Date?   // 선택 날짜를 넘기고 싶다면 사용, 아니면 삭제 가능
    
    // 선택 결과를 상위로 전달하기 위한 콜백
    let onConfirm: ((Set<TimeSlot>) -> Void)?
    
    // 명시적 이니셜라이저 (미사용 시 컴파일러가 "인자 없음"으로 간주)
    init(schedule: PendingScheduleModel, selectedDate: Date? = nil, onConfirm: ((Set<TimeSlot>) -> Void)? = nil) {
        self.schedule = schedule
        self.selectedDate = selectedDate
        self.onConfirm = onConfirm
        // 선택된 그룹 ID를 주입하여 그룹별 경로(/groups/{groupId}/…)로 접근
        _viewModel = StateObject(wrappedValue: ScheduleVotingViewModel(
            scheduleId: schedule.documentId ,
            groupId: AuthManager.shared.currentUserData?.selectedGroupId ?? "" // 비어있으면 상위에서 진입 차단 권장
        ))
    }
    
    
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            // MARK: - 스크롤 / 드래그 안내 텍스트
            Text("왼쪽은 스크롤, 오른쪽은 드래그로 시간을 선택하세요.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 8)
            HStack(spacing: 0) {
                // MARK: 왼쪽 시간 레일 (단일 ScrollView 내 VStack)
                leftTimeRail
                    .frame(width: timeRailWidth)
                    .background(Color(.systemBackground))
                    .zIndex(1)
                
                // MARK: 오른쪽 투표 그리드 (스크롤 제스처 무력화, 탭 및 드래그 페인팅만 가능)
                rightVotingGrid
                    .background(Color(.systemBackground))
            }
        }
        .overlay(alignment: .topTrailing) {
            // 전체 해제 버튼: 선택이 없으면 비활성(반투명)
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    viewModel.clearAll()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "xmark.circle")
                        .foregroundColor(Constants.Colors.primaryColor)
                    Text("전체 해제")
                        .font(.callout)
                        .fontWeight(.semibold)
                        .foregroundColor(Constants.Colors.primaryColor)
                    
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Constants.Colors.tintColor)
                )
                .opacity(viewModel.selected.isEmpty ? 0.8 : 1.0)
            }
            .buttonStyle(.plain)
            .disabled(viewModel.selected.isEmpty)
            .padding(.top, 50)
            .padding(.trailing, 12)
            .accessibilityLabel("전체 선택 해제")
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(selectedDate.map { DateFormatter.shortKOR.string(from: $0) } ?? "투표")
                    .font(.headline)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("확인") {
                    // 선택 결과 전달
                    onConfirm?(viewModel.selected)
                    // (권장) 저장은 상위에서 처리: 상위가 selectedDate를 캡처하고 있음
                    dismiss()
                }
                .foregroundColor(Constants.Colors.primaryColor)
            }
        }
        .toolbarBackground(Constants.Colors.tintColor, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)

        .task(id: selectedDate) {
            // 화면 최초 진입 및 날짜 변경 시 집계/내 선택 로드 → "n명" 배지 표시를 위해 필요
            let date = selectedDate ?? Date()
            await viewModel.loadAggregates(for: date)
            await viewModel.loadMyVotes(for: date)
        }

    }
    
    
}


// MARK: - Subviews
private extension ScheduleVotingView {
    // 왼쪽 시간 레일: 단일 ScrollView 내 VStack으로 변경
    var leftTimeRail: some View {
        VStack(spacing: 0) {
            ForEach(0..<24, id: \.self) { hour in
                ZStack(alignment: .topTrailing) {
                    // 오른쪽 격자와 동일한 위치에 시간 디바이더 라인 추가
                    Rectangle()
                        .frame(height: hourDividerHeight)
                        .foregroundStyle(Color.clear)
                        .padding(.leading, 0)
                    
                    // 시간 라벨: 디바이더 라인과 시각적으로 맞추기 위해 소폭 오프셋
                    Text(viewModel.labelForHour(hour))
                        .font(.callout)
                        .foregroundColor(.secondary)
                        .padding(.trailing, 8)
                        .padding(.top, -hourDividerHeight / 2)
                }
                .frame(height: hourRowHeight, alignment: .top)
            }
        }
        .padding(.trailing, 4)
    }
    
    // 오른쪽 투표 격자: 스크롤 오프셋 동기화 제거, 드래그 페인팅 및 탭 기능 유지
    var rightVotingGrid: some View {
        GeometryReader { geo in
            // 전체 콘텐츠 높이 (24시간)
            let contentHeight = CGFloat(viewModel.hours.count) * hourRowHeight
            
            ZStack(alignment: .topLeading) {
                // 격자 전체(스크롤은 부모 ScrollView가 담당)
                VStack(spacing: 0) {
                    ForEach(viewModel.hours, id: \.self) { hour in
                        VStack(spacing: 0) {
                            // 시간 디바이더 라인 (애플 캘린더 유사하게 시간선 강조) - hourDividerHeight 사용
                            Rectangle()
                                .frame(height: hourDividerHeight)
                                .foregroundColor(Color.secondary.opacity(0.3))
                                .padding(.leading, 0)
                            
                            // 30분 단위 2칸
                            ForEach(0..<VoteSlotConfig.segmentsPerHour, id: \.self) { quarter in
                                let selected = viewModel.isSelected(hour: hour, quarter: quarter)
                                ZStack {
                                    // 선택 배경
                                    Rectangle()
                                        .fill(selected ? Color(Constants.Colors.primaryColor).opacity(0.25) : Color.clear)
                                }
                                .frame(height: quarterRowHeight)
                                .contentShape(Rectangle())
                                .onTapGesture { // 짧은 탭만 허용 (롱프레스 없음)
                                    viewModel.toggle(hour: hour, quarter: quarter)
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .allowsHitTesting(true) // 탭 상호작용 허용
                
                // 상단/하단 페이드 마스크 (스크롤 느낌 시각 보조)
                LinearGradient(gradient: Gradient(colors: [Color(.systemBackground), Color(.systemBackground).opacity(0)]), startPoint: .top, endPoint: .bottom)
                    .frame(height: 16)
                    .allowsHitTesting(false)
                    .offset(y: 0)
                LinearGradient(gradient: Gradient(colors: [Color(.systemBackground).opacity(0), Color(.systemBackground)]), startPoint: .top, endPoint: .bottom)
                    .frame(height: 16)
                    .allowsHitTesting(false)
                    .offset(y: min(geo.size.height - 16, contentHeight - 16))
                
                // 드래그 멀티 선택(페인팅) 오버레이: 탭 기반 선택과 공존
                Rectangle()
                    .fill(Color.clear)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                // 컨텐츠 좌표계의 y (단일 ScrollView 내 위치)
                                let contentY = max(0, min(value.location.y, contentHeight - 1))
                                // 30분 슬롯 단위 인덱스 계산
                                let totalSlots = viewModel.hours.count * VoteSlotConfig.segmentsPerHour
                                let rawIndex = Int(contentY / quarterRowHeight)
                                let clampedIndex = max(0, min(rawIndex, totalSlots - 1))
                                let slot = viewModel.slot(fromLinear: clampedIndex)
                                
                                if dragStart == nil {
                                    // 드래그 시작: 현재 슬롯이 선택되어 있으면 해제 모드, 아니면 선택 모드
                                    dragStart = slot
                                    dragLatest = slot
                                    isDragging = true
                                    dragSelecting = !viewModel.selected.contains(slot)
                                    viewModel.set(slot, isSelected: dragSelecting)
                                } else if dragLatest != slot {
                                    // 시작~현재 슬롯 구간을 일괄 페인팅
                                    let s = viewModel.linearIndex(of: dragStart!)
                                    let e = viewModel.linearIndex(of: slot)
                                    let lo = min(s, e)
                                    let hi = max(s, e)
                                    for i in lo...hi {
                                        viewModel.set(viewModel.slot(fromLinear: i), isSelected: dragSelecting)
                                    }
                                    dragLatest = slot
                                }
                            }
                            .onEnded { _ in
                                dragStart = nil
                                dragLatest = nil
                                isDragging = false
                            }
                    )
                    .allowsHitTesting(true)
            }
            .clipped() // 격자 내용이 뷰 경계를 넘지 않도록 클립
        }
    }
}
