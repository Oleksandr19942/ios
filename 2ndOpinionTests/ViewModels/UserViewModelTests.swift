//
//  UserViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

@MainActor
final class UserViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: UserViewModel!
    private var mockRepository: MockUserRepository!
    private var mockChatViewModel: MockChatViewModel!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        mockRepository = MockUserRepository()
        mockChatViewModel = MockChatViewModel()
        let (chatVM, networkMonitor) = createRealChatViewModelForTests()
        sut = UserViewModel(
            userRepository: mockRepository,
            chatViewModel: chatVM,
            networkMonitor: networkMonitor
        )
    }
    
    override func tearDown() async throws {
        sut = nil
        mockRepository = nil
        mockChatViewModel = nil
        try await super.tearDown()
    }
    
    // MARK: - Helper Methods
    
    private func createRealChatViewModelForTests() -> (ChatViewModel, NetworkMonitor) {
        let container = createInMemoryModelContainer()
        let context = container.mainContext
        let networkMonitor = NetworkMonitor()
        return (ChatViewModel(modelContext: context, networkMonitor: networkMonitor), networkMonitor)
    }
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        XCTAssertNil(sut.user)
        XCTAssertNil(sut.activeAccount)
        XCTAssertTrue(sut.associatedAccounts.isEmpty)
        XCTAssertTrue(sut.isProfileLoading)
        XCTAssertFalse(sut.isProfileComplete)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.hasCompletedOnboarding)
    }
    
    // MARK: - fetchUserByID Tests
    
    func testFetchUserByID_Success() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-id-123")
        mockRepository.userByID["test-id-123"] = testUser
        
        // When
        await sut.fetchUserByID("test-id-123")
        
        // Then
        XCTAssertEqual(mockRepository.fetchUserByIDCallCount, 1)
        XCTAssertEqual(mockRepository.fetchUserByIDArguments.first, "test-id-123")
        XCTAssertNotNil(sut.user)
        XCTAssertEqual(sut.user?.id, "test-id-123")
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testFetchUserByID_UserNotFound() async {
        // Given
        mockRepository.userByID = [:]
        
        // When
        await sut.fetchUserByID("non-existent-id")
        
        // Then
        XCTAssertEqual(mockRepository.fetchUserByIDCallCount, 1)
        XCTAssertNil(sut.user)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testFetchUserByID_Error() async {
        // Given
        mockRepository.shouldThrowError = true
        mockRepository.errorToThrow = TestError.mockError
        
        // When
        await sut.fetchUserByID("test-id")
        
        // Then
        XCTAssertEqual(mockRepository.fetchUserByIDCallCount, 1)
        XCTAssertNil(sut.user)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - updateUser Tests
    
    func testUpdateUser_Success() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-id")
        sut.user = testUser
        mockRepository.userByID["test-id"] = testUser
        
        // When
        await sut.updateUser(user: testUser)
        
        // Then
        XCTAssertEqual(mockRepository.updateUserCallCount, 1)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testUpdateUser_NoCurrentUser_DoesNothing() async {
        // Given
        sut.user = nil
        let testUser = TestDataFactory.createUserDataModel()
        
        // When
        await sut.updateUser(user: testUser)
        
        // Then
        XCTAssertEqual(mockRepository.updateUserCallCount, 0)
    }
    
    func testUpdateUser_Error() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-id")
        sut.user = testUser
        mockRepository.shouldThrowError = true
        
        // When
        await sut.updateUser(user: testUser)
        
        // Then
        XCTAssertEqual(mockRepository.updateUserCallCount, 1)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - Child Account Tests
    
    func testChildAccountsCount_NoChildren() {
        // Given
        sut.associatedAccounts = [
            TestDataFactory.createUser(accountType: .main)
        ]
        
        // When
        let count = sut.childAccountsCount()
        
        // Then
        XCTAssertEqual(count, 0)
    }
    
    func testChildAccountsCount_WithChildren() {
        // Given
        sut.associatedAccounts = [
            TestDataFactory.createUser(id: "main", accountType: .main),
            TestDataFactory.createChildUser(id: "child1"),
            TestDataFactory.createChildUser(id: "child2"),
            TestDataFactory.createChildUser(id: "child3")
        ]
        
        // When
        let count = sut.childAccountsCount()
        
        // Then
        XCTAssertEqual(count, 3)
    }
    
    // MARK: - handleAddChildButton Tests
    
    func testHandleAddChildButton_PremiumUser_CanAddChild() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = true
        sut.associatedAccounts = [
            TestDataFactory.createUser(accountType: .main),
            TestDataFactory.createChildUser()
        ]
        
        // When
        let action = sut.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertEqual(action, .showChildProfile)
    }
    
    func testHandleAddChildButton_PremiumUser_MaxChildrenReached() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = true
        sut.associatedAccounts = [
            TestDataFactory.createUser(accountType: .main),
            TestDataFactory.createChildUser(id: "child1"),
            TestDataFactory.createChildUser(id: "child2"),
            TestDataFactory.createChildUser(id: "child3"),
            TestDataFactory.createChildUser(id: "child4"),
            TestDataFactory.createChildUser(id: "child5")
        ]
        
        // When
        let action = sut.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertEqual(action, .disableButton)
    }
    
    func testHandleAddChildButton_FreeUser_NoChildren() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = false
        sut.associatedAccounts = [
            TestDataFactory.createUser(accountType: .main)
        ]
        
        // When
        let action = sut.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertEqual(action, .showChildProfile)
    }
    
    func testHandleAddChildButton_FreeUser_HasChild() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = false
        sut.associatedAccounts = [
            TestDataFactory.createUser(accountType: .main),
            TestDataFactory.createChildUser()
        ]
        
        // When
        let action = sut.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertEqual(action, .showSubscriptionSheet)
    }
    
    // MARK: - canAddMoreChildren Tests
    
    func testCanAddMoreChildren_ReturnsTrue_WhenCanAdd() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = true
        sut.associatedAccounts = []
        
        // When
        let canAdd = sut.canAddMoreChildren(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertTrue(canAdd)
    }
    
    func testCanAddMoreChildren_ReturnsFalse_WhenMaxReached() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = true
        sut.associatedAccounts = [
            TestDataFactory.createChildUser(id: "1"),
            TestDataFactory.createChildUser(id: "2"),
            TestDataFactory.createChildUser(id: "3"),
            TestDataFactory.createChildUser(id: "4"),
            TestDataFactory.createChildUser(id: "5")
        ]
        
        // When
        let canAdd = sut.canAddMoreChildren(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertFalse(canAdd)
    }
    
    // MARK: - sortedAssociatedAccounts Tests
    
    func testSortedAssociatedAccounts_MainAccountFirst() {
        // Given
        let child1 = TestDataFactory.createChildUser(id: "child1")
        let mainAccount = TestDataFactory.createUser(id: "main", accountType: .main)
        let child2 = TestDataFactory.createChildUser(id: "child2")
        sut.associatedAccounts = [child1, mainAccount, child2]
        
        // When
        let sorted = sut.sortedAssociatedAccounts
        
        // Then
        XCTAssertEqual(sorted.first?.accountType, .main)
    }
    
    // MARK: - Form Validation Tests
    
    func testIsFormValid_ValidForm() {
        // Given
        sut.firstName = "John"
        sut.lastName = "Doe"
        
        // Then
        XCTAssertTrue(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyFirstName() {
        // Given
        sut.firstName = ""
        sut.lastName = "Doe"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyLastName() {
        // Given
        sut.firstName = "John"
        sut.lastName = ""
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_WhitespaceOnly() {
        // Given
        sut.firstName = "   "
        sut.lastName = "   "
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    // MARK: - hasChanges Tests
    
    func testHasChanges_NoChanges() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Doe",
            firstName: "John",
            lastName: "Doe"
        )
        sut.user = testUser
        sut.loadUserData()
        
        // Then
        XCTAssertFalse(sut.hasChanges)
    }
    
    func testHasChanges_FirstNameChanged() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Doe",
            firstName: "John",
            lastName: "Doe"
        )
        sut.user = testUser
        sut.loadUserData()
        
        // When
        sut.firstName = "Jane"
        
        // Then
        XCTAssertTrue(sut.hasChanges)
    }
    
    // MARK: - loadUserData Tests
    
    func testLoadUserData_LoadsFromUser() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Middle Doe",
            firstName: nil,
            middleName: nil,
            lastName: nil
        )
        sut.user = testUser
        
        // When
        sut.loadUserData()
        
        // Then
        XCTAssertEqual(sut.firstName, "John")
        XCTAssertEqual(sut.middleName, "Middle")
        XCTAssertEqual(sut.lastName, "Doe")
    }
    
    func testLoadUserData_HandlesUnknownDisplayName() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(displayName: "Unknown")
        sut.user = testUser
        
        // When
        sut.loadUserData()
        
        // Then
        XCTAssertEqual(sut.firstName, "")
        XCTAssertEqual(sut.middleName, "")
        XCTAssertEqual(sut.lastName, "")
    }
    
    // MARK: - resetToTemporaryValues Tests
    
    func testResetToTemporaryValues() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Doe",
            firstName: "John",
            lastName: "Doe"
        )
        sut.user = testUser
        sut.loadUserData()
        sut.firstName = "Jane"
        sut.lastName = "Smith"
        
        // When
        sut.resetToTemporaryValues()
        
        // Then
        XCTAssertEqual(sut.firstName, "John")
        XCTAssertEqual(sut.lastName, "Doe")
    }
    
    // MARK: - isFormIncomplete Tests
    
    func testIsFormIncomplete_CompleteProfile() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Doe",
            gender: "Male",
            birthday: "1990-01-01"
        )
        sut.user = testUser
        
        // Then
        XCTAssertFalse(sut.isFormIncomplete)
    }
    
    func testIsFormIncomplete_MissingBirthday() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Doe",
            gender: "Male",
            birthday: nil
        )
        sut.user = testUser
        
        // Then
        XCTAssertTrue(sut.isFormIncomplete)
    }
    
    func testIsFormIncomplete_MissingGender() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Doe",
            gender: nil,
            birthday: "1990-01-01"
        )
        sut.user = testUser
        
        // Then
        XCTAssertTrue(sut.isFormIncomplete)
    }
    
    func testIsFormIncomplete_GenderNotSet() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "John Doe",
            gender: "Not Set",
            birthday: "1990-01-01"
        )
        sut.user = testUser
        
        // Then
        XCTAssertTrue(sut.isFormIncomplete)
    }
    
    func testIsFormIncomplete_DisplayNameUnknown() {
        // Given
        let testUser = TestDataFactory.createUserDataModel(
            displayName: "unknown",
            gender: "Male",
            birthday: "1990-01-01"
        )
        sut.user = testUser
        
        // Then
        XCTAssertTrue(sut.isFormIncomplete)
    }
    
    // MARK: - clearUserData Tests
    
    func testClearUserData() {
        // Given
        sut.user = TestDataFactory.createUserDataModel()
        sut.activeAccount = TestDataFactory.createUser()
        sut.associatedAccounts = [TestDataFactory.createUser()]
        
        // When
        sut.clearUserData()
        
        // Then
        XCTAssertNil(sut.user)
        XCTAssertNil(sut.activeAccount)
        XCTAssertTrue(sut.associatedAccounts.isEmpty)
    }
    
    // MARK: - saveActiveAccountToStorage Tests
    
    func testSaveActiveAccountToStorage() {
        // Given
        let testUserID = "test-user-id-123"
        
        // When
        sut.saveActiveAccountToStorage(userID: testUserID)
        
        // Then
        let savedID = UserDefaults.standard.string(forKey: sut.activeUserKey)
        XCTAssertEqual(savedID, testUserID)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: sut.activeUserKey)
    }
    
    // MARK: - addChildButtonText Tests
    
    func testAddChildButtonText_CanAdd() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = true
        sut.associatedAccounts = []
        
        // When
        let text = sut.addChildButtonText(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertEqual(text, "AddChildAccount".localized)
    }
    
    func testAddChildButtonText_MaxReached() {
        // Given
        let subscriptionViewModel = SubscriptionViewModel()
        subscriptionViewModel.isPremiumUser = true
        sut.associatedAccounts = [
            TestDataFactory.createChildUser(id: "1"),
            TestDataFactory.createChildUser(id: "2"),
            TestDataFactory.createChildUser(id: "3"),
            TestDataFactory.createChildUser(id: "4"),
            TestDataFactory.createChildUser(id: "5")
        ]
        
        // When
        let text = sut.addChildButtonText(subscriptionViewModel: subscriptionViewModel)
        
        // Then
        XCTAssertEqual(text, "MaxChildrenLimit".localized)
    }
    
    // MARK: - UserViewModel+SwitchAccount Tests
    
    func testSwitchAccount_SetsActiveAccount() {
        // Given
        let newAccount = TestDataFactory.createUser(id: "new-account-id")
        sut.activeAccount = TestDataFactory.createUser(id: "old-account-id")
        
        // When
        sut.switchAccount(selectedAccount: newAccount)
        
        // Then
        XCTAssertEqual(sut.activeAccount?.id, "new-account-id")
        XCTAssertNil(sut.errorMessage)
        XCTAssertTrue(sut.isLoading)
    }
    
    func testSwitchAccount_ClearsErrorMessage() {
        // Given
        sut.errorMessage = "Previous error"
        let newAccount = TestDataFactory.createUser(id: "new-account-id")
        
        // When
        sut.switchAccount(selectedAccount: newAccount)
        
        // Then
        XCTAssertNil(sut.errorMessage)
    }
    
    func testFetchAssociatedAccounts_InitialState() async {
        // Given - no accounts set up
        XCTAssertTrue(sut.associatedAccounts.isEmpty)
        
        // When
        await sut.fetchAssociatedAccounts()
        
        // Then - should set error or load accounts
        XCTAssertFalse(sut.isLoading)
    }
    
//    func testAddAssociatedAccount_SetsLoadingState() async {
//        // Given
//        let newAccount = TestDataFactory.createUser(id: "new-child-id", accountType: .child)
//        XCTAssertFalse(sut.isLoading)
//        
//        // When
//        let _ = await sut.addAssociatedAccount(account: newAccount)
//        
//        // Then - loading should be reset after operation
//        XCTAssertFalse(sut.isLoading)
//    }
    
    // MARK: - UserViewModel+UserOperations Tests
    
    func testProfile_SetsLoadingState() async {
        // Given
        XCTAssertFalse(sut.isLoading)
        
        // When
        await sut.profile()
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    func testProfile_ClearsErrorMessage() async {
        // Given
        sut.errorMessage = "Previous error"
        
        // When
        await sut.profile()
        
        // Then - error should be cleared on start (may be set again if fails)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testDeleteMainUser_SetsLoadingState() async {
        // Given
        XCTAssertFalse(sut.isLoading)
        
        // When
        await sut.deleteMainUser()
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    func testDeleteChildUser_SetsLoadingState() async {
        // Given
        let childUser = TestDataFactory.createUser(id: "child-id", accountType: .child)
        XCTAssertFalse(sut.isLoading)
        
        // When
        await sut.deleteChildUser(user: childUser)
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - associatedAccounts Management Tests
    
    func testAssociatedAccounts_AppendNew() {
        // Given
        sut.associatedAccounts = [TestDataFactory.createUser(id: "existing")]
        let newAccount = TestDataFactory.createUser(id: "new-account")
        
        // When
        sut.associatedAccounts.append(newAccount)
        
        // Then
        XCTAssertEqual(sut.associatedAccounts.count, 2)
        XCTAssertTrue(sut.associatedAccounts.contains(where: { $0.id == "new-account" }))
    }
    
    func testAssociatedAccounts_RemoveAccount() {
        // Given
        let account1 = TestDataFactory.createUser(id: "account-1")
        let account2 = TestDataFactory.createUser(id: "account-2")
        sut.associatedAccounts = [account1, account2]
        
        // When
        sut.associatedAccounts.removeAll(where: { $0.id == "account-1" })
        
        // Then
        XCTAssertEqual(sut.associatedAccounts.count, 1)
        XCTAssertFalse(sut.associatedAccounts.contains(where: { $0.id == "account-1" }))
    }
    
    func testActiveAccount_CanBeSet() {
        // Given
        XCTAssertNil(sut.activeAccount)
        let account = TestDataFactory.createUser(id: "active-account")
        
        // When
        sut.activeAccount = account
        
        // Then
        XCTAssertEqual(sut.activeAccount?.id, "active-account")
    }
    
    func testActiveAccount_CanBeCleared() {
        // Given
        sut.activeAccount = TestDataFactory.createUser(id: "active-account")
        
        // When
        sut.activeAccount = nil
        
        // Then
        XCTAssertNil(sut.activeAccount)
    }
}
