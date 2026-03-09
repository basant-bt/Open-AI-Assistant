//
//  ChatView.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import SwiftUI

@available(iOS 17.0, *)
struct ChatView: View {
    @State private var viewModel = ChatViewModel()
    @AppStorage("hasSetAPIKey") private var hasSetAPIKey = false   
    @State private var showSettings = false

    var body: some View {
        // ── Show Onboarding if key not set yet ──
        if !hasSetAPIKey {
            OnboardingView { key in
                viewModel.saveAPIKey(key)
                hasSetAPIKey = true
            }
        } else {
            mainChatView
        }
    }
    
    // MARK: - Main Chat
    private var mainChatView: some View {
        NavigationStack {
            VStack(spacing: 0) {
                messageList
                Divider()
                InputBar(
                    text: $viewModel.inputText,
                    isLoading: viewModel.isLoading,
                    onSend: viewModel.sendMessage
                )
            }
            .navigationTitle("AI Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.clearChat()
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()                     
            }
            
            .onChange(of: hasSetAPIKey) {
                if !hasSetAPIKey {
                    viewModel.resetSession()
                }
            }
            
            
        }
    }
    
    // MARK: - Message List
    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    if viewModel.isLoading {
                        TypingIndicator()
                            .id("typing")
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    if let error = viewModel.errorMessage {
                        ErrorBanner(message: error)
                            .padding(.horizontal)
                            .id("error")
                    }
                }
                .padding(.vertical, 12)
                .animation(.spring(duration: 0.3), value: viewModel.messages.count)
                .animation(.spring(duration: 0.3), value: viewModel.isLoading)
            }
            .onChange(of: viewModel.messages.count) {
                withAnimation {
                    proxy.scrollTo(viewModel.messages.last?.id, anchor: .bottom)
                }
            }
            .onChange(of: viewModel.isLoading) {
                if viewModel.isLoading {
                    withAnimation {
                        proxy.scrollTo("typing", anchor: .bottom)
                    }
                }
            }
        }
    }
}

// MARK: - Input Bar
struct InputBar: View {
    @Binding var text: String
    let isLoading: Bool
    let onSend: () -> Void
    @FocusState private var isFocused: Bool
    
    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }
    
    var body: some View {
        HStack(spacing: 12) {
            TextField("Message...", text: $text, axis: .vertical)
                .lineLimit(1...5)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .focused($isFocused)
            
            Button(action: onSend) {
                ZStack {
                    Circle()
                        .fill(
                            canSend
                            ? AnyShapeStyle(LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                              ))
                            : AnyShapeStyle(Color.secondary.opacity(0.3))
                        )
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: "arrow.up")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .disabled(!canSend)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
    }
}

// MARK: - Error Banner
struct ErrorBanner: View {
    let message: String
    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.caption)
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.red.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
//#Preview {
//    ChatView()
//}
