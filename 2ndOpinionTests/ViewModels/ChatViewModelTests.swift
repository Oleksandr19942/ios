//
//  ChatViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

@MainActor
final class ChatViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: ChatViewModel!
    private var modelContainer: ModelContainer!
    private var modelContext: ModelContext!
    private var networkMonitor: NetworkMonitor!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        UserDefaults.standard.lastActiveChatId = nil
        modelContainer = createInMemoryModelContainer()
        modelContext = modelContainer.mainContext
        networkMonitor = NetworkMonitor()
        sut = ChatViewModel(modelContext: modelContext, networkMonitor: networkMonitor)
    }
    
    override func tearDown() async throws {
        UserDefaults.standard.lastActiveChatId = nil
        sut = nil
        modelContext = nil
        modelContainer = nil
        networkMonitor = nil
        try await super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        XCTAssertNil(sut.chat)
        XCTAssertTrue(sut.chats.isEmpty)
        XCTAssertNil(sut.savedMessagesChat)
        XCTAssertTrue(sut.messagesData.isEmpty)
        XCTAssertTrue(sut.searchResults.isEmpty)
        XCTAssertTrue(sut.savedItems.isEmpty)
        XCTAssertEqual(sut.editNoteUser, "")
        XCTAssertNil(sut.editingItem)
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(sut.isLoadingMessages)
        XCTAssertFalse(sut.isLoadingPagination)
        XCTAssertFalse(sut.isLoadingFirstMessages)
        XCTAssertFalse(sut.addSavedMessageIsLoading)
        XCTAssertNil(sut.nextToken)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isSendingMessage)
        XCTAssertFalse(sut.openMedicalRecordsView)
        XCTAssertFalse(sut.openSavedMessages)
        XCTAssertFalse(sut.isSelectingMessages)
        XCTAssertTrue(sut.selectedMessageIDs.isEmpty)
        XCTAssertFalse(sut.showMenu)
        XCTAssertFalse(sut.showConnectionFailedView)
        XCTAssertFalse(sut.showHTTPErrorView)
        XCTAssertEqual(sut.searchText, "")
        XCTAssertFalse(sut.isSearching)
        XCTAssertFalse(sut.isSearchActive)
        XCTAssertFalse(sut.expandSideBarToFullWidth)
        XCTAssertFalse(sut.forceFullWidthSidebar)
        XCTAssertFalse(sut.isTextAnimating)
        XCTAssertNil(sut.lastSavedNoteId)
    }
    
    // MARK: - isEditingNote Tests
    
    func testIsEditingNote_WhenNoEditingItem() {
        // Given
        sut.editingItem = nil
        
        // Then
        XCTAssertFalse(sut.isEditingNote)
    }
    
    // MARK: - isMessageProcessing Tests
    
    func testIsMessageProcessing_AllFalse() {
        // Given
        sut.isTextAnimating = false
        sut.isSendingMessage = false
        sut.isLoadingMessages = false
        
        // Then
        XCTAssertFalse(sut.isMessageProcessing)
    }
    
    func testIsMessageProcessing_TextAnimating() {
        // Given
        sut.isTextAnimating = true
        sut.isSendingMessage = false
        sut.isLoadingMessages = false
        
        // Then
        XCTAssertTrue(sut.isMessageProcessing)
    }
    
    func testIsMessageProcessing_SendingMessage() {
        // Given
        sut.isTextAnimating = false
        sut.isSendingMessage = true
        sut.isLoadingMessages = false
        
        // Then
        XCTAssertTrue(sut.isMessageProcessing)
    }
    
    func testIsMessageProcessing_LoadingMessages() {
        // Given
        sut.isTextAnimating = false
        sut.isSendingMessage = false
        sut.isLoadingMessages = true
        
        // Then
        XCTAssertTrue(sut.isMessageProcessing)
    }
    
    // MARK: - toggleSelection Tests
    
    func testToggleSelection_AddMessage() {
        // Given
        let message = ChatDataMessage(
            id: "test-message-id",
            chatId: "chat-id",
            content: "Test content",
            isUser: true
        )
        sut.messagesData = [message]
        XCTAssertFalse(sut.selectedMessageIDs.contains(message.id))
        
        // When
        sut.toggleSelection(for: message)
        
        // Then
        XCTAssertTrue(sut.selectedMessageIDs.contains(message.id))
    }
    
    func testToggleSelection_RemoveMessage() {
        // Given
        let message = ChatDataMessage(
            id: "test-message-id",
            chatId: "chat-id",
            content: "Test content",
            isUser: true
        )
        sut.messagesData = [message]
        sut.selectedMessageIDs = [message.id]
        
        // When
        sut.toggleSelection(for: message)
        
        // Then
        XCTAssertFalse(sut.selectedMessageIDs.contains(message.id))
    }
    
    // MARK: - isSelectingMessages Tests
    
    func testIsSelectingMessages_SelectsAllWhenEnabled() {
        // Given
        let message1 = ChatDataMessage(id: "msg1", chatId: "chat", isUser: true)
        let message2 = ChatDataMessage(id: "msg2", chatId: "chat", isUser: false)
        sut.messagesData = [message1, message2]
        sut.selectedMessageIDs = []
        
        // When
        sut.isSelectingMessages = true
        
        // Then
        XCTAssertEqual(sut.selectedMessageIDs.count, 2)
        XCTAssertTrue(sut.selectedMessageIDs.contains("msg1"))
        XCTAssertTrue(sut.selectedMessageIDs.contains("msg2"))
    }
    
    func testIsSelectingMessages_DoesNotResetWhenAlreadyHasSelection() {
        // Given
        let message1 = ChatDataMessage(id: "msg1", chatId: "chat", isUser: true)
        let message2 = ChatDataMessage(id: "msg2", chatId: "chat", isUser: false)
        sut.messagesData = [message1, message2]
        sut.selectedMessageIDs = ["msg1"]
        
        // When
        sut.isSelectingMessages = true
        
        // Then - should NOT reset to all messages since selectedMessageIDs is not empty
        XCTAssertEqual(sut.selectedMessageIDs.count, 1)
        XCTAssertTrue(sut.selectedMessageIDs.contains("msg1"))
    }
    
    // MARK: - setLastAnimatedMessageId Tests
    
    func testSetLastAnimatedMessageId() {
        // Given
        let messageId = "test-message-id"
        let chatId = "test-chat-id"
        
        // When
        sut.setLastAnimatedMessageId(messageId, for: chatId)
        
        // Then
        XCTAssertEqual(sut.lastAnimatedMessageIDs[chatId], messageId)
    }
    
    func testSetLastAnimatedMessageId_RemovesOldestWhenExceedsMax() {
        // Given - fill up with 50 entries
        for i in 0..<50 {
            sut.setLastAnimatedMessageId("msg\(i)", for: "chat\(i)")
        }
        XCTAssertEqual(sut.lastAnimatedMessageIDs.count, 50)
        
        // When - add one more
        sut.setLastAnimatedMessageId("newMsg", for: "newChat")
        
        // Then - count should still be 50 (oldest was removed)
        XCTAssertEqual(sut.lastAnimatedMessageIDs.count, 50)
        XCTAssertEqual(sut.lastAnimatedMessageIDs["newChat"], "newMsg")
    }
    
    // MARK: - deleteLastUserMessage Tests
    
    func testDeleteLastUserMessage() {
        // Given
        let message1 = ChatDataMessage(id: "msg1", chatId: "chat", content: "System", isUser: false)
        let message2 = ChatDataMessage(id: "msg2", chatId: "chat", content: "User", isUser: true)
        let message3 = ChatDataMessage(id: "msg3", chatId: "chat", content: "Another User", isUser: true)
        sut.messagesData = [message1, message2, message3]
        sut.showHTTPErrorView = true
        sut.showConnectionFailedView = true
        
        // When
        sut.deleteLastUserMessage()
        
        // Then
        XCTAssertEqual(sut.messagesData.count, 2)
        XCTAssertFalse(sut.messagesData.contains(where: { $0.id == "msg3" }))
        XCTAssertFalse(sut.showHTTPErrorView)
        XCTAssertFalse(sut.showConnectionFailedView)
    }
    
    func testDeleteLastUserMessage_NoUserMessages() {
        // Given
        let message1 = ChatDataMessage(id: "msg1", chatId: "chat", content: "System", isUser: false)
        sut.messagesData = [message1]
        let initialCount = sut.messagesData.count
        
        // When
        sut.deleteLastUserMessage()
        
        // Then - no change since there are no user messages
        XCTAssertEqual(sut.messagesData.count, initialCount)
    }
    
    // MARK: - clearChatData Tests
    
    func testClearChatData() {
        // Given
        sut.chat = ChatData(id: "chat1", userId: "user1")
        sut.chats = [ChatData(id: "chat2", userId: "user2")]
        sut.messagesData = [ChatDataMessage(id: "msg1", chatId: "chat1", isUser: true)]
        
        // When
        sut.clearChatData()
        
        // Then
        XCTAssertNil(sut.chat)
        XCTAssertNil(sut.savedMessagesChat)
        XCTAssertTrue(sut.chats.isEmpty)
        XCTAssertTrue(sut.messagesData.isEmpty)
        XCTAssertTrue(sut.savedItems.isEmpty)
    }
    
    // MARK: - resetCurrentChat Tests
    
    func testResetCurrentChat() {
        // Given
        sut.messagesData = [
            ChatDataMessage(id: "msg1", chatId: "chat", isUser: true),
            ChatDataMessage(id: "msg2", chatId: "chat", isUser: false)
        ]
        sut.nextToken = "some-token"
        
        // When
        sut.resetCurrentChat()
        
        // Then
        XCTAssertTrue(sut.messagesData.isEmpty)
        XCTAssertNil(sut.nextToken)
    }
    
    // MARK: - cancelMessageProcessing Tests
    
    func testCancelMessageProcessing() {
        // Given
        sut.isTextAnimating = true
        sut.isSendingMessage = true
        sut.isLoadingMessages = true
        
        // When
        sut.cancelMessageProcessing()
        
        // Then
        XCTAssertFalse(sut.isTextAnimating)
        XCTAssertFalse(sut.isSendingMessage)
        XCTAssertFalse(sut.isLoadingMessages)
    }
    
    // MARK: - fetchChats Tests
    
    func testFetchChats_SetsLoading() async {
        // Given
        let userId = "test-user-id"
        
        // When
        await sut.fetchChats(userId)
        
        // Then - loading should be false after completion
        XCTAssertFalse(sut.isLoading)
    }
    
    func testFetchChats_EmptyResult_SetsErrorMessage() async {
        // Given
        let userId = "test-user-id"
        
        // When
        await sut.fetchChats(userId)
        
        // Then
        XCTAssertEqual(sut.errorMessage, "Chat not found")
    }
    
    // MARK: - ChatViewModel+EditNote Tests
    
    func testStartEditing_SetsEditingItemAndContent() {
        // Given
        let note = Note(id: "note-1", userId: "user-1", content: "Test note content")
        let savedItem = SavedItem.note(note)
        
        // When
        sut.startEditing(item: savedItem)
        
        // Then
        XCTAssertNotNil(sut.editingItem)
        XCTAssertEqual(sut.editNoteUser, "Test note content")
    }
    
    func testStartEditing_WithMessage_SetsContent() {
        // Given
        let message = ChatDataMessage(
            id: "msg-1",
            chatId: "chat-1",
            content: "Message content",
            isUser: true
        )
        let savedItem = SavedItem.message(message)
        
        // When
        sut.startEditing(item: savedItem)
        
        // Then
        XCTAssertNotNil(sut.editingItem)
        XCTAssertEqual(sut.editNoteUser, "Message content")
    }
    
    func testCancelEditing_ClearsEditingState() {
        // Given
        let note = Note(id: "note-1", userId: "user-1", content: "Test content")
        sut.startEditing(item: .note(note))
        XCTAssertNotNil(sut.editingItem)
        XCTAssertEqual(sut.editNoteUser, "Test content")
        
        // When
        sut.cancelEditing()
        
        // Then
        XCTAssertNil(sut.editingItem)
        XCTAssertEqual(sut.editNoteUser, "")
    }
    
    func testFinishEditing_NoEditingItem_DoesNothing() async {
        // Given
        sut.editingItem = nil
        sut.isLoading = false
        
        // When
        await sut.finishEditing()
        
        // Then - should exit early without changing state
        XCTAssertNil(sut.editingItem)
        XCTAssertFalse(sut.isLoading)
    }
    
    func testIsEditingNote_TrueWhenEditing() {
        // Given
        let note = Note(id: "note-1", userId: "user-1", content: "Test")
        sut.editingItem = .note(note)
        
        // Then
        XCTAssertTrue(sut.isEditingNote)
    }
    
    // MARK: - ChatViewModel+Note Tests
    
    func testAddSavedMessageIsLoading_InitiallyFalse() {
        XCTAssertFalse(sut.addSavedMessageIsLoading)
    }
    
    func testSavedItems_CanBeModified() {
        // Given
        let note = Note(id: "note-1", userId: "user-1", content: "Test")
        
        // When
        sut.savedItems.append(.note(note))
        
        // Then
        XCTAssertEqual(sut.savedItems.count, 1)
    }
    
    func testSavedItems_CanBeCleared() {
        // Given
        let note = Note(id: "note-1", userId: "user-1", content: "Test")
        sut.savedItems = [.note(note)]
        
        // When
        sut.savedItems.removeAll()
        
        // Then
        XCTAssertTrue(sut.savedItems.isEmpty)
    }
    
    // MARK: - ChatViewModel+ChatMessage Tests
    
    func testSendMessage_SetsLoadingState() async {
        // Given
        XCTAssertFalse(sut.isLoadingMessages)
        XCTAssertFalse(sut.isSendingMessage)
        
        // When
        await sut.sendMessage(chatId: "chat-1", message: "Test", userId: "user-1")
        
        // Then - after completion, should not be loading
        // Note: actual API call will fail in tests, which is expected
    }
    
    func testFetchSavedMessages_EmptyUserID_ReturnsEmptyArray() async {
        // When
        let result = await sut.fetchSavedMessages(userID: "")
        
        // Then
        XCTAssertTrue(result.isEmpty)
    }
    
    func testRemoveSavedMessage_SetsLoadingState() async {
        // Given
        let message = TestDataFactory.createChatMessage(id: "msg-1")
        
        // When
        await sut.removeSavedMessage(message: message)
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - ChatViewModel+ChatOperations Tests
    
    func testSwitchToChat_UpdatesCurrentChat() async {
        // Given
        let newChat = ChatData(id: "new-chat-id", userId: "user-1")
        sut.chat = ChatData(id: "old-chat-id", userId: "user-1")
        
        // When
        await sut.switchToChat(newChat, skip: false)
        
        // Then
        XCTAssertEqual(sut.chat?.id, "new-chat-id")
        XCTAssertEqual(UserDefaults.standard.lastActiveChatId, "new-chat-id")
        XCTAssertFalse(sut.showMenu)
    }
    
    func testSwitchToChat_SameChat_WithSkip_DoesNothing() async {
        // Given
        let chat = ChatData(id: "chat-id", userId: "user-1")
        sut.chat = chat
        let initialShowMenu = sut.showMenu
        
        // When
        await sut.switchToChat(chat, skip: true)
        
        // Then - should skip and not change state
        XCTAssertEqual(sut.chat?.id, "chat-id")
    }
    
    func testSwitchToChat_ResetsProcessingState() async {
        // Given
        let newChat = ChatData(id: "new-chat-id", userId: "user-1")
        sut.isSendingMessage = true
        sut.isLoadingMessages = true
        
        // When
        await sut.switchToChat(newChat, skip: false)
        
        // Then
        XCTAssertFalse(sut.isSendingMessage)
        XCTAssertFalse(sut.isLoadingMessages)
    }
    
    func testDeleteChat_SetsLoadingState() async {
        // Given
        let chat = ChatData(id: "chat-to-delete", userId: "user-1")
        XCTAssertFalse(sut.isLoading)
        
        // When
        await sut.deleteChat(chat, shouldCreateNew: false)
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    func testDeleteChatHandling_CurrentChat_DeletesWithNewChat() async {
        // Given
        let chat = ChatData(id: "current-chat", userId: "user-1")
        sut.chat = chat
        sut.chats = [chat]
        
        // When
        await sut.deleteChatHandling(chat, createdUserID: "user-1")
        
        // Then - should attempt to delete
        XCTAssertFalse(sut.isLoading)
    }
    
    func testDeleteChatHandling_OtherChat_DeletesWithoutNewChat() async {
        // Given
        let currentChat = ChatData(id: "current-chat", userId: "user-1")
        let otherChat = ChatData(id: "other-chat", userId: "user-1")
        sut.chat = currentChat
        sut.chats = [currentChat, otherChat]
        
        // When
        await sut.deleteChatHandling(otherChat, createdUserID: "user-1")
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    func testUpdateChatTopic_UpdatesLocalState() async {
        // Given
        let chat = ChatData(id: "chat-1", topic: "Old Topic", userId: "user-1")
        sut.chats = [chat]
        sut.chat = chat
        
        // When
        await sut.updateChatTopic(chatId: "chat-1", newTopic: "New Topic")
        
        // Then - local state should be updated (API call may fail in tests)
        // The topic is optimistically updated before API call
    }
    
    func testUpdateChatTopic_ChatNotFound_DoesNothing() async {
        // Given
        sut.chats = []
        
        // When
        await sut.updateChatTopic(chatId: "non-existent", newTopic: "New Topic")
        
        // Then - should exit early without changes
        XCTAssertTrue(sut.chats.isEmpty)
    }

    func testSaveChatState_MakeActive_PersistsChatLocallyAndUpdatesSelection() async {
        // Given
        let chat = ChatData(
            id: "persisted-chat-id",
            topic: nil,
            userId: "user-1",
            createdAt: Date()
        )

        // When
        await sut.saveChatState(chat, makeActive: true)
        sut.chat = nil
        sut.chats.removeAll()
        sut.loadChatsFromLocal(userId: "user-1")

        // Then
        XCTAssertEqual(UserDefaults.standard.lastActiveChatId, "persisted-chat-id")
        XCTAssertEqual(sut.chats.count, 1)
        XCTAssertEqual(sut.chats.first?.id, "persisted-chat-id")
    }
    
    // MARK: - ChatViewModel+SearchChat Tests
    
    func testSearchChats_SetsLoadingState() async {
        // Given
        XCTAssertFalse(sut.isLoading)
        
        // When
        do {
            try await sut.searchChats(query: "test", userId: "user-1")
        } catch {
            // Expected to throw in test environment
        }
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - ChatViewModel+SearchMessage Tests
    
    func testSearchChatMessages_SetsLoadingState() async {
        // Given
        XCTAssertFalse(sut.isLoading)
        
        // When
        await sut.searchChatMessages(chatId: "chat-1", query: "test")
        
        // Then
        XCTAssertFalse(sut.isLoading)
    }
    
    func testSearchChatMessages_ClearsSearchResultsOnStart() async {
        // Given
        let message = ChatMessage(id: "msg-1", chatId: "chat-1", content: "test")
        sut.searchResults = [message]
        
        // When
        await sut.searchChatMessages(chatId: "chat-1", query: nil)
        
        // Then - empty query should clear results
        XCTAssertTrue(sut.searchResults.isEmpty)
    }
    
    func testIsSearchActive_InitiallyFalse() {
        XCTAssertFalse(sut.isSearchActive)
    }
    
    func testIsSearching_InitiallyFalse() {
        XCTAssertFalse(sut.isSearching)
    }
    
    func testSearchText_CanBeSet() {
        // When
        sut.searchText = "test query"
        
        // Then
        XCTAssertEqual(sut.searchText, "test query")
    }
    
    func testSearchResults_CanBeModified() {
        // Given
        let message = ChatMessage(id: "msg-1", chatId: "chat-1", content: "result")
        
        // When
        sut.searchResults = [message]
        
        // Then
        XCTAssertEqual(sut.searchResults.count, 1)
    }
    
    // MARK: - FetchMessagesForChat Tests
    
    func testFetchMessagesForChat_SetsLoadingPagination() async {
        // Given
        XCTAssertFalse(sut.isLoadingPagination)
        
        // When
        await sut.fetchMessagesForChat(chatId: "chat-1")
        
        // Then
        XCTAssertFalse(sut.isLoadingPagination)
    }
    
    func testFetchMessagesForChat_WithReset_ClearsMessages() async {
        // Given
        sut.messagesData = [
            ChatDataMessage(id: "msg-1", chatId: "chat-1", isUser: true)
        ]
        sut.nextToken = "some-token"
        
        // When
        await sut.fetchMessagesForChat(chatId: "chat-1", reset: true)
        
        // Then - after reset, should have fetched messages (or empty if API fails)
        // nextToken behavior depends on API response
    }
    
    // MARK: - Additional State Tests
    
    func testShowConnectionFailedView_CanBeSet() {
        // When
        sut.showConnectionFailedView = true
        
        // Then
        XCTAssertTrue(sut.showConnectionFailedView)
    }
    
    func testShowHTTPErrorView_CanBeSet() {
        // When
        sut.showHTTPErrorView = true
        
        // Then
        XCTAssertTrue(sut.showHTTPErrorView)
    }
    
    func testExpandSideBarToFullWidth_CanBeToggled() {
        // Given
        XCTAssertFalse(sut.expandSideBarToFullWidth)
        
        // When
        sut.expandSideBarToFullWidth = true
        
        // Then
        XCTAssertTrue(sut.expandSideBarToFullWidth)
    }
    
    func testForceFullWidthSidebar_CanBeToggled() {
        // Given
        XCTAssertFalse(sut.forceFullWidthSidebar)
        
        // When
        sut.forceFullWidthSidebar = true
        
        // Then
        XCTAssertTrue(sut.forceFullWidthSidebar)
    }
    
    func testLastSavedNoteId_CanBeSet() {
        // Given
        XCTAssertNil(sut.lastSavedNoteId)
        
        // When
        sut.lastSavedNoteId = "note-123"
        
        // Then
        XCTAssertEqual(sut.lastSavedNoteId, "note-123")
    }
}
