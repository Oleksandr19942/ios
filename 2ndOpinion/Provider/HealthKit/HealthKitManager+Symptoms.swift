//
//  HealthKitManager+Symptoms.swift
//  2ndOpinion
//
//  Created by Nikandr on 26.06.2024.
//

import Foundation
import HealthKit

extension HealthKitManager {
    
    func readAbdominalCramps() {
        let abdominalCrampsType = HKObjectType.categoryType(forIdentifier: .abdominalCramps)!
        fetchHealthData(for: abdominalCrampsType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let abdominalCrampsSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.abdominalCrampsSamples = abdominalCrampsSamples
            }
        }
    }

    func readBloating() {
        let bloatingType = HKObjectType.categoryType(forIdentifier: .bloating)!
        fetchHealthData(for: bloatingType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let bloatingSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.bloatingSamples = bloatingSamples
            }
        }
    }

    func readConstipation() {
        let constipationType = HKObjectType.categoryType(forIdentifier: .constipation)!
        fetchHealthData(for: constipationType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let constipationSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.constipationSamples = constipationSamples
            }
        }
    }

    func readDiarrhea() {
        let diarrheaType = HKObjectType.categoryType(forIdentifier: .diarrhea)!
        fetchHealthData(for: diarrheaType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let diarrheaSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.diarrheaSamples = diarrheaSamples
            }
        }
    }

    func readHeartburn() {
        let heartburnType = HKObjectType.categoryType(forIdentifier: .heartburn)!
        fetchHealthData(for: heartburnType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let heartburnSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.heartburnSamples = heartburnSamples
            }
        }
    }

    func readNausea() {
        let nauseaType = HKObjectType.categoryType(forIdentifier: .nausea)!
        fetchHealthData(for: nauseaType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let nauseaSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.nauseaSamples = nauseaSamples
            }
        }
    }

    func readVomiting() {
        let vomitingType = HKObjectType.categoryType(forIdentifier: .vomiting)!
        fetchHealthData(for: vomitingType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let vomitingSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.vomitingSamples = vomitingSamples
            }
        }
    }

    func readAppetiteChanges() {
        let appetiteChangesType = HKObjectType.categoryType(forIdentifier: .appetiteChanges)!
        fetchHealthData(for: appetiteChangesType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let appetiteChangesSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.appetiteChangesSamples = appetiteChangesSamples
            }
        }
    }

    func readChills() {
        let chillsType = HKObjectType.categoryType(forIdentifier: .chills)!
        fetchHealthData(for: chillsType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let chillsSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.chillsSamples = chillsSamples
            }
        }
    }

    func readDizziness() {
        let dizzinessType = HKObjectType.categoryType(forIdentifier: .dizziness)!
        fetchHealthData(for: dizzinessType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let dizzinessSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.dizzinessSamples = dizzinessSamples
            }
        }
    }

    func readFainting() {
        let faintingType = HKObjectType.categoryType(forIdentifier: .fainting)!
        fetchHealthData(for: faintingType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let faintingSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.faintingSamples = faintingSamples
            }
        }
    }

    func readFatigue() {
        let fatigueType = HKObjectType.categoryType(forIdentifier: .fatigue)!
        fetchHealthData(for: fatigueType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let fatigueSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.fatigueSamples = fatigueSamples
            }
        }
    }

    func readFever() {
        let feverType = HKObjectType.categoryType(forIdentifier: .fever)!
        fetchHealthData(for: feverType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let feverSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.feverSamples = feverSamples
            }
        }
    }

    func readGeneralizedBodyAche() {
        let generalizedBodyAcheType = HKObjectType.categoryType(forIdentifier: .generalizedBodyAche)!
        fetchHealthData(for: generalizedBodyAcheType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let generalizedBodyAcheSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.generalizedBodyAcheSamples = generalizedBodyAcheSamples
            }
        }
    }

    func readHotFlashes() {
        let hotFlashesType = HKObjectType.categoryType(forIdentifier: .hotFlashes)!
        fetchHealthData(for: hotFlashesType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let hotFlashesSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.hotFlashesSamples = hotFlashesSamples
            }
        }
    }

    func readChestTightnessOrPain() {
        let chestTightnessOrPainType = HKObjectType.categoryType(forIdentifier: .chestTightnessOrPain)!
        fetchHealthData(for: chestTightnessOrPainType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let chestTightnessOrPainSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.chestTightnessOrPainSamples = chestTightnessOrPainSamples
            }
        }
    }

    func readCoughing() {
        let coughingType = HKObjectType.categoryType(forIdentifier: .coughing)!
        fetchHealthData(for: coughingType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let coughingSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.coughingSamples = coughingSamples
            }
        }
    }

    func readRapidPoundingOrFlutteringHeartbeat() {
        let rapidPoundingOrFlutteringHeartbeatType = HKObjectType.categoryType(forIdentifier: .rapidPoundingOrFlutteringHeartbeat)!
        fetchHealthData(for: rapidPoundingOrFlutteringHeartbeatType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let rapidPoundingOrFlutteringHeartbeatSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.rapidPoundingOrFlutteringHeartbeatSamples = rapidPoundingOrFlutteringHeartbeatSamples
            }
        }
    }

    func readShortnessOfBreath() {
        let shortnessOfBreathType = HKObjectType.categoryType(forIdentifier: .shortnessOfBreath)!
        fetchHealthData(for: shortnessOfBreathType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let shortnessOfBreathSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.shortnessOfBreathSamples = shortnessOfBreathSamples
            }
        }
    }

    func readSkippedHeartbeat() {
        let skippedHeartbeatType = HKObjectType.categoryType(forIdentifier: .skippedHeartbeat)!
        fetchHealthData(for: skippedHeartbeatType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let skippedHeartbeatSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.skippedHeartbeatSamples = skippedHeartbeatSamples
            }
        }
    }

    func readWheezing() {
        let wheezingType = HKObjectType.categoryType(forIdentifier: .wheezing)!
        fetchHealthData(for: wheezingType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let wheezingSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.wheezingSamples = wheezingSamples
            }
        }
    }

    func readLowerBackPain() {
        let lowerBackPainType = HKObjectType.categoryType(forIdentifier: .lowerBackPain)!
        fetchHealthData(for: lowerBackPainType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let lowerBackPainSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.lowerBackPainSamples = lowerBackPainSamples
            }
        }
    }

    func readHeadache() {
        let headacheType = HKObjectType.categoryType(forIdentifier: .headache)!
        fetchHealthData(for: headacheType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let headacheSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.headacheSamples = headacheSamples
            }
        }
    }

    func readMemoryLapse() {
        let memoryLapseType = HKObjectType.categoryType(forIdentifier: .memoryLapse)!
        fetchHealthData(for: memoryLapseType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let memoryLapseSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.memoryLapseSamples = memoryLapseSamples
            }
        }
    }

    func readMoodChanges() {
        let moodChangesType = HKObjectType.categoryType(forIdentifier: .moodChanges)!
        fetchHealthData(for: moodChangesType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let moodChangesSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.moodChangesSamples = moodChangesSamples
            }
        }
    }

    func readLossOfSmell() {
        let lossOfSmellType = HKObjectType.categoryType(forIdentifier: .lossOfSmell)!
        fetchHealthData(for: lossOfSmellType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let lossOfSmellSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.lossOfSmellSamples = lossOfSmellSamples
            }
        }
    }

    func readLossOfTaste() {
        let lossOfTasteType = HKObjectType.categoryType(forIdentifier: .lossOfTaste)!
        fetchHealthData(for: lossOfTasteType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let lossOfTasteSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.lossOfTasteSamples = lossOfTasteSamples
            }
        }
    }

    func readRunnyNose() {
        let runnyNoseType = HKObjectType.categoryType(forIdentifier: .runnyNose)!
        fetchHealthData(for: runnyNoseType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let runnyNoseSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.runnyNoseSamples = runnyNoseSamples
            }
        }
    }

    func readSoreThroat() {
        let soreThroatType = HKObjectType.categoryType(forIdentifier: .soreThroat)!
        fetchHealthData(for: soreThroatType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let soreThroatSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.soreThroatSamples = soreThroatSamples
            }
        }
    }

    func readSinusCongestion() {
        let sinusCongestionType = HKObjectType.categoryType(forIdentifier: .sinusCongestion)!
        fetchHealthData(for: sinusCongestionType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let sinusCongestionSamples = samples.map { sample -> (startDate: Date, event: Int) in
                return (startDate: sample.startDate, event: sample.value)
            }

            DispatchQueue.main.async {
                self.sinusCongestionSamples = sinusCongestionSamples
            }
        }
    }
    
    func readBreastPain() {
        let breastPainType = HKObjectType.categoryType(forIdentifier: .breastPain)!
        fetchHealthData(for: breastPainType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let breastPainSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.breastPainSamples = breastPainSamples
            }
        }
    }

    func readPelvicPain() {
        let pelvicPainType = HKObjectType.categoryType(forIdentifier: .pelvicPain)!
        fetchHealthData(for: pelvicPainType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let pelvicPainSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.pelvicPainSamples = pelvicPainSamples
            }
        }
    }

    func readVaginalDryness() {
        let vaginalDrynessType = HKObjectType.categoryType(forIdentifier: .vaginalDryness)!
        fetchHealthData(for: vaginalDrynessType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let vaginalDrynessSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.vaginalDrynessSamples = vaginalDrynessSamples
            }
        }
    }

    func readAcne() {
        let acneType = HKObjectType.categoryType(forIdentifier: .acne)!
        fetchHealthData(for: acneType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let acneSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.acneSamples = acneSamples
            }
        }
    }

    func readDrySkin() {
        let drySkinType = HKObjectType.categoryType(forIdentifier: .drySkin)!
        fetchHealthData(for: drySkinType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let drySkinSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.drySkinSamples = drySkinSamples
            }
        }
    }

    func readHairLoss() {
        let hairLossType = HKObjectType.categoryType(forIdentifier: .hairLoss)!
        fetchHealthData(for: hairLossType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let hairLossSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.hairLossSamples = hairLossSamples
            }
        }
    }

    func readNightSweats() {
        let nightSweatsType = HKObjectType.categoryType(forIdentifier: .nightSweats)!
        fetchHealthData(for: nightSweatsType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let nightSweatsSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.nightSweatsSamples = nightSweatsSamples
            }
        }
    }

    func readSleepChanges() {
        let sleepChangesType = HKObjectType.categoryType(forIdentifier: .sleepChanges)!
        fetchHealthData(for: sleepChangesType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let sleepChangesSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.sleepChangesSamples = sleepChangesSamples
            }
        }
    }

    func readBladderIncontinence() {
        let bladderIncontinenceType = HKObjectType.categoryType(forIdentifier: .bladderIncontinence)!
        fetchHealthData(for: bladderIncontinenceType) { (samples, error) in
            guard let samples = samples as? [HKCategorySample], error == nil else {
                print(error!)
                return
            }

            let bladderIncontinenceSamples = samples.map { sample -> (startDate: Date, severity: Int) in
                return (startDate: sample.startDate, severity: sample.value)
            }

            DispatchQueue.main.async {
                self.bladderIncontinenceSamples = bladderIncontinenceSamples
            }
        }
    }
}
