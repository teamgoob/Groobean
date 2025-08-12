//
//  ㅇ.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI


struct PrivacyPolicyView: View {
    let privacyPolicyURL:URL = URL(string: "https://ubiquitous-angelfish-b58.notion.site/e5bdfaa836f4481a8b8fdc9aa939ad6a")!
    
    var body: some View {
        WebViewScreen(url: privacyPolicyURL, title: "개인정보 처리방침")
        
    }
}

#Preview {
    PrivacyPolicyView()
}
