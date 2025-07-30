//
//  SignUpView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 회원 가입 화면
struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Text("SignUpView")
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .tint(Constants.Colors.tintColor)
                    }
                }
            }
    }
}

#Preview {
    SignUpView()
}
