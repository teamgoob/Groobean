//
//  ScheduleSegmentedTabSelector.swift
//  Groobean
//
//  Created by kaeun on 8/21/25.
//

import SwiftUI

struct ScheduleSegmentedTabSelector: View {
    @Binding var selection: ScheduleCategory

    var body: some View {
        // 세그먼트 컨트롤
        Picker("일정 타입", selection: $selection) {
            ForEach(ScheduleCategory.allCases, id: \.self) { category in
                Text(category.title).tag(category)
            }
        }
        .pickerStyle(.segmented)
        .onAppear {
            UISegmentedControl.appearance().backgroundColor = UIColor(Constants.Colors.primaryColor)
        }
    }
}

#Preview {
    @Previewable @State var tab: ScheduleCategory = .pending
    ScheduleSegmentedTabSelector(selection: $tab)
        .padding()
}
