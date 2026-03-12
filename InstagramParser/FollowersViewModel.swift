import SwiftUI
import UniformTypeIdentifiers

// MARK: - ViewModel
class FollowersViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var followers: [String] = []
    @Published var following: [String] = []

    @Published var notFollowingBack: [String] = []

    func updateFollowers(from url: URL) {
        if let users = parseFollowersJSON(from: url) {
            DispatchQueue.main.async {
                self.followers = users
                self.updateNotFollowingBack()
            }
        }
    }

    func updateFollowing(from url: URL) {
        if let users = parseFollowingJSON(from: url) {
            DispatchQueue.main.async {
                self.following = users
                self.updateNotFollowingBack()
            }
        }
    }

    private func updateNotFollowingBack() {
            // Users you follow who don’t follow you back
            let notFollowingBack = following.filter { !followers.contains($0) }
            DispatchQueue.main.async {
                self.notFollowingBack = notFollowingBack.sorted()
            }
        }

    // MARK: - Parsing

    private func parseFollowersJSON(from url: URL) -> [String]? {
        guard let data = try? Data(contentsOf: url),
              let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            print("Failed to parse followers: \(url.lastPathComponent)")
            return nil
        }

        var users: [String] = []
        for entry in jsonArray {
            if let stringList = entry["string_list_data"] as? [[String: Any]] {
                for userDict in stringList {
                    if let value = userDict["value"] as? String {
                        users.append(value)
                    }
                }
            }
        }
        return users
    }

    private func parseFollowingJSON(from url: URL) -> [String]? {
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let relationships = json["relationships_following"] as? [[String: Any]] else {
            print("Failed to parse following: \(url.lastPathComponent)")
            return nil
        }

        var users: [String] = []

        for entry in relationships {
            if let title = entry["title"] as? String, !title.isEmpty {
                users.append(title)
            }
        }

        return users
    }

    // MARK: - Folder Loader
    func loadFolder(_ selectedFolder: URL) {
        let fileManager = FileManager.default

        let folderToScan: URL
        if selectedFolder.lastPathComponent == "followers_and_following" {
            folderToScan = selectedFolder
        } else {
            folderToScan = selectedFolder.appendingPathComponent("followers_and_following")
        }

        guard fileManager.fileExists(atPath: folderToScan.path),
              let enumerator = fileManager.enumerator(at: folderToScan, includingPropertiesForKeys: nil) else {
            print("Folder not found: \(folderToScan.path)")
            return
        }

        var foundFollowers = false
        var foundFollowing = false

        for case let fileURL as URL in enumerator {
            guard fileURL.pathExtension.lowercased() == "json" else { continue }
            let fileName = fileURL.lastPathComponent.lowercased()

            if fileName.contains("followers") {
                foundFollowers = true
                updateFollowers(from: fileURL)
            } else if fileName.contains("following") {
                foundFollowing = true
                updateFollowing(from: fileURL)
            }
        }

        print("Scanned folder: \(folderToScan.path)")
        print("Found followers file: \(foundFollowers)")
        print("Found following file: \(foundFollowing)")
    }
    
    func clearData() {
        DispatchQueue.main.async {
            self.username = ""
            self.followers = []
            self.following = []
            self.notFollowingBack = []
        }
    }
}



