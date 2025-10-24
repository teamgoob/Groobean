//
//  ConfirmScheduleDetailView.swift
//  Groobean
//
//  Created by kaeun on 10/24/25.
//

import SwiftUI

struct ConfirmScheduleDetailView: View {
    
    let model: ConfirmedScheduleModel
    
    var body: some View {
        
        // MARK: - 조율 일정에서 받아온 타이틀
        VStack(spacing: 2) {
            Text(model.title) // 조율일정에서 받아온 타이틀
                .font(.title2).fontWeight(.semibold)
                .foregroundColor(Constants.Colors.primaryColor)
                .frame(maxWidth: .infinity, alignment: .center)
                .lineLimit(1)            // 한 줄로 제한
                .truncationMode(.tail)   // 길면 말줄임표 처리
                .padding(.top, 8)
                .padding(.vertical, 30)
                .padding(.horizontal, 30)
        }
        .background(Color(Constants.Colors.tintColor))
        
        
    }
}
//
//#Preview {
//    ConfirmScheduleDetailView(model: ConfirmedScheduleModel)
//}
