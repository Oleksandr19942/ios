//
//  Notification.swift
//  2ndOpinion
//
//  Created by Nikandr on 14.08.2024.
//

import Foundation
import SwiftUI
import Combine

@Observable
public class DYNotification: Identifiable, Equatable, ObservableObject {

    public let id: String
    public var message: String
    public var title: String?
    public var image: Image?
    public let type: DYNotificationType
    public let displayDuration: TimeInterval
    public let dismissOnTap: Bool
    public let displayEdge: Edge
    public var hapticFeedbackType: UINotificationFeedbackGenerator.FeedbackType?
    public var tapHandler: (()->Void)?
    
    convenience init(
        id: String = UUID().uuidString,
        title: String? = nil,
        message: String,
        image: Image? = nil,
        type: DYNotificationType = .info,
        displayDuration: TimeInterval = 3,
        dismissOnTap: Bool = true,
        displayEdge: Edge = .top,
        hapticFeedbackType: UINotificationFeedbackGenerator.FeedbackType?,
        tapHandler: (()->Void)? = nil
    ) {
        self.init(id: id, title: title, message: message, image: image, type: type, displayDuration: displayDuration, dismissOnTap: dismissOnTap, displayEdge: displayEdge, tapHandler: tapHandler)
        self.hapticFeedbackType = hapticFeedbackType
    }
    
    public init(id: String = UUID().uuidString, title: String? = nil, message: String,  image: Image? = nil, type: DYNotificationType = .info, displayDuration: TimeInterval = 3, dismissOnTap: Bool = true, displayEdge: Edge = .top,  tapHandler: (()->Void)? = nil) {
        
        self.id = id
        self.message = message
        self.title = title
        self.image = image
        self.type = type
        self.displayDuration = displayDuration
        self.dismissOnTap = dismissOnTap
        self.displayEdge = displayEdge
        self.tapHandler = tapHandler
    }
    
    public static func == (lhs: DYNotification, rhs: DYNotification) -> Bool {
        lhs.id == rhs.id
    }
    
}

public enum DYNotificationType {
    case info, success, warning, error
}
