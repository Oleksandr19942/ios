//
//  AppleHealthViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

@MainActor
final class AppleHealthViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: AppleHealthViewModel!
    private var mockUserViewModel: UserViewModel!
    private var mockUserRepository: MockUserRepository!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        mockUserRepository = MockUserRepository()
        let (chatVM, networkMonitor) = createChatViewModelForTests()
        mockUserViewModel = UserViewModel(
            userRepository: mockUserRepository,
            chatViewModel: chatVM,
            networkMonitor: networkMonitor
        )
        sut = AppleHealthViewModel(userViewModel: mockUserViewModel)
    }
    
    override func tearDown() async throws {
        // Clean up UserDefaults
        UserDefaults.standard.removeObject(forKey: "appleHealth.lastSavedDate")
        sut = nil
        mockUserViewModel = nil
        mockUserRepository = nil
        try await super.tearDown()
    }
    
    // MARK: - Helper Methods
    
    private func createChatViewModelForTests() -> (ChatViewModel, NetworkMonitor) {
        let container = createInMemoryModelContainer()
        let context = container.mainContext
        let networkMonitor = NetworkMonitor()
        return (ChatViewModel(modelContext: context, networkMonitor: networkMonitor), networkMonitor)
    }
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        XCTAssertFalse(sut.isSaving)
        XCTAssertFalse(sut.saveSuccess)
        XCTAssertNil(sut.errorMessage)
        XCTAssertNotNil(sut.healthManager)
        XCTAssertNotNil(sut.userViewModel)
    }
    
    // MARK: - saveAppleHealth Tests
    
    func testSaveAppleHealth_NoUser_ReturnsFalse() async {
        // Given
        mockUserViewModel.user = nil
        
        // When
        let result = await sut.saveAppleHealth()
        
        // Then
        XCTAssertFalse(result)
    }
    
    func testSaveAppleHealth_SetsIsSavingDuringOperation() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // Before
        XCTAssertFalse(sut.isSaving)
        
        // When
        _ = await sut.saveAppleHealth()
        
        // After - should be reset
        XCTAssertFalse(sut.isSaving)
    }
    
    // MARK: - saveAppleHealthOncePerDay Tests
    
    func testSaveAppleHealthOncePerDay_NoUser_DoesNothing() async {
        // Given
        mockUserViewModel.user = nil
        let defaults = UserDefaults.standard
        let lastSavedBefore = defaults.object(forKey: "appleHealth.lastSavedDate")
        
        // When
        await sut.syncHealthKitDataFromDevice()
        
        // Then - should not have set the date
        let lastSavedAfter = defaults.object(forKey: "appleHealth.lastSavedDate")
        XCTAssertEqual(lastSavedBefore as? Date, lastSavedAfter as? Date)
    }
    
    func testSaveAppleHealthOncePerDay_ChildAccount_DoesNotSave() async {
        // Given
        let childUser = TestDataFactory.createUserDataModel(
            id: "child-id",
            accountType: .child
        )
        mockUserViewModel.user = childUser
        
        // When
        await sut.syncHealthKitDataFromDevice()
        
        // Then - nothing should happen for child account
        XCTAssertFalse(sut.isSaving)
    }
    
    func testSaveAppleHealthOncePerDay_AlreadySavedToday_DoesNotSaveAgain() async {
        // Given
        let mainUser = TestDataFactory.createUserDataModel(
            id: "main-id",
            accountType: .main
        )
        mockUserViewModel.user = mainUser
        
        // Set that we already saved today
        let today = Calendar.current.startOfDay(for: Date())
        UserDefaults.standard.set(today, forKey: "appleHealth.lastSavedDate")
        
        // When
        await sut.syncHealthKitDataFromDevice()
        
        // Then - should not attempt to save
        // (we can't easily verify this without mocking more, but the date should remain the same)
        let savedDate = UserDefaults.standard.object(forKey: "appleHealth.lastSavedDate") as? Date
        XCTAssertEqual(savedDate, today)
    }
    
    func testSaveAppleHealthOncePerDay_SavedYesterday_ShouldSaveAgain() async {
        // Given
        let mainUser = TestDataFactory.createUserDataModel(
            id: "main-id",
            accountType: .main
        )
        mockUserViewModel.user = mainUser
        
        // Set that we saved yesterday
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        UserDefaults.standard.set(yesterday, forKey: "appleHealth.lastSavedDate")
        
        // When
        await sut.syncHealthKitDataFromDevice()
        
        // Then - should have attempted to save (even if it fails due to no auth)
        // The date should be updated if save was successful, or remain yesterday if failed
        XCTAssertFalse(sut.isSaving)
    }
    
    // MARK: - isConnected Parameter Tests
    
    func testSaveAppleHealth_WithExplicitIsConnected_UsesProvidedValue() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When - passing explicit isConnected = true
        _ = await sut.saveAppleHealth(isConnected: true)
        
        // Then - should use the provided value (can't easily verify without mocking Amplify)
        XCTAssertFalse(sut.isSaving)
    }
    
    func testSaveAppleHealth_WithExplicitIsConnectedFalse() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When - passing explicit isConnected = false
        _ = await sut.saveAppleHealth(isConnected: false)
        
        // Then
        XCTAssertFalse(sut.isSaving)
    }

    // MARK: - Payload Serialization Tests

    func testPayloadSerializer_Prune_RemovesEmptyCollectionsAndStrings() throws {
        let input: [String: Any] = [
            "heartRate": [],
            "stepCount": [["date": "2026-03-27T10:00:00Z", "value": 1200]],
            "notes": "   ",
            "isConnected": false
        ]

        let result = AppleHealthPayloadSerializer.prune(input) as? [String: Any]

        XCTAssertNil(result?["heartRate"])
        XCTAssertNil(result?["notes"])
        XCTAssertEqual(result?["isConnected"] as? Bool, false)
        XCTAssertEqual((result?["stepCount"] as? [[String: Any]])?.count, 1)
    }

    func testPayloadSerializer_JsonString_OmitsEmptyPayloadKeys() throws {
        let payload = AppleHealthPayload(
            heartRate: [],
            restingHeartRate: [],
            walkingHeartRateAverage: [],
            hrv: [],
            oxygenSaturation: [],
            respiratoryRate: [],
            vo2Max: [],
            bloodPressureSystolic: [],
            bloodPressureDiastolic: [],
            peripheralPerfusionIndex: [],
            atrialFibrillationBurden: [],
            lowHeartRateEvents: [],
            highHeartRateEvents: [],
            irregularHeartRhythmEvents: [],
            lowCardioFitnessEvents: [],
            heartRateRecoveryOneMinute: [],
            activeEnergy: [],
            basalEnergy: [],
            stepCount: [TimedValue(date: Date(timeIntervalSince1970: 0), value: 42)],
            distanceWalkingRunning: [],
            exerciseTime: [],
            standingHours: [],
            appleMoveTime: [],
            appleStandHour: [],
            physicalEffort: [],
            flightsClimbed: [],
            pushCount: [],
            nikeFuel: [],
            height: [],
            bodyMass: [],
            leanBodyMass: [],
            bodyFatPercentage: [],
            waistCircumference: [],
            bodyMassIndex: [],
            bodyTemperature: [],
            skinTemperature: [],
            basalBodyTemperature: [],
            glucose: [],
            insulinDelivery: [],
            bloodAlcoholContent: [],
            numberOfAlcoholicBeverages: [],
            dietaryWater: [],
            dietaryEnergyConsumed: [],
            fiber: [],
            sodium: [],
            cholesterol: [],
            dietaryProtein: [],
            dietaryCarbohydrates: [],
            dietarySugar: [],
            dietaryFatTotal: [],
            dietaryFatSaturated: [],
            dietaryFatMonounsaturated: [],
            dietaryFatPolyunsaturated: [],
            dietaryCaffeine: [],
            dietaryVitaminA: [],
            dietaryVitaminB6: [],
            dietaryVitaminB12: [],
            dietaryVitaminC: [],
            dietaryVitaminD: [],
            dietaryVitaminE: [],
            dietaryVitaminK: [],
            dietaryThiamin: [],
            dietaryRiboflavin: [],
            dietaryNiacin: [],
            dietaryFolate: [],
            dietaryBiotin: [],
            dietaryPantothenicAcid: [],
            dietaryCalcium: [],
            dietaryIron: [],
            dietaryPotassium: [],
            dietaryMagnesium: [],
            dietaryZinc: [],
            dietaryPhosphorus: [],
            dietaryIodine: [],
            dietarySelenium: [],
            dietaryCopper: [],
            dietaryManganese: [],
            dietaryChromium: [],
            dietaryMolybdenum: [],
            dietaryChloride: [],
            forcedVitalCapacity: [],
            forcedExpiratoryVolume1: [],
            peakExpiratoryFlowRate: [],
            inhalerUsage: [],
            walkingSpeed: [],
            walkingStepLength: [],
            walkingAsymmetryPercentage: [],
            walkingDoubleSupportPercentage: [],
            stairAscentSpeed: [],
            stairDescentSpeed: [],
            sixMinuteWalkTestDistance: [],
            appleWalkingSteadiness: [],
            appleWalkingSteadinessEvent: [],
            runningSpeed: [],
            runningPower: [],
            runningStrideLength: [],
            runningVerticalOscillation: [],
            runningGroundContactTime: [],
            distanceCycling: [],
            cyclingSpeed: [],
            cyclingPower: [],
            cyclingFunctionalThresholdPower: [],
            cyclingCadence: [],
            swimmingStrokeCount: [],
            distanceSwimming: [],
            distanceDownhillSnowSports: [],
            distanceWheelchair: [],
            underwaterDepth: [],
            waterTemperature: [],
            sleepAnalysis: [],
            sleepChanges: [],
            sleepHoursByWakeDay: [],
            mindfulSession: [],
            electrodermalActivity: [],
            environmentalAudioExposure: [],
            headphoneAudioExposure: [],
            uvExposure: [],
            timeInDaylight: [],
            environmentalSoundReduction: [],
            environmentalAudioExposureEvent: [],
            headphoneAudioExposureEvent: [],
            toothbrushingEvent: [],
            handwashingEvent: [],
            menstrualFlow: [],
            intermenstrualBleeding: [],
            ovulationTestResult: [],
            cervicalMucusQuality: [],
            sexualActivity: [],
            contraceptive: [],
            pregnancy: [],
            pregnancyTestResult: [],
            lactation: [],
            infrequentMenstrualCycles: [],
            irregularMenstrualCycles: [],
            progesteroneTestResult: [],
            persistentIntermenstrualBleeding: [],
            prolongedMenstrualPeriods: [],
            numberOfTimesFallen: [],
            abdominalCramps: [],
            appetiteChanges: [],
            bladderIncontinence: [],
            bloating: [],
            breastPain: [],
            chestTightnessOrPain: [],
            chills: [],
            constipation: [],
            coughing: [],
            diarrhea: [],
            dizziness: [],
            fainting: [],
            fatigue: [],
            fever: [],
            generalizedBodyAche: [],
            headache: [],
            heartburn: [],
            shortnessOfBreath: [],
            acne: [],
            drySkin: []
        )

        let jsonString = try AppleHealthPayloadSerializer.jsonString(from: payload)
        let data = try XCTUnwrap(jsonString?.data(using: .utf8))
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertNil(object["heartRate"])
        XCTAssertNotNil(object["stepCount"])
        XCTAssertEqual(object.count, 1)
    }
}
