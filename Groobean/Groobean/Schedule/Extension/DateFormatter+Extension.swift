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
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()
}
