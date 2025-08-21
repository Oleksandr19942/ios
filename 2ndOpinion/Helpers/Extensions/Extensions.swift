//
//  Extensions.swift
//  2ndOpinion
//
//  Created by Nikandr on 23.07.2024.
//

import SwiftUI

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    func exportAsPDF(filename: String) -> URL? {
        let renderer = ImageRenderer(content: self)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(filename).pdf")

        renderer.render { size, context in
            var mediaBox = CGRect(origin: .zero, size: size)
            guard let pdfContext = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else { return }
            pdfContext.beginPDFPage(nil)
            context(pdfContext)
            pdfContext.endPDFPage()
            pdfContext.closePDF()
        }

        return url
    }
}

extension String {
    var localized: String {
        let lang = LanguageManager.shared.currentLanguage
        guard
            let path = Bundle.main.path(forResource: lang, ofType: "lproj"),
            let bundle = Bundle(path: path)
        else { return NSLocalizedString(self, comment: "") }
        return NSLocalizedString(self, bundle: bundle, comment: "")
    }
}

