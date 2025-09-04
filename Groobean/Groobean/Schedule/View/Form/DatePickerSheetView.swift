//
//  DatePickerSheetView.swift
//  Groobean
//
//  Created by kaeun on 8/22/25.
//
import SwiftUI
import UIKit // 햅틱 피드백 사용을 위한 UIKit 임포트

struct DatePickerSheetView: View {
    var title: String
    @Binding var date: Date
    @Binding var isPresented: Bool
    
    // 완료 시 선택된 날짜를 전달하기 위한 선택적 콜백
    var onConfirm: ((Date) -> Void)? = nil
    
    // 초기화 단계에서 바인딩 값으로 버퍼를 세팅하여 onAppear 시 변경 이벤트가 발생해 시트가 즉시 닫히는 문제를 방지
    init(title: String, date: Binding<Date>, isPresented: Binding<Bool>, onConfirm: ((Date) -> Void)? = nil) {
        self.title = title
        self._date = date
        self._isPresented = isPresented
        self.onConfirm = onConfirm
        // tempSelection을 초기 바인딩 값으로 즉시 초기화 (onAppear에서 세팅하지 않음)
        self._tempSelection = State(initialValue: date.wrappedValue)
    }
    
    // DatePicker의 내부 선택값을 임시로 저장하는 버퍼 상태 (모델과 직접 바인딩하지 않음)
    @State private var tempSelection: Date = Date()

    // 한국어 주석: 완료 버튼 활성/비활성 계산 (선택값이 변경되었을 때만 활성화)
    private var hasChanged: Bool { tempSelection != date }


    var body: some View {
        VStack(spacing: 16) {
            // 그래픽 데이트피커
            DatePicker(
                title,
                // 외부 모델과 직접 바인딩하지 않고 임시 상태(tempSelection)에 바인딩
                selection: $tempSelection,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
            .tint(Constants.Colors.primaryColor)
            .labelsHidden()
            .padding(.horizontal)
            .onChange(of: tempSelection) { _, _ in
                // 값 변경 시 추가 동작 없음 (햅틱 제거)
            }
            // 완료 버튼: 변경이 있을 때만 활성화
            Button(action: {
                // 최종 선택값을 외부 바인딩에 반영
                date = tempSelection
                // 필요 시 콜백으로 선택값 전달
                onConfirm?(tempSelection)
                // 애니메이션/트랜잭션 간섭을 피하기 위해 메인 큐에서 닫기
                DispatchQueue.main.async {
                    isPresented = false
                }
            }) {
                // 전체 영역을 커스텀 레이블로 구성: 배경 + 텍스트를 하나의 뷰로
                RoundedRectangle(cornerRadius:16)
                    .fill(hasChanged ? Constants.Colors.tintColor : Color.gray.opacity(0.3))
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .overlay(
                        Text("완료")
                            .fontWeight(.semibold)
                            .foregroundColor(hasChanged ? Constants.Colors.primaryColor : .white.opacity(0.6))
                    )
                    .shadow(
                        color: hasChanged ? Color.black.opacity(0.25) : Color.clear,
                        radius: hasChanged ? 4 : 0,
                        x: 0,
                        y: hasChanged ? 2 : 0
                    )
            }
            .buttonStyle(.plain) // 기본 버튼 배경 제거(겹침 방지)
            .contentShape(Rectangle()) // 터치 영역을 배경 전체로 확장
            .disabled(!hasChanged)
            .animation(.default, value: hasChanged)
            .padding(.horizontal, 30)
        }
        .padding(.top, 12)
        // 닫힘/업데이트 간섭 최소화
        .transaction { $0.disablesAnimations = true }
        .presentationDetents([.medium])
        // 시트 드래그 인디케이터 표시(선택 사항)
        .presentationDragIndicator(.visible)
    }
}
