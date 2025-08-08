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
        
        VStack(alignment: .center, spacing: 12) {
            Text("예정일자")
                .font(.headline)

            ForEach(formData.expectedDates.indices, id: \.self) { index in
                Button(action: {
                    isShowingDatePicker = true
                    selectedDateIndex = index
                }) {
                    HStack(alignment: .center) {
                        Text(dateFormatter.string(from: formData.expectedDates[index]))
                            .foregroundColor(Constants.Colors.textColor)
                            .padding(.vertical, 12)
//                        Spacer()
                        Button(action: {
                            formData.expectedDates.remove(at: index)
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.horizontal, 45)
                    .frame(maxWidth: .infinity)
//                    .frame(height: 60)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Constants.Colors.primaryColor.opacity(0.3), lineWidth: 2)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }

            DashedDivider()
            
            
            Button(action: {
                formData.expectedDates.append(Date())
            }) {
                
                Image("AddButton-circle-outline")
                    .foregroundColor(Constants.Colors.primaryColor)
                    .font(.title2)
                    .padding(.top, 8)
            }
        }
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
        
        
        
    }
}

#Preview {
    PendingScheduleDetailView()
}
