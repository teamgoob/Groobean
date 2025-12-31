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
    
    // 가장 많이 투표된 슬롯의 시간(h) 계산 (없으면 nil)
    private var mostVotedHour: Int? {
        // counts에서 최대 값의 키(TimeSlot)를 찾고, 해당 TimeSlot의 hour 반환
        guard let maxPair = counts.max(by: { $0.value < $1.value }) else { return nil }
        return maxPair.key.hour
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
                                        // 이 슬롯에 투표한 전체 인원 수를 votersBySlot 배열 길이로 계산
                                        let n = votersBySlot[slot]?.count ?? 0
                                        let isMine = mySelection.contains(slot)
                                        
                                        HStack(spacing: 0) {
                                            Spacer(minLength: 64) // 라벨 영역과 수평 정렬 유지
                                            Rectangle()
                                                .fill(isMine ? Color(Constants.Colors.primaryColor).opacity(0.25) : Color.clear)
                                            
                                                .frame(height: 32)
                                                .overlay(alignment: .leading) {
                                                    //왼쪽에 "투표 인원 수"와 "프로필 아바타 스택"을 함께 표시
                                                    let avatars = votersBySlot[slot] ?? []
                                                    if n > 0 || !avatars.isEmpty {
                                                        HStack(spacing: 8) {
                                                            // 투표자 프로필 아바타 나열(겹치지 않게, 최대 5명 표시, 초과 시 +N)
                                                            HStack(spacing: 3) {
                                                                ForEach(Array(avatars.prefix(5).enumerated()), id: \.offset) { idx, urlStr in
                                                                    if let url = URL(string: urlStr), !urlStr.isEmpty {
                                                                        // 프로필 URL이 유효한 경우 KFImage로 로드
                                                                        KFImage(url)
                                                                            .resizable()
                                                                            .scaledToFill()
                                                                            .frame(width: 25, height: 25)
                                                                            .clipShape(Circle())
                                                                            .overlay(Circle().stroke(Color.white, lineWidth: 1)) // 경계선으로 가독성
                                                                    } else {
                                                                        // 프로필 URL이 없거나 잘못된 경우 기본 이미지 표시
                                                                        Constants.Images.mainImage
                                                                            .resizable()
                                                                            .scaledToFill()
                                                                            .frame(width: 25, height: 25)
                                                                            .clipShape(Circle())
                                                                            .overlay(Circle().stroke(Color.white, lineWidth: 1))
                                                                    }
                                                                }
                                                                
                                                                // 5명 초과 시 +N 배지 추가
                                                                if avatars.count > 5 {
                                                                    let more = avatars.count - 5
                                                                    Text("+\(more)")
                                                                        .foregroundColor(Constants.Colors.textColor)
                                                                        .frame(width: 25, height: 25)
    //                                                                    .background(Circle().fill(Color.secondary.opacity(0.2)))
    //                                                                    .overlay(Circle().stroke(Color.white, lineWidth: 1))
                                                                }
                                                            }
                                                            .frame(height: 25, alignment: .leading)
                                                            
                                                            Spacer() // 오른쪽으로 "n명" 배지를 밀어내기

                                                            HStack(alignment: .center, spacing: 4) {
                                                                // 투표 인원 수 배지 (오른쪽 정렬)
                                                                Text("\(n)")
                                                                    .font(.caption)
                                                                Image("human")
                                                                        .resizable()
                                                                        .scaledToFit()
                                                                        .frame(height: UIFont.preferredFont(forTextStyle: .callout).pointSize) // caption 폰트 높이와 동일
                                                                        .alignmentGuide(.firstTextBaseline) { d in d[.bottom] } // 텍스트와 하단선 맞춤
                                                            }
//                                                            .padding(.horizontal, 6)
//                                                            .padding(.vertical, 4)
                                                                                                                  

                                                        }
                                                        .frame(maxWidth: .infinity, alignment: .leading)
                                                        .padding(.horizontal, 10)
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
                    // 선택된 날짜의 슬롯들 중 "가장 많이 투표된 시간"으로 스크롤 (없으면 맨 위)
                    if let h = mostVotedHour {
                        withAnimation(nil) { proxy.scrollTo("hour_\(h)", anchor: .top) }
                    } else {
                        withAnimation(nil) { proxy.scrollTo("hour_0", anchor: .top) }
                    }
                }
                .onChange(of: date) { _, _ in
                    // 날짜가 바뀌면 해당 날짜의 집계(counts)를 기준으로 다시 최다 투표 시간으로 이동
                    if let h = mostVotedHour {
                        withAnimation(nil) { proxy.scrollTo("hour_\(h)", anchor: .top) }
                    } else {
                        withAnimation(nil) { proxy.scrollTo("hour_0", anchor: .top) }
                    }
                }
                .onChange(of: counts) { _, _ in
                    // 집계가 갱신될 때(최초 로딩 직후 포함) 최다 투표 시간으로 이동
                    if let h = mostVotedHour {
                        withAnimation(nil) { proxy.scrollTo("hour_\(h)", anchor: .top) }
                    } else {
                        withAnimation(nil) { proxy.scrollTo("hour_0", anchor: .top) }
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
