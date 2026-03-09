//
//  SendMessageUseCase.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//



import Foundation

final class SendMessageUseCase {
    private let repository: OpenAIRepositoryProtocol
    
    init(repository: OpenAIRepositoryProtocol = OpenAIRepository()) {
        self.repository = repository
    }
    
    func execute(
        userInput: String,
        history: [Message],
        systemPrompt: String
    ) async throws -> Message {
        var messages = history
        let userMessage = Message(role: .user, content: userInput)
        messages.append(userMessage)
        
        let responseText = try await repository.sendMessage(
            messages: messages,
            systemPrompt: systemPrompt
        )
        
        return Message(role: .assistant, content: responseText)
    }
}
