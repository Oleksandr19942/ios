//
//  AsyncImage.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.03.2025.
//

import SwiftUI
import Combine

struct AsyncImage<Content: View>: View {
    @State private var image: UIImage? = nil
    let url: URL?
    let content: (Image) -> Content
    let placeholder: () -> any View
    
    init(url: URL?, @ViewBuilder content: @escaping (Image) -> Content, @ViewBuilder placeholder: @escaping () -> any View) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }
    
    var body: some View {
        if let image = image {
            content(Image(uiImage: image))
        } else {
            AnyView(placeholder())
                .onAppear {
                    loadImage()
                }
        }
    }
    
    private func loadImage() {
        guard let url = url else { return }
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data, let loadedImage = UIImage(data: data) {
                DispatchQueue.main.async {
                    self.image = loadedImage
                }
            }
        }.resume()
    }
}
