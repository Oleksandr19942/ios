//
//  DYNotificationBannerSettings.swift
//  2ndOpinion
//
//  Created by Nikandr on 14.08.2024.
//

import Foundation
import SwiftUI

internal typealias Shadow = (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat)

internal struct DYNotificationBannerSettings {

    var titleFont: Font = .headline
    var messageFont: Font = .body
    var textColor: Color = .primary

    var imageMaxHeight: CGFloat? = 40
    var imageMaxWidth: CGFloat? = 40
    var imageContentMode: ContentMode = .fit
    var imageRenderingMode: Image.TemplateRenderingMode = .template
    var imageColor: Color? = .primary
    
    var infoBannerBackgroundGradient: LinearGradient =  LinearGradient(colors: [.blue], startPoint: .top, endPoint: .bottom)
    var successBannerBackgroundGradient: LinearGradient =  LinearGradient(colors: [.green], startPoint: .top, endPoint: .bottom)
    var warningBannerBackgroundGradient: LinearGradient = LinearGradient(colors: [.yellow], startPoint: .top, endPoint: .bottom)
    var errorBannerBackgroundGradient: LinearGradient = LinearGradient(colors: [.red], startPoint: .top, endPoint: .bottom)
    var dropShadow: Shadow? = nil
    var cornerRadius: CGFloat = 0
    
    func gradientFor(notificationType:  DYNotificationType)->LinearGradient {
        switch notificationType {
            case .error:
                return self.errorBannerBackgroundGradient
            case .success:
                return self.successBannerBackgroundGradient
            case .warning:
                return self.warningBannerBackgroundGradient
            default:
                return self.infoBannerBackgroundGradient
        }
    }
}
