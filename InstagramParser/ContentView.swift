import SwiftUI
import UIKit
import AVKit

struct InstructionsView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.systemIndigo).opacity(0.18),
                    Color(.systemPink).opacity(0.12),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    glassHeader(
                        title: "📂 How to Load Your Data",
                        subtitle: "A quick guide to exporting and importing your Instagram data."
                    )

                    VStack(alignment: .leading, spacing: 14) {
                        Text("1) Computer")
                            .font(.headline)

                        if let videoURL = Bundle.main.url(forResource: "tutorial_computer", withExtension: "mov") {
                            VideoPlayer(player: AVPlayer(url: videoURL))
                                .frame(height: 250)
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        } else {
                            errorCard("⚠️ Tutorial video not found in bundle.")
                        }

                        Text("2) Phone")
                            .font(.headline)

                        if let videoURL = Bundle.main.url(forResource: "tutorial_phone", withExtension: "mov") {
                            VideoPlayer(player: AVPlayer(url: videoURL))
                                .frame(height: 250)
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        } else {
                            errorCard("⚠️ Tutorial video not found in bundle.")
                        }
                    }
                    .glassCard()

                    VStack(alignment: .leading, spacing: 12) {
                        instructionRow("1. Request Your Data", "Go to Instagram → Settings → Privacy & Security → Download Data.")
                        instructionRow("2. Choose JSON Format", "Make sure to select JSON, not HTML.")
                        instructionRow("3. Select Followers & Following Only", "Choose only Followers and Following files.")
                        instructionRow("4. Download & Unzip", "Unzip the downloaded file, then import into the app.")
                    }
                    .glassCard()
                }
                .padding()
            }
        }
        .navigationTitle("Instructions")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func glassHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.largeTitle.bold())

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    @ViewBuilder
    private func instructionRow(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)

            Text(body)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func errorCard(_ text: String) -> some View {
        Text(text)
            .foregroundColor(.red)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard()
    }
}

// MARK: - ContentView
struct ContentView: View {
    // MARK: - Variable
    @StateObject private var viewModel = FollowersViewModel()
    @State private var showingPicker = false
    @State private var showingInstructions = false
    @State private var searchText: String = ""

    // MARK: - list building
    var filteredUsers: [String] {
        if searchText.isEmpty {
            return viewModel.notFollowingBack
        } else {
            return viewModel.notFollowingBack.filter {
                $0.lowercased().contains(searchText.lowercased())
            }
        }
    }

    var body: some View {
        NavigationView {
            GeometryReader { geo in
                let width = geo.size.width
                let isSmallPhone = width < 390
                let sidePadding: CGFloat = isSmallPhone ? 14 : 20
                let cardPadding: CGFloat = isSmallPhone ? 14 : 18
                let rowCorner: CGFloat = isSmallPhone ? 20 : 24
                let useVerticalButtons = width < 370

                ZStack {
                    LinearGradient(
                        colors: [
                            Color(.systemBlue).opacity(0.16),
                            Color(.systemPurple).opacity(0.12),
                            Color(.systemBackground)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    // MARK: - upper part
                    VStack(spacing: isSmallPhone ? 12 : 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Who not follow you back?")
                                .font(isSmallPhone ? .title.bold() : .largeTitle.bold())
                                .minimumScaleFactor(0.8)

                            Text("Tap any username to open the Instagram profile.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassCard(padding: cardPadding)
                        // MARK: - counter
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Followers: \(viewModel.followers.count)")
                            Text("Following: \(viewModel.following.count)")
                            Text("Not following back: \(viewModel.notFollowingBack.count)")
                        }
                        .font(isSmallPhone ? .footnote : .subheadline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassCard(padding: cardPadding)

                        Group {
                            if useVerticalButtons {
                                VStack(spacing: 10) {
                                    downloadButton
                                    instructionsButton
                                }
                            } else {
                                HStack(spacing: 12) {
                                    downloadButton
                                    instructionsButton
                                }
                            }
                        }

                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(.secondary)

                            TextField("Search user...", text: $searchText)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        .padding(.horizontal, isSmallPhone ? 14 : 16)
                        .padding(.vertical, isSmallPhone ? 12 : 14)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: isSmallPhone ? 18 : 22, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: isSmallPhone ? 18 : 22, style: .continuous)
                                .stroke(Color.white.opacity(0.24), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.08), radius: 18, y: 8)

                        if filteredUsers.isEmpty {
                            Spacer()

                            VStack(spacing: 10) {
                                Image(systemName: "person.crop.circle.badge.exclamationmark")
                                    .font(.system(size: isSmallPhone ? 34 : 40))
                                    .foregroundStyle(.secondary)

                                Text(searchText.isEmpty ? "No users to show or everyone follows you back!" : "No match found")
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(.secondary)
                                    .font(isSmallPhone ? .footnote : .body)
                            }
                            .frame(maxWidth: .infinity)
                            .glassCard(padding: cardPadding)

                            Spacer(minLength: 0)
                        } else {
                            ScrollView {
                                LazyVStack(spacing: isSmallPhone ? 10 : 12) {
                                    ForEach(filteredUsers, id: \.self) { user in
                                        userRow(user, isSmallPhone: isSmallPhone, cornerRadius: rowCorner)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                        
                        Group {
                            if useVerticalButtons {
                                VStack(spacing: 10) {
                                    Button(role: .destructive) {
                                        searchText = ""
                                        viewModel.clearData()
                                    } label: {
                                        Label("Clear information", systemImage: "trash")
                                            .frame(maxWidth: .infinity)
                                    }
                                    .glassButton()

                                    Button {
                                        showingPicker = true
                                    } label: {
                                        Label("Load connections folder", systemImage: "folder.fill.badge.plus")
                                            .frame(maxWidth: .infinity)
                                    }
                                    .glassButton(
                                        horizontal: isSmallPhone ? 14 : 18,
                                        vertical: isSmallPhone ? 12 : 14,
                                        cornerRadius: isSmallPhone ? 18 : 22
                                    )
                                }
                            } else {
                                HStack(spacing: 12) {
                                    Button(role: .destructive) {
                                        searchText = ""
                                        viewModel.clearData()
                                    } label: {
                                        Label("Clear information", systemImage: "trash")
                                            .frame(maxWidth: .infinity)
                                    }
                                    .glassButton()

                                    Button {
                                        showingPicker = true
                                    } label: {
                                        Label("Load connections folder", systemImage: "folder.fill.badge.plus")
                                            .frame(maxWidth: .infinity)
                                    }
                                    .glassButton(
                                        horizontal: isSmallPhone ? 14 : 18,
                                        vertical: isSmallPhone ? 12 : 14,
                                        cornerRadius: isSmallPhone ? 18 : 22
                                    )
                                }
                            }
                        }
                        
        
                    }
                    .padding(.horizontal, sidePadding)
                    .padding(.vertical, 12)
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingPicker) {
                DocumentPicker { folderURL in
                    showingPicker = false
                    viewModel.loadFolder(folderURL)
                }
            }
            .background(
                NavigationLink(
                    destination: InstructionsView(),
                    isActive: $showingInstructions
                ) { EmptyView() }
                .hidden()
            )
            .onAppear {
                loadTestDataFromBundle()
            }
        }
    }

    private var downloadButton: some View {
        Button {
            if let url = URL(string: "https://www.instagram.com/download/request/") {
                UIApplication.shared.open(url)
            }
        } label: {
            Label("Download data", systemImage: "arrow.down.circle.fill")
                .frame(maxWidth: .infinity)
        }
        .glassButton()
    }

    private var instructionsButton: some View {
        Button {
            showingInstructions = true
        } label: {
            Label("How to load files?", systemImage: "questionmark.circle.fill")
                .frame(maxWidth: .infinity)
        }
        .glassButton()
    }

    @ViewBuilder
    private func userRow(_ user: String, isSmallPhone: Bool, cornerRadius: CGFloat) -> some View {
        let isMatch = user.lowercased().contains(searchText.lowercased()) && !searchText.isEmpty

        HStack(spacing: isSmallPhone ? 10 : 14) {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.18))
                    .frame(width: isSmallPhone ? 36 : 42, height: isSmallPhone ? 36 : 42)

                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: isSmallPhone ? 20 : 24))
                    .foregroundStyle(.white.opacity(0.95))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(user)
                    .font(isSmallPhone ? .subheadline : .headline)
                    .fontWeight(isMatch ? .bold : .medium)
                    .foregroundColor(isMatch ? .red : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text("Open Instagram profile")
                    .font(isSmallPhone ? .caption2 : .caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Image(systemName: "arrow.up.right.square.fill")
                .font(isSmallPhone ? .body : .title3)
                .foregroundStyle(.secondary)
        }
        .padding(isSmallPhone ? 12 : 16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Color.white.opacity(0.22), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 18, y: 8)
        .contentShape(Rectangle())
        .onTapGesture {
            openInstagramProfile(for: user)
        }
    }

    private func openInstagramProfile(for user: String) {
        let username = user
            .replacingOccurrences(of: "@", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !username.isEmpty else { return }

        let encodedUsername = username.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? username

        #if targetEnvironment(simulator)
        if let webURL = URL(string: "https://instagram.com/\(encodedUsername)") {
            UIApplication.shared.open(webURL)
        }
        #else
        if let appURL = URL(string: "instagram://user?username=\(encodedUsername)"),
           UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
        } else if let webURL = URL(string: "https://instagram.com/\(encodedUsername)") {
            UIApplication.shared.open(webURL)
        }
        #endif
    }

    private func loadTestDataFromBundle() {
        let bundle = Bundle.main
        if let followersURL = bundle.url(forResource: "followers_1", withExtension: "json"),
           let followingURL = bundle.url(forResource: "following", withExtension: "json") {
            viewModel.updateFollowers(from: followersURL)
            viewModel.updateFollowing(from: followingURL)
        }
    }
}

// MARK: - Reusable Liquid Glass Styles
extension View {
    func glassCard(padding: CGFloat = 18, cornerRadius: CGFloat = 28) -> some View {
        self
            .padding(padding)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 18, y: 8)
    }

    func glassButton(
        horizontal: CGFloat = 18,
        vertical: CGFloat = 14,
        cornerRadius: CGFloat = 22
    ) -> some View {
        self
            .font(.headline)
            .padding(.horizontal, horizontal)
            .padding(.vertical, vertical)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 16, y: 8)
    }
}



// MARK: - Preview
#Preview {
    ContentView()
}
