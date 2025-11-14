//
//  ㅇ.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI


struct PrivacyPolicyView: View {
    let privacyPolicyURL:URL = URL(string: "https://cosmic-crayon-e07.notion.site/2a477cced03380cfa079d637d3c63503?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: privacyPolicyURL, title: "개인정보 처리방침")
        
    }
}

#Preview {
    PrivacyPolicyView()
}
