import SwiftUI
import LocalAuthentication
import UserNotifications
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: NianRiStore
    @State private var faceIDEnabled = false
    @State private var status = "所有记录仅保存在本机"
    @State private var backupURL: URL?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationStack {
            List {
                Section("隐私与安全") {
                    Toggle("Face ID 验证", isOn: $faceIDEnabled)
                        .onChange(of: faceIDEnabled) { _, enabled in
                            if enabled { authenticate() }
                            else { status = "Face ID 验证未启用" }
                        }
                    Label(status, systemImage: "lock.shield")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("提醒") {
                    Button {
                        requestNotifications()
                    } label: {
                        Label("开启本地通知权限", systemImage: "bell.badge")
                    }
                }
                Section("数据管理") {
                    Button {
                        do {
                            backupURL = try store.makeBackup()
                            showExporter = true
                        } catch {
                            alertMessage = "备份创建失败：\(error.localizedDescription)"
                            showAlert = true
                        }
                    } label: { Label("导出数据备份", systemImage: "square.and.arrow.up") }

                    Button { showImporter = true } label: {
                        Label("从备份恢复", systemImage: "square.and.arrow.down")
                    }
                    Text("备份文件包含纪念日与日记文字。照片和音乐文件建议通过系统文件备份另行保存。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("关于念日") {
                    LabeledContent("版本", value: "1.0.0")
                    LabeledContent("数据方式", value: "仅本地存储")
                    Text("让陪伴有刻度，让日常有回声。")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("我的")
            .fileExporter(isPresented: $showExporter,
                          document: backupURL.map { URLDocument(url: $0) },
                          contentType: .json,
                          defaultFilename: "念日备份") { result in
                if case .failure(let error) = result {
                    alertMessage = error.localizedDescription; showAlert = true
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                do {
                    let url = try result.get()
                    try store.restoreBackup(from: url)
                    alertMessage = "文字数据已恢复。照片和音乐文件需单独放回应用数据目录。"
                } catch {
                    alertMessage = "恢复失败：\(error.localizedDescription)"
                }
                showAlert = true
            }
            .alert("念日", isPresented: $showAlert) {
                Button("好", role: .cancel) { }
            } message: { Text(alertMessage) }
        }
    }

    private func authenticate() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            faceIDEnabled = false
            status = "设备不支持系统身份验证"
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "验证身份以保护私人回忆") { success, _ in
            DispatchQueue.main.async {
                if success { status = "本次身份验证成功" }
                else { faceIDEnabled = false; status = "身份验证未通过" }
            }
        }
    }

    private func requestNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                status = granted ? "已允许本地通知" : "通知权限未开启"
            }
        }
    }
}

struct URLDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    let url: URL
    init(url: URL) { self.url = url }
    init(configuration: ReadConfiguration) throws {
        let temp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        try configuration.file.regularFileContents?.write(to: temp)
        url = temp
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: try Data(contentsOf: url))
    }
}
