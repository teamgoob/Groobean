//
//  PendingScheduleDetailView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI
import Combine

class PendingScheduleFormData: ObservableObject {
    @Published var title: String = ""
    @Published var expectedDates: [Date] = []
    @Published var voteStartDate: Date = Date()
    @Published var voteEndDate: Date = Date()
    @Published var description: String = ""
}


struct PendingScheduleDetailView: View {
    @ObservedObject var formData = PendingScheduleFormData()
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // 플레이스홀더
            if formData.title.isEmpty {
                Text("제목을 입력하세요")
                    .foregroundColor(.gray)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 8)
            }
            
            TextEditor(text: $formData.title)
                .padding(4)
                .background(Color.clear)
        }
        .frame(height: 100)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.5))
        )
        .padding()
    }
}

#Preview {
    PendingScheduleDetailView()
}
