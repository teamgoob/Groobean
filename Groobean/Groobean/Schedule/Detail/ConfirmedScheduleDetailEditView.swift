//
//  ConfirmedScheduleDetail+EditingView.swift
//  Groobean
//
//  Created by kaeun on 11/10/25.
//

import SwiftUI

struct ConfirmedScheduleDetailEditView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject var vm: ConfirmedScheduleEditViewModel
    
    // 부모에서 전달: 제목(선택), 일자, 시간, 일정내용, 확정 콜백
    let confirmedDocumentId : String    //  Firestore 문서 ID
    
    let title: String
    let expectedDates: [Date]
    let initialContent: String
    var onConfirm: ((Date, Date?, String) -> Void)?
    
    // 내부 상태: 날짜/시간 선택 및 내용 편집
    @State private var selectedDateOnly: Date
    @State private var selectedTimeOnly: Date
    
    // 예정일자 목록에서 사용자가 직접 고른 날짜 (미리 선택 방지용)
    @State private var selectedDateFromExpected: Date? = nil
    // 최초 탭 시: 이미 저장된 확정 날짜/시간을 화면 상태에 반영만 하고 팝업은 띄우지 않음
    @State private var hasAcknowledgedInitialDate: Bool = false
    @State private var content: String

    // 일정 성격 아이콘 선택 상태
    @State private var selectedIcon: ScheduleIcon? = nil
    
    // 제목 편집 상태
    @State private var editableTitle: String
    
    @FocusState private var isTitleFocused: Bool
    @State private var isEditing: Bool = false
    
    // 확정일정 편집 전용 초기화 — 상위에서 모델과 뷰모델을 주입받아 상태를 세팅
    init(
        model: ConfirmedScheduleModel,
        vm: ConfirmedScheduleEditViewModel,
        onConfirm: ((Date, Date?, String) -> Void)? = nil
    ) {
        // ViewModel 주입 (@StateObject에 래핑)
        _vm = StateObject(wrappedValue: vm)

        // 문서 식별자/표시용 텍스트/초기 콘텐츠 저장
        self.confirmedDocumentId = model.documentId
        self.title = model.title
        self.expectedDates = [model.finalDate]              // 편집에서는 확정일 1개를 기준으로 사용
        self.initialContent = model.description ?? ""
        self.onConfirm = onConfirm

        // 기본 기준 날짜: 확정 시작 시각
        let baseDate = model.finalDate

        // 상태 프로퍼티 초기값 세팅
        _selectedDateOnly = State(initialValue: Calendar.current.startOfDay(for: baseDate)) // 날짜 전용
        _selectedTimeOnly = State(initialValue: baseDate)                                    // 시간 전용
        _content = State(initialValue: model.description ?? "")
        _editableTitle = State(initialValue: model.title)
        _selectedIcon = State(initialValue: model.icon)

        // 이미 저장된 확정 시간 정보를 화면에 즉시 반영(탭 없이 선택된 상태처럼 보이게 함)
        _selectedEndTimeOnly = State(initialValue: model.finalEndDate ?? baseDate)
        _didPickTime = State(initialValue: true)                  // 시작 시간 배지 노출
        _didPickEndTime = State(initialValue: model.finalEndDate != nil)
        _didPickDate = State(initialValue: true)                  // 버튼 라벨이 날짜를 바로 표시
        _hasAcknowledgedInitialDate = State(initialValue: true)   // 첫 탭 시 재시딩 방지
    }
    
    @State private var showTimePicker: Bool = false   // 시간 선택 시트 표시 여부
    @State private var showEndTimePicker: Bool = false   // 종료 시간 선택 시트 표시 여부
    @State private var didPickTime: Bool = false      // 시간 선택 완료 여부
    @State private var didPickEndTime: Bool = false       // 종료 시간 선택 여부
    @State private var selectedEndTimeOnly: Date = Date() // 종료 시간 값(옵셔널)
    @State private var showDatePicker: Bool = false     // 날짜 선택 시트 표시 여부 (예정일자 없음용)
    @State private var didPickDate: Bool = false        // 날짜 선택 완료 여부 (예정일자 없음용)
    // 예정일자가 있어도 처음엔 버튼만 보이고, 탭하면 날짜 선택 다이얼로그 → 시간 피커 순으로 진행
    @State private var showDateChoice: Bool = false
    
    var body: some View {
        
        // MARK: - 확정된 일정에서 받아온 타이틀
        VStack(alignment: .center, spacing: 8) {
            
            if isEditing {
                HStack {
                    TextField("", text: $editableTitle, onCommit: {
                        isEditing = false
                    })
                    .multilineTextAlignment(.center)
                    .foregroundColor(Constants.Colors.primaryColor)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .background(Color.clear)
                    .cornerRadius(8)
                    
                    .focused($isTitleFocused)
                    .submitLabel(.return)
                    .onSubmit {
                        isEditing = false
                        isTitleFocused = false
                    }
                    .onAppear {
                        // 상태 전환 직후 한 텀 뒤에 포커스를 주어 키보드가 확실히 뜨도록 처리
                        DispatchQueue.main.async {
                            isTitleFocused = true
                        }
                    }
                    
                }
            } else {
                ZStack {
                    let displayTitle = editableTitle.isEmpty ? "제목을 입력하세요" : editableTitle
                    let displayColor = editableTitle.isEmpty ? Color.gray.opacity(0.5) : Constants.Colors.primaryColor
                    
                    // 가운데에 제목 텍스트만 배치
                    Text(displayTitle)
                        .foregroundColor(displayColor)
                        .fontWeight(.semibold)
                        .font(.title2)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                
                .frame(maxWidth: .infinity)
                // 프레임의 가장 오른쪽에 아이콘 고정
                .overlay(
                    Image(systemName: "pencil")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .padding(.trailing, 30)
                        .allowsHitTesting(false),
                    alignment: .trailing
                )
                .onTapGesture {
                    isEditing = true
                }
            }
        }
        .padding(.top, 8)
        .padding(.vertical, 30)
        .padding(.horizontal, 30)
        .background(Color(Constants.Colors.tintColor))
        
        
        ScrollView(.vertical, showsIndicators: false){
    
            // MARK: - 일정 타입 선택
            VStack(alignment: .center, spacing: 12){
                VStack {
                    ConfirmTypeView(selectedIcon: $selectedIcon)
                        .frame(height: 100)
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white) // 배경 먼저 채움
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 1.5)
                                .shadow(color: Color("#333333").opacity(0.25),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
            }
            .padding(.top)
            
            
            // MARK: - 날짜/시간 섹션
            VStack(alignment: .center, spacing: 12) {
                Text("날짜 및 시간 지정")
                    .foregroundColor(Constants.Colors.textColor)
                VStack(spacing: 12) {
                    //예정일자가 없는 경우/있는 경우 모두 동일 버튼 엔트리
                    Button {
                        // 1) 첫 탭: 이미 저장된 확정 날짜/시간을 불러오고(상태만 반영), 팝업은 띄우지 않음
                        if !hasAcknowledgedInitialDate {
                            let start = vm.draft.finalDate
                            selectedDateOnly = Calendar.current.startOfDay(for: start)
                            selectedTimeOnly = start
                            didPickTime = true
                            if let end = vm.draft.finalEndDate {
                                selectedEndTimeOnly = end
                                didPickEndTime = true
                            } else {
                                didPickEndTime = false
                            }
                            hasAcknowledgedInitialDate = true
                            return
                        }

                        // 2) 이후 탭: 무조건 날짜 선택 시트부터 표시(요구사항에 따라 다이얼로그 대신 시트 사용)
                        showDatePicker = true
                    } label: {
                        HStack {
                            Image(systemName: "calendar.badge.clock")
                            if expectedDates.isEmpty {
                                Text(!didPickDate && !didPickTime ? "날짜와 시간을 선택하세요" : DateFormatter.pendingSchedule.string(from: selectedDateOnly))
                                    .lineLimit(1)
                            } else {
                                Text(selectedDateFromExpected == nil && !didPickTime ? "날짜와 시간을 선택하세요" : DateFormatter.pendingSchedule.string(from: selectedDateOnly))
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(
                            (
                                (expectedDates.isEmpty && !didPickDate && !didPickTime) ||
                                (!expectedDates.isEmpty && selectedDateFromExpected == nil && !didPickTime)
                            ) ? Constants.Colors.lightGrayColor : Constants.Colors.primaryColor
                        )
                        .background(
                            RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
                                .fill(didPickTime ? Constants.Colors.tintColor : Color.white)
                        )
                    }
                    .buttonStyle(.plain)

                    // 시작 시간이 선택되었으면 배지 노출
                    if didPickTime {
                        HStack {
                            Image(systemName: "clock.arrow.2.circlepath")
                            Text("시작 시간 : \(DateFormatter.timeOnly.string(from: selectedTimeOnly))")
                        }
                        .foregroundColor(Constants.Colors.textColor)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                    }

                    // 종료 시간 선택(옵셔널)
                    Button {
                        // 시작 시간이 먼저 선택되어야 종료 시간 선택 가능
                        if didPickTime {
                            showEndTimePicker = true
                        } else {
                            // 시작 시간 미지정 시 먼저 시작 시간을 유도
                            showTimePicker = true
                        }
                    } label: {
                        HStack {
                            Image(systemName: "clock.arrow.2.circlepath")
                            Text(didPickEndTime ? "종료 시간 : \(DateFormatter.timeOnly.string(from: selectedEndTimeOnly))" : "종료 시간을 선택하세요 (선택)")
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(didPickEndTime ? Constants.Colors.textColor : Constants.Colors.lightGrayColor)
                    }
                    .buttonStyle(.plain)

                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 1.5)
                                .shadow(color: Color("#333333").opacity(0.25),
                                        radius: 4,
                                        x: 2,
                                        y: 2)
                        )
                )
                .contentShape(Rectangle())
            }
            .padding(.top)
            
            
            // MARK: - 일정내용 섹션
            VStack {
                Text("일정 소개")
                    .foregroundColor(Constants.Colors.textColor)
                
                TextEditor(text: $content)
                    .frame(minHeight: 100)
                    .scrollContentBackground(.hidden)   // ← 기본 배경 제거
                    .padding(12)                        // 내부 여백 먼저
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Constants.Colors.tintColor.opacity(1), lineWidth: 1.5)
                                    .shadow(color: Color("#333333").opacity(0.25),
                                            radius: 4,
                                            x: 2,
                                            y: 2)
                            )
                    )
                    .listRowInsets(EdgeInsets(top: 8, leading: 10, bottom: 8, trailing: 0))
            }
            .padding(.top)
        }
        .padding(.horizontal, 20)
        // 스크롤뷰 끝
        
        //  selectedIcon.rawValue 를 Firestore 필드로 저장하거나, 상위 onConfirm 콜백에 함께 전달 가능
        // MARK: 확정 버튼

                Button {
                    // 사용자가 수정한 값들을 공통 유틸 combinedDate로 병합하여 저장
                    // 1) 날짜 + 시간 합성 → 시작 시각 생성
                    let startDate = combinedDate(date: selectedDateOnly, time: selectedTimeOnly)

                    // 2) 종료 시각(옵션) 계산: 선택됐으면 합성하고, 시작보다 빠르면 시작으로 보정
                    let endDate: Date? = {
                        if didPickEndTime {
                            let merged = combinedDate(date: selectedDateOnly, time: selectedEndTimeOnly)
                            return max(merged, startDate)
                        } else {
                            return nil
                        }
                    }()

                    // 3) 제목/아이콘/내용 정리: 제목이 비어있으면 기존 제목 유지
                    let titleToSave = editableTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? title : editableTitle
                    let iconToSave = selectedIcon
                    let contentToSave = content

                    // 4) 저장 및 닫기 처리
                    Task {
                        // 외부 콜백이 주어졌으면 먼저 호출
                        onConfirm?(startDate, endDate, contentToSave)

                        // ViewModel에 변경사항 반영 (updateConfirmed 메서드는 VM에 구현되어 있어야 함)
                        await vm.updateConfirmed(
                            documentId: confirmedDocumentId,
                            title: titleToSave,
                            icon: iconToSave,
                            finalDate: startDate,
                            finalEndDate: endDate,
                            description: contentToSave
                        )

                        dismiss()
                    }
                } label: {
                    Text("일정 수정하기")
                        .frame(maxWidth: .infinity)
                }
            
        .floatingCapsuleStyle()
        .padding()
        
        // MARK: - picker sheet 모음
        .sheet(isPresented: $showTimePicker) {
            VStack(spacing: 12) {
                HStack {
                    Button("취소") {
                        showTimePicker = false
                    }
                    .foregroundStyle(Color(Constants.Colors.textColor))

                    Spacer()
                    Button("완료") {
                        didPickTime = true
                        // 시작 시간 선택 시, 종료 시간이 아직 없으면 같은 시각으로 초기화
                        if !didPickEndTime { selectedEndTimeOnly = selectedTimeOnly }
                        showTimePicker = false
                    }
                    .foregroundStyle(Color(Constants.Colors.textColor))

                }
                .padding(.horizontal)
                .padding(.top, 12)
                
                DatePicker("", selection: $selectedTimeOnly, displayedComponents: [.hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .tint(Constants.Colors.primaryColor)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)
                
                Spacer(minLength: 12)
            }
            .presentationDetents([.height(320), .medium])
        }
        .sheet(isPresented: $showEndTimePicker) {
            VStack(spacing: 12) {
                HStack {
                    Button("종료시간 없음") {
                        // 종료 시간 선택 해제
                        didPickEndTime = false
                        showEndTimePicker = false
                    }
                    .foregroundStyle(Color(Constants.Colors.textColor))
                    Spacer()
                    Button("완료") {
                        // 종료 시간은 시작 시간과 동일하거나 이후여야 함
                        let start = selectedTimeOnly
                        if selectedEndTimeOnly < start {
                            selectedEndTimeOnly = start
                        }
                        didPickEndTime = true
                        showEndTimePicker = false
                    }
                    .foregroundStyle(Color(Constants.Colors.textColor))

                }
                .padding(.horizontal)
                .padding(.top, 12)

                DatePicker("", selection: $selectedEndTimeOnly, displayedComponents: [.hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .tint(Constants.Colors.primaryColor)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)

                Spacer(minLength: 12)
            }
            .presentationDetents([.height(320), .medium])
        }
        .sheet(isPresented: $showDatePicker) {
            VStack(spacing: 12) {
                HStack {
                    Button("취소") {
                        showDatePicker = false
                    }
                    .foregroundStyle(Color(Constants.Colors.textColor))
                    Spacer()
                    Button("다음") {
                        didPickDate = true
                        showDatePicker = false
                        // 날짜 선택 후 시간 선택으로 이어서 표시
                        showTimePicker = true
                    }
                    .foregroundStyle(Color(Constants.Colors.textColor))

                }
                .padding(.horizontal)
                .padding(.top, 12)

                DatePicker("", selection: $selectedDateOnly, displayedComponents: [.date])
                    .datePickerStyle(.graphical)
                    .tint(Constants.Colors.primaryColor)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)

                Spacer(minLength: 12)
            }
            .presentationDetents([.medium, .large])
        }
        // 예정일자 선택 다이얼로그 (버튼 탭 시 표시)
        .confirmationDialog("날짜 선택", isPresented: $showDateChoice, titleVisibility: .visible) {
            ForEach(expectedDates, id: \.self) { date in
                Button(DateFormatter.pendingSchedule.string(from: date)) {
                    selectedDateFromExpected = date
                    selectedDateOnly = Calendar.current.startOfDay(for: date) // 날짜 상태 동기화
                    // 날짜 선택 후 시간 피커를 이어서 열기
                    showTimePicker = true
                }
                .foregroundStyle(Color(Constants.Colors.textColor))

            }
            Button("취소", role: .cancel) { }
        }
        
        .hideKeyboardOnTapTap()
        //스와이프-뒤로 제스처 활성화
        .background(EnableSwipeBack())
        .customBackButton(title: "", color: Constants.Colors.primaryColor, hideTabBar: false)
        .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: false) // 진입 시 숨김, 뒤로가기 복원책임없음
        
        // MARK: - 네비게이션 바 그림자 or 헤어라인 삭제
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // 제목 색상 변경: principal 자리에 직접 커스텀 텍스트 뷰를 넣어 색상 지정
            ToolbarItem(placement: .principal) {
                Text("일정 수정하기")
                    .font(.headline) // 시스템 타이틀 대비 가독성 유지
                    .foregroundColor(Constants.Colors.primaryColor) // 원하는 색상 적용
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
            .scrollContentBackground(.hidden)
        .navigationBarHidden(false)
        .toolbar(.hidden, for: .bottomBar)
        .toolbarBackground(Color(Constants.Colors.tintColor), for: .navigationBar)
        
    }
}

//#Preview {
//    ConfirmedScheduleDetailEditView()
//}
