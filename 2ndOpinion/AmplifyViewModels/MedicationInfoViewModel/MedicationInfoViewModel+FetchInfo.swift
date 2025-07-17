//
//  MedicationInfoViewModel+FetchInfo.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.07.2025.
//

import Foundation
import Amplify

extension MedicationInfoViewModel {
    func fetchMedicationInfo(from url: String) async {
        isLoadingFetchInfo = true
        errorMessage = nil
        medicationInfo = nil
        
        let document = """
           mutation GetMedicationInfo($url: String!) {
             getMedicationInfo(url: $url) {
               id
               userId
               url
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
                self.updateFields(from: data)
                print("✅ Medication Info: \(data)")
            case .failure(let error):
                self.errorMessage = "❌ API error: \(error.errorDescription)"
                print("❌ GraphQL error: \(error)")
            }
        } catch {
            self.errorMessage = "❌ Unexpected error: \(error.localizedDescription)"
            print("❌ Unexpected error: \(error)")
        }
        
        isLoadingFetchInfo = false
    }
}
