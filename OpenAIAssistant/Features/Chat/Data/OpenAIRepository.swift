//
//  OpenAIRepository.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import Foundation


protocol OpenAIRepositoryProtocol {
    func sendMessage(messages: [Message], systemPrompt: String) async throws -> String
}

final class OpenAIRepository: OpenAIRepositoryProtocol {
    
    private let networkManager: NetworkManager
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    private let model = "gpt-4o-mini"
    
    init(networkManager: NetworkManager = .shared) {
        self.networkManager = networkManager
    }
    
    func sendMessage(messages: [Message], systemPrompt: String) async throws -> String {
        guard let apiKey = KeychainManager.shared.retrieve(key: "openai_api_key"),
              !apiKey.isEmpty else {
            throw APIError.noAPIKey
        }
        
        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }
        
        // Build message history
        var chatMessages: [ChatMessage] = [
            ChatMessage(role: "system", content: systemPrompt)
        ]
        chatMessages += messages.map {
            ChatMessage(role: $0.role.rawValue, content: $0.content)
        }
        
        let requestBody = ChatCompletionRequest(
            model: model,
            messages: chatMessages,
            temperature: 0.7,
            maxTokens: 1000
        )
        
        let headers = [
            "Content-Type": "application/json",
            "Authorization": "Bearer \(apiKey)"
        ]
        
        let response: ChatCompletionResponse = try await networkManager.request(
            url: url,
            headers: headers,
            body: requestBody
        )
        
        guard let content = response.choices.first?.message.content else {
            throw APIError.decodingFailed
        }
        
        return content
    }
}
