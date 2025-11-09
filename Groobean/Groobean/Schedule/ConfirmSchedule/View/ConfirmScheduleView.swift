//
//  ConfirmScheduleView.swift
//  Groobean
//
//  Created by kaeun on 9/19/25.
//

import SwiftUI




// MARK: - 확정일정 뷰 (예정일자 중 하나를 날짜 선택 + 시간 지정하여 확정)
// - 부모가 조율일정에서 넘겨준 예정일자 배열과 일정내용을 바탕으로 확정일정을 생성
// - 예정일자가 비어있다면 사용자가 날짜+시간을 1개 직접 추가할 수 있음
// - "일정 확정하기" 버튼 탭 시 onConfirm 콜백으로 (확정된 Date, 내용) 전달 → 부모가 리스트 이동 처리
struct ConfirmedScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    
    // 부모에서 전달: 제목(선택), 예정일자들, 초기 일정내용, 확정 콜백
    let pendingDocumentId: String    //어떤 조율일정을 확정하는지 식별하기 위한 Firestore 문서 ID
    
    let title: String
    let expectedDates: [Date]
    let initialContent: String
    var onConfirm: ((Date, Date?, String) -> Void)?
    
    // 내부 상태: 날짜/시간 선택 및 내용 편집
    @State private var selectedDateOnly: Date
    @State private var selectedTimeOnly: Date
    // 예정일자 목록에서 사용자가 직접 고른 날짜 (미리 선택 방지용)
    @State private var selectedDateFromExpected: Date? = nil
    @State private var content: String

    // 일정 성격 아이콘 선택 상태
    @State private var selectedIcon: ScheduleIcon? = nil
    // 제목 편집 상태
    @State private var editableTitle: String
    
    @FocusState private var isTitleFocused: Bool
    @State private var isEditing: Bool = false

    
    // 초기화에서 기본 선택값 세팅
    init(
        pendingDocumentId: String,
        title: String,
        expectedDates: [Date],
        initialContent: String,
        onConfirm: ((Date, Date?, String) -> Void)? = nil
    ) {
        self.pendingDocumentId = pendingDocumentId
        // 예정일자 정렬(오름차순)
        let sorted = expectedDates.sorted()
        
        self.title = title
        self.expectedDates = sorted
        self.initialContent = initialContent
        self.onConfirm = onConfirm
        
        // 기본 기준 날짜: 예정일자가 있으면 첫 번째, 없으면 오늘
        let baseDate = sorted.first ?? Date()
        
        // 상태 프로퍼티 초기값 세팅
        _selectedDateOnly = State(initialValue: baseDate)
        _selectedTimeOnly = State(initialValue: baseDate) // 시간 전용으로 사용
        _content = State(initialValue: initialContent)
        // 제목 편집 초기값은 부모가 넘겨준 타이틀
        _editableTitle = State(initialValue: title)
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
        
        
        // MARK: - 조율 일정에서 받아온 타이틀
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
        
        
        ScrollView(.vertical, showsIndicators: false) {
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
                        if expectedDates.isEmpty {
                            // 예정일자가 없는 경우: 날짜 선택 시트부터 표시
                            showDatePicker = true
                        } else {
                            // 예정일자가 있는 경우: 날짜 선택 다이얼로그
                            showDateChoice = true
                        }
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
            
            
            .hideKeyboardOnTapTap()

        }
        .padding(.horizontal, 20)

        
        
        
        //  selectedIcon.rawValue 를 Firestore 필드로 저장하거나, 상위 onConfirm 콜백에 함께 전달 가능
        // MARK: 확정 버튼
        Button {
            
            // 확정 버튼 액션 시작부에 추가
            let currentGroupId = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
            print("현재 선택된 그룹 ID:", currentGroupId.isEmpty ? "<빈 값>" : currentGroupId)
            guard !currentGroupId.isEmpty else {
                print("[Confirm] groupId가 비어 있어 확정을 중단합니다.")
                return
            }
            let baseDate: Date = expectedDates.isEmpty ? selectedDateOnly : (selectedDateFromExpected ?? selectedDateOnly)
            let finalDate = combinedDate(date: baseDate, time: selectedTimeOnly)
            
            
            
            // 확정 완료를 노티로 전달하여 상위 리스트(ScheduleListView)에서 Firestore 이동(조율→확정) 처리
            let payload = ConfirmedSchedulePayload(
                groupId: currentGroupId,             // 새 필드 추가
                documentId: pendingDocumentId,       // 이름 변경
                title: editableTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                finalDate: finalDate,
                finalEndDate: didPickEndTime ? combinedDate(date: baseDate, time: selectedEndTimeOnly) : nil,
                content: content,
                icon: selectedIcon, // 선택한 일정 성격을 함께 전달 (옵셔널)
                confirmFlag: true,   // 조율일정 -> 확정일정 삭제할지말지 결정
                createdByUid: (AuthManager.shared.currentUserData?.id ?? "") // 생성자 UID는 전역 AuthManager에서 직접 주입
            )
            NotificationCenter.default.post(name: .didConfirmSchedule, object: payload)
            
            
            onConfirm?(
                finalDate,
                didPickEndTime ? combinedDate(date: baseDate, time: selectedEndTimeOnly) : nil,
                content
            )
            // 1) 현재 화면(시트/상단 스택 한 단계) 닫기
            dismiss()
            
            // 2) 루트 리스트로 복귀 요청(부모 컨테이너가 NavigationPath를 비우도록 알림)
            NotificationCenter.default.post(name: .popToMainList, object: nil)
        } label: {
            Text("일정 확정하기")
                .frame(maxWidth: .infinity)
        }
        .floatingCapsuleStyle()
        .padding()
        
        .disabled(!canConfirm)
        
        .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: false) // 진입 시 숨김, 뒤로 복원 아님

        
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
                Text("일정 확정하기")
                    .font(.headline) // 시스템 타이틀 대비 가독성 유지
                    .foregroundColor(Constants.Colors.primaryColor) // 원하는 색상 적용
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
//            .scrollContentBackground(.hidden)
        .navigationBarHidden(false)
        .toolbar(.hidden, for: .bottomBar)
        .toolbarBackground(Color(Constants.Colors.tintColor), for: .navigationBar)
        
    }
    
    // MARK: - 유효성: 날짜/시간 선택이 완료되어야 확정 가능
    private var canConfirm: Bool {
        if expectedDates.isEmpty {
            // 날짜+시간을 동시에 고르는 케이스 (그래픽 DatePicker)
            return true
        } else {
            // 예정일자가 있는 경우: 날짜를 선택했고 시간도 선택 완료해야 활성화
            return selectedDateFromExpected != nil && didPickTime
        }
    }
    
    // MARK: - 날짜와 시간 합성 유틸
    /// 날짜(연-월-일)와 시간(시-분)을 합쳐 단일 Date로 반환
    private func combinedDate(date: Date, time: Date) -> Date {
        let cal = Calendar.current
        let day = cal.dateComponents([.year, .month, .day], from: date)
        let t = cal.dateComponents([.hour, .minute, .second], from: time)
        
        var comps = DateComponents()
        comps.year = day.year
        comps.month = day.month
        comps.day = day.day
        comps.hour = t.hour
        comps.minute = t.minute
        comps.second = t.second ?? 0
        
        return cal.date(from: comps) ?? date
    }
    
    // MARK: - 하단 푸터 안내 문구
    private var footerHint: String {
        if expectedDates.isEmpty {
            return "예정일자가 없으므로 날짜와 시간을 직접 선택해 확정합니다."
        } else {
            return "목록에서 날짜를 고른 뒤 시간을 지정해 확정합니다."
        }
    }
}

#// MARK: - 네비게이션 루트로 복귀 알림 이름
#extension Notification.Name {
#    /// 확정 완료 후 메인 리스트(루트)로 복귀시키기 위한 알림
#    static let popToMainList = Notification.Name("popToMainList")
#}

#// MARK: - 미리보기
#Preview {
    NavigationStack {
        ConfirmedScheduleView(
            pendingDocumentId: "demo-pending-id",
            title: "스터디 회의",
            expectedDates: [
                Calendar.current.date(bySettingHour: 0, minute: 0, second: 0, of: Date())!,
                Calendar.current.date(byAdding: .day, value: 1, to: Date())!
            ],
            initialContent: "안건: iOS 일정 조율 및 DB 스키마 확정",
            onConfirm: { start, end, memo in
                print("확정된 일정:", start, "종료:", end as Any, "내용:", memo)
            }
        )
    }
}
