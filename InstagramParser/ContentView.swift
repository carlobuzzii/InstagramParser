import SwiftUI

import SwiftUI
import AVKit

struct InstructionsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("📂 How to Load Your Data")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                // MARK: - Video Tutorial
                Text("1) Computer")
                    .font(.subheadline)
                    .fontWeight(.bold)
                if let videoURL = Bundle.main.url(forResource: "tutorial_computer", withExtension: "mov") {
                    VideoPlayer(player: AVPlayer(url: videoURL))
                        .frame(height: 250)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                        .padding(.vertical)
                } else {
                    Text("⚠️ Tutorial video not found in bundle.")
                        .foregroundColor(.red)
                }
                Text("2) Phone")
                    .font(.subheadline)
                    .fontWeight(.bold)
                if let videoURL = Bundle.main.url(forResource: "tutorial_phone", withExtension: "mov") {
                    VideoPlayer(player: AVPlayer(url: videoURL))
                        .frame(height: 250)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                        .padding(.vertical)
                } else {
                    Text("⚠️ Tutorial video not found in bundle.")
                        .foregroundColor(.red)
                }
                Spacer()

                // 🔹 Steps (like before)
                Group {
                    Text("1. Request Your Data").font(.headline)
                    Text("Go to Instagram → Settings → Privacy & Security → Download Data.")
                    Text("2. Choose JSON Format").font(.headline)
                    Text("Make sure to select **JSON**, not HTML.")
                    Text("3. Select Followers & Following Only").font(.headline)
                    Text("Choose only Followers and Following files.")
                    Text("4. Download & Unzip").font(.headline)
                    Text("Unzip the downloaded file, then import into the app.")
                }
            }
            .padding()
        }
        .navigationTitle("Instructions")
    }
}
// MARK: - ContentView
struct ContentView: View {
    @StateObject private var viewModel = FollowersViewModel()
    @State private var showingPicker = false
    @State private var showingInstructions = false
    @State private var searchText: String = ""

    var filteredUsers: [String] {
        if searchText.isEmpty {
            return viewModel.notFollowingBack
        } else {
            return viewModel.notFollowingBack.filter { $0.lowercased().contains(searchText.lowercased()) }
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {

                Button("Download your Instagram data") {
                    if let url = URL(string: "https://www.instagram.com/download/request/") {
                        UIApplication.shared.open(url)
                    }
                }

                // 🔹 New Button for Instructions
                Button("How to load files?") {
                    showingInstructions = true
                }
                .padding(.bottom, 8)

                // MARK: - Search Bar
                TextField("Search user...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                // MARK: - List of Users
                if filteredUsers.isEmpty {
                    Spacer()
                    Text(searchText.isEmpty ? "No users to show or everyone follows you back!" : "No match found")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    List(filteredUsers, id: \.self) { user in
                        Text(user)
                            .foregroundColor(user.lowercased().contains(searchText.lowercased()) && !searchText.isEmpty ? .red : .primary)
                            .fontWeight(user.lowercased().contains(searchText.lowercased()) && !searchText.isEmpty ? .bold : .regular)
                    }
                }

                Spacer()

                Button("Load connections folder") {
                    showingPicker = true
                }
                .padding(.bottom)
            }
            .navigationTitle("Not Following Back")
            .sheet(isPresented: $showingPicker) {
                DocumentPicker { folderURL in
                    showingPicker = false
                    viewModel.loadFolder(folderURL)
                }
            }
            // 🔹 Navigation to instructions screen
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

    private func loadTestDataFromBundle() {
        let bundle = Bundle.main
        if let followersURL = bundle.url(forResource: "followers_1", withExtension: "json"),
           let followingURL = bundle.url(forResource: "following", withExtension: "json") {
            viewModel.updateFollowers(from: followersURL)
            viewModel.updateFollowing(from: followingURL)
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
