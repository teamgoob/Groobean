//
//  FAQFeedbackView .swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct FAQFeedbackView: View {
    let FAQFeedbackURL: URL = URL(string: "https://ubiquitous-angelfish-b58.notion.site/FAQ-Feedback-243535be31d380d08567cf479a014e66")!
    
    var body: some View {
        WebViewScreen(url: FAQFeedbackURL, title: "FAQ/Feedback")
    }
}

#Preview {
        FAQFeedbackView()
}
