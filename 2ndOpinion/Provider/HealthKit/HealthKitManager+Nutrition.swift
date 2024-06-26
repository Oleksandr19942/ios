//
//  HealthKitManager+Nutrition.swift
//  2ndOpinion
//
//  Created by Nikandr on 25.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readDietaryEnergyConsumed() {
        let energyConsumedType = HKObjectType.quantityType(forIdentifier: .dietaryEnergyConsumed)!
        fetchHealthData(for: energyConsumedType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary energy consumed data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let energySamples = samples.map { sample -> (startDate: Date, energyConsumed: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.kilocalorie())
                return (startDate: sample.startDate, energyConsumed: value)
            }

            DispatchQueue.main.async {
                self.dietaryEnergyConsumedSamples = energySamples
            }
        }
    }

    func readDietaryFatTotal() {
        let fatTotalType = HKObjectType.quantityType(forIdentifier: .dietaryFatTotal)!
        fetchHealthData(for: fatTotalType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary fat total data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let fatTotalSamples = samples.map { sample -> (startDate: Date, fatTotal: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, fatTotal: value)
            }

            DispatchQueue.main.async {
                self.dietaryFatTotalSamples = fatTotalSamples
            }
        }
    }

    func readDietaryFatMonounsaturated() {
        let fatMonounsaturatedType = HKObjectType.quantityType(forIdentifier: .dietaryFatMonounsaturated)!
        fetchHealthData(for: fatMonounsaturatedType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary fat monounsaturated data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let fatMonounsaturatedSamples = samples.map { sample -> (startDate: Date, fatMonounsaturated: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, fatMonounsaturated: value)
            }

            DispatchQueue.main.async {
                self.dietaryFatMonounsaturatedSamples = fatMonounsaturatedSamples
            }
        }
    }

    func readDietaryFatPolyunsaturated() {
        let fatPolyunsaturatedType = HKObjectType.quantityType(forIdentifier: .dietaryFatPolyunsaturated)!
        fetchHealthData(for: fatPolyunsaturatedType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary fat polyunsaturated data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let fatPolyunsaturatedSamples = samples.map { sample -> (startDate: Date, fatPolyunsaturated: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, fatPolyunsaturated: value)
            }

            DispatchQueue.main.async {
                self.dietaryFatPolyunsaturatedSamples = fatPolyunsaturatedSamples
            }
        }
    }

    func readDietaryFatSaturated() {
        let fatSaturatedType = HKObjectType.quantityType(forIdentifier: .dietaryFatSaturated)!
        fetchHealthData(for: fatSaturatedType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary fat saturated data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let fatSaturatedSamples = samples.map { sample -> (startDate: Date, fatSaturated: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, fatSaturated: value)
            }

            DispatchQueue.main.async {
                self.dietaryFatSaturatedSamples = fatSaturatedSamples
            }
        }
    }

    func readDietaryCholesterol() {
        let cholesterolType = HKObjectType.quantityType(forIdentifier: .dietaryCholesterol)!
        fetchHealthData(for: cholesterolType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary cholesterol data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let cholesterolSamples = samples.map { sample -> (startDate: Date, cholesterol: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, cholesterol: value)
            }

            DispatchQueue.main.async {
                self.dietaryCholesterolSamples = cholesterolSamples
            }
        }
    }

    func readDietaryCarbohydrates() {
        let carbohydratesType = HKObjectType.quantityType(forIdentifier: .dietaryCarbohydrates)!
        fetchHealthData(for: carbohydratesType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary carbohydrates data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let carbohydratesSamples = samples.map { sample -> (startDate: Date, carbohydrates: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, carbohydrates: value)
            }

            DispatchQueue.main.async {
                self.dietaryCarbohydratesSamples = carbohydratesSamples
            }
        }
    }

    func readDietaryFiber() {
        let fiberType = HKObjectType.quantityType(forIdentifier: .dietaryFiber)!
        fetchHealthData(for: fiberType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary fiber data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let fiberSamples = samples.map { sample -> (startDate: Date, fiber: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, fiber: value)
            }

            DispatchQueue.main.async {
                self.dietaryFiberSamples = fiberSamples
            }
        }
    }

    func readDietarySugar() {
        let sugarType = HKObjectType.quantityType(forIdentifier: .dietarySugar)!
        fetchHealthData(for: sugarType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary sugar data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let sugarSamples = samples.map { sample -> (startDate: Date, sugar: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, sugar: value)
            }

            DispatchQueue.main.async {
                self.dietarySugarSamples = sugarSamples
            }
        }
    }

    func readDietaryProtein() {
        let proteinType = HKObjectType.quantityType(forIdentifier: .dietaryProtein)!
        fetchHealthData(for: proteinType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary protein data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let proteinSamples = samples.map { sample -> (startDate: Date, protein: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, protein: value)
            }

            DispatchQueue.main.async {
                self.dietaryProteinSamples = proteinSamples
            }
        }
    }

    func readDietaryVitaminA() {
        let vitaminAType = HKObjectType.quantityType(forIdentifier: .dietaryVitaminA)!
        fetchHealthData(for: vitaminAType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary vitamin A data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let vitaminASamples = samples.map { sample -> (startDate: Date, vitaminA: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, vitaminA: value)
            }

            DispatchQueue.main.async {
                self.dietaryVitaminASamples = vitaminASamples
            }
        }
    }
    
    func readDietaryThiamin() {
        let thiaminType = HKObjectType.quantityType(forIdentifier: .dietaryThiamin)!
        fetchHealthData(for: thiaminType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary thiamin data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let thiaminSamples = samples.map { sample -> (startDate: Date, thiamin: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, thiamin: value)
            }

            DispatchQueue.main.async {
                self.dietaryThiaminSamples = thiaminSamples
            }
        }
    }

    func readDietaryRiboflavin() {
        let riboflavinType = HKObjectType.quantityType(forIdentifier: .dietaryRiboflavin)!
        fetchHealthData(for: riboflavinType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary riboflavin data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let riboflavinSamples = samples.map { sample -> (startDate: Date, riboflavin: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, riboflavin: value)
            }

            DispatchQueue.main.async {
                self.dietaryRiboflavinSamples = riboflavinSamples
            }
        }
    }

    func readDietaryNiacin() {
        let niacinType = HKObjectType.quantityType(forIdentifier: .dietaryNiacin)!
        fetchHealthData(for: niacinType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary niacin data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let niacinSamples = samples.map { sample -> (startDate: Date, niacin: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, niacin: value)
            }

            DispatchQueue.main.async {
                self.dietaryNiacinSamples = niacinSamples
            }
        }
    }

    func readDietaryPantothenicAcid() {
        let pantothenicAcidType = HKObjectType.quantityType(forIdentifier: .dietaryPantothenicAcid)!
        fetchHealthData(for: pantothenicAcidType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary pantothenic acid data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let pantothenicAcidSamples = samples.map { sample -> (startDate: Date, pantothenicAcid: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, pantothenicAcid: value)
            }

            DispatchQueue.main.async {
                self.dietaryPantothenicAcidSamples = pantothenicAcidSamples
            }
        }
    }

    func readDietaryVitaminB6() {
        let vitaminB6Type = HKObjectType.quantityType(forIdentifier: .dietaryVitaminB6)!
        fetchHealthData(for: vitaminB6Type) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary vitamin B6 data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let vitaminB6Samples = samples.map { sample -> (startDate: Date, vitaminB6: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, vitaminB6: value)
            }

            DispatchQueue.main.async {
                self.dietaryVitaminB6Samples = vitaminB6Samples
            }
        }
    }

    func readDietaryBiotin() {
        let biotinType = HKObjectType.quantityType(forIdentifier: .dietaryBiotin)!
        fetchHealthData(for: biotinType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary biotin data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let biotinSamples = samples.map { sample -> (startDate: Date, biotin: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gram())
                return (startDate: sample.startDate, biotin: value)
            }

            DispatchQueue.main.async {
                self.dietaryBiotinSamples = biotinSamples
            }
        }
    }

    func readDietaryVitaminB12() {
        let vitaminB12Type = HKObjectType.quantityType(forIdentifier: .dietaryVitaminB12)!
        fetchHealthData(for: vitaminB12Type) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary vitamin B12 data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let vitaminB12Samples = samples.map { sample -> (startDate: Date, vitaminB12: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, vitaminB12: value)
            }

            DispatchQueue.main.async {
                self.dietaryVitaminB12Samples = vitaminB12Samples
            }
        }
    }

    func readDietaryVitaminC() {
        let vitaminCType = HKObjectType.quantityType(forIdentifier: .dietaryVitaminC)!
        fetchHealthData(for: vitaminCType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary vitamin C data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let vitaminCSamples = samples.map { sample -> (startDate: Date, vitaminC: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, vitaminC: value)
            }

            DispatchQueue.main.async {
                self.dietaryVitaminCSamples = vitaminCSamples
            }
        }
    }

    func readDietaryVitaminD() {
        let vitaminDType = HKObjectType.quantityType(forIdentifier: .dietaryVitaminD)!
        fetchHealthData(for: vitaminDType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary vitamin D data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let vitaminDSamples = samples.map { sample -> (startDate: Date, vitaminD: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.internationalUnit())
                return (startDate: sample.startDate, vitaminD: value)
            }

            DispatchQueue.main.async {
                self.dietaryVitaminDSamples = vitaminDSamples
            }
        }
    }

    func readDietaryVitaminE() {
        let vitaminEType = HKObjectType.quantityType(forIdentifier: .dietaryVitaminE)!
        fetchHealthData(for: vitaminEType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary vitamin E data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let vitaminESamples = samples.map { sample -> (startDate: Date, vitaminE: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, vitaminE: value)
            }

            DispatchQueue.main.async {
                self.dietaryVitaminESamples = vitaminESamples
            }
        }
    }

    func readDietaryVitaminK() {
        let vitaminKType = HKObjectType.quantityType(forIdentifier: .dietaryVitaminK)!
        fetchHealthData(for: vitaminKType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary vitamin K data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let vitaminKSamples = samples.map { sample -> (startDate: Date, vitaminK: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, vitaminK: value)
            }

            DispatchQueue.main.async {
                self.dietaryVitaminKSamples = vitaminKSamples
            }
        }
    }

    func readDietaryFolate() {
        let folateType = HKObjectType.quantityType(forIdentifier: .dietaryFolate)!
        fetchHealthData(for: folateType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary folate data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            let folateSamples = samples.map { sample -> (startDate: Date, folate: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, folate: value)
            }
            
            DispatchQueue.main.async {
                self.dietaryFolateSamples = folateSamples
            }
        }
    }
    
    func readDietaryCalcium() {
        let calciumType = HKObjectType.quantityType(forIdentifier: .dietaryCalcium)!
        fetchHealthData(for: calciumType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary calcium data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let calciumSamples = samples.map { sample -> (startDate: Date, calcium: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, calcium: value)
            }

            DispatchQueue.main.async {
                self.dietaryCalciumSamples = calciumSamples
            }
        }
    }

    func readDietaryChloride() {
        let chlorideType = HKObjectType.quantityType(forIdentifier: .dietaryChloride)!
        fetchHealthData(for: chlorideType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary chloride data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let chlorideSamples = samples.map { sample -> (startDate: Date, chloride: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, chloride: value)
            }

            DispatchQueue.main.async {
                self.dietaryChlorideSamples = chlorideSamples
            }
        }
    }

    func readDietaryIron() {
        let ironType = HKObjectType.quantityType(forIdentifier: .dietaryIron)!
        fetchHealthData(for: ironType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary iron data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let ironSamples = samples.map { sample -> (startDate: Date, iron: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, iron: value)
            }

            DispatchQueue.main.async {
                self.dietaryIronSamples = ironSamples
            }
        }
    }

    func readDietaryMagnesium() {
        let magnesiumType = HKObjectType.quantityType(forIdentifier: .dietaryMagnesium)!
        fetchHealthData(for: magnesiumType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary magnesium data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let magnesiumSamples = samples.map { sample -> (startDate: Date, magnesium: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, magnesium: value)
            }

            DispatchQueue.main.async {
                self.dietaryMagnesiumSamples = magnesiumSamples
            }
        }
    }

    func readDietaryPhosphorus() {
        let phosphorusType = HKObjectType.quantityType(forIdentifier: .dietaryPhosphorus)!
        fetchHealthData(for: phosphorusType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary phosphorus data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let phosphorusSamples = samples.map { sample -> (startDate: Date, phosphorus: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, phosphorus: value)
            }

            DispatchQueue.main.async {
                self.dietaryPhosphorusSamples = phosphorusSamples
            }
        }
    }

    func readDietaryPotassium() {
        let potassiumType = HKObjectType.quantityType(forIdentifier: .dietaryPotassium)!
        fetchHealthData(for: potassiumType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary potassium data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let potassiumSamples = samples.map { sample -> (startDate: Date, potassium: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, potassium: value)
            }

            DispatchQueue.main.async {
                self.dietaryPotassiumSamples = potassiumSamples
            }
        }
    }

    func readDietarySodium() {
        let sodiumType = HKObjectType.quantityType(forIdentifier: .dietarySodium)!
        fetchHealthData(for: sodiumType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary sodium data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let sodiumSamples = samples.map { sample -> (startDate: Date, sodium: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, sodium: value)
            }

            DispatchQueue.main.async {
                self.dietarySodiumSamples = sodiumSamples
            }
        }
    }

    func readDietaryZinc() {
        let zincType = HKObjectType.quantityType(forIdentifier: .dietaryZinc)!
        fetchHealthData(for: zincType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary zinc data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let zincSamples = samples.map { sample -> (startDate: Date, zinc: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, zinc: value)
            }

            DispatchQueue.main.async {
                self.dietaryZincSamples = zincSamples
            }
        }
    }

    func readDietaryWater() {
        let waterType = HKObjectType.quantityType(forIdentifier: .dietaryWater)!
        fetchHealthData(for: waterType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary water data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let waterSamples = samples.map { sample -> (startDate: Date, water: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.liter())
                return (startDate: sample.startDate, water: value)
            }

            DispatchQueue.main.async {
                self.dietaryWaterSamples = waterSamples
            }
        }
    }

    func readDietaryCaffeine() {
        let caffeineType = HKObjectType.quantityType(forIdentifier: .dietaryCaffeine)!
        fetchHealthData(for: caffeineType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary caffeine data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let caffeineSamples = samples.map { sample -> (startDate: Date, caffeine: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, caffeine: value)
            }

            DispatchQueue.main.async {
                self.dietaryCaffeineSamples = caffeineSamples
            }
        }
    }

    func readDietaryChromium() {
        let chromiumType = HKObjectType.quantityType(forIdentifier: .dietaryChromium)!
        fetchHealthData(for: chromiumType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary chromium data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let chromiumSamples = samples.map { sample -> (startDate: Date, chromium: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, chromium: value)
            }

            DispatchQueue.main.async {
                self.dietaryChromiumSamples = chromiumSamples
            }
        }
    }

    func readDietaryCopper() {
        let copperType = HKObjectType.quantityType(forIdentifier: .dietaryCopper)!
        fetchHealthData(for: copperType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary copper data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let copperSamples = samples.map { sample -> (startDate: Date, copper: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, copper: value)
            }

            DispatchQueue.main.async {
                self.dietaryCopperSamples = copperSamples
            }
        }
    }
    
    func readDietaryIodine() {
        let iodineType = HKObjectType.quantityType(forIdentifier: .dietaryIodine)!
        fetchHealthData(for: iodineType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary iodine data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let iodineSamples = samples.map { sample -> (startDate: Date, iodine: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, iodine: value)
            }

            DispatchQueue.main.async {
                self.dietaryIodineSamples = iodineSamples
            }
        }
    }
    
    func readDietaryManganese() {
        let manganeseType = HKObjectType.quantityType(forIdentifier: .dietaryManganese)!
        fetchHealthData(for: manganeseType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary manganese data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let manganeseSamples = samples.map { sample -> (startDate: Date, manganese: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, manganese: value)
            }

            DispatchQueue.main.async {
                self.dietaryManganeseSamples = manganeseSamples
            }
        }
    }

    func readDietaryMolybdenum() {
        let molybdenumType = HKObjectType.quantityType(forIdentifier: .dietaryMolybdenum)!
        fetchHealthData(for: molybdenumType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary molybdenum data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let molybdenumSamples = samples.map { sample -> (startDate: Date, molybdenum: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, molybdenum: value)
            }

            DispatchQueue.main.async {
                self.dietaryMolybdenumSamples = molybdenumSamples
            }
        }
    }

    func readDietarySelenium() {
        let seleniumType = HKObjectType.quantityType(forIdentifier: .dietarySelenium)!
        fetchHealthData(for: seleniumType) { (samples, error) in
            guard let samples = samples as? [HKQuantitySample], error == nil else {
                print("Error fetching dietary selenium data: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            let seleniumSamples = samples.map { sample -> (startDate: Date, selenium: Double) in
                let value = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .micro))
                return (startDate: sample.startDate, selenium: value)
            }

            DispatchQueue.main.async {
                self.dietarySeleniumSamples = seleniumSamples
            }
        }
    }
}
