//
//  ScheduleListViewModel.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI
import FirebaseFirestore

//각 일정 셀에 표시할 투표 여부 상태를 관리하고, Firestore에서 그 데이터를 가져오는 역할
final class ScheduleRowViewModel: ObservableObject {


    @Published var didVote: Bool = false

    private let scheduleId: String
    // 날짜 배열 전체 중 하나라도 내가 투표했는지 확인하기 위해 보관
    private let dates: [Date]
    
    init(scheduleId: String, dates: [Date]) {
        self.scheduleId = scheduleId
        // 날짜는 하루 단위로 정규화해서 키 일치 보장
        self.dates = dates.map { Calendar.current.startOfDay(for: $0) }
    }
    
    @MainActor
    func load() async {
        for day in dates {
            do {
                let snap = try await Firestore.firestore()
                    .collection("votes")
                    .whereField("scheduleId", isEqualTo: scheduleId)
                    .whereField("date", isEqualTo: day)
                    .getDocuments()
                let mine = snap.documents
                if !mine.isEmpty {
                    self.didVote = true
                    return
                }
            } catch {
                print("Error fetching votes: \(error)")
            }
        }
        self.didVote = false
    }
}
