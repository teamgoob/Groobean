//
//  ContentView.swift
//  Groobean
//
//  Created by 최명수 on 7/22/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        switch AuthManager.shared.isLoggedIn {
        case nil:
            LoginCheckingView()
        case true:
            MainTabView()
        case false:
            LoginView()
        case .some(_):
            LoginCheckingView()
        }
    }
}

#Preview {
    ContentView()
}
