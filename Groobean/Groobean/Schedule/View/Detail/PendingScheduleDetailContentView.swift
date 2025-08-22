//
//  PendingScheduleDetailContentView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI

struct PendingScheduleDetailContentView: View {
    
    var schedule: PendingSchedule?
    @ObservedObject var formData: PendingScheduleFormData
    var isEditable: Bool
    
    @State private var isShowingDatePicker = false
    @State private var selectedDateIndex: Int = 0
    
    @State private var isShowingVoteStartPicker = false
    @State private var isShowingVoteEndPicker = false
    
    // 표시용 날짜 배열 (없을 때 1개 기본 노출)
    private var displayedDates: [Date] {
        if isEditable {
            return formData.expectedDates.isEmpty ? [Date()] : formData.expectedDates
        } else {
            return schedule?.expectedDates.isEmpty ?? true ? [Date()] : schedule!.expectedDates
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            if isEditable {
                TitleInputSectionView(title: $formData.title, isEditing: .constant(true))
                    .padding(.horizontal, 30)
            } else {
                HStack {
                    Text(schedule?.title ?? "")
                        .font(.title)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 30)
                    Spacer()
                }
            }
            
            VStack(spacing: 10) {
                if isEditable {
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
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("예정일자")
                            .font(.headline)
                            .padding(.horizontal, 30)
                        ForEach(displayedDates, id: \.self) { date in
                            Text(date, style: .date)
                                .padding(.horizontal, 30)
                        }
                    }
                }
                
                if isEditable {
                    VoteDateSectionView(
                        voteStartDate: $formData.voteStartDate,
                        voteEndDate: $formData.voteEndDate,
                        isShowingVoteStartPicker: $isShowingVoteStartPicker,
                        isShowingVoteEndPicker: $isShowingVoteEndPicker
                    )
                    .padding(.top)
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("투표 일정")
                            .font(.headline)
                            .padding(.horizontal, 30)
                        if let start = schedule?.voteStartDate {
                            Text("시작: \(start, style: .date)")
                                .padding(.horizontal, 30)
                        }
                        if let end = schedule?.voteEndDate {
                            Text("종료: \(end, style: .date)")
                                .padding(.horizontal, 30)
                        }
                    }
                    .padding(.top)
                }
                
                if isEditable {
                    ScheduleDescriptionSectionView(description: $formData.description)
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("설명")
                            .font(.headline)
                            .padding(.horizontal, 30)
                        Text(schedule?.description ?? "")
                            .padding(.horizontal, 30)
                    }
                }
            }
            .padding(.bottom, 100) // ensure space for floating button
        }
    }
}


// PendingScheduleDetailView.swift

import SwiftUI
import Combine


struct PendingScheduleDetailView: View {
    
    var onAdd: (PendingSchedule) -> Void
    
    @ObservedObject var formData = PendingScheduleFormData()
    @State private var isEditing = false
    
    @Environment(\.dismiss) private var dismiss
    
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
                    PendingScheduleDetailContentView(formData: formData, isEditable: true)
                }
                .overlay(
                    VStack {
                        Spacer()
                        Button(action: {
                            let newSchedule = PendingSchedule(
                                icon: "calendar",
                                title: formData.title,
//                                subtitle: nil,
                                tab: .pending,
                                style: .votePending,
                                expectedDates: formData.expectedDates,
                                voteStartDate: formData.voteStartDate,
                                voteEndDate: formData.voteEndDate,
                                description: formData.description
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



// PendingScheduleReadOnlyDetailView.swift

import SwiftUI

struct PendingScheduleReadOnlyDetailView: View {
    let schedule: PendingSchedule
    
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
                    PendingScheduleDetailContentView(schedule: schedule, formData: PendingScheduleFormData(), isEditable: false)
                }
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
            .navigationTitle("일정 상세")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(false)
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
