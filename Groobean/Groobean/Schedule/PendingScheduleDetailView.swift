//
//  PendingScheduleDetailView.swift
//  Groobean
//
//  Created by 김가은 on 8/8/25.
//

import SwiftUI
import Combine

class PendingScheduleFormData: ObservableObject {
    @Published var title: String = ""
    @Published var expectedDates: [Date] = []
    @Published var voteStartDate: Date = Date()
    @Published var voteEndDate: Date = Date()
    @Published var description: String = ""
}


struct DashedDivider: View {
    var color: Color = .gray.opacity(0.5)
    var dash: [CGFloat] = [5]
    var lineWidth: CGFloat = 1
    var horizontalPadding: CGFloat = 30
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width - horizontalPadding * 2
                path.move(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: width, y: 0))
            }
            .stroke(style: StrokeStyle(lineWidth: lineWidth, dash: dash))
            .foregroundColor(color)
            .frame(height: lineWidth)
            .padding(.horizontal, horizontalPadding)
        }
        .frame(height: lineWidth)
    }
}

struct PendingScheduleDetailView: View {
    @ObservedObject var formData = PendingScheduleFormData()
    @State private var isEditing = false
    @State private var isShowingDatePicker = false
    @State private var selectedDateIndex: Int = 0
    
    @State private var isShowingVoteStartPicker = false
    @State private var isShowingVoteEndPicker = false
    
    // 표시용 날짜 배열 (없을 때 1개 기본 노출)
    private var displayedDates: [Date] {
        formData.expectedDates.isEmpty ? [Date()] : formData.expectedDates
    }
    
    let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()
    
    var body: some View {
        //        BackgroundStyle()
        //        LinearGradient(gradient: Gradient(colors: [Constants.Colors.primaryColor, Color.white]), startPoint: .top, endPoint: .bottom)
        
        // 일정 이름
        VStack(alignment: .center, spacing: 8) {
            if isEditing {
                // 텍스트 필드가 보이는 편집 상태
                HStack {
                    Spacer()
                    TextField("제목을 입력하세요", text: $formData.title, onCommit: {
                        isEditing = false
                    })
                    .multilineTextAlignment(.center)
                    .foregroundColor(Constants.Colors.textColor)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(8)
                    .background(Color.clear)
                    .cornerRadius(8)
                    Spacer()
                }
                
            } else {
                // 읽기 전용 상태
                ZStack(alignment: .center) {
                    HStack(alignment: .center, spacing: 4) {
                        Text(formData.title.isEmpty ? "제목을 입력하세요" : formData.title)
                            .foregroundColor(formData.title.isEmpty ? Color.gray.opacity(0.5) : Constants.Colors.textColor)
                            .fontWeight(.semibold)
                            .padding(.vertical, 12)
                            .padding(.leading, 8)
                            .font(.title2)
                        Image(systemName: "pencil")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.5))
                )
                .onTapGesture {
                    isEditing = true
                }
            }
        }
        .padding()
        
        // 예정일자 섹션 (박스 감싸기 + 기본 1개 노출)
        VStack(alignment: .center, spacing: 12) {
            Text("예정일자")
                .font(.headline)
            
            // 🔹 박스로 감싼 영역 (includes DashedDivider inside)
            VStack(spacing: 12) {
                // 날짜 목록
                ForEach(displayedDates.indices, id: \.self) { index in
                    Button(action: {
                        // 비어 있을 때(placeholder) 첫 탭 시 실제 데이터로 하나 추가하고 편집
                        if formData.expectedDates.isEmpty {
                            withAnimation(nil) {
                                formData.expectedDates.append(displayedDates[index])
                                selectedDateIndex = 0
                            }
                        } else {
                            selectedDateIndex = index
                        }
                        isShowingDatePicker = true
                    }) {
                        // 가운데 정렬: 날짜 + 휴지통을 한 덩어리로 가운데 배치
                        HStack(alignment: .center, spacing: 8) {
                            Text(dateFormatter.string(from: displayedDates[index]))
                                .foregroundColor(Constants.Colors.textColor)
                            
                            // 삭제 버튼: 기본(placeholder)에도 노출되지만 비활성화
                            Button(action: {
                                if !formData.expectedDates.isEmpty, index < formData.expectedDates.count {
                                    withAnimation(nil) {
                                        _ = formData.expectedDates.remove(at: index)
                                    }
                                }
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.gray)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .disabled(formData.expectedDates.isEmpty)
                            .opacity(formData.expectedDates.isEmpty ? 0.4 : 1.0)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity) // 캡슐 자체를 가로 전체로 확장
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Constants.Colors.primaryColor.opacity(0.3), lineWidth: 1.5)
                        )
                        .contentShape(Rectangle()) // 확장된 영역 탭 가능
                        
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // 구분선
                DashedDivider()
                
                // 박스 내부에 포함되는 추가 버튼 (가운데 정렬)
                Button(action: {
                    withAnimation(nil) {
                        formData.expectedDates.append(Date())
                    }
                }) {
                    Image("addbutton-circle-outline")
                        .foregroundColor(Constants.Colors.primaryColor)
                        .font(.title2)
                        .padding(.vertical, 4)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Constants.Colors.primaryColor.opacity(0.25), lineWidth: 2)
                    )
            )
            .animation(nil, value: formData.expectedDates)
        }
        .transaction { $0.disablesAnimations = true }
        .padding(.horizontal, 30)
        
        .sheet(isPresented: $isShowingDatePicker) {
            if selectedDateIndex < formData.expectedDates.count {
                DatePicker(
                    "날짜 선택",
                    selection: Binding(
                        get: { formData.expectedDates[selectedDateIndex] },
                        set: { formData.expectedDates[selectedDateIndex] = $0 }
                    ),
                    displayedComponents: [.date]
                )
                .datePickerStyle(GraphicalDatePickerStyle())
                .padding()
            }
        }
        
        // 투표 기간 섹션 (예정일자와 동일한 스타일)
        VStack(alignment: .center, spacing: 12) {
            Text("투표 기간")
                .font(.headline)

            HStack(alignment: .top, spacing: 16) {
                // 투표 시작일 박스
                Button(action: { isShowingVoteStartPicker = true }) {
                    HStack(spacing: 8) {
                        Text(dateFormatter.string(from: formData.voteStartDate))
                            .foregroundColor(Constants.Colors.textColor)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Constants.Colors.primaryColor.opacity(0.3), lineWidth: 1.5)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())

                // 투표 마감일 박스
                Button(action: { isShowingVoteEndPicker = true }) {
                    HStack(spacing: 8) {
                        Text(dateFormatter.string(from: formData.voteEndDate))
                            .foregroundColor(Constants.Colors.textColor)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Constants.Colors.primaryColor.opacity(0.3), lineWidth: 1.5)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 30)
        .padding(.top, 8)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Constants.Colors.primaryColor.opacity(0.25), lineWidth: 2)
                )
        )
        .animation(nil, value: formData.voteStartDate)
        .animation(nil, value: formData.voteEndDate)
        // 시트: 시작/마감
        .sheet(isPresented: $isShowingVoteStartPicker) {
            DatePicker(
                "투표 시작일",
                selection: $formData.voteStartDate,
                displayedComponents: [.date]
            )
            .datePickerStyle(GraphicalDatePickerStyle())
            .padding()
        }
        .sheet(isPresented: $isShowingVoteEndPicker) {
            DatePicker(
                "투표 마감일",
                selection: $formData.voteEndDate,
                displayedComponents: [.date]
            )
            .datePickerStyle(GraphicalDatePickerStyle())
            .padding()
        }
        
        
        
    }
}


 



#Preview {
    PendingScheduleDetailView()
}
