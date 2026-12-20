# 安小信·玻璃版（CampusGlass）

归若自制的原生 iOS 液态玻璃校园客户端，SwiftUI + iOS 26 原生 Tab / glassEffect，
最低 iOS 26.0，Bundle ID `com.guiruo.campusglass`，显示名「安小信·玻璃版」。

**非官方原型**：与安徽信息工程学院及官方「安小信」无关，不修改官方安装包，
不逆向、不模拟官方私有 API，不抓包绕过登录，App 不收集、不保存账号密码。

## 功能清单：本地真功能 vs 官方网页入口

### 本地真功能（数据只存在本机 UserDefaults）

| 功能 | 说明 |
|---|---|
| 首页 | 问候、今日课程（按星期自动）、快捷入口、课程备忘、待办倒计时 |
| 课表 | 预填 2026-12-21 至 12-27 真实课表，可增删改，本地持久化 |
| 待办/考试 | 预填期末 5 场考试与晚会彩排，可增删勾选，倒计时实时计算 |
| 智慧运动 | CoreLocation GPS 跑步：开始/暂停/结束、距离、时长、配速、历史记录、学期目标可设置。**本地记录，不上传官方成绩，不能替代官方打卡** |
| 考试成绩 | 录入课程成绩，自动算平均分与 4.0 制绩点（本地估算） |
| 素质学分 | 录入活动学分，自动累计 |
| 一卡通账本 | 记录充值/消费，自动算余额 |
| 搜索 | 服务条目与资讯标题真过滤 |
| 我的 | 个人信息可编辑保存；早读/晚自习提醒走本地通知（申请权限后调度，关开关即取消）；跑步目标可调 |

### 官方网页入口（内置 WKWebView，登录由本人在官方页面完成）

服务页「官方入口」组，入口经学校官网首页核实（2026-12-20），https 优先：

- 信息门户 https://in.aiit.edu.cn
- 教务系统 https://teach.aiit.edu.cn/sso/uaaclogin（官方课表/成绩查询走这里；
  实测 http/https 均返回 403，疑似 WAF 或限校园网，加载失败时界面会提示改从信息门户进入）
- 学生工作 https://students.aiit.edu.cn
- 图书系统 https://lib.aiit.edu.cn
- 校园缴费 http://xsjf.aiit.edu.cn:8081/CasLogin.aspx
- 邮件系统 http://mail.aiit.edu.cn
- 校长信箱 http://xzxx.aiit.edu.cn:8080/dist/#/homePage/index?siteSource=XXGW
- 教务处 https://dean.aiit.edu.cn
- 就业网 http://aiit.ahbys.com

内置浏览器带前进/后退/刷新/在 Safari 打开。因部分官方站为 http 明文，
Info.plist 为 `aiit.edu.cn` 与 `ahbys.com`（含子域）加了 ATS 例外。

### 资讯

联网抓取学校官网公开新闻列表（学校要闻 node/388、学校动态 node/389、
通知公告 node/391、学术信息 node/392），解析 `/info/<id>` 文章链接，
点开用内置浏览器看原文；抓取失败回退内置示例并显示离线提示。

## 诚实说明：做不到的部分

官方账号数据（官方成绩、考勤打卡、智慧运动成绩上传、一卡通真实余额等）
没有公开接口，第三方客户端无法直连。本应用的对应功能是本地账本/本地记录，
需要官方数据时请走上面的官方网页入口，或继续使用官方「安小信」。

## 编译路线（本机 Linux 无 Xcode，未在此编译）

工程结构与已验证的 PhotoMeta 工程一致，`.github/workflows/build-ipa.yml`
会在 GitHub Actions（macos-latest，最新 Xcode）编译未签名 IPA 并发布到 Release：

1. 在 GitHub 新建公开仓库（例如 `Guiruo/CampusGlass`）。
2. 把本目录全部文件推到仓库 `main` 分支（注意 `.github/workflows/build-ipa.yml` 不要漏）。
3. Actions 自动运行，或在 Actions 页手动 Run workflow。
4. 在仓库 Releases 下载 `CampusGlass-unsigned.ipa`。
5. 导入 LiveContainer 当客人 App（不占签名名额），或用 SideStore 签名安装。

图标由 `tools/make_icon.py`（PIL）生成，改图标后重跑该脚本即可。
