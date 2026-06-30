import SwiftUI
import AppKit

struct FetchResult {
    let path: String
    let size: String
}

final class ViewModel: ObservableObject {
    @Published var url = ""
    @Published var outputDir = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Desktop")
    @Published var isRunning = false
    @Published var output = ""
    @Published var errorMessage: String?
    @Published var result: FetchResult?

    func selectOutputDir() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.directoryURL = outputDir
        panel.prompt = "选择保存位置"
        if panel.runModal() == .OK, let url = panel.url {
            outputDir = url
        }
    }

    func startFetch() {
        guard !url.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        isRunning = true
        output = ""
        errorMessage = nil
        result = nil

        // 找到 bundle 内的 Python 脚本
        guard let scriptPath = Bundle.main.path(forResource: "wechat_cover", ofType: "py") else {
            errorMessage = "找不到打包的 wechat_cover.py，请确认资源文件完整"
            isRunning = false
            return
        }

        // 确保输出目录存在
        try? FileManager.default.createDirectory(at: outputDir,
                                                  withIntermediateDirectories: true)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
        process.arguments = [scriptPath, url.trimmingCharacters(in: .whitespaces),
                             outputDir.path]

        let outPipe = Pipe()
        process.standardOutput = outPipe
        let errPipe = Pipe()
        process.standardError = errPipe

        // 异步读取 stdout
        outPipe.fileHandleForReading.readabilityHandler = { [weak self] h in
            let data = h.availableData
            guard !data.isEmpty, let s = String(data: data, encoding: .utf8) else { return }
            DispatchQueue.main.async { self?.output += s }
        }

        process.terminationHandler = { [weak self] proc in
            DispatchQueue.main.async {
                self?.isRunning = false
                if proc.terminationStatus == 0 {
                    // 解析结果
                    let lines = self?.output.components(separatedBy: "\n") ?? []
                    var path: String?
                    var size: String?
                    for line in lines {
                        if line.contains("路径:") {
                            path = line.components(separatedBy: "路径:")
                                .last?.trimmingCharacters(in: .whitespaces)
                        }
                        if line.contains("尺寸:") {
                            size = line.components(separatedBy: "尺寸:")
                                .last?.trimmingCharacters(in: .whitespaces)
                        }
                    }
                    if let p = path, let s = size {
                        self?.result = FetchResult(path: p, size: s)
                    } else {
                        self?.errorMessage = "抓取完成但未解析到结果"
                    }
                } else {
                    let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
                    let errStr = String(data: errData, encoding: .utf8) ?? "未知错误"
                    self?.errorMessage = "抓取失败: \(errStr)"
                }
            }
        }

        do {
            try process.run()
        } catch {
            errorMessage = "启动 Python 失败: \(error.localizedDescription)"
            isRunning = false
        }
    }
}
