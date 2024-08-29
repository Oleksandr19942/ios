//
//  NotificationHandler.swift
//  2ndOpinion
//
//  Created by Nikandr on 14.08.2024.
//

import Foundation
import SwiftUI
import Combine

public class DYNotificationHandler: ObservableObject {

    #if os(iOS)
    let feedbackGenerator: UINotificationFeedbackGenerator
    #endif
    let queue: OperationQueue
    
    var queuedOperations: [String: Operation ] = [:]
    
    @Published public var currentNotification: DYNotification?
    @Published public var isSleeping: Bool = false
    
    public init() {
        
        self.queue = OperationQueue()
        self.queue.maxConcurrentOperationCount = 1
        self.queue.qualityOfService = .userInteractive
        
        #if os(iOS)
        self.feedbackGenerator = UINotificationFeedbackGenerator()
        #endif
    }
    
    public func show(notification: DYNotification) {
        #if os(iOS)
        self.feedbackGenerator.prepare()
        #endif
        
        let operation = BlockOperation()
        
        operation.addExecutionBlock {
            DispatchQueue.main.async {
                self.currentNotification = notification
                #if os(iOS)
                if let hapticFeedbackType = self.currentNotification?.hapticFeedbackType {
                    self.feedbackGenerator.notificationOccurred(hapticFeedbackType)
                }
                #endif
            }
            
            let interval: TimeInterval = 0.1
            var elapsedTime: TimeInterval = 0
            
            while elapsedTime < notification.displayDuration {
                if operation.isCancelled || self.isSleeping {
                    break
                }
                
                Thread.sleep(forTimeInterval: interval)
                elapsedTime += interval
            }
            
            if operation.isCancelled == false && !self.isSleeping {
                DispatchQueue.main.async {
                    self.remove(notification: notification)
                }
        
                Thread.sleep(forTimeInterval: 1.1) // to allow the banner to disappear before the next one appears
            }
        }
        
        self.queuedOperations[notification.id] = operation
        self.queue.addOperation(operation)
    }
    
    func remove(notification: DYNotification, userInitiated: Bool = false) {
        if self.currentNotification == notification {
            self.currentNotification = nil
        }

        if let operation = self.queuedOperations.removeValue(forKey: notification.id) as? BlockOperation {
            if userInitiated {
                operation.cancel()
            }
        }
    }
}
