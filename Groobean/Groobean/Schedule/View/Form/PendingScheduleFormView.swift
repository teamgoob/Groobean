//
//  PendingScheduleFormView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//
//조율일정 폼 본문(UI)담당

import SwiftUI

struct PendingScheduleFormView: View {

    @ObservedObject var formData: PendingScheduleFormViewModel
    
    @State private var isShowingDatePicker = false
    @State private var selectedDateIndex: Int = 0
    
    @State private var isShowingVoteStartPicker = false
    @State private var isShowingVoteEndPicker = false
    
    // 표시용 날짜 배열 (없을 때 1개 기본 노출)
    private var displayedDates: [Date] {
        return formData.expectedDates.isEmpty ? [Date()] : formData.expectedDates
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 제목 부분 TitleInputSectionView
            TitleInputSectionView(title: $formData.title)
                .padding(.horizontal, 30)
            
            VStack(spacing: 10) {
                // MARK: - 예정일자 ExpectedDateSectionView
                ExpectedDateSectionView(
                    formData: formData,
                    isShowingDatePicker: $isShowingDatePicker,
                    selectedDateIndex: $selectedDateIndex
                )
                //datepicker
                .sheet(isPresented: $isShowingDatePicker) {
                    if selectedDateIndex < formData.expectedDates.count {
                        //  중간 버퍼는 DatePickerSheetView 내부 @State(tempSelection)에서 운용됨. 여기서는 바인딩 get/set만 처리
                        DatePickerSheetView(
                            title: "예정일자",
                            date: Binding(
                                get: { formData.expectedDates[selectedDateIndex] },
                                set: { newValue in
                                    // 변경된 날짜를 선택된 인덱스 위치에 우선 반영
                                    // (실제 데이터는 반드시 formData.expectedDates에 저장/수정)
                                    formData.expectedDates[selectedDateIndex] = newValue

                                    // 변경 직후, 가장 빠른 날짜(오름차순) 기준으로 정렬
                                    // ※ UI 표시용 displayedDates는 사용하지 않고, 실제 데이터(expectedDates)만 정렬합니다.
                                    formData.expectedDates.sort()

                                    // 정렬로 인해 인덱스가 바뀔 수 있으므로, 방금 수정한 날짜의 새 인덱스를 계산해 반영
                                    if let newIndex = formData.expectedDates.firstIndex(of: newValue) {
                                        selectedDateIndex = newIndex
                                    }
                                }
                            ),
                            isPresented: $isShowingDatePicker
                        )
                        // 다른 칩으로 진입 시 DatePicker 내부 상태가 섞이지 않도록 뷰 식별자 부여
                        .id(selectedDateIndex)
                        // 시트 닫힘 애니메이션과 상태 업데이트 간섭 최소화
                        .transaction { $0.disablesAnimations = true }
                    }
                }
                // MARK: - 투표일정 VoteDateSectionView
                VoteDateSectionView(
                    voteStartDate: $formData.voteStartDate,
                    voteEndDate: $formData.voteEndDate,
                    isShowingVoteStartPicker: $isShowingVoteStartPicker,
                    isShowingVoteEndPicker: $isShowingVoteEndPicker
                )
                .padding(.top)
                
                // MARK: - 일정내용 SchduleDescriptionSectionView
                ScheduleDescriptionSectionView(description: $formData.description)
            }
            .padding(.bottom, 100) // ensure space for floating button
        }
    }
}

// MARK: - Previews
#Preview("Form Only") {
    // 폼 전용 미리보기: 독립적인 더미 상태를 주입하여 화면 구성만 확인
    PendingScheduleFormView(formData: PendingScheduleFormViewModel())
}
