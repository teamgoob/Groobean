//
//  FloatingPlusButton.swift
//  Groobean
//
//  Created by kaeun on 10/17/25.
//

import SwiftUI

// MARK: - 플로팅 + 버튼 (액션용)
struct FloatingPlusButton: View {
    /// 탭 시 수행할 액션
    var action: (() -> Void)?
    
    /// 버튼 시각 속성
    var size: CGFloat = 56
    var trailing: CGFloat = 20
    var bottom: CGFloat = 150
    var background: Color = Constants.Colors.primaryColor
    var foreground: Color = Constants.Colors.backgroundColor
    var shadowOpacity: Double = 0.2
    
    var body: some View {
        // 레이아웃 포함된 완성형 플로팅 버튼
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button {
                    action?()
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(foreground)
                        .frame(width: size, height: size)
                        .background(background)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(shadowOpacity), radius: 4, x: 0, y: 2)
                }
                .padding(.trailing, trailing)
                .padding(.bottom, bottom)
            }
        }
    }
}

// MARK: - 플로팅 + 버튼 (NavigationLink 포함 버전)

/**
 
 FloatingPlusButtonLink(
     destination: PendingScheduleAddView(groupId: currentGroupId)
 )
 
 **/

struct FloatingPlusButtonLink<Destination: View>: View {
    /// 이동할 목적지
    let destination: Destination
    
    /// 버튼 시각 속성
    var size: CGFloat = 56
    var trailing: CGFloat = 20
    var bottom: CGFloat = 150
    var background: Color = Constants.Colors.primaryColor
    var foreground: Color = Constants.Colors.backgroundColor
    var shadowOpacity: Double = 0.2
    
    var body: some View {
        // 레이아웃(.overlay) 포함, 버튼 위치 자동 고정
        VStack {
            Spacer()
            HStack {
                Spacer()
                NavigationLink(destination: destination) {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(foreground)
                        .frame(width: size, height: size)
                        .background(background)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(shadowOpacity), radius: 4, x: 0, y: 2)
                }
                .padding(.trailing, trailing)
                .padding(.bottom, bottom)
            }
        }
    }
}



// MARK: - 재사용 플로팅 + 스피드 다이얼 (두 개 선택지)

/*
 
 .overlay(
     FloatingPlusSpeedDial(
         label1: "조율 일정 추가",
         dest1: { 옵션 1},
         label2: "확정 일정 만들기",
         dest2: { 옵션 2 }, // 필요 시 다른 뷰로 교체 가능
         size: 56, trailing: 20, bottom: 150
     )
 )
 
 */
struct FloatingPlusSpeedDial<Dest1: View, Dest2: View>: View {
    //     각 선택지의 라벨과 목적지 뷰를 클로저로 주입받음 (네비게이션용)
    let label1: String
    let dest1: () -> Dest1
    let label2: String
    let dest2: () -> Dest2
    
    //     버튼 비주얼/레이아웃 파라미터
    var size: CGFloat = 56
    var trailing: CGFloat = 20
    var bottom: CGFloat = 150
    var background: Color = Constants.Colors.primaryColor
    var foreground: Color = Constants.Colors.backgroundColor
    var shadowOpacity: Double = 0.2
    var spacing: CGFloat = 14      // 펼침 시 각 옵션 간 간격
    var labelPadding: CGFloat = 10 // 옵션 라벨 캡슐 내 패딩
    
    //     펼침 상태
    @State private var isOpen: Bool = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // 외부 터치 시 닫히도록 전체 화면 투명 레이어 추가
            if isOpen {
                Color.black.opacity(0.001)  // 시각적으로는 보이지 않지만 터치 이벤트는 받음
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // 다른 곳을 터치하면 닫힘
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            isOpen = false
                        }
                    }
            }

            // 기존 플로팅 버튼 + 펼침 옵션 스택
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    // 버튼과 옵션을 같은 VStack에 넣어, 옵션이 버튼 "위"로 펼쳐지도록 구성
                    VStack(alignment: .trailing, spacing: spacing) {
                        if isOpen {
                            // 펼쳐진 옵션들 (버튼 위로 세로 스택)
                            VStack(alignment: .trailing, spacing: spacing) {
                                // 옵션 1
                                NavigationLink(destination: dest1()) {
                                    HStack(spacing: 8) {
                                        Text(label1)
                                            .foregroundColor(Constants.Colors.primaryColor)
                                            .padding()
                                            .padding(.horizontal, labelPadding)
                                            .background(
                                                Capsule(style: .continuous)
                                                    .fill(Color(Constants.Colors.tintColor))
                                                    .opacity(0.8)
                                            )
                                    }
                                }
                                // 네비게이션 직전 닫힘 처리 (탭 즉시 닫히는 UX)
                                .simultaneousGesture(TapGesture().onEnded {
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                                        isOpen = false
                                    }
                                })

                                // 옵션 2
                                NavigationLink(destination: dest2()) {
                                    HStack(spacing: 8) {
                                        Text(label2)
                                            .foregroundColor(Constants.Colors.primaryColor)
                                            .padding()
                                            .padding(.horizontal, labelPadding)
                                            .background(
                                                Capsule(style: .continuous)
                                                    .fill(Color(Constants.Colors.tintColor))
                                                    .opacity(0.8)
                                            )
                                    }
                                }
                                // 네비게이션 직전 닫힘 처리 (탭 즉시 닫히는 UX)
                                .simultaneousGesture(TapGesture().onEnded {
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                                        isOpen = false
                                    }
                                })
                            }
                            .shadow(color: .black.opacity(shadowOpacity), radius: 4, x: 0, y: 2)
                            .transition(.move(edge: .bottom).combined(with: .opacity)) // 아래에서 위로 등장
                            .padding(.bottom, 8)
                        }

                        // 메인 플로팅 + 버튼 (펼침/닫힘 토글) — 항상 마지막(아래)에 위치
                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                                isOpen.toggle()
                            }
                        } label: {
                            Image(systemName: isOpen ? "xmark" : "plus")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(foreground)
                                .frame(width: size, height: size)
                                .background(isOpen ? Color(Constants.Colors.tintColor.opacity(0.8)) : background)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(shadowOpacity), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(.trailing, trailing)
                    .padding(.bottom, bottom)
                }
            }
        }
        // 화면 전환/사라질 때 자동으로 접기
        .onDisappear {
            //     다른 화면으로 이동하거나, 이 뷰가 사라질 때 자동으로 닫음
            isOpen = false
        }
    }
}




extension View {
    // 화면에 플로팅 + 버튼을 붙이는 헬퍼
    func floatingPlusButton(
        size: CGFloat = 56,
        trailing: CGFloat = 20,
        bottom: CGFloat = 150,
        background: Color = Constants.Colors.primaryColor,
        foreground: Color = Constants.Colors.backgroundColor,
        shadowOpacity: Double = 0.2,
        action: (() -> Void)? = nil
    ) -> some View {
        // 기존 View 위에 오버레이로 플로팅 버튼을 얹음
        self.overlay(
            FloatingPlusButton(
                action: action,
                size: size,
                trailing: trailing,
                bottom: bottom,
                background: background,
                foreground: foreground,
                shadowOpacity: shadowOpacity
            )
        )
    }

    // 네비게이션 링크 버전
    func floatingPlusLink<Destination: View>(
        size: CGFloat = 56,
        trailing: CGFloat = 20,
        bottom: CGFloat = 150,
        background: Color = Constants.Colors.primaryColor,
        foreground: Color = Constants.Colors.backgroundColor,
        shadowOpacity: Double = 0.2,
        destination: Destination
    ) -> some View {
        self.overlay(
            FloatingPlusButtonLink(
                destination: destination,
                size: size,
                trailing: trailing,
                bottom: bottom,
                background: background,
                foreground: foreground,
                shadowOpacity: shadowOpacity
            )
        )
    }

    // 스피드 다이얼 버전
    func floatingPlusSpeedDial<Dest1: View, Dest2: View>(
        label1: String,
        dest1: @escaping () -> Dest1,
        label2: String,
        dest2: @escaping () -> Dest2,
        size: CGFloat = 56,
        trailing: CGFloat = 20,
        bottom: CGFloat = 150
    ) -> some View {
        self.overlay(
            FloatingPlusSpeedDial(
                label1: label1,
                dest1: dest1,
                label2: label2,
                dest2: dest2,
                size: size,
                trailing: trailing,
                bottom: bottom
            )
        )
    }
}
