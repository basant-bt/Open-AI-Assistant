//
//  SettingsView.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("hasSetAPIKey") private var hasSetAPIKey = false

    @State private var newKey = ""
    @State private var isKeyVisible = false
    @State private var saveStatus: SaveStatus = .idle
    @State private var currentKeyMasked = ""
    @State private var showLogoutConfirm = false

    enum SaveStatus { case idle, saved }

    private var isValidKey: Bool {
        newKey.hasPrefix("sk-") && newKey.count > 20
    }

    var body: some View {
        NavigationStack {
            Form {

                // ── Current Key Status ──
                Section {
                    HStack {
                        Label("Status", systemImage: "lock.shield.fill")
                        Spacer()
                        if currentKeyMasked.isEmpty {
                            Text("Not set")
                                .foregroundStyle(.red)
                        } else {
                            Text(currentKeyMasked)
                                .foregroundStyle(.secondary)
                                .font(.system(.caption, design: .monospaced))
                        }
                    }
                } header: {
                    Text("Current API Key")
                }

                // ── Update Key ──
                Section {
                    HStack {
                        if isKeyVisible {
                            TextField("sk-proj-...", text: $newKey)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                        } else {
                            SecureField("sk-proj-...", text: $newKey)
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

                    Button {
                        saveKey()
                    } label: {
                        HStack {
                            if saveStatus == .saved {
                                Label("Saved!", systemImage: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            } else {
                                Label("Save New Key", systemImage: "key.fill")
                            }
                        }
                    }
                    .disabled(!isValidKey || saveStatus == .saved)

                } header: {
                    Text("Update API Key")
                } footer: {
                    Text("Your key is stored securely in iOS Keychain and never leaves your device.")
                }

                // ── Links ──
                Section {
                    Link(destination: URL(string: "https://platform.openai.com/api-keys")!) {
                        Label("Get API Key", systemImage: "arrow.up.right.square")
                    }
                    Link(destination: URL(string: "https://platform.openai.com/usage")!) {
                        Label("View Usage & Billing", systemImage: "chart.bar.fill")
                    }
                } header: {
                    Text("OpenAI Platform")
                }

                // ── Logout ──
                Section {
                    Button(role: .destructive) {
                        showLogoutConfirm = true
                    } label: {
                        HStack {
                            Spacer()
                            Label("Remove API Key & Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                            Spacer()
                        }
                    }
                } footer: {
                    Text("This will delete your saved API key from Keychain and return to the setup screen.")
                }

            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                loadMaskedKey()
            }
            // ── Logout Confirmation Alert ──
            .confirmationDialog(
                "Remove API Key?",
                isPresented: $showLogoutConfirm,
                titleVisibility: .visible
            ) {
                Button("Remove & Sign Out", role: .destructive) {
                    logout()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Your API key will be deleted from this device. You'll need to enter it again to use the app.")
            }
        }
    }

    // MARK: - Actions

    private func saveKey() {
        KeychainManager.shared.save(key: "openai_api_key", value: newKey)
        saveStatus = .saved
        newKey = ""
        loadMaskedKey()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            saveStatus = .idle
            dismiss()
        }
    }

    private func logout() {
        // 1. Delete API key from Keychain
        KeychainManager.shared.delete(key: "openai_api_key")

        // 2. Flip the AppStorage flag → triggers ChatView to show OnboardingView
        hasSetAPIKey = false

        // 3. Dismiss settings sheet
        dismiss()
    }

    private func loadMaskedKey() {
        if let key = KeychainManager.shared.retrieve(key: "openai_api_key"), !key.isEmpty {
            currentKeyMasked = "sk-....\(key.suffix(6))"
        } else {
            currentKeyMasked = ""
        }
    }
}
