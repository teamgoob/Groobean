//
//  PendingScheduleSheet.swift
//  Groobean
//
//  Created by kaeun on 9/5/25.
//
// PendingScheduleSheet.swift
import SwiftUI

/// 한국어 주석: 폼뷰의 .sheet 본문을 외부로 뺀 래퍼 뷰
struct PendingScheduleSheet: View {
    @ObservedObject var formData: PendingScheduleFormViewModel
    @Binding var isShowingDatePicker: Bool
    @Binding var selectedDateIndex: Int

    var body: some View {
        if selectedDateIndex < formData.expectedDates.count {
            //편집 모드 - 선택된 인덱스를 바인딩하여 수정 반영
            DatePickerSheetView(
                title: "예정일자",
                date: Binding(
                    get: { formData.expectedDates[selectedDateIndex] },
                    set: { newValue in
                        // 한국어 주석: ViewModel 메서드로 정렬/인덱스 보정 일괄 처리
                        selectedDateIndex = formData.apply(date: newValue, at: selectedDateIndex)
                    }
                ),
                isPresented: $isShowingDatePicker
            )
            .id(selectedDateIndex) // 내부 상태 섞임 방지
        } else {
            // 추가 모드 - 시트 내 임시값 선택 후 완료 시에만 append
            AddDateSheetWrapper(
                onConfirm: { picked in
                    // 한국어 주석: ViewModel 메서드로 추가 + 정렬 + 인덱스 보정
                    selectedDateIndex = formData.append(date: picked)
                },
                onCancel: {
                    // 취소 시 처리 없음
                },
                isPresented: $isShowingDatePicker
            )
        }
    }
}
