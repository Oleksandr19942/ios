//
//  DYNotificationBanner.swift
//  2ndOpinion
//
//  Created by Nikandr on 14.08.2024.
//

import Foundation
import SwiftUI

public struct DYNotificationBanner: View {
    
    @ObservedObject var viewModel = SecondOpinionApp().viewModel
    var notification: DYNotification
    var settings: DYNotificationBannerSettings = DYNotificationBannerSettings()
    let frameWidth: CGFloat
    
    #if os(iOS)
    let topSafeArea: CGFloat = UIApplication.shared.windows.first?.safeAreaInsets.top ?? 0
    let bottomSafeArea: CGFloat = UIApplication.shared.windows.first?.safeAreaInsets.bottom ?? 0
    #else
    let topSafeArea: CGFloat = NSApplication.shared.windows.first?.contentView?.safeAreaInsets.top ?? 0
    let bottomSafeArea: CGFloat = NSApplication.shared.windows.first?.contentView?.safeAreaInsets.bottom ?? 0
    #endif
    
    public init(notification: DYNotification, frameWidth: CGFloat) {
  
        self.notification = notification
        self.frameWidth = frameWidth
    }
    
    public var body: some View {
            HStack(spacing: 5) {
                
                Spacer()
                
                if let image = notification.image {
                    image.renderingMode(settings.imageRenderingMode).resizable().aspectRatio(contentMode: settings.imageContentMode).frame(maxWidth: settings.imageMaxWidth, maxHeight: settings.imageMaxHeight).foregroundColor(settings.imageColor).padding(.horizontal, 10)
                    
                }
                VStack(alignment: .leading, spacing:5) {
                    if let title = notification.title {
                        Text(title).font(settings.titleFont)
                    }
                    Text(viewModel.counter.toTimeString()).font(settings.messageFont).fixedSize(horizontal: false, vertical: true)
                }.foregroundColor(settings.textColor)
                
                Spacer()
                
            }.padding(.top, notification.displayEdge == .top ?  topSafeArea : 5)
                .padding(.bottom, notification.displayEdge == .bottom ?  bottomSafeArea : 5)
                .padding(8)
                .frame(width: frameWidth)
                .background(settings.gradientFor(notificationType: notification.type))
                .clipShape(backgroundShape)
                .shadow(color: settings.dropShadow?.color ?? .clear, radius: settings.dropShadow?.radius ?? 0, x: settings.dropShadow?.x ?? 0, y: settings.dropShadow?.y ?? 0)
        
    }
    
    var backgroundShape: some Shape {
        let topCorner: CGFloat = notification.displayEdge != .top ? settings.cornerRadius :  0
        let bottomCorner: CGFloat = notification.displayEdge != .bottom ? settings.cornerRadius : 0
        
        return RoundedCornerRectangle(tl: topCorner, tr: topCorner, bl: bottomCorner, br: bottomCorner)
    }
}

public extension View where Self == DYNotificationBanner {
    
    func text(titleFont: Font = .headline, messageFont: Font = .body, color: Color = .primary)->DYNotificationBanner {
        
        var modView = self
        modView.settings.titleFont = titleFont
        modView.settings.messageFont = messageFont
        modView.settings.textColor = color
        return modView
        
    }
    
    func image(maxHeight: CGFloat? = 40, maxWidth: CGFloat? = 40, contentMode: ContentMode = .fit, renderingMode: Image.TemplateRenderingMode = .template, color: Color? = .primary)->DYNotificationBanner {
        var modView = self
        modView.settings.imageMaxWidth = maxWidth
        modView.settings.imageMaxHeight = maxHeight
        modView.settings.imageContentMode = contentMode
        modView.settings.imageRenderingMode = renderingMode
        modView.settings.imageColor = color
        return modView
    }
    
    func backgroundGradientForNotificationType(info: LinearGradient = LinearGradient(colors: [.blue], startPoint: .top, endPoint: .bottom), success: LinearGradient = LinearGradient(colors: [.green], startPoint: .top, endPoint: .bottom), warning: LinearGradient = LinearGradient(colors: [.yellow], startPoint: .top, endPoint: .bottom), error: LinearGradient = LinearGradient(colors: [.red], startPoint: .top, endPoint: .bottom))-> DYNotificationBanner {
        
        var modView = self
        modView.settings.infoBannerBackgroundGradient = info
        modView.settings.successBannerBackgroundGradient = success
        modView.settings.warningBannerBackgroundGradient = warning
        modView.settings.errorBannerBackgroundGradient = error
        return modView
        
    }
    
    func cornerRadius(_ radius: CGFloat = 0)->DYNotificationBanner {
        var modView = self
        modView.settings.cornerRadius = radius
        return modView
    }
    
    func dropShadow(color: Color = .clear, radius: CGFloat = 5, x: CGFloat = 0, y: CGFloat = 5)->DYNotificationBanner {
        var shadow: Shadow?
        if color != .clear {
            shadow = Shadow(color: color, radius: radius, x: x, y: y)
        }
        var modView = self
        modView.settings.dropShadow = shadow
        return modView
    }
}

struct DYNotificationBanner_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            VStack {
                DYNotificationBanner(notification: DYNotification(title: "Cool Lorem Ipsum", message: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.", image: Image(systemName: "checkmark.circle"), displayEdge: .top), frameWidth: min(450, proxy.size.width))
                    
            }
            .edgesIgnoringSafeArea(.all)
        }
    }
}

#if canImport(AppKit)
extension NSWindow {
    var titlebarHeight: CGFloat {
        frame.height - contentRect(forFrameRect: frame).height
    }
}
#endif
