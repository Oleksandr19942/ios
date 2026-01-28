//
//  HealthKitManager+Nutrition.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readDietaryWater() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryWater,
            hkUnit: .literUnit(with: .milli),
            assignTo: { [weak self] result in
                self?.dietaryWaterSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryWater дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readDietaryEnergyConsumed() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryEnergyConsumed,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.dietaryEnergyConsumedSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryEnergyConsumed дані отримано (\(result.count) записів)")
            }
        )
    }
    
    func readFiberIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFiber,
            hkUnit: .gram()
        ) { [weak self] result in
            self?.fiberIntakeSamples = result
            print("✅ Fiber отримано (\(result.count))")
        }
    }
    
    func readSodiumIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietarySodium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.sodiumIntakeSamples = result
            print("✅ Sodium отримано (\(result.count))")
        }
    }
    
    func readCholesterolIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCholesterol,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.cholesterolIntakeSamples = result
            print("✅ Cholesterol отримано (\(result.count))")
        }
    }
    
    func readDietaryProtein() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryProtein,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryProteinSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryProtein отримано (\(result.count))")
            }
        )
    }
    
    func readDietaryCarbohydrates() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCarbohydrates,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryCarbohydratesSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryCarbohydrates отримано (\(result.count))")
            }
        )
    }

    func readDietarySugar() async {
        await readQuantitySamples(
            typeIdentifier: .dietarySugar,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietarySugarSamples = result.map { ($0.0, $0.1) }
                print("✅ DietarySugar отримано (\(result.count))")
            }
        )
    }
    
    func readDietaryFatTotal() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFatTotal,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryFatTotalSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryFatTotal отримано (\(result.count))")
            }
        )
    }
    
    func readDietaryFatSaturated() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFatSaturated,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryFatSaturatedSamples = result.map { ($0.0, $0.1) }
                print("✅ DietaryFatSaturated отримано (\(result.count))")
            }
        )
    }
    
    func readDietaryVitaminC() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminC,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryVitaminCSamples = result.map { ($0.0, $0.1) }
            print("✅ DietaryVitaminC отримано (\(result.count))")
        }
    }

    func readDietaryVitaminD() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminD,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryVitaminDSamples = result.map { ($0.0, $0.1) }
            print("✅ DietaryVitaminD отримано (\(result.count))")
        }
    }
    
    func readDietaryCalcium() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCalcium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryCalciumSamples = result.map { ($0.0, $0.1) }
            print("✅ DietaryCalcium отримано (\(result.count))")
        }
    }
    
    func readDietaryIron() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryIron,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryIronSamples = result.map { ($0.0, $0.1) }
            print("✅ DietaryIron отримано (\(result.count))")
        }
    }

    func readDietaryPotassium() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryPotassium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryPotassiumSamples = result.map { ($0.0, $0.1) }
            print("✅ DietaryPotassium отримано (\(result.count))")
        }
    }

    func readDietaryMagnesium() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryMagnesium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryMagnesiumSamples = result.map { ($0.0, $0.1) }
            print("✅ DietaryMagnesium отримано (\(result.count))")
        }
    }
}
