//
//  FAQFeedbackView .swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct AppInfoView: View {
    let appInfoURL: URL = URL(string: "https://cosmic-crayon-e07.notion.site/2a477cced033800ca766f7c5f5b60036?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: appInfoURL, title: "앱 정보")
    }
}

#Preview {
        FAQFeedbackView()
}
