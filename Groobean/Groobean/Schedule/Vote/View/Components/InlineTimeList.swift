//
//  InlineTimeList.swift
//  Groobean
//
//  Created by kaeun on 9/26/25.
//

import SwiftUI
import Kingfisher

// 24시간 타임라인을 인라인으로 표시하는 공용 리스트 뷰
// - 시간 라벨(오전/오후 h시)과 디바이더 라인을 수평 정렬
// - counts: 슬롯별 투표 인원 수 집계
// - mySelection: 내가 선택한 슬롯(강조용)

struct InlineTimeList: View {
    let date: Date
    let counts: [TimeSlot: Int]          // 슬롯별 집계 맵
    let mySelection: Set<TimeSlot>       // 내가 선택한 슬롯(강조용)
    let votersBySlot: [TimeSlot: [String]]   // 슬롯별 투표자 프로필 이미지 URL 배열
    
    // 기본값 제공: 이전 코드가 date만 넘겨도 컴파일되도록 호환성 유지
    init(date: Date,
         counts: [TimeSlot: Int] = [:],
         mySelection: Set<TimeSlot> = [],
         votersBySlot: [TimeSlot: [String]] = [:]) {
        //  날짜/집계/내 선택/슬롯별 투표자 아바타(URL) 주입
        self.date = date
        self.counts = counts
        self.mySelection = mySelection
        self.votersBySlot = votersBySlot
    }
    
    var body: some View {
        // Identity reset은 부모에서 .id(date)로 처리하므로 이곳에서는 별도 id 불필요
        VStack(spacing: 0) {
            Divider()
            
            ScrollViewReader { proxy in
                // 24시간 리스트 (더미)
                ScrollView(showsIndicators: true) {
                    LazyVStack(spacing: 0) {
                        ForEach(0..<24, id: \.self) { h in
                            VStack(spacing: 0) {
                                // 상단 라벨 + 디바이더를 한 줄로 구성하여, 시간 텍스트와 선의 y축을 일치시킴
                                HStack(spacing: 8) {
                                    Text(InlineTimeList.hourLabel(for: h, on: date))
                                        .font(.callout)
                                        .foregroundStyle(.secondary)
                                        .frame(width: 64, alignment: .leading)
                                        .alignmentGuide(.firstTextBaseline) { d in d[.firstTextBaseline] }
                                    
                                    // 라벨 오른쪽부터 이어지는 얇은 선 (시작 기준선과 정렬)
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundStyle(Color.secondary.opacity(0.25))
                                }
                                .padding(.horizontal, 16)
                                
                                //시간 블록(컨텐츠 영역). 필요 시 가용도/선택 UI가 들어갈 자리
                                VStack(spacing: 0) {
                                    ForEach(0..<VoteSlotConfig.segmentsPerHour, id: \.self) { s in
                                        let slot = TimeSlot(hour: h, quarter: s)
                                        let n = counts[slot] ?? 0
                                        let isMine = mySelection.contains(slot)
                                        
                                        HStack(spacing: 0) {
                                            Spacer(minLength: 64) // 라벨 영역과 수평 정렬 유지
                                            Rectangle()
                                                .fill(isMine ? Color(Constants.Colors.primaryColor).opacity(0.25) : Color.clear)
                                            
                                                .frame(height: 32)
                                                .overlay(alignment: .trailing) {
                                                    if n > 0 {
                                                        Text("\(n)명")
                                                            .font(.caption.weight(.semibold))
                                                            .padding(.horizontal, 8)
                                                            .padding(.vertical, 4)
                                                            .background(Capsule().fill(Color.secondary.opacity(0.18)))
                                                            .padding(.trailing, 10)
                                                    }
                                                }
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                }
                            }
                            .id("hour_\(h)")
                        }
                    }
                    .padding(.vertical, 12)
                }
                .frame(maxHeight: .infinity) // 스크롤뷰가 남는 공간을 채우도록
                .onAppear {
                    //오늘이면 현재 시간 근처로 스크롤
                    if Calendar.current.isDateInToday(date) {
                        let hr = Calendar.current.component(.hour, from: Date())
                        withAnimation(nil) { proxy.scrollTo("hour_\(max(0, min(23, hr-1)))", anchor: .top) }
                    }
                }
                .onChange(of: date) { _, newDate in
                    // 날짜가 변경될 때 스크롤 위치를 적절히 갱신
                    if Calendar.current.isDateInToday(newDate) {
                        // 오늘이면 현재 시간 근처로 이동
                        let hr = Calendar.current.component(.hour, from: Date())
                        withAnimation(nil) {
                            proxy.scrollTo("hour_\(max(0, min(23, hr-1)))", anchor: .top)
                        }
                    } else {
                        // 오늘이 아니면 리스트 맨 위로 이동
                        withAnimation(nil) {
                            proxy.scrollTo("hour_0", anchor: .top)
                        }
                    }
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top) // 컨테이너도 가능한 크게
    }
    
    // "오전/오후 h시" 형태 라벨 생성 헬퍼
    fileprivate static let hourFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "a h시"
        return f
    }()
    
    fileprivate static func hourLabel(for hour: Int, on baseDate: Date) -> String {
        let cal = Calendar.current
        let date = cal.date(bySettingHour: hour, minute: 0, second: 0, of: baseDate) ?? baseDate
        return hourFormatter.string(from: date)
    }
}

