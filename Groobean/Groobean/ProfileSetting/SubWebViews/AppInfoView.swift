//
//  FAQFeedbackView .swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct AppInfoView: View {
    let appInfoURL: URL = URL(string: "https://interesting-amount-1e3.notion.site/Groobean-28e82e4b6cdd800cbe7afd9430cf5ae0?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: appInfoURL, title: "앱 정보")
    }
}

#Preview {
        FAQFeedbackView()
}
