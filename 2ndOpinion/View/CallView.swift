//
//  callView.swift
//  2ndOpinion
//
//  Created by Nikandr on 05.08.2024.
//

import SwiftUI
import Combine
//import SwiftUI_NotificationBanner

struct CallView: View {
    @EnvironmentObject var notificationHandler: DYNotificationHandler
    
    var body: some View {
        Color.clear
        .ignoresSafeArea(.all)
        .notificationView(handler: notificationHandler, notificationBanner: { notification in
            DYNotificationBanner(notification: notification, frameWidth: min(450, UIScreen.main.bounds.size.width))
                .text(color: .white)
                .background(.blue)
                .frame(height: 44)
        }).statusBarHidden(true)
    }
}
