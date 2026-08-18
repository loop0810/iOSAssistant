import AssistantCore
import SwiftUI

struct ContentView: View {
    // @StateObject 创建并持有 ViewModel，其生命周期与视图绑定
    @StateObject private var viewModel: LLMChatViewModel
    // 使用 @State 管理视图自身的私有状态
    @State private var userText = ""
    @State private var simulateFailure = false

    private let mockClient: MockLLMClient

    init() {
        let client = MockLLMClient()
        mockClient = client
        _viewModel = StateObject(
            wrappedValue: LLMChatViewModel(client: client)
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        if viewModel.messages.isEmpty {
                            ContentUnavailableView(
                                "还没有消息",
                                systemImage: "bubble.left.and.bubble.right",
                                description: Text("输入问题，使用 Mock LLM 开始一次本地对话")
                            )
                            .frame(maxWidth: .infinity)
                        } else {
                            ForEach(viewModel.messages) { message in
                                messageBubble(message)
                            }
                        }

                        if case .sending = viewModel.state {
                            HStack(spacing: 8) {
                                ProgressView()
                                Text("Mock LLM 正在生成回答…")
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal)
                        }

                        if let errorMessage = viewModel.errorMessage {
                            VStack(alignment: .leading, spacing: 8) {
                                Label(errorMessage, systemImage: "exclamationmark.triangle")
                                    .foregroundStyle(.red)
                                Button("重试", action: retry)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                }

                Divider()

                VStack(spacing: 8) {
                    Toggle("模拟失败", isOn: $simulateFailure)
                        .font(.footnote)

                    HStack(alignment: .bottom, spacing: 8) {
                        TextField("输入问题", text: $userText, axis: .vertical)
                            .textFieldStyle(.roundedBorder)

                        if case .sending = viewModel.state {
                            Button(action: viewModel.cancel) {
                                Image(systemName: "stop.fill")
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)
                            .accessibilityLabel("取消发送")
                        } else {
                            Button(action: submit) {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.title2)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(userText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            .accessibilityLabel("发送")
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Day 3 · Chat")
        }
    }

    @ViewBuilder
    private func messageBubble(_ message: LLMChatMessage) -> some View {
        HStack {
            if message.role == .assistant {
                Text(message.text)
                    .padding(12)
                    .background(.secondary.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))
                Spacer(minLength: 48)
            } else {
                Spacer(minLength: 48)
                Text(message.text)
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(.blue, in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private func submit() {
        let prompt = userText
        let behavior: MockLLMClient.Behavior = simulateFailure
            ? .failure(.simulatedFailure)
            : .success(MockLLMClient.defaultResponse)

        Task { @MainActor in
            await mockClient.setBehavior(behavior)
            viewModel.send(prompt: prompt)
            userText = ""
        }
    }

    private func retry() {
        let behavior: MockLLMClient.Behavior = simulateFailure
            ? .failure(.simulatedFailure)
            : .success(MockLLMClient.defaultResponse)

        Task { @MainActor in
            await mockClient.setBehavior(behavior)
            viewModel.retry()
        }
    }
}
