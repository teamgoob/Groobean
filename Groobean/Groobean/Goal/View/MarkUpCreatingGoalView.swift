//
//  SwiftUIView.swift
//  Groobean
//
//  Created by 박선린 on 9/4/25.
//

import SwiftUI

struct MarkUpCreatingGoalView: View {
    @Binding var viewModel: MarkUpCreatingGoalViewModel
@State var isExon: Bool = true
    var body: some View {
        VStack {
            if isExon {
                    VStack {
                        HStack {
                            Text("예시")
                                .foregroundStyle(.gray)
                                .fontWeight(.bold)
                                .padding(.leading)
                            Spacer()
                            Button {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                    isExon = false
                                }
                            } label: {
                                Image(systemName: "minus.circle")
                                    .foregroundStyle(Constants.Colors.redColor)
                            }
                        }
                        HStack {
                            Text(viewModel.exText)
                                .foregroundStyle(.gray)
                                .font(.system(.body, design: .monospaced))
                                .padding(.leading)
                            Spacer()
                        }
                        
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField).stroke(Constants.Colors.lightGrayColor, lineWidth: Constants.Sizes.borderLineWidth))
                
            }
            TextEditor(text: $viewModel.inputText)
                .font(.system(.body, design: .monospaced))
                .padding()
                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.textField).stroke(Constants.Colors.lightGrayColor, lineWidth: Constants.Sizes.borderLineWidth))

        }
        .padding()
    }
}


#Preview {
    MarkUpCreatingGoalView(viewModel: .constant(MarkUpCreatingGoalViewModel()))
}
