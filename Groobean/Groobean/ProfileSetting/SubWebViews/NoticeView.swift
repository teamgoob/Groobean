//
//  NoticeView.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct NoticeView: View {
    let noticeURL: URL = URL(string:"https://ubiquitous-angelfish-b58.notion.site/Groobean-243535be31d380cd98b9f683ddbe53c4")!
    
    var body: some View {
        WebViewScreen(url: noticeURL, title: "공지사항")
    }
}

#Preview {
        NoticeView()
}
 

