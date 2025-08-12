//
//  ScheduleCategory.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import Foundation

enum ScheduleCategory: String, CaseIterable {
    case pending = "조율일정"
    case confirmed = "확정일정"
    
    var index: Int {
        switch self {
        case .pending: return 0
        case .confirmed: return 1
        }
    }
    
    var title: String {
           switch self {
           case .pending: return "예정일자"
           case .confirmed: return "확정일자"
           }
       }
    
}
