//
//  HealthKitManagerMedicalID.swift
//  2ndOpinion
//
//  Created by Nikandr on 02.09.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readMedicalConditions() {
        let conditionType = HKObjectType.clinicalType(forIdentifier: .conditionRecord)!
        fetchHealthData(for: conditionType) { (samples, error) in
            guard let samples = samples as? [HKClinicalRecord], error == nil else {
                print(error!)
                return
            }
            
            let conditionSamples = samples.map { sample -> (startDate: Date, condition: String) in
                let fhirResource = sample.fhirResource
                let condition = fhirResource?.description ?? "Unknown condition"
                return (startDate: sample.startDate, condition: condition)
            }
            
            DispatchQueue.main.async {
                self.medicalConditions = conditionSamples
                print("HALO1 \(conditionSamples)")
            }
        }
    }
        
    func readMedications() {
        let medicationType = HKObjectType.clinicalType(forIdentifier: .medicationRecord)!
        fetchHealthData(for: medicationType) { (samples, error) in
            guard let samples = samples as? [HKClinicalRecord], error == nil else {
                print(error!)
                return
            }
            
            let medicationSamples = samples.map { sample -> (startDate: Date, medication: String) in
                let fhirResource = sample.fhirResource
                let medication = fhirResource?.description ?? "Unknown medication"
                return (startDate: sample.startDate, medication: medication)
            }
            
            DispatchQueue.main.async {
                self.medications = medicationSamples
                print("HALO2 \(medicationSamples)")
            }
        }
    }
        
    func readAllergies() {
        let allergyType = HKObjectType.clinicalType(forIdentifier: .allergyRecord)!
        fetchHealthData(for: allergyType) { (samples, error) in
            guard let samples = samples as? [HKClinicalRecord], error == nil else {
                print(error!)
                return
            }
            
            let allergySamples = samples.map { sample -> (startDate: Date, allergy: String) in
                let fhirResource = sample.fhirResource
                let allergy = fhirResource?.description ?? "Unknown allergy"
                return (startDate: sample.startDate, allergy: allergy)
            }
            
            DispatchQueue.main.async {
                self.allergies = allergySamples
                print("HALO3 \(allergySamples)")
            }
        }
    }
}
