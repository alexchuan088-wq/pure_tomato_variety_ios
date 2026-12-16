import SwiftUI

struct ContentView: View {
    @StateObject private var model = TimerModel()
    @Environment(\.scenePhase) private var scenePhase

    /// 专注番茄红 / 休息薄荷绿。
    private var tint: Color {
        model.phase == .focus
            ? Color(red: 0.89, green: 0.29, blue: 0.23)
            : Color(red: 0.20, green: 0.68, blue: 0.53)
    }

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            Text(model.phase.title)
                .font(.headline)
                .foregroundStyle(tint)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Capsule().fill(tint.opacity(0.12)))

            ZStack {
                Circle()
                    .stroke(tint.opacity(0.15), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: model.progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.25), value: model.progress)
                VStack(spacing: 8) {
                    Text(model.timeText)
                        .font(.system(size: 64, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                    if model.state == .finished {
                        Text("本阶段完成")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 280, height: 280)

            Spacer()

            VStack(spacing: 16) {
                Button(action: model.toggle) {
                    Text(primaryTitle)
                        .font(.title3.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(tint)

                Button("重置", action: model.reset)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .disabled(model.state == .idle && model.remaining == model.total)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
        }
        .onChange(of: scenePhase) { newValue in
            if newValue == .active {
                model.refresh()
            }
        }
    }

    private var primaryTitle: String {
        switch model.state {
        case .idle:
            return model.phase == .focus ? "开始专注" : "开始休息"
        case .running:
            return "暂停"
        case .paused:
            return "继续"
        case .finished:
            return model.phase == .focus ? "开始休息" : "开始专注"
        }
    }
}

#Preview {
    ContentView()
}
