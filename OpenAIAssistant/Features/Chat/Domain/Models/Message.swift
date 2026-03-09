//
//  Message.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import Foundation


struct Message: Identifiable, Equatable {
    let id: UUID
    let role: MessageRole
    let content: String
    let timestamp: Date
    var isStreaming: Bool
    
    init(
        id: UUID = UUID(),
        role: MessageRole,
        content: String,
        timestamp: Date = .now,
        isStreaming: Bool = false
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.isStreaming = isStreaming
    }
}

enum MessageRole: String {
    case user, assistant, system
}
