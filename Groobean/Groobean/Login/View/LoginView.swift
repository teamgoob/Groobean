//
//  LoginView.swift
//  Groobean
//
//  Created by 최명수 on 2025/7/30.
//

import SwiftUI

// MARK: - 로그인 화면
struct LoginView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Text("Login View")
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
    LoginView()
}
