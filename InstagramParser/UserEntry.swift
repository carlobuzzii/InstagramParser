import Foundation

struct UserEntry: Codable, Identifiable {
    var id = UUID()
    let string_list_data: [StringValue]

    struct StringValue: Codable {
        let value: String
    }
}
