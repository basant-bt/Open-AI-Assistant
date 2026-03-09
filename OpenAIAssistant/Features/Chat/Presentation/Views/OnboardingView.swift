//
//  OnboardingView.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import SwiftUI

struct OnboardingView: View {
    let onComplete: (String) -> Void
    
    @State private var apiKey = ""
    @State private var isKeyVisible = false
    
    private var isValidKey: Bool {
        apiKey.hasPrefix("sk-") && apiKey.count > 20
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 110, height: 110)
                    .shadow(color: .purple.opacity(0.4), radius: 20, y: 8)
                
                Image(systemName: "sparkles")
                    .font(.system(size: 50))
                    .foregroundStyle(.white)
            }
            .padding(.bottom, 28)
            
            // Title
            Text("AI Assistant")
                .font(.system(size: 34, weight: .bold))
            
            Text("Powered by OpenAI GPT-4")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
                .padding(.bottom, 48)
            
            // Features list
            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(
                    icon: "bolt.fill",
                    color: .yellow,
                    title: "Instant Answers",
                    subtitle: "Powered by GPT-4o mini"
                )
                FeatureRow(
                    icon: "lock.shield.fill",
                    color: .green,
                    title: "Secure & Private",
                    subtitle: "Key stored in iOS Keychain"
                )
                FeatureRow(
                    icon: "bubble.left.and.bubble.right.fill",
                    color: .blue,
                    title: "Full Conversations",
                    subtitle: "Context-aware chat history"
                )
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
            
            // API Key Input
            VStack(alignment: .leading, spacing: 8) {
                Text("OpenAI API Key")
                    .font(.headline)
                    .padding(.horizontal, 4)
                
                HStack {
                    if isKeyVisible {
                        TextField("sk-proj-...", text: $apiKey)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    } else {
                        SecureField("sk-proj-...", text: $apiKey)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    
                    Button {
                        isKeyVisible.toggle()
                    } label: {
                        Image(systemName: isKeyVisible ? "eye.slash" : "eye")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(14)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Validation indicator
                if !apiKey.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: isValidKey ? "checkmark.circle.fill" : "xmark.circle.fill")
                        Text(isValidKey ? "Valid key format" : "Key should start with sk-")
                    }
                    .font(.caption)
                    .foregroundStyle(isValidKey ? .green : .red)
                    .padding(.horizontal, 4)
                }
                
                Text("Get your key at platform.openai.com → API Keys")
                    .font(.caption)
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 4)
            }
            .padding(.horizontal, 28)
            
            Spacer().frame(height: 24)
            
            // CTA Button
            Button {
                onComplete(apiKey)
            } label: {
                HStack {
                    Text("Get Started")
                        .font(.headline)
                    Image(systemName: "arrow.right")
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    isValidKey
                    ? AnyShapeStyle(LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                      ))
                    : AnyShapeStyle(Color.secondary.opacity(0.4))
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(
                    color: isValidKey ? .blue.opacity(0.4) : .clear,
                    radius: 10, y: 4
                )
            }
            .disabled(!isValidKey)
            .padding(.horizontal, 28)
            
            // Link to OpenAI
            Link(destination: URL(string: "https://platform.openai.com/api-keys")!) {
                Text("Don't have a key? Create one →")
                    .font(.footnote)
                    .foregroundStyle(.blue)
            }
            .padding(.top, 16)
            
            Spacer()
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
