import Foundation
import UserNotifications

/// 番茄钟阶段：专注 25 分钟 / 休息 5 分钟（经典时长，刻意不做设置项）。
enum Phase {
    case focus
    case rest

    var duration: TimeInterval {
        switch self {
        case .focus: return 25 * 60
        case .rest: return 5 * 60
        }
    }

    var title: String {
        switch self {
        case .focus: return "专注"
        case .rest: return "休息"
        }
    }

    var next: Phase {
        self == .focus ? .rest : .focus
    }
}

/// 运行状态。
enum RunState {
    case idle      // 未开始
    case running   // 计时中
    case paused    // 已暂停
    case finished  // 本阶段结束，等待一键进入下一阶段
}

/// 计时状态机。
/// 核心思路：记录目标结束时间点 endDate，剩余时间由当前时刻倒推，
/// 因此切后台、锁屏再回来，时间依然准确；到点提醒交给系统本地通知，
/// App 在后台甚至被杀掉也能准时响。
final class TimerModel: ObservableObject {
    @Published private(set) var phase: Phase = .focus
    @Published private(set) var state: RunState = .idle
    @Published private(set) var remaining: TimeInterval = Phase.focus.duration

    private var endDate: Date?
    private var ticker: Timer?
    private var permissionRequested = false
    private let notificationID = "pomodoro.phase.end"

    var total: TimeInterval { phase.duration }

    /// 已过去的比例，用于环形进度。
    var progress: Double {
        guard total > 0 else { return 0 }
        return min(max(1 - remaining / total, 0), 1)
    }

    var timeText: String {
        let seconds = Int(ceil(max(remaining, 0)))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    /// 主按钮：开始 / 暂停 / 继续 / 一键进入下一阶段。
    func toggle() {
        switch state {
        case .idle, .paused:
            start()
        case .running:
            pause()
        case .finished:
            advance()
        }
    }

    /// 重置当前阶段。
    func reset() {
        stopTicker()
        cancelNotification()
        endDate = nil
        remaining = phase.duration
        state = .idle
    }

    /// 按 endDate 校准剩余时间；回到前台和定时器都会调用。
    func refresh() {
        guard state == .running, let end = endDate else { return }
        remaining = max(end.timeIntervalSinceNow, 0)
        if remaining <= 0 {
            finish()
        }
    }

    // MARK: - 私有

    private func start() {
        requestNotificationPermissionIfNeeded()
        endDate = Date().addingTimeInterval(remaining)
        scheduleNotification(after: remaining)
        state = .running
        startTicker()
    }

    private func pause() {
        if let end = endDate {
            remaining = max(end.timeIntervalSinceNow, 0)
        }
        endDate = nil
        stopTicker()
        cancelNotification()
        state = .paused
    }

    /// 本阶段完成 → 一键切换并开始下一阶段（不自动连转）。
    private func advance() {
        phase = phase.next
        remaining = phase.duration
        state = .idle
        start()
    }

    private func finish() {
        stopTicker()
        endDate = nil
        remaining = 0
        state = .finished
    }

    private func startTicker() {
        stopTicker()
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        // .common 模式保证滚动等交互时计时不暂停刷新。
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    // MARK: - 本地通知

    private func requestNotificationPermissionIfNeeded() {
        guard !permissionRequested else { return }
        permissionRequested = true
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func scheduleNotification(after interval: TimeInterval) {
        cancelNotification()
        guard interval > 0 else { return }
        let content = UNMutableNotificationContent()
        content.title = phase == .focus ? "专注结束" : "休息结束"
        content.body = phase == .focus ? "25 分钟专注完成，休息一下吧。" : "休息结束，开始新一轮专注。"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelNotification() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [notificationID])
        center.removeDeliveredNotifications(withIdentifiers: [notificationID])
    }
}
