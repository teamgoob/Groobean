//
//  PendingScheduleFormView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//
// 조율일정 추가하기 폼 본문(UI)담당

import SwiftUI

struct PendingScheduleFormView: View {
    
    @ObservedObject var formData: PendingScheduleAddFormViewModel
    
    @State private var isShowingDatePicker = false
    @State private var selectedDateIndex: Int = 0

    @State private var isShowingVoteStartPicker = false
    @State private var isShowingVoteEndPicker = false
    
    
    // 표시용 날짜 배열 (없을 때 1개 기본 노출)
    private var displayedDates: [Date] {
        return formData.expectedDates
        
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
                    PendingScheduleSheet(
                        formData: formData,
                        isShowingDatePicker: $isShowingDatePicker,
                        selectedDateIndex: $selectedDateIndex
                    )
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
        }
        .padding(.bottom,100)
        .toolbar(.hidden, for: .tabBar)
    }
}




//        // MARK: - Previews
//        #Preview("Form Only") {
//            // 폼 전용 미리보기: 독립적인 더미 상태를 주입하여 화면 구성만 확인
//            PendingScheduleFormView(formData: PendingScheduleAddFormViewModel())
//        }
