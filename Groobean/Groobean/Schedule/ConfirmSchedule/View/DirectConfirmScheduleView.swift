////
////  DirectConfirmScheduleView.swift
////  Groobean
////
////  Created by kaeun on 10/17/25.
////
//
//import Foundation
////
////  ConfirmScheduleView.swift
////  Groobean
////
////  Created by kaeun on 9/19/25.
////
//
//import SwiftUI
//
//// MARK: - 확정 알림 노티 이름 + 페이로드
//extension Notification.Name {
//    static let didConfirmSchedule = Notification.Name("didConfirmSchedule")
//}
//
///// 확정 완료 시 노티로 전달할 페이로드
//struct ConfirmedSchedulePayload {
//    let pendingDocumentId: String   // 조율일정의 문서 ID (삭제 대상)
//    let title: String               // 확정 제목
//    let finalDate: Date             // 확정된 날짜+시간
//    let content: String             // 확정 메모/내용
//    let icon: ScheduleIcon?         // 일정 성격 아이콘 (선택 안 했으면 nil)
//}
//
//
//
//// MARK: - 확정일정 뷰 (예정일자 중 하나를 날짜 선택 + 시간 지정하여 확정)
//// - 부모가 조율일정에서 넘겨준 예정일자 배열과 일정내용을 바탕으로 확정일정을 생성
//// - 예정일자가 비어있다면 사용자가 날짜+시간을 1개 직접 추가할 수 있음
//// - "일정 확정하기" 버튼 탭 시 onConfirm 콜백으로 (확정된 Date, 내용) 전달 → 부모가 리스트 이동 처리
//struct ConfirmScheduleView: View {
//    @Environment(\.dismiss) private var dismiss
//    
//    // 부모에서 전달: 제목(선택), 예정일자들, 초기 일정내용, 확정 콜백
//    let pendingDocumentId: String    //어떤 조율일정을 확정하는지 식별하기 위한 Firestore 문서 ID
//    
//    let title: String
//    let expectedDates: [Date]
//    let initialContent: String
//    var onConfirm: ((Date, String) -> Void)?
//    
//    // 내부 상태: 날짜/시간 선택 및 내용 편집
//    @State private var selectedDateOnly: Date
//    @State private var selectedTimeOnly: Date
//    @State private var content: String
//    
//    // 일정 성격 아이콘 선택 상태
//    @State private var selectedIcon: ScheduleIcon? = nil
//    
//    
//    // 초기화에서 기본 선택값 세팅
//    init(
//        pendingDocumentId: String,
//        title: String,
//        expectedDates: [Date],
//        initialContent: String,
//        onConfirm: ((Date, String) -> Void)? = nil
//    ) {
//        self.pendingDocumentId = pendingDocumentId
//        // 예정일자 정렬(오름차순)
//        let sorted = expectedDates.sorted()
//        
//        self.title = title
//        self.expectedDates = sorted
//        self.initialContent = initialContent
//        self.onConfirm = onConfirm
//        
//        // 기본 기준 날짜: 예정일자가 있으면 첫 번째, 없으면 오늘
//        let baseDate = sorted.first ?? Date()
//        
//        // 상태 프로퍼티 초기값 세팅
//        _selectedDateOnly = State(initialValue: baseDate)
//        _selectedTimeOnly = State(initialValue: baseDate) // 시간 전용으로 사용
//        _content = State(initialValue: initialContent)
//    }
//    
//    @State private var showTimePicker: Bool = false   // 시간 선택 시트 표시 여부
//    @State private var didPickTime: Bool = false      // 시간 선택 완료 여부
//    
//    var body: some View {
//        
//        
//        // MARK: - 조율 일정에서 받아온 타이틀
//        VStack(spacing: 2) {
//            Text(title) // 조율일정에서 받아온 타이틀
//                .font(.title2).fontWeight(.semibold)
//                .foregroundColor(Constants.Colors.textColor)
//                .frame(maxWidth: .infinity, alignment: .center)
//                .lineLimit(1)            // 한 줄로 제한
//                .truncationMode(.tail)   // 길면 말줄임표 처리
//                .padding(.top, 8)
//                .padding(.vertical, 30)
//                .padding(.horizontal, 30)
//        }
//        
//        ScrollView(.vertical, showsIndicators: false) {
//            // MARK: - 일정 타입 선택
//            
//            VStack(alignment: .center, spacing: 12){
//                Text("일정 속성 선택")
//                    .foregroundColor(Constants.Colors.textColor)
//                
//                VStack {
//                    ConfirmTypeView(selectedIcon: $selectedIcon)
//                        .frame(height: 80)
//                }
//                .background(
//                    RoundedRectangle(cornerRadius: 12)
//                        .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
//                        .fill(Color.white)
//                )
//            }
//            
//            // MARK: 날짜/시간 섹션
//            
//            VStack(alignment: .center, spacing: 12) {
//                Text("날짜 및 시간 지정")
//                    .foregroundColor(Constants.Colors.textColor)
//                VStack(spacing: 12) {
//                    if expectedDates.isEmpty {
//                        // 예정일자가 없는 경우: 날짜+시간을 한 번에 추가
//                        DatePicker("날짜 및 시간 지정", selection: $selectedDateOnly, displayedComponents: [.date, .hourAndMinute])
//                            .datePickerStyle(.graphical)
//                            .labelsHidden()
//                            .onChange(of: selectedDateOnly) {
//                                // 날짜+시간을 함께 받는 경우, 내부적으로 시간 전용 상태도 동기화
//                                selectedTimeOnly = selectedDateOnly
//                            }
//                    } else {
//                        // 예정일자가 있는 경우: 날짜는 목록에서 고르고, 시간은 별도로 지정
//                        Picker(selection: $selectedDateOnly, label: EmptyView()) {
//                            ForEach(expectedDates, id: \.self) { date in
//                                Text(DateFormatter.pendingSchedule.string(from: date))
//                                    .tag(date)
//                                    .foregroundColor(.black)
//                            }
//                        }
//                        .pickerStyle(.menu) // 드롭다운 메뉴 형태
//                        .labelsHidden()     // "날짜" 같은 라벨 숨김
//                        .tint(Color(Constants.Colors.textColor))
//                        .onChange(of: selectedDateOnly) {
//                            showTimePicker = true
//                        }
//                        if didPickTime {
//                            Text(DateFormatter.timeOnly.string(from: selectedTimeOnly))
//                                .foregroundColor(Constants.Colors.textColor)
//                                .frame(maxWidth: .infinity, alignment: .center)
//                                .padding()
//                                .background(
//                                    RoundedRectangle(cornerRadius: Constants.CornerRadius.block)
//                                        .fill(Color(Constants.Colors.primaryColor))
//                                    
//                                )
//                        }
//                        
//                    }
//                }
//                .padding(.vertical, 12)
//                .padding(.horizontal, 16)
//                .frame(maxWidth: .infinity)
//                .background(
//                    RoundedRectangle(cornerRadius: 12)
//                        .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
//                        .fill(Color.white)
//                    
//                )
//                .contentShape(Rectangle())
//                
//                
//            }
//            
//            // MARK: 일정내용 섹션
//            VStack {
//                Text("일정 소개")
//                    .foregroundColor(Constants.Colors.textColor)
//                
//                TextEditor(text: $content)
//                    .frame(minHeight: 200)
//                    .background(
//                        RoundedRectangle(cornerRadius: 12)
//                            .stroke(Constants.Colors.primaryColor.opacity(1), lineWidth: 1.5)
//                            .fill(Color.white)
//                        
//                    )
//                    .listRowInsets(EdgeInsets(top: 8, leading: 10, bottom: 8, trailing: 0))
//            }
//            .padding(.top)
//        }
//        
//        
//        
//        // 한글 주석: selectedIcon.rawValue 를 Firestore 필드로 저장하거나, 상위 onConfirm 콜백에 함께 전달 가능
//        // MARK: 확정 버튼
//        Section {
//            Button {
//                // 확정 버튼 액션 시작부에 추가
//                let currentGroupId = AuthManager.shared.currentUserData?.selectedGroupId ?? ""
//                print("현재 선택된 그룹 ID:", currentGroupId.isEmpty ? "<빈 값>" : currentGroupId)
//                
//                let finalDate = combinedDate(date: selectedDateOnly, time: selectedTimeOnly)
//                
//                
//                // 확정 완료를 노티로 전달하여 상위 리스트(ScheduleListView)에서 Firestore 이동(조율→확정) 처리
//                let payload = ConfirmedSchedulePayload(
//                    pendingDocumentId: pendingDocumentId,
//                    title: title,
//                    finalDate: finalDate,
//                    content: content,
//                    icon: selectedIcon // 한글 주석: 선택한 일정 성격을 함께 전달 (옵셔널)
//                )
//                NotificationCenter.default.post(name: .didConfirmSchedule, object: payload)
//                
//                
//                
//                onConfirm?(finalDate, content)   // 부모에게 확정 결과 전달
//                dismiss()                        // 화면 닫기
//            } label: {
//                Text("일정 확정하기")
//                    .frame(maxWidth: .infinity)
//            }
//            .buttonStyle(.borderedProminent)
//            .disabled(!canConfirm)
//        } footer: {
//            // 사용성 안내
//            Text(footerHint)
//        }
//        
//        .navigationTitle("")
//        .navigationBarTitleDisplayMode(.inline)
//        //탭바 숨김
//        .hideFloatingTabBarStacked()
//        
//        
//        .sheet(isPresented: $showTimePicker) {
//            VStack(spacing: 12) {
//                HStack {
//                    Button("취소") {
//                        showTimePicker = false
//                    }
//                    Spacer()
//                    Button("완료") {
//                        didPickTime = true
//                        showTimePicker = false
//                    }
//                }
//                .padding(.horizontal)
//                .padding(.top, 12)
//                
//                DatePicker("", selection: $selectedTimeOnly, displayedComponents: [.hourAndMinute])
//                    .datePickerStyle(.wheel)
//                    .labelsHidden()
//                    .frame(maxWidth: .infinity)
//                    .padding(.horizontal)
//                
//                Spacer(minLength: 12)
//            }
//            .presentationDetents([.height(320), .medium])
//        }
//    }
//    
//    // MARK: - 유효성: 날짜/시간 선택이 완료되어야 확정 가능
//    private var canConfirm: Bool {
//        // 예정일자가 없는 경우: selectedDateOnly(날짜+시간 동시)만 있으면 확정 가능
//        // 예정일자가 있는 경우: 날짜는 Picker로, 시간은 DatePicker로 모두 선택되어야 함
//        true
//    }
//    
//    // MARK: - 날짜와 시간 합성 유틸
//    /// 날짜(연-월-일)와 시간(시-분)을 합쳐 단일 Date로 반환
//    private func combinedDate(date: Date, time: Date) -> Date {
//        let cal = Calendar.current
//        let day = cal.dateComponents([.year, .month, .day], from: date)
//        let t = cal.dateComponents([.hour, .minute, .second], from: time)
//        
//        var comps = DateComponents()
//        comps.year = day.year
//        comps.month = day.month
//        comps.day = day.day
//        comps.hour = t.hour
//        comps.minute = t.minute
//        comps.second = t.second ?? 0
//        
//        return cal.date(from: comps) ?? date
//    }
//    
//    // MARK: - 하단 푸터 안내 문구
//    private var footerHint: String {
//        if expectedDates.isEmpty {
//            return "예정일자가 없으므로 날짜와 시간을 직접 선택해 확정합니다."
//        } else {
//            return "목록에서 날짜를 고른 뒤 시간을 지정해 확정합니다."
//        }
//    }
//}
//
//// MARK: - 미리보기
//#Preview {
//    NavigationStack {
//        ConfirmScheduleView(
//            pendingDocumentId: "demo-pending-id",
//            title: "스터디 회의",
//            expectedDates: [
//                Calendar.current.date(bySettingHour: 0, minute: 0, second: 0, of: Date())!,
//                Calendar.current.date(byAdding: .day, value: 1, to: Date())!
//            ],
//            initialContent: "안건: iOS 일정 조율 및 DB 스키마 확정",
//            onConfirm: { date, memo in
//                print("확정된 일정:", date, "내용:", memo)
//            }
//        )
//    }
//}
