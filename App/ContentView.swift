import AssistantCore
import SwiftUI

struct ContentView: View {
    @State private var userText = "解释一下 Token 和 Context Window 的关系"

    private var requestJSON: String {
        let request = DayOneRequestFactory.makeRequest(userText: userText)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(request),
              let json = String(data: data, encoding: .utf8) else {
            return "无法编码请求"
        }
        return json
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Day 1 · LLM 请求预览")
                        .font(.title2.bold())

                    Text("输入会变成 messages，模型根据 model、上下文和参数生成响应。当前页面只展示请求，不会发送真实网络请求。")
                        .foregroundStyle(.secondary)

                    TextField("输入问题", text: $userText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Outgoing JSON")
                            .font(.headline)
                        Text(requestJSON)
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
            }
            .navigationTitle("AI Native Assistant")
        }
    }
}
