//
//  FAQFeedbackView .swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct FAQFeedbackView: View {
    let FAQFeedbackURL: URL = URL(string: "https://interesting-amount-1e3.notion.site/FAQ-Feedback-28b82e4b6cdd807f883df6f0960a3d23?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: FAQFeedbackURL, title: "FAQ/Feedback")
    }
}

#Preview {
        FAQFeedbackView()
}
