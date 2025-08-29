//
//  DatePickerSheetView.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//
import SwiftUI

struct DatePickerSheetView: View {
    var title: String
    @Binding var date: Date
    @Binding var isPresented: Bool

    var body: some View {
        VStack {
            DatePicker(
                title,
                selection: $date,
                displayedComponents: [.date]
            )
            .datePickerStyle(GraphicalDatePickerStyle())
            .padding()
            .onChange(of: date) {
                isPresented = false
            }
        }
        .presentationDetents([.medium])
    }
}
