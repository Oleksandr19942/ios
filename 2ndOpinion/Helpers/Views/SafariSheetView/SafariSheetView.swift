//
//  SafariSheetView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.08.2025.
//


import SwiftUI
import SafariServices

struct SafariSheetView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        return SFSafariViewController(url: url, configuration: config)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}