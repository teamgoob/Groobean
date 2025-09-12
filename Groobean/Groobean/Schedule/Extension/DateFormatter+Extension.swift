//
//  DateFormatter+Extension.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//

// DateFormatter+Extension.swift
import Foundation

extension DateFormatter {
    static let pendingSchedule: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "yy.MM.dd (E)"
        return f
    }()
}
