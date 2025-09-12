//
//  AttendanceCalendarModalView.swift
//  Groobean
//
//  Created by 최명수 on 2025/8/21.
//

import SwiftUI

// MARK: - AttendanceCalendarModalView
// 월간 출석 달력 뷰에서 달력 셀을 선택했을 때 표시될 시트 뷰
struct AttendanceCalendarModalView: View {
    // 시트 뷰에 표시할 멤버 목록을 저장하기 위한 배열
    @State private var memberList: [AttendanceCalendarModalData] = []
    
    // 현재 시트에 표시할 날짜 정보 저장
    let dateData: AttendanceDateCellData
    
    // 날짜를 읽기 좋은 문자열 형태로 변환하는 계산 속성
    var descriptionString: String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "ko_KR")
        dateFormatter.dateFormat = "yyyy년 M월 d일"
        
        return dateFormatter.string(from: dateData.date)
    }
    
    var body: some View {
        VStack {
            // 날짜 문자열 표시
            Text(descriptionString + " 출석 목록")
                .font(.headline)
                .padding()
                .padding(.top, 8)
            
            // 해당 날짜에 출석한 멤버 정보 리스트 표시
            ScrollView(showsIndicators: true) {
                if memberList.isEmpty {
                    Text("출석한 멤버가 없습니다.")
                        .font(.title2)
                        .foregroundStyle(Constants.Colors.textColor)
                        .padding()
                    Constants.Images.mainImage
                        .resizable()
                        .logoImageStyle(margin: 160)
                } else {
                    ForEach(memberList) { memberData in
                        AttendanceCalendarModalCellView(memberAttendanceData: memberData)
                    }
                }
            }
            .task {
                memberList = await AttendanceManager.shared.loadMemberListForSelectedDate(in: dateData.yearMonth, on: dateData.dateInfo)
            }
        }
    }
}

#Preview {
    AttendanceCalendarModalView(dateData: AttendanceDateCellData(date: Date(), isInCurrentMonth: true, isAttended: true))
}
