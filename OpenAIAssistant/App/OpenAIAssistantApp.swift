//
//  OpenAIAssistantApp.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import SwiftUI

@main
struct AIAssistantApp: App {
    var body: some Scene {
        WindowGroup {
            if #available(iOS 17.0, *) {
                ChatView()
            } else {
                // Fallback on earlier versions
            }
        }
    }
}
