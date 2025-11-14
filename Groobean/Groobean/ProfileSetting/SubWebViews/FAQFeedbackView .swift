//
//  FAQFeedbackView .swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct FAQFeedbackView: View {
    let FAQFeedbackURL: URL = URL(string: "https://cosmic-crayon-e07.notion.site/FAQ-Feedback-2a477cced03380a89dc4f17695a447f9?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: FAQFeedbackURL, title: "FAQ/Feedback")
    }
}

#Preview {
        FAQFeedbackView()
}
