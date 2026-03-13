import Foundation
import SwiftUI

struct AppConfig: Codable {
    var leftPath: String
    var rightPath: String
    var leftViewMode: String
    var rightViewMode: String
    var leftSortMode: String
    var rightSortMode: String
    var showingSidebar: Bool
    var bookmarks: [String]
    var leftTabs: [String]
    var rightTabs: [String]
    var leftActiveTab: Int
    var rightActiveTab: Int
    
    static let defaultURL = URL(fileURLWithPath: NSHomeDirectory())
    
    static var `default`: AppConfig {
        AppConfig(
            leftPath: NSHomeDirectory(),
            rightPath: "/",
            leftViewMode: "full",
            rightViewMode: "full",
            leftSortMode: "name",
            rightSortMode: "name",
            showingSidebar: false,
            bookmarks: [NSHomeDirectory(), "/Applications", "/"],
            leftTabs: [NSHomeDirectory()],
            rightTabs: ["/"],
            leftActiveTab: 0,
            rightActiveTab: 0
        )
    }
}

class ConfigManager: ObservableObject {
    @Published var config: AppConfig
    private let fileURL: URL
    
    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("NortonCommander")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.fileURL = folder.appendingPathComponent("config.json")
        
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(AppConfig.self, from: data) {
            self.config = decoded
        } else {
            self.config = .default
        }
    }
    
    func save() {
        if let data = try? JSONEncoder().encode(config) {
            try? data.write(to: fileURL)
        }
    }
}
