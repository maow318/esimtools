# esimtools

一款原生 macOS 应用,用于 Giffgaff eSIM 自助换卡。登录你的 Giffgaff 账户后,一键完成「预订 eSIM → 交换 SIM → 查询可下载 eSIM → 获取下载令牌」的完整流程,最终生成 eSIM 二维码,用 iPhone 相机扫码即可安装。

## 下载

前往 [Releases](https://github.com/maow318/esimtools/releases) 页面下载最新的 `esimtools.dmg`,打开后将 App 拖入「应用程序」文件夹。

> 首次打开如提示「无法验证开发者」,请在 **系统设置 → 隐私与安全性** 中点击「仍要打开」。

## 功能

- **OAuth 登录** — 通过 Giffgaff 官方 OAuth(PKCE)流程登录,凭据仅保存在本机
- **MFA 验证** — 支持短信 / 邮箱两种渠道接收验证码
- **换卡流水线** — 分步执行并实时显示每一步状态:预订 eSIM → 交换 SIM → 查询可下载 eSIM → 获取下载令牌
- **二维码安装** — 自动生成 LPA 激活二维码,同时提供 SM-DP+ 地址和激活码供手动录入
- **会员信息面板** — 显示账户昵称、手机号、SIM 状态等信息
- **服务窗口提示** — Giffgaff 换卡服务仅在英国时间 04:30–21:30 开放,应用会显示当前是否在服务窗口内

## 使用步骤

1. 打开应用,使用 Giffgaff 账户登录
2. 选择短信或邮箱接收验证码并完成验证
3. 点击开始换卡,等待流水线四个步骤依次完成
4. 用 iPhone **设置 → 蜂窝网络 → 添加 eSIM** 扫描生成的二维码(或手动输入 SM-DP+ 地址和激活码)

## 系统要求

- macOS 15.0 及以上
- 一个有效的 Giffgaff 账户

## 从源码构建

```bash
git clone https://github.com/maow318/esimtools.git
cd esimtools/esimtools
cp GGConstants.example.swift GGConstants.swift
cp GiffgaffClient.example.swift GiffgaffClient.swift
cp SwapService.example.swift SwapService.swift
open ../esimtools.xcodeproj
```

出于隐私考虑,凭据与核心自动化逻辑未随仓库发布。请将上述三个 `*.example.swift`
复制为对应的正式文件,并填入你自己的 `clientId` / `clientSecret` 以及网关交互实现,
再用 Xcode ⌘R 运行。这三个正式文件已在 `.gitignore` 中忽略,不会被提交,无第三方依赖。

## 注意事项

- 换卡会**立即停用当前 SIM 卡**,请确认后再操作
- 请在英国时间 04:30–21:30 的服务窗口内操作,窗口外请求会失败
- 本项目为个人工具,与 Giffgaff 官方无关,使用风险自负

## 技术栈

SwiftUI · Combine · Giffgaff GraphQL API · OAuth 2.0 (PKCE)

## 交流群

有问题或建议,欢迎加入 Telegram 群:[t.me/esimtools](https://t.me/+BMNiJDL-Qjc5MDg1)
