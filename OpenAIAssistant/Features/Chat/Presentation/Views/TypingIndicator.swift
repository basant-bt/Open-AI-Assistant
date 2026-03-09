//
//  TypingIndicator.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import SwiftUI


struct TypingIndicator: View {
    @State private var animate = false
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            // AI Avatar
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 32, height: 32)
                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
            }
            
            HStack(spacing: 5) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.secondary)
                        .frame(width: 8, height: 8)
                        .scaleEffect(animate ? 1.2 : 0.8)
                        .opacity(animate ? 1.0 : 0.4)
                        .animation(
                            .easeInOut(duration: 0.5)
                            .repeatForever()
                            .delay(Double(index) * 0.15),
                            value: animate
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemBackground))
            .clipShape(
                .rect(topLeadingRadius: 4, bottomLeadingRadius: 18,
                      bottomTrailingRadius: 18, topTrailingRadius: 18)
            )
            
            Spacer(minLength: 60)
        }
        .padding(.horizontal, 16)
        .onAppear { animate = true }
    }
}
