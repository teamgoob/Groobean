//
//  NoticeView.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct NoticeView: View {
    let noticeURL: URL = URL(string:"https://interesting-amount-1e3.notion.site/Groobean-28b82e4b6cdd8023be46fad8703ccd10?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: noticeURL, title: "공지사항")
    }
}

#Preview {
        NoticeView()
}
 

