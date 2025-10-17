//
//  ㅇ.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI


struct PrivacyPolicyView: View {
    let privacyPolicyURL:URL = URL(string: "https://interesting-amount-1e3.notion.site/Groobean-28b82e4b6cdd80c090ecdc2ab61bda3d?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: privacyPolicyURL, title: "개인정보 처리방침")
        
    }
}

#Preview {
    PrivacyPolicyView()
}
