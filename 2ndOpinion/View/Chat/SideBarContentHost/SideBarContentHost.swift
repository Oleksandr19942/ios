//
//  SideBarContentHost.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.11.2025.
//

import SwiftUI

struct SideBarContentHost<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        content
            .id("side-bar-static-content") 
    }
}
