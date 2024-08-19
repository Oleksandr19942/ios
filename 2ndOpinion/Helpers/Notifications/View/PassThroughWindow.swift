//
//  PassThroughWindow.swift
//  2ndOpinion
//
//  Created by Nikandr on 14.08.2024.
//

#if canImport(UIKit)
import Foundation
import UIKit

public class PassThroughWindow: UIWindow {
    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let hitView = super.hitTest(point, with: event) else { return nil }
        return rootViewController?.view == hitView ? nil : hitView
  }
}
#endif
