# 纯粹番茄钟（iOS）

一个极简到骨子里的番茄钟：专注 25 分钟 ↔ 休息 5 分钟，只有开始 / 暂停 / 继续 / 重置，没有统计、任务、账号、设置页，没有任何多余的东西。

- 原生 SwiftUI，iOS 16.0 及以上，零第三方依赖
- 计时基于目标结束时间点，切后台、锁屏回来时间不漂移
- 到点由系统本地通知提醒（首次开始时请求一次通知权限；拒绝也不影响前台计时）
- 阶段结束不自动连转，主按钮一键进入下一阶段
- 专注番茄红 / 休息薄荷绿，深浅色模式自适应

## 你需要准备

| 东西 | 说明 |
| --- | --- |
| GitHub 账号 | 免费注册：https://github.com |
| Windows 电脑 | 不需要 Mac，编译在 GitHub 云端 macOS 机器上完成 |
| iPhone + 数据线 | iOS 16 或更新系统 |
| Apple ID | 免费即可；建议用小号，别用主力账号 |
| Sideloadly | 官网下载：https://sideloadly.io |
| iTunes（Windows 版） | 提供 iPhone 驱动，装过可跳过 |

## 第一步：上传工程，云端编译出 ipa

1. 登录 GitHub，右上角 **+ → New repository**，仓库名随意（如 `pure-pomodoro`），选 **Public**（公开仓库的 macOS 构建免费），点 Create repository。
2. 在新仓库页面点 **uploading an existing file**（或 Add file → Upload files），把本工程文件夹里的**全部内容**拖进去（包括 `Sources`、`Resources`、`project.yml`、`.github` 等），点 Commit changes。
   - ⚠️ 如果拖拽后列表里看不到 `.github/workflows/build.yml`（部分系统会跳过隐藏文件夹），手动补建：仓库页 Add file → Create new file，文件名输入 `.github/workflows/build.yml`，把本地同名文件的内容粘贴进去，Commit。
3. 上传完成后点仓库顶部 **Actions** 标签，会看到 "Build Unsigned IPA" 正在运行（黄色圆圈）。等它变成绿色对勾，一般几分钟。
4. 点进这次运行记录，页面底部 **Artifacts** 区域下载 `PurePomodoro-unsigned-ipa`，解压得到 `PurePomodoro-unsigned.ipa`。

> 这是**未签名** ipa，不能直接安装，需要下一步用你自己的 Apple ID 签名。
> 以后改了代码重新上传，会自动重新构建，重复第 4 步下载新包即可。

## 第二步：Sideloadly 签名并安装到 iPhone

1. Windows 安装 Sideloadly 和 iTunes（官网版，非微软商店版兼容性更好）。
2. 数据线连接 iPhone，解锁手机，弹窗点"信任此电脑"。
3. 打开 Sideloadly：
   - iDevice 选你的 iPhone
   - Apple ID 填你的账号邮箱
   - 把 `PurePomodoro-unsigned.ipa` 拖进窗口
4. 点 **Start**，输入 Apple ID 密码。开了双重认证的话，手机会弹六位验证码，**直接接在密码后面输入**（如 `密码123456`，中间无空格）。
5. 等到显示 Done，手机桌面出现"纯粹番茄钟"图标。
6. iPhone 上完成两件事：
   - **开发者模式**（iOS 16+）：设置 → 隐私与安全性 → 开发者模式 → 打开 → 重启。（这个开关只在第一次成功装上自签 App 后才出现，装之前找不到是正常的。）
   - **信任证书**：设置 → 通用 → VPN与设备管理 → 找到你的 Apple ID 开发者证书 → 信任。
7. 打开 App，点"开始专注"，允许通知，enjoy。

## 免费 Apple ID 的三条硬限制

- **7 天有效期**：到期 App 打不开。用同一个 ipa、同一个 Apple ID 在 Sideloadly 重签一次即可，数据不丢，有效期重新算 7 天。Sideloadly 支持同一 Wi-Fi 下自动续签（首次 USB 配对后，在 iTunes 里开启"通过 Wi-Fi 与此设备同步"）。
- **同设备最多 3 个自签 App**：超了要先卸载别的自签应用。
- **7 天内最多注册 10 个 App ID**：一般人碰不到。

想一年免续签：付费 Apple Developer 账号（$99/年），签名有效期 1 年。

## 常见问题

- **Actions 没触发**：确认 `.github/workflows/build.yml` 在仓库里且路径一字不差；也可在 Actions 页选该 workflow 点 Run workflow 手动触发。
- **构建失败**：点进失败记录看红色步骤的日志；重跑一次（Re-run jobs）常能解决偶发的环境问题。
- **Sideloadly 识别不到 iPhone**：装好官网版 iTunes 并确认它能认出手机；换根数据线；重插。
- **登录报错 / 闪退**：把 Advanced Options 里的 Anisette authentication 改成 Remote 试试。
- **App 点开闪退（7 天后）**：签名到期了，重签即可，不要卸载。

## 工程结构

```
纯粹番茄钟/
├── project.yml                  # XcodeGen 工程配置（改 Bundle ID、版本号在这里）
├── Sources/
│   ├── PomodoroApp.swift        # App 入口
│   ├── TimerModel.swift         # 计时状态机 + 本地通知
│   └── ContentView.swift        # 唯一界面
├── Resources/Assets.xcassets/   # App 图标
├── .github/workflows/build.yml  # 云端编译流水线
└── docs/设计方案.md              # 设计文档
```

想改时长（比如 50/10）：编辑 `Sources/TimerModel.swift` 里 `Phase.duration` 的两个数字，重新上传即可。

---

内容由 AI 生成
