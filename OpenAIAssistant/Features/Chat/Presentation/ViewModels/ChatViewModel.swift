//
//  ChatViewModel.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import Foundation

import Observation

@available(iOS 17.0, *)
@Observable
final class ChatViewModel {
    
    // MARK: - State
    var messages: [Message] = []
    var inputText: String = ""
    var isLoading: Bool = false
    var errorMessage: String? = nil
    var showAPIKeyAlert: Bool = false
    
    // MARK: - Config
    let systemPrompt = """
    You are a helpful, intelligent AI assistant. 
    Be concise, clear, and friendly. 
    Format responses with markdown when helpful.
    """
    
    // MARK: - Dependencies
    private let sendMessageUseCase: SendMessageUseCase
    
    init(sendMessageUseCase: SendMessageUseCase = SendMessageUseCase()) {
        self.sendMessageUseCase = sendMessageUseCase
        setupInitialMessage()
    }
    
    // MARK: - Actions
    
    func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isLoading else { return }
        
        let userMessage = Message(role: .user, content: text)
        messages.append(userMessage)
        inputText = ""
        isLoading = true
        errorMessage = nil
        
        Task { @MainActor in
            do {
                let response = try await sendMessageUseCase.execute(
                    userInput: text,
                    history: messages.dropLast(),
                    systemPrompt: systemPrompt
                )
                messages.append(response)
            } catch APIError.noAPIKey {
                showAPIKeyAlert = true
                messages.removeLast() 
            } catch {
                errorMessage = error.localizedDescription
                messages.removeLast()
            }
            isLoading = false
        }
    }
    
    func saveAPIKey(_ key: String) {
        KeychainManager.shared.save(key: "openai_api_key", value: key)
    }
    
    func clearChat() {
        messages = []
        setupInitialMessage()
    }
    
    // MARK: - Private
    
    private func setupInitialMessage() {
        messages = [
            Message(
                role: .assistant,
                content: "Hi! I'm your AI assistant. How can I help you today? "
            )
        ]
    }
    
    func resetSession() {
        messages = []
        inputText = ""
        isLoading = false
        errorMessage = nil
        setupInitialMessage()
    }
    
    
    
}
