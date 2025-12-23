import SwiftUI


// MARK: - 바로 확정하기 뷰

struct DirectConfirmScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    
    // 부모에서 전달: 제목(선택), 예정일자들, 초기 일정내용, 확정 콜백
    let pendingDocumentId: String    //어떤 조율일정을 확정하는지 식별하기 위한 Firestore 문서 ID
    
    let initialTitle: String
    @State private var inputTitle: String
    let expectedDates: [Date]
    let initialContent: String
    
    // 콜백 시그니처 변경
    var onConfirm: ((Date, Date?, String) -> Void)? // (시작, 종료?, 내용)
    // 내부 상태: 날짜/시간 선택 및 내용 편집
    @State private var selectedDateOnly: Date
    @State private var selectedTimeOnly: Date
    // 종료 시간 선택(옵셔널)
    @State private var selectedEndTimeOnly: Date = Date()
    @State private var didPickEndTime: Bool = false
    // 종료 시간이 시작 시간보다 빠른 경우 알림 표시용
    @State private var showEndTimeInvalidAlert: Bool = false
    // 예정일자 목록에서 사용자가 직접 고른 날짜 (미리 선택 방지용)
    @State private var selectedDateFromExpected: Date? = nil
    @State private var content: String

    // 일정 성격 아이콘 선택 상태
    @State private var selectedIcon: ScheduleIcon? = nil
    
    @FocusState private var isTitleFocused: Bool
    @State private var isEditing: Bool = false
    @StateObject private var vm = ConfirmedScheduleViewModel() // MVVM: View → ViewModel → Repository(파사드) 간접 의존
    
    // 초기화에서 기본 선택값 세팅
    init(
        pendingDocumentId: String,
        initialTitle: String,
        expectedDates: [Date],
        initialContent: String,
        onConfirm: ((Date, Date?, String) -> Void)? = nil
    ) {
        self.pendingDocumentId = pendingDocumentId
        // 예정일자 정렬(오름차순)
        let sorted = expectedDates.sorted()
        
        self.initialTitle = initialTitle
        self.expectedDates = sorted
        self.initialContent = initialContent
        self.onConfirm = onConfirm
        
        // 기본 기준 날짜: 예정일자가 있으면 첫 번째, 없으면 오늘
        let baseDate = sorted.first ?? Date()
        
        // 상태 프로퍼티 초기값 세팅
        _selectedDateOnly = State(initialValue: baseDate)
        _selectedTimeOnly = State(initialValue: baseDate) // 시간 전용으로 사용
        _content = State(initialValue: initialContent)
        _inputTitle = State(initialValue: initialTitle)
    }
    
    @State private var showTimePicker: Bool = false   // 시간 선택 시트 표시 여부
    @State private var showEndTimePicker: Bool = false   // 종료 시간 선택 시트 표시 여부
    @State private var didPickTime: Bool = false      // 시간 선택 완료 여부
    @State private var showDatePicker: Bool = false     // 날짜 선택 시트 표시 여부 (예정일자 없음용)
    @State private var didPickDate: Bool = false        // 날짜 선택 완료 여부 (예정일자 없음용)
    // 예정일자가 있어도 처음엔 버튼만 보이고, 탭하면 날짜 선택 다이얼로그 → 시간 피커 순으로 진행
    @State private var showDateChoice: Bool = false
    
    var body: some View {
        
        NavigationStack{
            // MARK: - 제목 입력 (부모 없음/제목 미제공 대비)
            VStack(alignment: .center, spacing: 8) {
                if isEditing {
                    HStack {
                        TextField("", text: $inputTitle, onCommit: {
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
                        let displayTitle = inputTitle.isEmpty ? "제목을 입력하세요" : inputTitle
                        let displayColor = inputTitle.isEmpty ? Color.gray.opacity(0.5) : Constants.Colors.primaryColor
                        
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
            
            
            
            
            
            
            // MARK: - 일정 설정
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
                
                
                // MARK: 날짜/시간 섹션
                VStack(alignment: .center, spacing: 12) {
                    Text("날짜 및 시간 지정")
                        .foregroundColor(Constants.Colors.textColor)
                    VStack(spacing: 12) {
                        //예정일자가 없는 경우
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
                        
                        // 시간이 선택되었으면 선택된 시간 배지 노출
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
                
                // MARK: 일정내용 섹션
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
            
            //  selectedIcon.rawValue 를 Firestore 필드로 저장하거나, 상위 onConfirm 콜백에 함께 전달 가능
            // MARK: - 확정버튼
            Button {
                let currentGroupId = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
                guard !currentGroupId.isEmpty else { return }
                
                let baseDate: Date = expectedDates.isEmpty
                ? selectedDateOnly
                : (selectedDateFromExpected ?? selectedDateOnly)
                let finalDate = combinedDate(date: baseDate, time: selectedTimeOnly)
                
                // 유효성: 종료 시간이 선택된 경우 시작 ≤ 종료 검증
                if didPickEndTime {
                    let candidateEnd = combinedDate(date: baseDate, time: selectedEndTimeOnly)
                    if candidateEnd < finalDate {
                        // 종료가 시작보다 빠르면 알림 표시하고 조기 종료
                        showEndTimeInvalidAlert = true
                        return
                    }
                }
                
                if pendingDocumentId.isEmpty {
                    // ✅ 조율 문서 없이 +에서 시작한 경우 → 바로 생성
                    Task {
                        do {
                            // MVVM: View → ViewModel → Repository(파사드) 순으로 위임
                            try await vm.createConfirmedDirect(
                                groupId: currentGroupId,
                                title: inputTitle,
                                description: content,
                                finalDate: finalDate,
                                finalEndDate: didPickEndTime ? combinedDate(date: baseDate, time: selectedEndTimeOnly) : nil,
                                icon: selectedIcon,
                                // 생성자 UID: currentUserData.id 사용(앱 전역 UID 기준 통일)
                                createdByUid: AuthManager.shared.currentUserData?.id ?? ""
                            )
                            dismiss()
                        } catch {
                            print("[DirectCreate Confirmed] error:", error)
                        }
                    }
                } else {
                    // 기존 경로: 조율 → 확정 이동
                    let payload = ConfirmedSchedulePayload(
                        groupId: currentGroupId,
                        documentId: pendingDocumentId,
                        title: inputTitle,
                        finalDate: finalDate,
                        finalEndDate: didPickEndTime ? combinedDate(date: baseDate, time: selectedEndTimeOnly) : nil,
                        content: content,
                        icon: selectedIcon,
                        confirmFlag: true,
                        createdByUid: AuthManager.shared.currentUserData?.id ?? "" // 조율일정 생성자 uid 저장
                    )
                    NotificationCenter.default.post(name: .didConfirmSchedule, object: payload)
                    onConfirm?(
                        finalDate,
                        didPickEndTime ? combinedDate(date: baseDate, time: selectedEndTimeOnly) : nil,
                        content
                    )
                    dismiss()
                }
            } label: {
                Text("일정 확정하기")
                    .frame(maxWidth: .infinity)
            }
            .floatingCapsuleStyle()
            .padding()
            .disabled(!canConfirm)
            
            .customBackButton(title: "", color: Constants.Colors.primaryColor, hideTabBar: true)
            .manageTabBarDepth(hideOnAppear: true, restoreOnDisappear: true) // 진입 시 숨김, 뒤로가면 복원
            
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
            //스와이프-뒤로 제스처 활성화
            .background(EnableSwipeBack())
            .hideKeyboardOnTapTap()

            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // 제목 색상 변경: principal 자리에 직접 커스텀 텍스트 뷰를 넣어 색상 지정
                ToolbarItem(placement: .principal) {
                    Text("일정 바로 확정하기")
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
            
     
            // 상단 안전영역까지 배경을 확장해 색 경계선이 보이지 않도록 처리
//            .background(Color(Constants.Colors.tintColor).ignoresSafeArea(edges: .top))
            .alert("종료 시간이 시작 시간보다 빠릅니다", isPresented: $showEndTimeInvalidAlert) {
                Button("확인", role: .cancel) { }
            } message: {
                Text("종료 시간은 시작 시간과 같거나 이후여야 합니다.")
            }
        }

    }
    
    private var isTitleValid: Bool {
        !inputTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    private var canConfirm: Bool {
        guard isTitleValid else { return false }
        if expectedDates.isEmpty {
            return didPickDate && didPickTime
        } else {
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


struct ConfirmedTimeFormatter {
    //시작/끝 시간이 모두 있으면 "HH:mm~HH:mm", 아니면 시작만
    static func timeLine(start: Date, end: Date?) -> String {
        if let end { return "\(DateFormatter.hm.string(from: start))~\(DateFormatter.hm.string(from: end))" }
        return DateFormatter.hm.string(from: start)
    }

    //     "yyyy.MM.dd E   HH:mm~HH:mm" 형태로 합성
    static func dateAndTimeLine(date: Date, end: Date?) -> String {
        let d = DateFormatter.pendingSchedule.string(from: date)
        let t = timeLine(start: date, end: end)
        return "\(d)   \(t)"
    }
}

