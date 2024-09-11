//
//  NotificationScene.swift
//  2ndOpinion
//
//  Created by Nikandr on 14.08.2024.
//

import SwiftUI

internal struct NotificationScene<N: View>: ViewModifier {
    @ObservedObject var notificationHandler: DYNotificationHandler
    @ObservedObject var viewModel = SecondOpinionApp().viewModel
    let animation: Animation
    var notificationView: (DYNotification)->N
    
    func body(content: Content)-> some View {
            ZStack {
                
                content

                    VStack {
                        if let notification = self.notificationHandler.currentNotification, notification.displayEdge == .bottom {
                            Spacer()
                        }
                        if let notification = self.notificationHandler.currentNotification {
                            self.notificationView(notification)
                                .onTapGesture {
                                    if notification.dismissOnTap {
                                        self.notificationHandler.remove(notification: notification, userInitiated: true) // remove the current notfication, initiated by user
                                    }
                                    notification.tapHandler?()
                                }
                                .id(notification.id)
                                .transition(AnyTransition.move(edge: notification.displayEdge))
                        }
                        
                        if let notification = self.notificationHandler.currentNotification, notification.displayEdge == .top {
                            Spacer()
                        }
                    }
                    
               
            }
            .edgesIgnoringSafeArea(.all)
            .animation(animation, value: notificationHandler.currentNotification)
            .fullScreenCover(isPresented: $viewModel.showCallpage) {
                CallPage(forceUpdate: .constant(false))
            }
    }
}

public extension View {
    
    func notificationView<N: View>(handler: DYNotificationHandler, animation: Animation = .easeInOut(duration: 0.5), notificationBanner: @escaping (DYNotification)->N)->some View {
        self.modifier(NotificationScene(notificationHandler: handler, animation: animation, notificationView:  notificationBanner))
    }
}
