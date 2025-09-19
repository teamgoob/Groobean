//
//  ProfileSettingViewModel.swift
//  Groobean
//
//  Created by 박선린 on 9/17/25.
//

import SwiftUI

@Observable
class ProfileSettingViewModel {
    var userData: UserData?
    init(userData: UserData?) {
        self.userData = userData 
    }
    
}
