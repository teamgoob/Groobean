//
//  AddDateSheetWrapper.swift
//  Groobean
//
//  Created by kaeun on 9/5/25.
//

import SwiftUI

// '추가' 전용 래퍼 - 내부에서만 임시 선택값을 관리하고, 완료 시 onConfirm로 넘김
struct AddDateSheetWrapper: View {
    let onConfirm: (Date) -> Void
    let onCancel: () -> Void
    @Binding var isPresented: Bool
    @State private var tempSelection: Date = Date()
    
    var body: some View {
        DatePickerSheetView(
            title: "날짜 후보",
            date: $tempSelection,
            isPresented: $isPresented,
            onConfirm: { picked in
                onConfirm(picked)
            }
        )
    }
}
