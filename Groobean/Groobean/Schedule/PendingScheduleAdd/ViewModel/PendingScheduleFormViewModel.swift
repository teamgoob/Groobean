//
//  PendingScheduleFormViewModel.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

// PendingScheduleFormViewModel.swift
import SwiftUI
import Combine
import FirebaseFirestore

class PendingScheduleFormViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var expectedDates: [Date] = []
    @Published var voteStartDate: Date = Date()
    @Published var voteEndDate: Date = Date()
    @Published var description: String = ""
    @Published var tab: ScheduleCategory = .pending
    @Published var style: ScheduleStyle = .votePending
    
    // 조율일정 리스트
    @Published var pendingSchedules: [PendingSchedule] = []
    
    // 저장 상태 표시용
    @Published var isSaving: Bool = false
    @Published var saveError: String? = nil
    
    // 조율일정 추가 메서드 (작성 즉시 Firestore 업로드)
    func addPendingSchedule() {
        // 한국어 주석: 간단 유효성 검사
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            saveError = "제목을 입력해 주세요."
            return
        }
        guard !expectedDates.isEmpty else {
            saveError = "예정일자를 최소 1개 이상 선택해 주세요."
            return
        }
        
        // 한국어 주석: ViewModel의 enum 상태를 Firestore 저장용 rawValue로 변환
        let iconSymbol = (style == .votePending) ? "exclamationmark.circle.fill" : "checkmark"
        var newSchedule = PendingSchedule(
            id: nil,                                  // Firestore 문서 ID는 생성 후 주입
            icon: iconSymbol,
            title: title,
            subtitle: nil,
            tabRaw: tab.rawValue,                     // enum → 문자열 저장
            styleRaw: style.rawValue,                 // enum → 문자열 저장
            expectedDates: expectedDates,
            voteStartDate: voteStartDate,
            voteEndDate: voteEndDate,
            description: description
        )
        
        isSaving = true
        saveError = nil
        
        // 한국어 주석: Firestore에 즉시 업로드
        let db = Firestore.firestore()
        let ref = db.collection("pendingSchedules").document() // 최상단 조율 컬렉션
        newSchedule.id = ref.documentID                         // 문서 ID를 모델에도 주입(선택)
        let data = newSchedule.toFirestoreData()
        
        ref.setData(data) { [weak self] error in
            guard let self = self else { return }
            self.isSaving = false
            
            if let error = error {
                // 한국어 주석: 업로드 실패 시 에러 메시지 표시
                self.saveError = "저장 중 오류가 발생했습니다: \(error.localizedDescription)"
                return
            }
            
            // 한국어 주석: 성공 처리
            // 실시간 리스너를 쓰는 경우, 아래 append 없이도 자동 갱신됩니다.
            // 리스너가 아직 없다면 임시로 로컬 배열에 추가해 UI를 즉시 갱신합니다.
            self.pendingSchedules.append(newSchedule)
            
            // 한국어 주석: 필요 시 입력값 초기화
            // self.title = ""
            // self.expectedDates = []
            // self.description = ""
        }
    }
    
    // MARK: - 예정일자 편의 메서드 (정렬/인덱스 보정 포함)
    /// 기존 인덱스 위치의 날짜를 변경하고, 정렬 후 새 인덱스를 반환합니다.
    @discardableResult
    func apply(date: Date, at index: Int) -> Int {
        guard expectedDates.indices.contains(index) else { return index }
        expectedDates[index] = date
        expectedDates.sort()
        return expectedDates.firstIndex(of: date) ?? index
    }

    /// 새 날짜를 추가하고, 정렬 후 해당 날짜의 인덱스를 반환합니다.
    @discardableResult
    func append(date: Date) -> Int {
        expectedDates.append(date)
        expectedDates.sort()
        return expectedDates.firstIndex(of: date) ?? max(0, expectedDates.count - 1)
    }
    
}
