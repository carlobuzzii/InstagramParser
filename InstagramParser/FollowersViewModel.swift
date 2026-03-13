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
        
        guard let enumerator = fileManager.enumerator(
            at: selectedFolder,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            print("Could not scan folder")
            return
        }

        var foundFolders: [(url: URL, date: Date)] = []

        // Find all followers_and_following folders
        for case let url as URL in enumerator {
            if url.lastPathComponent == "followers_and_following" {
                
                if let values = try? url.resourceValues(forKeys: [.contentModificationDateKey]),
                   let date = values.contentModificationDate {
                    
                    foundFolders.append((url, date))
                }
            }
        }

        // Pick newest folder
        guard let newestFolder = foundFolders
            .sorted(by: { $0.date > $1.date })
            .first?.url else {
            print("No followers_and_following folder found")
            return
        }

        print("Using newest folder:", newestFolder.path)

        loadFollowersAndFollowing(from: newestFolder)
    }
    
    
    func loadFollowersAndFollowing(from folder: URL) {
        let fileManager = FileManager.default
        
        guard let files = fileManager.enumerator(at: folder, includingPropertiesForKeys: nil) else {
            return
        }

        var foundFollowers = false
        var foundFollowing = false

        for case let fileURL as URL in files {
            guard fileURL.pathExtension.lowercased() == "json" else { continue }

            let name = fileURL.lastPathComponent.lowercased()

            if name.contains("followers") {
                foundFollowers = true
                updateFollowers(from: fileURL)
            } else if name.contains("following") {
                foundFollowing = true
                updateFollowing(from: fileURL)
            }
        }

        print("Followers found:", foundFollowers)
        print("Following found:", foundFollowing)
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



