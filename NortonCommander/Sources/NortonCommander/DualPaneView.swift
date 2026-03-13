import SwiftUI
import QuickLook

struct NortonColors {
    static let classicBlue = Color(red: 0.0, green: 0.0, blue: 0.67) // VGA Blue
    static let lightGray = Color(red: 0.67, green: 0.67, blue: 0.67) // VGA Silver
    static let yellow = Color(red: 1.0, green: 1.0, blue: 0.33)    // VGA Yellow
    static let cyan = Color(red: 0.33, green: 1.0, blue: 1.0)      // VGA Cyan
    static let white = Color.white
    static let black = Color.black
    static let red = Color.red
}

extension View {
    func nortonFont(size: CGFloat = 12, weight: Font.Weight = .regular) -> some View {
        self.font(.custom("Monaco", size: size).weight(weight))
            .textCase(.uppercase)
    }
}

struct DoubleLineBorder: View {
    var body: some View {
        ZStack {
            Rectangle().stroke(NortonColors.white, lineWidth: 1)
            Rectangle().inset(by: 2).stroke(NortonColors.white, lineWidth: 1)
        }
    }
}

struct QuickJumpOverlay: View {
    @Binding var isPresented: DualPaneView.MenuType?
    @Binding var path: String
    let locations = [
        ("Home", NSHomeDirectory()),
        ("Root", "/"),
        ("Desktop", NSHomeDirectory() + "/Desktop"),
        ("Downloads", NSHomeDirectory() + "/Downloads"),
        ("Documents", NSHomeDirectory() + "/Documents")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(locations, id: \.0) { name, loc in
                Button(action: {
                    path = loc
                    isPresented = nil
                }) {
                    Text(name).nortonFont()
                        .foregroundColor(NortonColors.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(width: 150)
        .background(NortonColors.classicBlue)
        .border(NortonColors.cyan, width: 2)
    }
}

struct TopMenuOverlay: View {
    @Binding var isPresented: DualPaneView.MenuType?
    @Binding var selectedIndex: Int
    let categories = ["Left", "Files", "Commands", "Options", "Right"]
    
    // Actions passed from parent
    var onAction: (String) -> Void
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Dismiss background
            Color.black.opacity(0.001)
                .onTapGesture { isPresented = nil }
            
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 0) {
                    ForEach(0..<categories.count, id: \.self) { i in
                        Button(action: { 
                            selectedIndex = i 
                        }) {
                            Text("  \(categories[i])  ")
                                .nortonFont(size: 14, weight: .bold)
                                .padding(.vertical, 2)
                                .background(selectedIndex == i ? NortonColors.black : Color.clear)
                                .foregroundColor(selectedIndex == i ? NortonColors.white : NortonColors.black)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .frame(height: 22)
                .background(NortonColors.cyan)
                
                // Submenu
                VStack(alignment: .leading, spacing: 0) {
                    renderSubmenu()
                }
                .nortonFont(size: 13)
                .foregroundColor(NortonColors.white)
                .background(NortonColors.classicBlue)
                .border(NortonColors.cyan, width: 2)
                .frame(width: 220, alignment: .leading)
                .offset(x: CGFloat(selectedIndex * 60))
            }
        }
    }
    
    @ViewBuilder
    func renderSubmenu() -> some View {
        switch selectedIndex {
        case 0, 4: // Left / Right
            MenuButton(label: "Brief", shortcut: "Ctrl-F1") { onAction("mode_brief") }
            MenuButton(label: "Full", shortcut: "Ctrl-F2") { onAction("mode_full") }
            MenuButton(label: "Info", shortcut: "") { onAction("mode_info") }
            MenuButton(label: "Tree", shortcut: "") { onAction("mode_tree") }
            Divider().background(NortonColors.cyan)
            MenuButton(label: "Sort...", shortcut: "") { onAction("sort") }
            MenuButton(label: "Filter...", shortcut: "") { onAction("filter") }
            MenuButton(label: "Drive...", shortcut: "Alt-F1") { onAction("drive") }
        case 1: // Files
            MenuButton(label: "View", shortcut: "F3") { onAction("view") }
            MenuButton(label: "Edit", shortcut: "F4") { onAction("edit") }
            MenuButton(label: "Copy", shortcut: "F5") { onAction("copy") }
            MenuButton(label: "RenMov", shortcut: "F6") { onAction("move") }
            MenuButton(label: "Mkdir", shortcut: "F7") { onAction("mkdir") }
            MenuButton(label: "Delete", shortcut: "F8") { onAction("delete") }
            Divider().background(NortonColors.cyan)
            MenuButton(label: "Attributes", shortcut: "Alt-Enter") { onAction("info") }
            MenuButton(label: "Select group", shortcut: "Num +") { onAction("select_plus") }
            MenuButton(label: "Unselect group", shortcut: "Num -") { onAction("select_minus") }
        case 2: // Commands
            MenuButton(label: "Find file", shortcut: "Alt-F7") { onAction("search") }
            MenuButton(label: "History", shortcut: "Alt-F8") { onAction("history") }
            MenuButton(label: "System info", shortcut: "") { onAction("sysinfo") }
        case 3: // Options
            MenuButton(label: "Bookmarks", shortcut: "Ctrl-D") { onAction("bookmarks") }
            MenuButton(label: "Configuration", shortcut: "") { onAction("config") }
            MenuButton(label: "Colors", shortcut: "") { onAction("colors") }
            MenuButton(label: "Save setup", shortcut: "") { onAction("save") }
        default: EmptyView()
        }
    }
}

struct MenuButton: View {
    let label: String
    let shortcut: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                Text(label).nortonFont()
                Spacer()
                Text(shortcut).nortonFont().foregroundColor(NortonColors.lightGray)
            }
            .padding(4)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct HelpOverlay: View {
    @Binding var isPresented: Bool
    var body: some View {
        VStack(spacing: 20) {
            Text("NORTON COMMANDER HELP").nortonFont(size: 16, weight: .bold)
            VStack(alignment: .leading, spacing: 8) {
                Text("F1: Help          F2: Rename").nortonFont()
                Text("F3: View          F4: Edit").nortonFont()
                Text("F5: Copy          F6: Move").nortonFont()
                Text("F7: Mkdir         F8: Delete").nortonFont()
                Text("F9: Menu          F10: Quit").nortonFont()
                Text("----------------------------").nortonFont()
                Text("Alt-F1: Left Drive Selection").nortonFont()
                Text("Alt-F2: Right Drive Selection").nortonFont()
                Text("Space: Tag/Untag File").nortonFont()
            }
            .nortonFont(size: 13)
            
            Button(" Close ") { isPresented = false }
                .buttonStyle(.borderedProminent)
                .tint(NortonColors.black)
        }
        .padding(30)
        .background(NortonColors.classicBlue)
        .foregroundColor(NortonColors.white)
        .border(NortonColors.cyan, width: 2)
    }
}

struct SidebarView: View {
    @Binding var leftPath: String
    @Binding var rightPath: String
    @Binding var isPresented: Bool
    
    let locations = [
        ("Home", NSHomeDirectory(), "house"),
        ("iCloud", NSHomeDirectory() + "/Library/Mobile Documents/com~apple~CloudDocs", "icloud"),
        ("Desktop", NSHomeDirectory() + "/Desktop", "desktopcomputer"),
        ("Downloads", NSHomeDirectory() + "/Downloads", "arrow.down.circle"),
        ("Documents", NSHomeDirectory() + "/Documents", "doc"),
        ("Root", "/", "folder")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(" PLACES ").nortonFont(weight: .bold)
                .frame(maxWidth: .infinity)
                .background(NortonColors.cyan)
                .foregroundColor(NortonColors.black)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(locations, id: \.0) { name, path, icon in
                        Button(action: {
                            leftPath = path
                        }) {
                            HStack {
                                Image(systemName: icon)
                                Text(name)
                            }
                            .nortonFont(size: 13)
                            .foregroundColor(NortonColors.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 8)
            }
        }
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 1)
    }
}

struct InfoPanelOverlay: View {
    @Binding var isPresented: Bool
    let file: FileItem
    
    var body: some View {
        VStack(spacing: 20) {
            Text("FILE INFORMATION").nortonFont(size: 14, weight: .bold)
            
            VStack(alignment: .leading, spacing: 8) {
                InfoRow(label: "Name:", value: file.name)
                InfoRow(label: "Path:", value: file.url.path)
                InfoRow(label: "Size:", value: file.sizeString + " bytes")
                InfoRow(label: "Modified:", value: file.modDateString + " " + file.timeString)
                Divider().background(NortonColors.cyan)
                Text("Permissions:").nortonFont(size: 10).foregroundColor(NortonColors.lightGray)
                Text(getPermissions()).nortonFont(size: 13)
            }
            .foregroundColor(NortonColors.white)
            
            Button(" Close ") { isPresented = false }
                .buttonStyle(.borderedProminent)
                .tint(NortonColors.cyan)
        }
        .padding(30)
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 2)
        .frame(width: 450)
    }
    
    struct InfoRow: View {
        let label: String
        let value: String
        var body: some View {
            HStack(alignment: .top) {
                Text(label).nortonFont().frame(width: 80, alignment: .leading).foregroundColor(NortonColors.lightGray)
                Text(value).nortonFont().frame(maxWidth: .infinity, alignment: .leading)
            }
            .nortonFont()
        }
    }
    
    func getPermissions() -> String {
        let attrs = try? FileManager.default.attributesOfItem(atPath: file.url.path)
        let posix = attrs?[.posixPermissions] as? Int ?? 0
        let owner = attrs?[.ownerAccountName] as? String ?? "unknown"
        return String(format: "%o", posix) + " (Owner: \(owner))"
    }
}

struct SysInfoOverlay: View {
    @Binding var isPresented: Bool
    var body: some View {
        VStack(spacing: 20) {
            Text("SYSTEM INFORMATION")
                .nortonFont(size: 14, weight: .bold)
                .foregroundColor(NortonColors.black)
                .frame(maxWidth: .infinity)
                .background(NortonColors.cyan)
            
            VStack(alignment: .leading, spacing: 12) {
                InfoRow(label: "Username:", value: NSUserName())
                InfoRow(label: "Host:", value: Host.current().localizedName ?? "Mac")
                InfoRow(label: "OS Version:", value: ProcessInfo.processInfo.operatingSystemVersionString)
                InfoRow(label: "CPU Cores:", value: "\(ProcessInfo.processInfo.activeProcessorCount)")
                InfoRow(label: "Physical Memory:", value: "\(ProcessInfo.processInfo.physicalMemory / (1024*1024*1024)) GB")
                InfoRow(label: "Uptime:", value: "\(Int(ProcessInfo.processInfo.systemUptime / 3600)) hours")
            }
            .padding()
            
            Button(" Close ") { isPresented = false }
                .buttonStyle(.borderedProminent)
                .tint(NortonColors.cyan)
                .nortonFont()
        }
        .padding(30)
        .background(NortonColors.classicBlue)
        .foregroundColor(NortonColors.white)
        .border(NortonColors.white, width: 2)
        .frame(width: 450)
    }
    
    struct InfoRow: View {
        let label: String
        let value: String
        var body: some View {
            HStack {
                Text(label).nortonFont().foregroundColor(NortonColors.lightGray).frame(width: 140, alignment: .leading)
                Text(value).nortonFont().frame(maxWidth: .infinity, alignment: .leading)
            }
            .nortonFont(size: 13)
        }
    }
}

struct PatternSelectOverlay: View {
    @Binding var isPresented: Bool
    let action: CommanderPane.PatternAction
    @State private var pattern = "*"
    var onApply: (String) -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text(action == .select ? "SELECT GROUP" : "UNSELECT GROUP").nortonFont(size: 14, weight: .bold)
                .foregroundColor(NortonColors.black)
                .frame(maxWidth: .infinity)
                .background(NortonColors.cyan)
            
            VStack(alignment: .leading) {
                Text("Enter selection pattern (e.g. *.txt)").nortonFont(size: 10)
                TextField("", text: $pattern)
                    .textFieldStyle(.roundedBorder)
                    .nortonFont()
            }
            .padding(.horizontal)
            
            HStack {
                Button(" Cancel ") { isPresented = false }.nortonFont()
                Spacer()
                Button(" OK ") { onApply(pattern) }.nortonFont()
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
        }
        .padding(.vertical)
        .background(NortonColors.classicBlue)
        .foregroundColor(NortonColors.white)
        .border(NortonColors.cyan, width: 2)
        .frame(width: 300)
    }
}

struct MkdirOverlay: View {
    @Binding var isPresented: Bool
    @State private var name = ""
    var onApply: (String) -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("CREATE DIRECTORY").nortonFont(size: 14, weight: .bold)
                .foregroundColor(NortonColors.black)
                .frame(maxWidth: .infinity)
                .background(NortonColors.cyan)
            
            VStack(alignment: .leading) {
                Text("Directory name:").nortonFont(size: 10)
                TextField("", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .nortonFont()
            }
            .padding(.horizontal)
            
            HStack {
                Button(" Cancel ") { isPresented = false }.nortonFont()
                Spacer()
                Button(" OK ") { onApply(name); isPresented = false }.nortonFont()
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
        }
        .padding(.vertical)
        .background(NortonColors.classicBlue)
        .foregroundColor(NortonColors.white)
        .border(NortonColors.cyan, width: 2)
        .frame(width: 300)
    }
}

struct HistoryOverlay: View {
    @Binding var isPresented: Bool
    let history: [String]
    var onSelect: (String) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Text("PATH HISTORY").nortonFont(size: 14, weight: .bold)
                .foregroundColor(NortonColors.black)
                .frame(maxWidth: .infinity)
                .background(NortonColors.cyan)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(history, id: \.self) { path in
                        Button(path) {
                            onSelect(path)
                            isPresented = false
                        }
                        .buttonStyle(.plain)
                        .padding(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(NortonColors.classicBlue)
                        .foregroundColor(NortonColors.cyan)
                        .nortonFont()
                    }
                }
            }
            .frame(maxHeight: 300)
            
            Button(" Close ") { isPresented = false }
                .buttonStyle(.plain)
                .padding()
                .nortonFont()
        }
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 2)
        .frame(width: 500)
    }
}

struct BookmarkOverlay: View {
    @Binding var isPresented: Bool
    @ObservedObject var configMgr: ConfigManager
    var onSelect: (String) -> Void
    @State private var newBookmark = ""
    
    var body: some View {
        VStack(spacing: 0) {
            Text("BOOKMARKS").nortonFont(size: 14, weight: .bold)
                .foregroundColor(NortonColors.black)
                .frame(maxWidth: .infinity)
                .background(NortonColors.cyan)
            
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(configMgr.config.bookmarks, id: \.self) { (bookmarkPath: String) in
                            HStack {
                                Button(action: {
                                    onSelect(bookmarkPath)
                                    isPresented = false
                                }) {
                                    Text(bookmarkPath).nortonFont() // Applied .nortonFont() directly
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(4)
                                        .foregroundColor(NortonColors.cyan)
                                }
                                .buttonStyle(.plain)
                                
                                Button(action: {
                                    configMgr.config.bookmarks.removeAll { $0 == bookmarkPath }
                                    configMgr.save()
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(NortonColors.red)
                                }
                                .buttonStyle(.plain)
                                .padding(.trailing, 8)
                            }
                        }
                    }
            .padding(.vertical, 8)
            
            Divider().background(NortonColors.cyan)
            
            HStack {
                TextField("Add current path...", text: $newBookmark)
                    .textFieldStyle(.plain)
                    .nortonFont(size: 13)
                    .padding(4)
                    .background(NortonColors.black)
                    .foregroundColor(NortonColors.white)
                
                Button(" Add ") {
                    if !newBookmark.isEmpty {
                        configMgr.config.bookmarks.append(newBookmark)
                        configMgr.save()
                        newBookmark = ""
                    }
                }
                .buttonStyle(.plain)
                .padding(4)
                .background(NortonColors.cyan)
                .foregroundColor(NortonColors.black)
                .nortonFont()
            }
            .padding()
            
            Button(" Close ") { isPresented = false }
                .buttonStyle(.plain)
                .padding()
                .nortonFont()
        }
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 2)
        .frame(width: 450)
    }
}
struct ConfigOverlay: View {
    @Binding var isPresented: Bool
    @ObservedObject var configMgr: ConfigManager
    
    var body: some View {
        VStack(spacing: 20) {
            Text("CONFIGURATION").nortonFont(size: 14, weight: .bold)
            
            VStack(alignment: .leading, spacing: 10) {
                Toggle("Show Sidebar", isOn: $configMgr.config.showingSidebar)
                    .toggleStyle(.checkbox)
                    .nortonFont()
                
                Text("Default Left Path:").nortonFont(size: 10)
                TextField("", text: $configMgr.config.leftPath).textFieldStyle(.roundedBorder).nortonFont()
                
                Text("Default Right Path:").nortonFont(size: 10)
                TextField("", text: $configMgr.config.rightPath).textFieldStyle(.roundedBorder).nortonFont()
            }
            .foregroundColor(NortonColors.white)
            
            HStack {
                Button(" Save & Close ") {
                    configMgr.save()
                    isPresented = false
                }
                .buttonStyle(.borderedProminent)
                .tint(NortonColors.cyan)
                .nortonFont()
                
                Button(" Cancel ") { isPresented = false }
                    .buttonStyle(.plain)
                    .nortonFont()
            }
        }
        .padding(30)
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 2)
        .frame(width: 400)
    }
}

struct ColorsOverlay: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Text("COLOR SELECTION").nortonFont(size: 14, weight: .bold)
            
            VStack(spacing: 10) {
                ColorSquare(name: "Classic Blue", color: NortonColors.classicBlue)
                ColorSquare(name: "Cyan", color: NortonColors.cyan)
                ColorSquare(name: "Yellow", color: NortonColors.yellow)
                ColorSquare(name: "White", color: NortonColors.white)
                ColorSquare(name: "Light Gray", color: NortonColors.lightGray)
            }
            
            Button(" Close ") { isPresented = false }
                .buttonStyle(.borderedProminent)
                .tint(NortonColors.cyan)
                .nortonFont()
        }
        .padding(30)
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 2)
        .frame(width: 300)
    }
    
    struct ColorSquare: View {
        let name: String
        let color: Color
        var body: some View {
            HStack {
                Rectangle().fill(color).frame(width: 20, height: 20).border(NortonColors.white, width: 1)
                Text(name).nortonFont().foregroundColor(NortonColors.white)
                Spacer()
            }
        }
    }
}

struct DualPaneView: View {
    @StateObject private var configMgr = ConfigManager()
    @State private var leftTabs: [String] = ["/"]
    @State private var rightTabs: [String] = ["/"]
    @State private var leftActiveIndex: Int = 0
    @State private var rightActiveIndex: Int = 0
    
    @State private var showingInfo = false
    @State private var showingSysInfo = false
    @State private var showingBookmarks = false
    @State private var showingConfig = false
    @State private var showingColors = false
    @State private var menuSelectedIndex = 0
    @State private var showingMenu: MenuType? = nil
    @State private var showingHelp = false
    @State private var showingSidebar = false
    @State private var commandInput = ""
    @State private var leftViewMode: CommanderPane.ViewMode = .full
    @State private var rightViewMode: CommanderPane.ViewMode = .full
    @State private var leftSortMode: CommanderPane.SortMode = .name
    @State private var rightSortMode: CommanderPane.SortMode = .name
    @FocusState private var focusedPane: PaneSide?
    
    let categories = ["Left", "Files", "Commands", "Options", "Right"]
    
    enum MenuType: Hashable {
        case top, leftJump, rightJump
    }
    
    enum PaneSide: Hashable {
        case left, right
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Menu Bar
            HStack(spacing: 0) {
                ForEach(0..<categories.count, id: \.self) { i in
                    Button(action: { 
                        menuSelectedIndex = i
                        showingMenu = .top 
                    }) {
                        Text("  \(categories[i])  ").nortonFont(size: 14, weight: .bold)
                            .padding(.vertical, 2)
                            .foregroundColor(NortonColors.black)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .frame(height: 22)
            .background(NortonColors.cyan)

            HSplitView {
                if showingSidebar {
                    SidebarView(leftPath: Binding(get: { leftTabs[leftActiveIndex] }, set: { leftTabs[leftActiveIndex] = $0 }), 
                                rightPath: Binding(get: { rightTabs[rightActiveIndex] }, set: { rightTabs[rightActiveIndex] = $0 }), 
                                isPresented: $showingSidebar)
                        .frame(width: 150)
                }
                CommanderPane(tabs: $leftTabs, activeIndex: $leftActiveIndex, otherPath: rightTabs[rightActiveIndex], side: .left, focusedPane: $focusedPane, viewMode: $leftViewMode, sortMode: $leftSortMode)
                CommanderPane(tabs: $rightTabs, activeIndex: $rightActiveIndex, otherPath: leftTabs[leftActiveIndex], side: .right, focusedPane: $focusedPane, viewMode: $rightViewMode, sortMode: $rightSortMode)
            }
            .background(NortonColors.classicBlue)
            
            // Command Line
            HStack(spacing: 0) {
                Text(URL(fileURLWithPath: (focusedPane == .left ? leftTabs[leftActiveIndex] : rightTabs[rightActiveIndex])).path + ">").nortonFont()
                    .foregroundColor(NortonColors.white)
                TextField("", text: $commandInput)
                    .textFieldStyle(.plain)
                    .foregroundColor(NortonColors.white)
                    .nortonFont()
                    .onSubmit { executeCommand() }
            }
            .padding(.horizontal, 4)
            .frame(height: 26)
            .background(NortonColors.black)
            
            // Function Bar
            FunctionBar()
        }
        .overlay(alignment: .topLeading) {
            if let menu = showingMenu {
                switch menu {
                case .top: TopMenuOverlay(isPresented: $showingMenu, selectedIndex: $menuSelectedIndex) { action in
                    handleMenuAction(action, sideIndex: menuSelectedIndex)
                }
                case .leftJump: QuickJumpOverlay(isPresented: $showingMenu, path: Binding(get: { leftTabs[leftActiveIndex] }, set: { leftTabs[leftActiveIndex] = $0 }))
                    .offset(x: 20, y: 40)
                case .rightJump: QuickJumpOverlay(isPresented: $showingMenu, path: Binding(get: { rightTabs[rightActiveIndex] }, set: { rightTabs[rightActiveIndex] = $0 }))
                    .offset(x: (NSScreen.main?.frame.width ?? 1200) / 4, y: 40)
                }
            }
        }
        .overlay {
            if showingHelp { HelpOverlay(isPresented: $showingHelp) }
            if showingSysInfo { SysInfoOverlay(isPresented: $showingSysInfo) }
            if showingBookmarks {
                BookmarkOverlay(isPresented: $showingBookmarks, configMgr: configMgr) { path in
                    if focusedPane == .left { leftTabs[leftActiveIndex] = path }
                    else { rightTabs[rightActiveIndex] = path }
                }
            }
            if showingConfig { ConfigOverlay(isPresented: $showingConfig, configMgr: configMgr) }
            if showingColors { ColorsOverlay(isPresented: $showingColors) }
        }
        .onAppear { 
            loadConfig()
            focusedPane = .left 
        }
        .onKeyPress(.tab) {
            focusedPane = (focusedPane == .left) ? .right : .left
            return .handled
        }
        .onKeyPress(.init("9")) { // F9
            showingMenu = (showingMenu == .top) ? nil : .top
            return .handled
        }
        .onKeyPress(.init("1"), action: { // F1 or Alt-F1
            if NSEvent.modifierFlags.contains(.option) {
                showingMenu = .leftJump; return .handled
            } else {
                showingHelp = true; return .handled
            }
        })
        .onKeyPress(.init("2"), action: {
            if NSEvent.modifierFlags.contains(.option) {
                showingMenu = .rightJump; return .handled
            }
            return .ignored
        })
        .onKeyPress(.init("s"), action: {
            if NSEvent.modifierFlags.contains(.option) {
                showingSidebar.toggle()
                configMgr.config.showingSidebar = showingSidebar
                configMgr.save()
                return .handled
            }
            return .ignored
        })
        .onKeyPress(.init("d"), action: {
            if NSEvent.modifierFlags.contains(.control) {
                showingBookmarks = true; return .handled
            }
            return .ignored
        })
        .onChange(of: leftTabs) { configMgr.config.leftTabs = leftTabs; configMgr.save() }
        .onChange(of: rightTabs) { configMgr.config.rightTabs = rightTabs; configMgr.save() }
        .onChange(of: leftActiveIndex) { configMgr.config.leftActiveTab = leftActiveIndex; configMgr.save() }
        .onChange(of: rightActiveIndex) { configMgr.config.rightActiveTab = rightActiveIndex; configMgr.save() }
        .onChange(of: leftViewMode) { configMgr.config.leftViewMode = String(describing: leftViewMode); configMgr.save() }
        .onChange(of: rightViewMode) { configMgr.config.rightViewMode = String(describing: rightViewMode); configMgr.save() }
        .onChange(of: leftSortMode) { configMgr.config.leftSortMode = String(describing: leftSortMode); configMgr.save() }
        .onChange(of: rightSortMode) { configMgr.config.rightSortMode = String(describing: rightSortMode); configMgr.save() }
    }
    
    func loadConfig() {
        let c = configMgr.config
        leftTabs = c.leftTabs
        rightTabs = c.rightTabs
        leftActiveIndex = c.leftActiveTab
        rightActiveIndex = c.rightActiveTab
        showingSidebar = c.showingSidebar
        
        // Mode mapping helpers
        if c.leftViewMode == "brief" { leftViewMode = .brief }
        else if c.leftViewMode == "info" { leftViewMode = .info }
        else { leftViewMode = .full }
        
        if c.rightViewMode == "brief" { rightViewMode = .brief }
        else if c.rightViewMode == "info" { rightViewMode = .info }
        else { rightViewMode = .full }
        
        // Sort mapping
        if c.leftSortMode == "ext" { leftSortMode = .ext }
        else if c.leftSortMode == "size" { leftSortMode = .size }
        else if c.leftSortMode == "date" { leftSortMode = .date }
        else { leftSortMode = .name }
        
        if c.rightSortMode == "ext" { rightSortMode = .ext }
        else if c.rightSortMode == "size" { rightSortMode = .size }
        else if c.rightSortMode == "date" { rightSortMode = .date }
        else { rightSortMode = .name }
    }
    
    
    func executeCommand() {
        guard !commandInput.isEmpty else { return }
        let command = commandInput
        commandInput = ""
        
        // Simple bridge to zsh
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-c", command]
        process.currentDirectoryURL = URL(fileURLWithPath: (focusedPane == .left ? leftTabs[leftActiveIndex] : rightTabs[rightActiveIndex]))
        
        try? process.run()
    }
    
    func handleMenuAction(_ action: String, sideIndex: Int) {
        showingMenu = nil
        let targetSide: PaneSide? = (sideIndex == 0) ? .left : (sideIndex == 4 ? .right : nil)
        let userInfo: [AnyHashable: Any]? = targetSide != nil ? ["side": targetSide!] : nil
        
        switch action {
        case "mode_brief":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "mode_brief", userInfo: userInfo)
        case "mode_full":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "mode_full", userInfo: userInfo)
        case "mode_info":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "mode_info", userInfo: userInfo)
        case "select_plus":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "select_plus", userInfo: userInfo)
        case "select_minus":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "select_minus", userInfo: userInfo)
        case "mode_tree":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "mode_full", userInfo: userInfo) // Fallback
        case "sort":
            NotificationCenter.default.post(name: NSNotification.Name("ToggleSort"), object: nil, userInfo: userInfo)
        case "filter":
            print("Filter requested")
        case "drive":
            showingMenu = (targetSide == .left ? .leftJump : (targetSide == .right ? .rightJump : (focusedPane == .left ? .leftJump : .rightJump)))
        case "view":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "3", userInfo: userInfo)
        case "edit":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "4", userInfo: userInfo)
        case "copy":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "5", userInfo: userInfo)
        case "move":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "6", userInfo: userInfo)
        case "mkdir":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "7", userInfo: userInfo)
        case "rename":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "2", userInfo: userInfo)
        case "delete":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "8", userInfo: userInfo)
        case "search":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "search", userInfo: userInfo)
        case "info":
            NotificationCenter.default.post(name: NSNotification.Name("MenuKey"), object: "info", userInfo: userInfo)
        case "sysinfo":
            showingSysInfo = true
        case "bookmarks":
            showingBookmarks = true
        case "config":
            showingConfig = true
        case "colors":
            showingColors = true
        case "save":
            configMgr.save()
        default: break
        }
    }
}

struct BreadcrumbBar: View {
    @Binding var path: String
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 2) {
                ForEach(pathComponents, id: \.path) { component in
                    Button(action: { path = component.path }) {
                        Text(component.name + "»").nortonFont(size: 11, weight: .bold)
                            .foregroundColor(NortonColors.cyan)
                            .padding(.horizontal, 2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 4)
        .frame(height: 18)
        .background(NortonColors.black)
    }
    
    struct Component {
        let name: String
        let path: String
    }
    
    var pathComponents: [Component] {
        var result: [Component] = []
        let parts = path.split(separator: "/", omittingEmptySubsequences: true)
        result.append(Component(name: "/", path: "/"))
        var current = ""
        for part in parts {
            current += "/" + String(part)
            result.append(Component(name: String(part), path: current))
        }
        return result
    }
}

struct TabBar: View {
    @Binding var tabs: [String]
    @Binding var activeIndex: Int
    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { (i: Int) in
                HStack(spacing: 0) {
                    Button(action: { activeIndex = i }) {
                        Text(" \(getTabName(i)) ").nortonFont(size: 11)
                            .padding(.vertical, 2)
                            .background(activeIndex == i ? NortonColors.cyan : NortonColors.classicBlue)
                            .foregroundColor(activeIndex == i ? NortonColors.black : NortonColors.white)
                    }
                    .buttonStyle(.plain)
                    
                    if _tabs.wrappedValue.count > 1 {
                        Button(action: { 
                            _tabs.wrappedValue.remove(at: i)
                            if activeIndex >= _tabs.wrappedValue.count { activeIndex = _tabs.wrappedValue.count - 1 }
                        }) {
                            Text("×").nortonFont(size: 11)
                                .padding(.horizontal, 4)
                                .background(activeIndex == i ? NortonColors.cyan : NortonColors.classicBlue)
                                .foregroundColor(NortonColors.red)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .border(NortonColors.white, width: 1)
            }
            .id("tabs_\(_tabs.wrappedValue.count)") 
            
            Button(action: {
                tabs.append(_tabs.wrappedValue[activeIndex])
                activeIndex = _tabs.wrappedValue.count - 1
            }) {
                Text(" + ")
                    .nortonFont(size: 11)
                    .padding(.vertical, 2)
                    .padding(.horizontal, 4)
                    .background(NortonColors.classicBlue)
                    .foregroundColor(NortonColors.white)
                    .border(NortonColors.white, width: 1)
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .frame(height: 20)
        .background(NortonColors.black)
    }
    
    func getTabName(_ i: Int) -> String {
        guard i < _tabs.wrappedValue.count else { return "" }
        let url = URL(fileURLWithPath: _tabs.wrappedValue[i])
        return url.lastPathComponent.isEmpty ? "/" : url.lastPathComponent
    }
}

struct CommanderPane: View {
    @Binding var tabs: [String]
    @Binding var activeIndex: Int
    var otherPath: String
    let side: DualPaneView.PaneSide
    var focusedPane: FocusState<DualPaneView.PaneSide?>.Binding
    
    // Computed properties for convenience
    private var currentPath: String { tabs[activeIndex] }
    private var currentPathBinding: Binding<String> {
        Binding(
            get: { tabs[activeIndex] },
            set: { tabs[activeIndex] = $0 }
        )
    }
    
    @State private var files: [FileItem] = []
    @State private var selection: Set<UUID> = []
    @State private var tagged: Set<UUID> = []
    @State private var quickLookURL: URL?
    @State private var showingMkdir = false
    @State private var newDirName = ""
    @State private var showingBatchRename = false
    @State private var showingSearch = false
    @State private var showingInfo = false
    @Binding var viewMode: ViewMode
    @Binding var sortMode: SortMode
    @State private var showingPatternSelect = false
    @State private var showingHistory = false
    @State private var pathHistory: [String] = []
    @State private var patternInput = ""
    @State private var lastPatternAction: PatternAction = .select
    
    enum SortMode {
        case name, ext, size, date
    }
    
    enum ViewMode {
        case brief, full, info, tree
    }
    
    enum PatternAction {
        case select, unselect
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerSection
            tableSection
            footerSection
        }
        .focusable()
        .focused(focusedPane, equals: side)
        .onKeyPress(.return) {
            if let id = selection.first, let file = files.first(where: { $0.id == id }) {
                if file.isDirectory { enterDirectory(file.url); return .handled }
                else { quickLookURL = file.url; return .handled }
            }
            return .ignored
        }
        .onKeyPress(.space) {
            if let id = selection.first {
                if tagged.contains(id) { tagged.remove(id) }
                else { tagged.insert(id) }
                return .handled
            }
            return .ignored
        }
        .onKeyPress(.delete) { goUp(); return .handled }
        .onKeyPress(.init("3")) { quickLookSelected(); return .handled }
        .onKeyPress(.init("4")) { editSelected(); return .handled }
        .onKeyPress(.init("0")) { NSApplication.shared.terminate(nil); return .handled }
        .onKeyPress(.init("2")) { showingBatchRename = true; return .handled }
        .onKeyPress(.init("5"), action: {
            if NSEvent.modifierFlags.contains(.option) { compressSelected(); return .handled }
            copySelected(); return .handled
        })
        .onKeyPress(.init("6")) { moveSelected(); return .handled }
        .onKeyPress(.init("8")) { deleteSelected(); return .handled }
        .onKeyPress(.init("9"), action: {
            if NSEvent.modifierFlags.contains(.option) { unarchiveSelected(); return .handled }
            return .ignored // Parent handles F9 menu
        })
        .onKeyPress(.init("7")) {
            if NSEvent.modifierFlags.contains(.option) { showingSearch = true; return .handled }
            showingMkdir = true; return .handled
        }
        .onKeyPress(.return, action: {
            if NSEvent.modifierFlags.contains(.option) { showingInfo = true; return .handled } // Alt-Enter
            return .ignored // Let regular return handler deal with it
        })
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("MenuKey"))) { notification in
            let key = notification.object as? String ?? ""
            let targetSide = notification.userInfo?["side"] as? DualPaneView.PaneSide
            
            if let targetSide = targetSide {
                guard targetSide == side else { return }
            } else {
                guard focusedPane.wrappedValue == side else { return }
            }
            
            switch key {
            case "3": quickLookSelected()
            case "4": editSelected()
            case "5": copySelected()
            case "6": moveSelected()
            case "7": showingMkdir = true
            case "8": deleteSelected()
            case "2": showingBatchRename = true
            case "search": showingSearch = true
            case "info": showingInfo = true
            case "history": showingHistory = true
            case "mode_brief": viewMode = .brief
            case "mode_full": viewMode = .full
            case "mode_info": viewMode = .info
            case "select_plus": 
                lastPatternAction = .select
                showingPatternSelect = true
            case "select_minus":
                lastPatternAction = .unselect
                showingPatternSelect = true
            default: break
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ToggleSort"))) { notification in
            let targetSide = notification.userInfo?["side"] as? DualPaneView.PaneSide
            if let targetSide = targetSide {
                guard targetSide == side else { return }
            } else {
                guard focusedPane.wrappedValue == side else { return }
            }
            cycleSort()
        }
        .onAppear { loadFiles() }
        .onChange(of: activeIndex) { loadFiles() }
        .onChange(of: tabs[activeIndex]) { 
             loadFiles()
             let newPath = tabs[activeIndex]
             if !pathHistory.contains(newPath) {
                 pathHistory.insert(newPath, at: 0)
                 if pathHistory.count > 20 { pathHistory.removeLast() }
             }
        }
        .quickLookPreview($quickLookURL)
        .sheet(isPresented: $showingMkdir) {
            MkdirOverlay(isPresented: $showingMkdir) { name in
                createDirectory(name: name)
            }
        }
        .sheet(isPresented: $showingHistory) {
            HistoryOverlay(isPresented: $showingHistory, history: pathHistory) { path in
                tabs[activeIndex] = path
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 0) {
            TabBar(tabs: $tabs, activeIndex: $activeIndex)
            BreadcrumbBar(path: currentPathBinding)
        }
    }
    
    private var tableSection: some View {
        ZStack(alignment: .top) {
            if viewMode == .full {
                FullTableView(files: files, selection: $selection, tagged: tagged, quickLookURL: $quickLookURL, openWithSelected: openWithSelected, moveToTrash: moveToTrash)
            } else {
                BriefTableView(files: files, selection: $selection, tagged: tagged)
            }
            
            DoubleLineBorder().allowsHitTesting(false)
            
            overlays
        }
    }
    
    @ViewBuilder
    private var overlays: some View {
        if showingBatchRename {
            BatchRenameOverlay(isPresented: $showingBatchRename, targets: getTargets()) {
                loadFiles()
            }
        }
        
        if showingSearch {
            SearchOverlay(isPresented: $showingSearch, currentPath: currentPath) { resultPath in
                tabs[activeIndex] = resultPath
            }
        }
        
        if showingInfo, let id = selection.first, let file = files.first(where: { $0.id == id }) {
            InfoPanelOverlay(isPresented: $showingInfo, file: file)
        }
        
        if showingPatternSelect {
            PatternSelectOverlay(isPresented: $showingPatternSelect, action: lastPatternAction) { pattern in
                applyPattern(pattern, action: lastPatternAction)
            }
        }
    }
    
    private var footerSection: some View {
        ZStack(alignment: .top) {
            // Pane Header (Title) - Overlayed on top border
            Text(side == .left ? " Left " : " Right ").nortonFont(weight: .bold)
                .padding(.horizontal, 4)
                .background(focusedPane.wrappedValue == side ? NortonColors.black : NortonColors.cyan)
                .foregroundColor(focusedPane.wrappedValue == side ? NortonColors.white : NortonColors.black)
                .offset(y: -8) // Pull it up onto the border
        }
        .padding(.top, 8)
    }
    
    func loadFiles() {
        let url = URL(fileURLWithPath: currentPath)
        do {
            var items: [FileItem] = []
            if currentPath != "/" {
                let parentURL = url.deletingLastPathComponent()
                items.append(FileItem(url: parentURL, customName: "..", isDirOverride: true))
            }
            let contents = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey], options: .skipsHiddenFiles)
            
            var sortedContents = contents
            switch sortMode {
            case .name: sortedContents.sort { $0.lastPathComponent.lowercased() < $1.lastPathComponent.lowercased() }
            case .ext: sortedContents.sort { $0.pathExtension.lowercased() < $1.pathExtension.lowercased() }
            case .size: 
                sortedContents.sort { 
                    let s1 = (try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                    let s2 = (try? $1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                    return s1 > s2
                }
            case .date:
                sortedContents.sort { 
                    let d1 = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? Date.distantPast
                    let d2 = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? Date.distantPast
                    return d1 > d2
                }
            }
            
            items.append(contentsOf: sortedContents.map { FileItem(url: $0) })
            files = items
        } catch { print("Error: \(error)") }
    }
    
    func cycleSort() {
        switch sortMode {
        case .name: sortMode = .ext
        case .ext: sortMode = .size
        case .size: sortMode = .date
        case .date: sortMode = .name
        }
        loadFiles()
    }
    
    func enterDirectory(_ url: URL) {
        tabs[activeIndex] = url.path
        loadFiles()
        selection = []
    }
    
    func goUp() {
        if currentPath != "/" {
            tabs[activeIndex] = URL(fileURLWithPath: currentPath).deletingLastPathComponent().path
            loadFiles()
            selection = []
        }
    }

    func quickLookSelected() {
        if let selectedID = selection.first, let file = files.first(where: { $0.id == selectedID }), !file.isDirectory {
            quickLookURL = file.url
        }
    }
    
    func editSelected() {
        if let selectedID = selection.first, let file = files.first(where: { $0.id == selectedID }) {
            NSWorkspace.shared.open(file.url)
        }
    }
    
    func getTargets() -> [FileItem] {
        if !tagged.isEmpty {
            return files.filter { tagged.contains($0.id) }
        } else if let id = selection.first, let file = files.first(where: { $0.id == id }) {
            return [file]
        }
        return []
    }

    func copySelected() {
        let targets = getTargets()
        let destBase = URL(fileURLWithPath: otherPath)
        for file in targets {
            let dest = destBase.appendingPathComponent(file.name)
            try? FileManager.default.copyItem(at: file.url, to: dest)
        }
        tagged = [] // Clear tags after batch op
        loadFiles()
    }
    
    func moveSelected() {
        let targets = getTargets()
        let destBase = URL(fileURLWithPath: otherPath)
        for file in targets {
            let dest = destBase.appendingPathComponent(file.name)
            try? FileManager.default.moveItem(at: file.url, to: dest)
        }
        tagged = []
        loadFiles()
    }
    
    func deleteSelected() {
        let targets = getTargets()
        for file in targets {
            moveToTrash(file)
        }
        tagged = []
        loadFiles()
    }
    
    func moveToTrash(_ file: FileItem) {
        do {
            try FileManager.default.trashItem(at: file.url, resultingItemURL: nil)
        } catch {
            // Fallback if trash is not available (e.g. on external drive)
            try? FileManager.default.removeItem(at: file.url)
        }
    }
    
    func openWithSelected(_ file: FileItem) {
        let openPanel = NSOpenPanel()
        openPanel.directoryURL = URL(fileURLWithPath: "/Applications")
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = false
        openPanel.message = "Choose an application to open \(file.name)"
        
        if openPanel.runModal() == .OK, let appURL = openPanel.url {
            NSWorkspace.shared.open([file.url], withApplicationAt: appURL, configuration: NSWorkspace.OpenConfiguration())
        }
    }
    
    func createDirectory(name: String) {
        guard !name.isEmpty else { return }
        let newURL = URL(fileURLWithPath: currentPath).appendingPathComponent(name)
        try? FileManager.default.createDirectory(at: newURL, withIntermediateDirectories: true)
        loadFiles()
    }
    
    func compressSelected() {
        let targets = getTargets()
        guard !targets.isEmpty else { return }
        let dest = URL(fileURLWithPath: currentPath).appendingPathComponent("archive.zip")
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-c", "-k", "--sequesterRsrc"] + targets.map { $0.url.path } + [dest.path]
        
        try? process.run()
        process.waitUntilExit()
        loadFiles()
    }
    
    func unarchiveSelected() {
        guard let id = selection.first, let file = files.first(where: { $0.id == id }) else { return }
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-x", "-k", file.url.path, currentPath]
        
        try? process.run()
        process.waitUntilExit()
        loadFiles()
    }
    
    func applyPattern(_ pattern: String, action: PatternAction) {
        let normalizedPattern = pattern.replacingOccurrences(of: ".", with: "\\.")
                                     .replacingOccurrences(of: "*", with: ".*")
        let regex = try? NSRegularExpression(pattern: "^\(normalizedPattern)$", options: .caseInsensitive)
        
        let matchingIDs = Set(files.filter { file in
            let range = NSRange(location: 0, length: file.name.utf16.count)
            return regex?.firstMatch(in: file.name, options: [], range: range) != nil
        }.map { $0.id })
        
        if action == .select {
            tagged.formUnion(matchingIDs)
        } else {
            tagged.subtract(matchingIDs)
        }
        showingPatternSelect = false
    }
}

struct FullTableView: View {
    let files: [FileItem]
    @Binding var selection: Set<UUID>
    let tagged: Set<UUID>
    @Binding var quickLookURL: URL?
    let openWithSelected: (FileItem) -> Void
    let moveToTrash: (FileItem) -> Void
    
    var body: some View {
        Table(files, selection: $selection) {
            TableColumn("    Name") { file in
                HStack(spacing: 0) {
                    if file.name == ".." {
                        Text("►UP--DIR◄").nortonFont(weight: .bold).foregroundColor(NortonColors.white)
                    } else {
                        Text(file.name).nortonFont()
                            .foregroundColor(tagged.contains(file.id) ? NortonColors.yellow : (file.isDirectory ? NortonColors.white : NortonColors.cyan))
                    }
                    Spacer()
                    Rectangle().fill(NortonColors.lightGray).frame(width: 1).padding(.vertical, -4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 4)
                .contextMenu {
                    if file.name != ".." {
                        Button("Open With...") { openWithSelected(file) }
                        Button("Move to Trash") { moveToTrash(file) }
                        Divider()
                        Button("QuickLook") { quickLookURL = file.url }
                    }
                }
            }
            TableColumn("  Size") { file in
                HStack(spacing: 0) {
                    Text(file.name == ".." ? "" : (file.isDirectory ? "UP--DIR" : file.sizeString)).nortonFont()
                        .foregroundColor(tagged.contains(file.id) ? NortonColors.yellow : (file.isDirectory ? NortonColors.white : NortonColors.lightGray))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 4)
                    Rectangle().fill(NortonColors.lightGray).frame(width: 1).padding(.vertical, -4)
                }
            }
            .width(90)
            TableColumn("  Date") { file in
                HStack(spacing: 0) {
                    Text(file.name == ".." ? "" : file.modDateString).nortonFont()
                        .foregroundColor(tagged.contains(file.id) ? NortonColors.yellow : NortonColors.lightGray)
                        .frame(maxWidth: .infinity, alignment: .center)
                    Rectangle().fill(NortonColors.lightGray).frame(width: 1).padding(.vertical, -4)
                }
            }
            .width(90)
            TableColumn("Time") { file in
                Text(file.name == ".." ? "" : file.timeString).nortonFont()
                    .foregroundColor(tagged.contains(file.id) ? NortonColors.yellow : NortonColors.lightGray)
            }
            .width(60)
        }
        .tableStyle(.inset)
        .alternatingRowBackgrounds(.disabled)
        .scrollContentBackground(.hidden)
        .background(NortonColors.classicBlue)
        .foregroundColor(NortonColors.lightGray)
        .nortonFont()
    }
}

struct BriefTableView: View {
    let files: [FileItem]
    @Binding var selection: Set<UUID>
    let tagged: Set<UUID>
    
    var body: some View {
        Table(files, selection: $selection) {
            TableColumn("    Name") { file in
                HStack(spacing: 0) {
                    if file.name == ".." {
                        Text("►UP--DIR◄").foregroundColor(NortonColors.white).nortonFont(weight: .bold)
                    } else {
                        Text(file.name)
                            .foregroundColor(tagged.contains(file.id) ? NortonColors.yellow : (file.isDirectory ? NortonColors.white : NortonColors.cyan))
                            .nortonFont()
                    }
                    Spacer()
                    Rectangle().fill(NortonColors.lightGray).frame(width: 1).padding(.vertical, -4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 4)
            }
        }
        .tableStyle(.inset)
        .alternatingRowBackgrounds(.disabled)
        .scrollContentBackground(.hidden)
        .background(NortonColors.classicBlue)
        .foregroundColor(NortonColors.lightGray)
        .nortonFont()
    }
}

struct FileItem: Identifiable {
    let id = UUID()
    let url: URL
    let name: String
    let isDirectory: Bool
    let size: Int64
    let modDate: Date
    
    var sizeString: String { String(size) }
    var modDateString: String {
        let f = DateFormatter(); f.dateFormat = "M-dd-yy"; return f.string(from: modDate)
    }
    var timeString: String {
        let f = DateFormatter(); f.dateFormat = "h:mma"; return f.string(from: modDate).lowercased()
    }
    
    init(url: URL, customName: String? = nil, isDirOverride: Bool? = nil) {
        self.url = url
        self.name = customName ?? url.lastPathComponent
        let res = try? url.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey])
        self.isDirectory = isDirOverride ?? res?.isDirectory ?? false
        self.size = Int64(res?.fileSize ?? 0)
        self.modDate = res?.contentModificationDate ?? Date()
    }
}

struct BatchRenameOverlay: View {
    @Binding var isPresented: Bool
    let targets: [FileItem]
    let onComplete: () -> Void
    @State private var findText = ""
    @State private var replaceText = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("BATCH RENAME (\(targets.count) files)").nortonFont(size: 14, weight: .bold)
            
            VStack(alignment: .leading) {
                Text("Search for:").nortonFont(size: 10)
                TextField("", text: $findText).textFieldStyle(.roundedBorder).nortonFont()
                Text("Replace with:").nortonFont(size: 10)
                TextField("", text: $replaceText).textFieldStyle(.roundedBorder).nortonFont()
            }
            .foregroundColor(NortonColors.white)
            
            HStack {
                Button(" Cancel ") { isPresented = false }.buttonStyle(.bordered).tint(.gray).nortonFont()
                Button(" Rename ") {
                    applyRename()
                    isPresented = false
                    onComplete()
                }.buttonStyle(.borderedProminent).tint(NortonColors.cyan).nortonFont()
            }
        }
        .padding(30)
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 2)
        .frame(width: 400)
    }
    
    func applyRename() {
        for file in targets {
            let newName = file.name.replacingOccurrences(of: findText, with: replaceText)
            let newURL = file.url.deletingLastPathComponent().appendingPathComponent(newName)
            try? FileManager.default.moveItem(at: file.url, to: newURL)
        }
    }
}

struct SearchOverlay: View {
    @Binding var isPresented: Bool
    let currentPath: String
    let onSelect: (String) -> Void
    @State private var query = ""
    @State private var results: [String] = []
    
    var body: some View {
        VStack(spacing: 20) {
            Text("FIND FILE").nortonFont(size: 14, weight: .bold)
            TextField("Search in \(currentPath)...", text: $query)
                .textFieldStyle(.roundedBorder)
                .nortonFont()
            
            ScrollView {
                VStack(alignment: .leading) {
                    ForEach(results, id: \.self) { res in
                        Button(res) {
                            onSelect((res as NSString).deletingLastPathComponent)
                            isPresented = false
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(NortonColors.cyan)
                    }
                }
            }
            .frame(maxHeight: 200)
            
            HStack {
                Button("Close") { isPresented = false }.nortonFont()
                Button("Search") { performSearch() }.buttonStyle(.borderedProminent).nortonFont()
            }
        }
        .padding(30)
        .background(NortonColors.classicBlue)
        .border(NortonColors.white, width: 2)
        .frame(width: 500)
    }
    
    func performSearch() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        process.arguments = ["-onlyin", currentPath, query]
        
        let pipe = Pipe()
        process.standardOutput = pipe
        
        try? process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        if let output = String(data: data, encoding: .utf8) {
            results = output.components(separatedBy: .newlines).filter { !$0.isEmpty }
        }
    }
}
struct FunctionBar: View {
    let keys = ["Help", "Rename", "View", "Edit", "Copy", "RenMov", "Mkdir", "Delete", "Menu", "Quit"]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<10) { i in
                HStack(spacing: 0) {
                    Text("\(i + 1)").nortonFont(size: 11, weight: .bold)
                        .foregroundColor(NortonColors.black)
                        .padding(.horizontal, 4)
                        .background(NortonColors.lightGray)
                    Text(keys[i]).nortonFont(size: 11)
                        .foregroundColor(NortonColors.white)
                        .padding(.horizontal, 4)
                }
                .frame(maxWidth: .infinity)
                .background(NortonColors.black)
            }
        }
        .frame(height: 24)
        .background(NortonColors.black)
    }
}
