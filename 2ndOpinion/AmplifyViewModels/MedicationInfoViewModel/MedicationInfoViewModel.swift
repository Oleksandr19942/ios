//
//  MedicationInfoViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.07.2025.
//

//if let medInfo = medicationInfoViewModel.medicationInfo {
//    VStack(alignment: .leading, spacing: 6) {
//        Text("Name: \(medInfo.name ?? "-")")
//        Text("Strength: \(medInfo.strength ?? "-")")
//        Text("Unit: \(medInfo.unit ?? "-")")
//        Text("Form: \(medInfo.form ?? "-")")
//        Text("Frequency: \(medInfo.frequency ?? "-")")
//   
//    }
//    .padding()
//}
//@StateObject private var medicationInfoViewModel = MedicationInfoViewModel()
//
//if let firstUrlString = urls.first {
//    await medicationInfoViewModel.fetchMedicationInfo(from: firstUrlString)
//}

import Foundation
import Amplify

@MainActor
class MedicationInfoViewModel: ObservableObject {
    @Published var medicationInfo: MedicationInfoType?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    func fetchMedicationInfo(from url: String) async {
        isLoading = true
        errorMessage = nil
        medicationInfo = nil

        let document = """
        mutation GetMedicationInfo($url: String!) {
            getMedicationInfo(url: $url) {
                name
                strength
                unit
                form
                frequency
            }
        }
        """

        let request = GraphQLRequest<MedicationInfoResponse>(
            document: document,
            variables: ["url": url],
            responseType: MedicationInfoResponse.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success(let response):
                let data = response.getMedicationInfo
                self.medicationInfo = data
                print("✅ Medication Info: \(data)")
            case .failure(let error):
                self.errorMessage = "❌ API error: \(error.errorDescription)"
                print("❌ GraphQL error: \(error)")
            }
        } catch {
            self.errorMessage = "❌ Unexpected error: \(error.localizedDescription)"
            print("❌ Unexpected error: \(error)")
        }

        isLoading = false
    }
}

