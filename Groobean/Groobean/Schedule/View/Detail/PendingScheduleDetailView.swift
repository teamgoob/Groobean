//
//  PendingScheduleDetailView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI
import Combine


struct PendingScheduleDetailView: View {
    
    var onAdd: (PendingSchedule) -> Void
    
    @ObservedObject var formData = PendingScheduleFormData()
    @State private var isEditing = false
    @State private var isShowingDatePicker = false
    @State private var selectedDateIndex: Int = 0
    
    @State private var isShowingVoteStartPicker = false
    @State private var isShowingVoteEndPicker = false
    
    @Environment(\.dismiss) private var dismiss
    
    // 표시용 날짜 배열 (없을 때 1개 기본 노출)
    private var displayedDates: [Date] {
        formData.expectedDates.isEmpty ? [Date()] : formData.expectedDates
    }
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Constants.Colors.primaryColor, location: 0.0),
                        .init(color: Constants.Colors.primaryColor, location: 0.4),
                        .init(color: .white, location: 0.7),
                        .init(color: .white, location: 1.0)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        TitleInputSectionView(title: $formData.title, isEditing: $isEditing)
                            .padding(.horizontal, 30)
                        
                        VStack(spacing: 10) {
                            // 이후 기존 ScrollView 내부의 일정 입력 필드, 투표일자, 설명란 등 모든 뷰는 그대로 아래에 유지
                            // MARK: - 예정일자
                            ExpectedDateSectionView(
                                formData: formData,
                                isShowingDatePicker: $isShowingDatePicker,
                                selectedDateIndex: $selectedDateIndex
                            )
                            .sheet(isPresented: $isShowingDatePicker) {
                                if selectedDateIndex < formData.expectedDates.count {
                                    DatePickerSheetView(
                                        title: "예정일자",
                                        date: Binding(
                                            get: { formData.expectedDates[selectedDateIndex] },
                                            set: { formData.expectedDates[selectedDateIndex] = $0 }
                                        ),
                                        isPresented: $isShowingDatePicker
                                    )
                                }
                            }
                            // MARK: - 투표일정
                            
                            VoteDateSectionView(
                                voteStartDate: $formData.voteStartDate,
                                voteEndDate: $formData.voteEndDate,
                                isShowingVoteStartPicker: $isShowingVoteStartPicker,
                                isShowingVoteEndPicker: $isShowingVoteEndPicker
                            )
                            .padding(.top)
                            
                            // MARK: - 일정 내용
                            ScheduleDescriptionSectionView(description: $formData.description)
                            
                        }
                        .padding(.bottom, 100) // ensure space for floating button
                    }
                }
                .overlay(
                    VStack {
                        Spacer()
                        Button(action: {
                            let newSchedule = PendingSchedule(
                                icon: "calendar",
                                title: formData.title,
                                tab: .pending,
                                style: .votePending,
                                voteEndDate: formData.voteEndDate
                            )
                            onAdd(newSchedule)
                            dismiss()
                        }) {
                            Text("조율 일정 추가 하기")
                                .foregroundColor(Constants.Colors.primaryColor)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Constants.Colors.tintColor)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                                .shadow(radius: 3)
                        }
                        .padding(.bottom, 30)
                        .frame(height: 50)
                    }
                )
            }
            .onAppear {
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.backgroundColor = UIColor(Constants.Colors.primaryColor)
                appearance.shadowImage = UIImage()
                appearance.shadowColor = .clear
                UINavigationBar.appearance().standardAppearance = appearance
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
            }
            .navigationTitle("일정 추가하기")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .modifier(DismissButtonModifier())
            .toolbar(.hidden, for: .bottomBar)
            .scrollContentBackground(.hidden)
            .navigationBarHidden(false)
        }
    }
}






#Preview {
    PendingScheduleDetailView { _ in }
}
