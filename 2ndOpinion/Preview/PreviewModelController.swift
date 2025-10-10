//
//  PreviewModelController.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import Foundation
import SwiftData

@MainActor
final class UserDataModelContainer {
    let container: ModelContainer
    
    init(inMemory: Bool = false) {
        do {
            let schema = Schema([FileDataModel.self, UserDataModel.self, ChatDataMessage.self, ChatData.self])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
            self.container = try ModelContainer(for: schema, configurations: [configuration])
            print("✅ Successfully created UserDataModelContainer with FileDataModel and UserDataModel")
        } catch {
            print("❌ Failed to create UserDataModelContainer: \(error)")
            fatalError("❌ Failed to create UserDataModelContainer: \(error)")
        }
    }
}
