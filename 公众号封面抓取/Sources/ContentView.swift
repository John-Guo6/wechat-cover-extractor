import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: ViewModel

    var body: some View {
        VStack(spacing: 14) {
            // ── 标题 ──
            Text("📸 公众号封面抓取")
                .font(.title2).bold()
                .padding(.top, 4)

            // ── URL 输入 ──
            VStack(alignment: .leading, spacing: 4) {
                Text("文章链接").font(.caption).foregroundColor(.secondary)
                TextField(
                    "粘贴微信公众号文章链接 (mp.weixin.qq.com/...)",
                    text: $viewModel.url
                )
                .textFieldStyle(.roundedBorder)
                .onSubmit { viewModel.startFetch() }
            }

            // ── 输出目录 ──
            HStack {
                Text("保存到:").font(.caption).foregroundColor(.secondary)
                Text(viewModel.outputDir.path)
                    .font(.caption)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button("选择...") { viewModel.selectOutputDir() }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }

            // ── 抓取按钮 ──
            Button(action: viewModel.startFetch) {
                if viewModel.isRunning {
                    HStack(spacing: 6) {
                        ProgressView()
                            .scaleEffect(0.7)
                            .frame(width: 14, height: 14)
                        Text("抓取中...")
                    }
                } else {
                    Label("开始抓取", systemImage: "arrow.down.circle")
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(viewModel.isRunning || viewModel.url.trimmingCharacters(in: .whitespaces).isEmpty)

            // ── 终端输出 ──
            if !viewModel.output.isEmpty {
                ScrollViewReader { proxy in
                    ScrollView {
                        Text(viewModel.output)
                            .font(.system(.caption, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(6)
                            .id("outputBottom")
                    }
                    .frame(height: 130)
                    .background(Color(nsColor: .textBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .onChange(of: viewModel.output) {
                        withAnimation { proxy.scrollTo("outputBottom", anchor: .bottom) }
                    }
                }
            }

            // ── 错误 ──
            if let err = viewModel.errorMessage {
                Text("❌ \(err)")
                    .font(.caption)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            // ── 结果 ──
            if let r = viewModel.result {
                VStack(spacing: 5) {
                    Label("抓取完成", systemImage: "checkmark.seal.fill")
                        .foregroundColor(.green)
                    Text("文件: \((r.path as NSString).lastPathComponent)")
                        .font(.caption)
                    Text("尺寸: \(r.size)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Button("📂 在 Finder 中打开") {
                        NSWorkspace.shared.activateFileViewerSelecting(
                            [URL(fileURLWithPath: r.path)]
                        )
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .padding(8)
                .background(Color(nsColor: .controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            Spacer(minLength: 4)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .frame(minWidth: 520, maxWidth: 520, minHeight: 480)
    }
}
