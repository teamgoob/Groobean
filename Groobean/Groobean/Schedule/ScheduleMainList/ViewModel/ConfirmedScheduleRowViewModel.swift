
//
//  ConfirmedScheduleRowViewModel.swift
//  Groobean
//
//  Created by kaeun on 10/20/25.
//

import Foundation
import SwiftUI

/// 한글 주석: 확정 일정 리스트의 단일 Row를 위한 뷰모델 (MVVM)
/// - 역할: ConfirmedScheduleModel → 화면 표시용 텍스트/아이콘으로 변환
/// - 주의: 컬렉션 리스닝은 리스트 뷰모델에서 수행하고, Row VM은 표시 전용으로 가볍게 유지
@MainActor
final class ConfirmedScheduleRowViewModel: ObservableObject {
    // 원본 모델 보관 (탭/네비게이션 등에서 필요할 수 있음)
    private(set) var model: ConfirmedScheduleModel

    // 리스트 바인딩용 표시 속성
    @Published var title: String
    @Published var icon: ScheduleIcon?
    @Published var startAt: Date
    @Published var endAt: Date?

    // 파생 표시 텍스트 (카드 하단의 날짜·시간 한 줄)
    @Published var dateTimeLine: String

    // 초기화: 모델 → 표시 속성 매핑
    init(model: ConfirmedScheduleModel) {
        self.model = model
        self.title = model.title
        self.icon = model.icon
        self.startAt = model.finalDate
        self.endAt = model.finalEndDate
        self.dateTimeLine = ConfirmedScheduleRowViewModel.buildDateTimeLine(start: model.finalDate, end: model.finalEndDate)
    }

    // 리스트 리스너에서 동일 문서가 변경되었을 때 Row VM을 갱신하는 헬퍼
    func update(with newModel: ConfirmedScheduleModel) {
        self.model = newModel
        self.title = newModel.title
        self.icon = newModel.icon
        self.startAt = newModel.finalDate
        self.endAt = newModel.finalEndDate
        self.dateTimeLine = ConfirmedScheduleRowViewModel.buildDateTimeLine(start: newModel.finalDate, end: newModel.finalEndDate)
    }
}

// MARK: - 포맷터/빌더
private extension ConfirmedScheduleRowViewModel {
    /// 한 줄짜리 날짜/시간 표시 문자열 생성
    /// 예) "25.10.21 (화) 14:00 ~ 16:00" 또는 "25.10.21 (화) 14:00"
    static func buildDateTimeLine(start: Date, end: Date?) -> String {
        let day = DateFormatter.pendingSchedule.string(from: start)
        let startHM = DateFormatter.hm.string(from: start)
        if let end = end {
            let sameDay = Calendar.current.isDate(start, inSameDayAs: end)
            let endHM = DateFormatter.hm.string(from: end)
            if sameDay {
                return "\(day) \(startHM) ~ \(endHM)"
            } else {
                let endDay = DateFormatter.pendingSchedule.string(from: end)
                return "\(day) \(startHM) ~ \(endDay) \(endHM)"
            }
        } else {
            return "\(day) \(startHM)"
        }
    }
}
