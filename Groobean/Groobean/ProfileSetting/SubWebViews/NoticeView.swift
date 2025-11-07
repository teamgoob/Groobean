//
//  NoticeView.swift
//  Groobean
//
//  Created by 박선린 on 8/2/25.
//

import SwiftUI

struct NoticeView: View {
    let noticeURL: URL = URL(string:"https://cosmic-crayon-e07.notion.site/2a477cced03380b18eaeed9206691a68?source=copy_link")!
    
    var body: some View {
        WebViewScreen(url: noticeURL, title: "공지사항")
    }
}

#Preview {
        NoticeView()
}
 

