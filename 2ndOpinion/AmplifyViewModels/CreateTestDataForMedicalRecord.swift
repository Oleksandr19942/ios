//
//  TestDataViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.07.2025.
//

//                            Task {
//                                if let userId = userViewModel.user?.id {
//                                    await testDataViewModel.createTestDataForMedicalRecord(userId: userId, count: 2)
//                                }
//                            }
//@StateObject private var testDataViewModel = CreateTestDataForMedicalRecord()

import Foundation
import Amplify

@MainActor
class CreateTestDataForMedicalRecord: ObservableObject {
    @Published var resultMessage: String?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    func createTestDataForMedicalRecord(userId: String, ownerId: String? = nil, count: Int? = nil) async {
        isLoading = true
        errorMessage = nil
        resultMessage = nil

        let request = GraphQLRequest<String>(
            document: """
            mutation CreateTestDataForMedicalRecord($userId: String!, $ownerId: String, $count: Int) {
                createTestDataForMedicalRecord(userId: $userId, ownerId: $ownerId, count: $count)
            }
            """,
            variables: [
                "userId": userId,
                "ownerId": ownerId as Any,
                "count": count as Any
            ],
            responseType: String.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success(let stringResult):
                resultMessage = stringResult
                print("✅ Test data created: \(stringResult)")
            case .failure(let apiError):
                errorMessage = "❌ API error: \(apiError.errorDescription)"
                print("❌ GraphQL API error: \(apiError)")
            }
        } catch {
            errorMessage = "❌ Unexpected error: \(error.localizedDescription)"
            print("❌ Unexpected error: \(error)")
        }

        isLoading = false
    }
}
