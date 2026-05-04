//
//  HealthKitService+Nutrition.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {
    func readDietaryWater() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryWater,
            hkUnit: .literUnit(with: .milli),
            assignTo: { [weak self] result in
                self?.dietaryWaterSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readDietaryEnergyConsumed() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryEnergyConsumed,
            hkUnit: .kilocalorie(),
            assignTo: { [weak self] result in
                self?.dietaryEnergyConsumedSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readFiberIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFiber,
            hkUnit: .gram()
        ) { [weak self] result in
            self?.fiberIntakeSamples = result
        }
    }
    
    func readSodiumIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietarySodium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.sodiumIntakeSamples = result
        }
    }
    
    func readCholesterolIntake() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCholesterol,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.cholesterolIntakeSamples = result
        }
    }
    
    func readDietaryProtein() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryProtein,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryProteinSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readDietaryCarbohydrates() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCarbohydrates,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryCarbohydratesSamples = result.map { ($0.0, $0.1) }
            }
        )
    }

    func readDietarySugar() async {
        await readQuantitySamples(
            typeIdentifier: .dietarySugar,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietarySugarSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readDietaryFatTotal() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFatTotal,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryFatTotalSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readDietaryFatSaturated() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFatSaturated,
            hkUnit: .gram(),
            assignTo: { [weak self] result in
                self?.dietaryFatSaturatedSamples = result.map { ($0.0, $0.1) }
            }
        )
    }
    
    func readDietaryVitaminC() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminC,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryVitaminCSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readDietaryVitaminD() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminD,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryVitaminDSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryCalcium() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCalcium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryCalciumSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryIron() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryIron,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryIronSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readDietaryPotassium() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryPotassium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryPotassiumSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readDietaryMagnesium() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryMagnesium,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryMagnesiumSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Fats
    
    func readDietaryFatMonounsaturated() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFatMonounsaturated,
            hkUnit: .gram()
        ) { [weak self] result in
            self?.dietaryFatMonounsaturatedSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryFatPolyunsaturated() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFatPolyunsaturated,
            hkUnit: .gram()
        ) { [weak self] result in
            self?.dietaryFatPolyunsaturatedSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryCaffeine() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCaffeine,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryCaffeineSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Vitamins
    
    func readDietaryVitaminA() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminA,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryVitaminASamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryVitaminB6() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminB6,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryVitaminB6Samples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryVitaminB12() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminB12,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryVitaminB12Samples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryVitaminE() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminE,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryVitaminESamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryVitaminK() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryVitaminK,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryVitaminKSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryThiamin() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryThiamin,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryThiaminSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryRiboflavin() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryRiboflavin,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryRiboflavinSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryNiacin() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryNiacin,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryNiacinSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryFolate() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryFolate,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryFolateSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryBiotin() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryBiotin,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryBiotinSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryPantothenicAcid() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryPantothenicAcid,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryPantothenicAcidSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Minerals
    
    func readDietaryZinc() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryZinc,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryZincSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryPhosphorus() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryPhosphorus,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryPhosphorusSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryIodine() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryIodine,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryIodineSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietarySelenium() async {
        await readQuantitySamples(
            typeIdentifier: .dietarySelenium,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietarySeleniumSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryCopper() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryCopper,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryCopperSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryManganese() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryManganese,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryManganeseSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryChromium() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryChromium,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryChromiumSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readDietaryMolybdenum() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryMolybdenum,
            hkUnit: .gramUnit(with: .micro)
        ) { [weak self] result in
            self?.dietaryMolybdenumSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readDietaryChloride() async {
        await readQuantitySamples(
            typeIdentifier: .dietaryChloride,
            hkUnit: .gramUnit(with: .milli)
        ) { [weak self] result in
            self?.dietaryChlorideSamples = result.map { (date: $0.0, milligrams: $0.1) }
        }
    }
}
