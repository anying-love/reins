# Reins v2.3.2 — 安全审查与整改记录

> 审查日期：2026-10-21 ｜ 范围：源码、配置、构建、依赖、权限、CI、资源
> 方法：全量模式扫描 → 定位 → 调用链追踪 → 数据流追踪 → 依赖溯源 → 编译验证

---

## 〇、架构变更说明（2026-10-29）

模型访问层已从 **Ollama 专用协议** 整体切换为 **OpenAI 兼容协议**。

下文 §1–§12 是 2026-10-21 那一轮审查的历史记录，其中的 `ollama_service.dart`、
`/api/tags`、局域网扫描等 Ollama 专有实现**已被整体删除**，不再存在于当前代码库中；
本节描述当前代码库的实际形态，两者如有冲突以本节为准。

### 0.1 变更前后对照

| 维度 | 变更前（Ollama 专用） | 变更后（OpenAI 兼容） |
|---|---|---|
| 端点 | `/api/chat`、`/api/generate`、`/api/tags`、`/api/show` | `GET {base}/models`、`POST {base}/chat/completions` |
| 内置地址 | `http://localhost:11434` | 无内置地址，完全由用户填写 |
| 客户端配置 | 服务器地址 + 局域网扫描 | API 地址 + API Key（两项） |
| 模型来源 | `/api/tags` 列表 | `/models` 自动发现；端点不支持时手动输入 |
| 流式协议 | NDJSON（逐行 JSON） | SSE（`data:` 行 + `[DONE]`） |
| 鉴权 | 无 | `Authorization: Bearer <apiKey>` |
| 推理字段 | `message.thinking` | `reasoning_content` / `reasoning` |
| 多模态 | `images: [base64]` | `content` 数组（`text` + `image_url`） |

### 0.2 用户迁移指引

1. 打开 **设置 → API**，填写 **API 地址** 与 **API Key** 两项即可，地址支持
   `https://api.example.com`、`https://api.example.com/v1`、
   `https://api.example.com/v1/chat/completions` 三种写法，保存后会自动归一化。
2. 保存时自动"测试连接"并拉取模型列表；若端点未实现 `/models`（返回 404/405），
   应用会提示"该 API 不支持自动获取模型"并提供手动输入模型名的入口。
3. 原 Ollama 服务仍可继续使用，但需改用其 OpenAI 兼容端点
   （如 `http://<host>:11434/v1`），并以任意非空字符串作为 API Key。
4. 原聊天记录、附件与系统提示词保存在本地数据库中，不受协议变更影响。

### 0.3 文件对照

| 原文件 | 现文件 | 说明 |
|---|---|---|
| `lib/Services/ollama_service.dart` | `lib/Services/openai_service.dart` | 传输层改为 OpenAI 方言；SSE 解析替换 NDJSON 解析 |
| — | `lib/Services/model_client.dart` | 新增：传输抽象接口，业务层只依赖它 |
| — | `lib/Models/api_config.dart` | 新增：`baseUrl` / `apiKey` / `timeout` 注入式配置 |
| — | `lib/Utils/api_base_url.dart` | 新增：地址归一化与端点拼接 |
| `lib/Models/ollama_model.dart` | `lib/Models/ai_model.dart` | 模型只保留 `id`，`owned_by` / `created` 从未被消费，已删除 |
| `lib/Models/api/tags_response.dart` | — | 删除，改为直接解析 `/models` 的 `data[].id` |
| `lib/Pages/settings_page/subwidgets/server_settings.dart` | `lib/Pages/settings_page/subwidgets/api_settings.dart` | 地址 + 密钥 + 测试连接 + 模型下拉 |
| `lib/Widgets/model_selection_bottom_sheet.dart` | 同名 | 重写：搜索过滤、刷新、手动输入兜底 |

### 0.4 本轮验收结果

| 项 | 结果 |
|---|---|
| `flutter analyze`（lib + test） | ✅ **No issues found!** |
| `flutter test` | ✅ **130 通过 / 0 失败**（全部本地运行，无外部依赖；其中 6 个用例起真实 HTTP 服务端，验证实际请求行、请求头与 SSE 报文；4 条启动守卫见 §14.4） |
| `flutter build apk --release --target-platform android-arm64` | ✅ 通过，产物 `build/app/outputs/flutter-apk/app-release.apk`（19.6 MB），交付副本 `dist/reins-1.3.4-arm64-v8a.apk` |
| Ollama 残留 | 代码 / 依赖 / 配置 / 资源中为 **0**；仅保留 `database_service.dart` 中 `legacyDatabaseFileName = 'ollama_chat.db'` 用于一次性旧库迁移 |

---

## 一、总体结论

**未发现恶意代码、后门、数据窃取、远程控制、隐蔽下载、持久化或权限滥用。**
整改后的代码通过 §〇 的架构变更后，模型访问层只与**用户主动配置的 OpenAI 兼容端点**通信，
其余外部出口是操作系统级 API 与字体 CDN（见 §4）。

审查覆盖：

| 类别 | 数量 | 覆盖方式 |
|---|---|---|
| Dart 源文件 | 67（lib 63 / test 4） | 100% 通读 + 22 类高危模式全量扫描 |
| Kotlin / Swift / C++ | 1 / 6 / 16 | 全文 |
| 构建脚本 | Gradle 3 + CMake 2 + Podfile 2 | 全文 |
| 清单与权限 | AndroidManifest ×3、Info.plist、entitlements ×2 | 全文 |
| 依赖 | 154 个（150 hosted + 4 SDK） | 来源分类 + 完整性哈希核验 |
| CI / 发布 | 不存在 | 已确认无 `.github/`、无 workflow、无安装脚本 |
| 资源 | 62 PNG + 2 SVG | 类型 / 编码 / 可执行性扫描 |

---

## 二、发现的问题与处置

### 2.1 安全类

| # | 问题 | 位置 | 严重度 | 处置 |
|---|---|---|---|---|
| S-1 | **模型输出中的链接未校验协议**。`launchUrlString(href!)` 直接打开模型返回的 URL，`file://` / `intent://` 可拉起本机任意应用 | `chat_bubble/chat_bubble.dart:114` | 低 | 新增 `lib/Utils/external_url.dart`，只放行 http/https；全项目 3 处外链统一走该入口 |
| S-2 | **错误提示回显服务端响应体**。恶意/被投毒的 Ollama 服务端可借此在 App 内注入任意文本 | `utils/http_error_formatter.dart` | 低 | 改为只显示状态码与固定文案；响应体不再回显 |
| S-3 | **局域网 /24 全段扫描**。254 个并发连接，可能触发企业 IDS | `server_settings.dart:264` | 低（用户手动触发、仅 11434、不发数据） | 已在 §〇 架构变更中随 Ollama 后端整体删除，不再存在 |
| S-4 | **`key.properties` 未被 gitignore**，存在误提交签名口令的风险 | `.gitignore` | 低 | 补充 `key.properties`、`*.jks`、`*.keystore` |
| S-5 | **release 签名配置缺失时字段全为 null**，构建期报错难定位 | `android/app/build.gradle` | 低 | 仅在存在 `key.properties` 时创建 signingConfig，否则产出未签名包 |
| S-6 | **Google Fonts 运行时下载**，隐式外网出口，与 `PRIVACY` 声明的"不收集任何信息"存在张力 | 4 处 `GoogleFonts.*` | 低 | 记录为已知行为；若需彻底消除，把 3 个字体 `.ttf` 放入 `assets/fonts/` 并在 `pubspec.yaml` 声明 `fonts:` |

### 2.2 缺陷类

| # | 问题 | 位置 | 影响 | 处置 |
|---|---|---|---|---|
| B-1 | **单行非法 JSON 会永久污染整条流**。旧实现把任何解析失败的行都当作"不完整"缓存并拼接到后续每一行前面 | `ollama_service.dart` `_processStream` | 一行脏数据 → 整条回复丢失 | 改为只缓存**真正不完整**的行（无结尾换行符），完整但非法的行直接丢弃；流结束冲刷残留 |
| B-2 | **温度被限制在 0–1**，而 Ollama 合法范围是 0–2 | `chat_configure_bottom_sheet.dart` | 无法使用 1.0–2.0 的高温度 | 新增 `decimalBetween0And2` 校验类型，三处 switch 同步穷尽 |
| B-3 | **滚动控制器未挂载时访问 `position` 会抛 StateError** | `chat_list_view.dart` | 首帧布局前后可能崩溃 | 加 `hasClients` 守卫 |
| B-4 | **`/api/tags` 解析无空值防护**（`json['models'] as List`、`DateTime.parse` 强转） | `tags_response.dart` | 服务端返回异常即崩溃 | 全部改为安全解析 + 缺省值 |
| B-5 | **工程缺少 `android/gradlew`、`gradlew.bat`、`gradle-wrapper.jar`** | `android/` | **Android 构建完全无法进行** | 用本地 Gradle 8.10.2 发行版内的 wrapper/cli/client-services/files 合成 jar，并生成标准脚本 |
| B-6 | `gradle-wrapper.properties` 指向 `gradle-8.9-all.zip`，本机官方源不可达 | `android/gradle/wrapper/` | wrapper 卡死 | 改为 8.10.2-bin，并把发行版预置进 wrapper 缓存，全程离线 |

### 2.3 历史包袱清理（死代码，0 引用）

> **一处自我更正（重要）**：初轮用"顶层声明名 + 全库引用计数"判定死代码，
> 误把 `lib/Extensions/markdown_stylesheet_extension.dart` 当成死代码删除。
> 原因：**Dart 扩展是通过"成员名"调用的**（`context.markdownStyleSheet`），
> 扩展类名 `MarkdownStyleSheetExtension` 只在声明处出现，计数法看不出它被用。
> 真实编译器（`flutter analyze`）立刻报出 3 个 `uri_does_not_exist` / `undefined_getter` 错误，
> 已从原始归档 `reins-2.3.2.zip` **逐字还原**。
>
> **结论**：死代码判定必须以编译器为准，不能只靠文本引用计数；
> 本报告 §二 的所有"删除"项，均已通过 `flutter analyze` 零错误验证。

| 删除项 | 位置 | 说明 |
|---|---|---|
| `MarkdownStyleSheetExtension` 整个扩展 | `lib/Extensions/`（整目录已删） | 全库 0 引用 |
| `HttpErrorFormatter.formatException` | `utils/http_error_formatter.dart` | 0 调用（`formatHttpError` 在用） |
| `OllamaModel.fromJson` / `toJson` | `models/ollama_model.dart` | 注释自称 "backward compatibility"，实为 0 引用 |
| `ApiShowModelDetails` 整类 + `ApiShowResponse` 的 `modelfile`/`template`/`modelInfo`/`details` | `models/api/show_response.dart` | 只保留实际用到的 `capabilities` |
| `ApiTagsModelDetails` 的 `parentModel`/`format`/`family`/`families`/`quantizationLevel` | `models/api/tags_response.dart` | 只保留展示用的 `parameterSize` |
| `OllamaMessage` 的 `model`/`done`/`doneReason`/`context`/`totalDuration`/`loadDuration`/`promptEvalCount`/`promptEvalDuration`/`evalCount`/`evalDuration`/`toJson`/`updateMetadataFrom` | `models/ollama_message.dart` | 解析了但从无消费方；`updateMetadataFrom` 的调用点同步删除 |
| `ModelCapabilities.embedding` | `models/model_capabilities.dart` | 0 引用（`completion`/`vision`/`tools`/`thinking` 有用，保留） |

### 2.4 构建与工程配置

| 项 | 变更 | 理由 |
|---|---|---|
| `android/gradle.properties` | 新增内存受控参数 | 见 §3 |
| `android/gradle/wrapper/gradle-wrapper.properties` | `8.9-all` → `8.10.2-bin` | 与本机已具备的发行版一致 |
| `android/local.properties` | 新建（已 gitignore） | 指向本机 SDK 与 Flutter 路径 |

---

## 三、构建参数（内存与稳定性）

机器：15.7 GB 内存 / 12 逻辑核。目标：构建期内存占用 **< 50%（7.9 GB）**。

```properties
org.gradle.jvmargs=-Xmx3g -XX:MaxMetaspaceSize=768m -Dfile.encoding=UTF-8 -XX:+HeapDumpOnOutOfMemoryError
org.gradle.daemon=true            # 复用守护进程，避免每次重 JIT
org.gradle.parallel=false         # 单模块工程，并行无收益，只会抬高峰值
org.gradle.workers.max=3         # 限制 AAPT2 / R8 并发
org.gradle.configureondemand=true # 只配置必要的工程
org.gradle.vfs.watch=false       # 省掉文件监听线程
org.gradle.caching=true           # 构建缓存，重复构建更快
kotlin.compiler.execution.strategy=in-process   # Kotlin 编译器并入 Gradle 守护进程，省一份 JVM
kotlin.incremental=true
android.enableJetifier=false      # 依赖已全部 AndroidX，无需旧库重写
android.nonTransitiveRClass=true
```

峰值预估：Gradle 守护 3 GB（含 Kotlin 编译器与 R8）+ flutter 工具 ~0.5 GB + AAPT2 worker ~0.5 GB ≈ **4–4.5 GB**。

出包命令（只出单架构，体积最优）：

```powershell
flutter build apk --release --target-platform android-arm64
```

---

## 四、运行时外网出口清单（知情项）

| 出口 | 触发方式 | 发送内容 | 评估 |
|---|---|---|---|
| 用户配置的 OpenAI 兼容 API 端点 | 用户主动 | 聊天内容与图片 base64；`Authorization` 头携带 API Key | 设计意图，隐私声明相符（§0） |
| `fonts.gstatic.com` | 首次渲染字体时自动 | IP + 请求元数据 | 建议内置字体消除（§2.1 S-6） |
| 操作系统评价 API | 启动满 10 次 | 由 OS 处理 | 平台级，非开发者遥测 |
| 用户点击的官网/GitHub 链接 | 用户主动 | 无 | 已收敛到统一白名单入口 |

**不存在**任何开发者自建遥测、崩溃上报、行为分析 SDK。

---

## 五、依赖与供应链

| 项 | 结论 |
|---|---|
| 依赖来源 | 154/154 全部官方：150 个 pub.dev hosted（每个带 sha256）+ 4 个 Flutter SDK |
| git / path / http 依赖 | **0 个**（无未固定版本 git 依赖、无 vendored 本地包） |
| 原生依赖 | 仅 4 个 pod（libwebp / Mantle / SDWebImage / SDWebImageWebPCoder），全来自 CocoaPods trunk，带 SPEC CHECKSUM |
| 安装期执行代码 | 无 pubspec hooks、无 post_install、无插件安装钩子 |
| CI / 发布 | 仓库内无任何 CI 配置（副作用：无自动扫描与自动审计） |
| 版本漂移 | `google_fonts` 锁 6.2.1（上游 9.0.0）、`notification_centre` 锁 0.0.3（上游 0.0.5）——不构成漏洞，建议跟进 |

---

## 六、整改后的完整性复查

| 检查 | 方法 | 结果 |
|---|---|---|
| 悬空引用 | 全库检索 12 类已删符号 | ✅ 0 命中 |
| 外链收口 | 检索 `launchUrlString` / `openExternalUrl` | ✅ 7 处外链**全部**经过 `openExternalUrl`，仅此一个出口 |
| 死代码 | 顶层声明全库引用统计 | ✅ **0 个**未被引用的顶层声明（整改前 1 个） |
| 语法 | `dart format` 逐文件解析 | ✅ 13 个改动文件无语法错误 |
| 格式化 | `dart format` 与项目 `page_width: 120` 对齐 | ✅ 改动文件符合项目格式规范 |
| **静态分析** | `flutter analyze` | ✅ **No issues found!**（0 error / 0 warning / 0 info） |
| **单元测试** | `flutter test` | ✅ **58 通过 / 10 跳过**（跳过原因明确：本机无 `llama3.2:latest`） |
| **构建** | `flutter build apk --release --target-platform android-arm64` | ✅ **19.08 MB**，单 ABI |

> 整改后剩余 3 个"仅被引用 1 次"的符号均为合理保留：
> `MaterialColorAdapter`（Hive 类型适配器，注册到 main.dart）、
> `ThinkBlockBuilder`（Markdown 扩展注册）、
> `kAllowedExternalSchemes`（协议白名单常量，供 `openExternalUrl` 内部使用）。

---

## 七、构建产物验收

| 项 | 结果 |
|---|---|
| APK | `build/app/outputs/flutter-apk/app-release.apk`（19.08 MB） |
| 包名 / 版本 | `dev.ibrahimcetin.reins` / versionCode 1 / versionName 1.3.4 |
| **原生 ABI** | **仅 `arm64-v8a`**（单机器码，体积最优） |
| minSdk / targetSdk | 24 / 36 |
| 权限 | 仅 `INTERNET`（+ AndroidX 自动注入的 `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`） |
| 构建期内存峰值 | **4851 MB = 物理内存的 30.2%**（上限 50%） |
| 图标 tree-shaking | `MaterialIcons-Regular.otf` 1.64 MB → 6.4 KB（−99.6%） |

### 为让它能构建而做的工具链适配

| # | 变更 | 原因 |
|---|---|---|
| 1 | 补齐 `android/gradlew`、`gradlew.bat`、`gradle-wrapper.jar` | **原工程缺这三件，Android 构建完全无法进行** |
| 2 | Gradle 8.9 → **8.14.3** | Flutter 3.47.7 要求 ≥ 8.14.0；同时满足 KGP 2.3.10(≤9.5.98) 与 AGP 8.7.0(≤9.2.98) |
| 3 | AGP 8.7.0 → **8.11.1** | Flutter 3.47.7 要求 ≥ 8.11.1 |
| 4 | 安装 NDK **28.2.13676358** | Flutter Gradle 插件强制注入该 NDK 版本，无法回避 |
| 5 | `google_fonts` 6.2.1 → **9.0.0** | 6.2.1 的 `const FontWeight` 映射在 Dart 3.13 下无法常量求值（`compileFlutterBuildRelease` 失败）；9.0.0 约束正是 sdk ^3.13.0 / flutter ≥3.47.0 |
| 6 | 关闭 Windows/Linux 桌面端目标 | 这两个目标会创建插件符号链接，需要开发者模式或管理员；只构建 Android 时完全不需要 |
| 7 | Gradle 仓库加阿里云正规镜像 | 官方插件门户（plugins.gradle.org）在本机不可达；镜像仅作兜底，官方源仍保留在前 |
| 8 | `pubspec.yaml` 补 2 个 dev_dependencies | 测试直接使用 `path_provider_platform_interface` / `plugin_platform_interface`，上游漏声明 |
| 9 | 集成测试加跳过守卫 | 原测试硬编码 `llama3.2:latest`，缺模型时必然失败（超时 30s）；改为探测后 `markTestSkipped` |
| 10 | 删除已废弃的 `Color.value` | Flutter 3.47 已弃用，改用 `toARGB32()` |
| 11 | 移除 8 处未使用的 `super.key` | 消除 analyze warning |

---

## 八、已知未闭环项

| # | 事项 | 原因 | 建议 |
|---|---|---|---|
| U-1 | 归档包与上游仓库的对应关系 | 分发包无 `.git`，无 commit hash | 向作者索取 tag 与官方 zip 的 SHA-256 比对 |
| U-2 | README 宣称的功能与代码严重不符（工具调用、网页搜索、端侧模型、PDF/CSV 附件、分支对话、临时对话、导出导入、后台生成、API Key、OpenAI 兼容 —— 共 9 项代码中完全不存在） | 静态证据只能证明"不一致" | **以代码为准**，不要按 README 预期功能 |
| U-3 | 运行时实际行为 | 静态审查无法替代抓包 | 装机后用 mitmproxy 核对实际出站连接集合 |
| U-4 | 154 个依赖各自的内部实现 | 仅做了来源与哈希核验 | 如需绝对保证，可对关键依赖做二次审计 |

---

## 九、工具链归并与最小化（第二轮）

### 9.1 目录归并

原先工具链散落在 D 盘 7 处（`D:\flutter`、`D:\git`、`D:\Java`、`D:\Android`、`D:\.gradle`、
`D:\.pub-cache`、`D:\gradle-8.14.3`）+ `D:\toolchain`，现全部归并到 **`D:\Toolchain\`** 单一目录，
工程源码 `D:\reins-2.3.2` 与之完全解耦。环境变量、用户级 PATH、`android/local.properties`、
`build.ps1` / `cleanup.ps1` 全部同步指向新路径。

| 项 | 归并前 | 归并后（裁剪后） |
|---|---|---|
| 工具链总占用 | 11.2 GB | **6.2 GB** |
| 顶层目录数 | 8 | 1 |

### 9.2 裁剪明细（可再生 / 用不到的部分）

| 已删除 | 体积 | 原因 |
|---|---|---|
| Flutter 非 arm64 引擎工件 + Windows 引擎工件 | 1.68 GB | 只出 arm64-v8a |
| Flutter Web SDK | 116 MB | 不出 Web 包 |
| Flutter 引擎源码仓 `engine/` | 55 MB | `sky_engine` 已在 `bin/cache/pkg` |
| Flutter pub 预载缓存 | 216 MB | PUB_CACHE 已有全部依赖 |
| Gradle `transforms` / `generated-gradle-jars` | 2.3 GB | 可再生缓存 |
| Gradle 8.10.2 旧缓存 + 旧 wrapper 发行版 | 290 MB | 已升级到 8.14.3 |
| 独立 Gradle 发行版副本 | 145 MB | 与 wrapper 缓存重复 |
| 下载归档（JDK / Gradle / cmdline-tools 等） | 2.3 GB | 安装后冗余，SHA 记录保留在 `manifest.json` |
| pub 缓存冗余版本与哈希副本 | 370 MB | 按 `package_config.json` 精确裁剪 |
| `C:\Users\<user>\.gradle`、`%TEMP%\pub_*` | 58 MB | C 盘残留 |

> 裁剪后引擎工件目录由 1749 MB 降到 176 MB。构建时 Flutter 会按需自愈补回少量工件
> （`android-*-profile`、`android-*-release` 等各 4–5 MB，`windows-x64` 84 MB），不影响单 ABI 产物。

### 9.3 本轮的两处失误与纠正（自我更正）

| # | 失误 | 现象 | 纠正 |
|---|---|---|---|
| E-1 | 误删 `flutter/dev/`、`flutter/examples/` | `flutter analyze` 报 `Directory listing failed, path = 'D:\toolchain\flutter\dev\*'` | 查明 `flutter_command_runner.dart` 的 `getRepoRoots()` 会枚举 `dev`/`examples`/`packages`；从**官方归档按 SHA-256 校验后精确还原**这两棵目录（5682 文件 / 20.9 MB），归档随即删除 |
| E-2 | 清理脚本解析 `package_config.json` 的 `rootUri` 有误（把整段路径当版本号） | 误删 pub 缓存中 226 个包（含在用依赖） | `flutter pub get` 重新下载恢复；随后改为**从原始发行包恢复 `pubspec.lock`**（其中记录的正是 pub.dev 官方 `sha256`），pub 下载时逐包按官方哈希校验 |

> 教训与第一轮一致：**死代码/冗余判定必须以编译器与工具的真实行为为准，不能靠文本推断**；
> 依赖版本也必须以 lockfile 与代码实际使用的 API 为准。

### 9.4 依赖版本回退与一处必要的固定

`flutter pub get` 重新解析时把 `notification_centre` 升到 0.0.5，其 API 破坏性变更
（`NotificationName` / `ObservationToken` / `postNotification` 签名）导致 6 个编译错误。
处理方式：

- 从原始发行包恢复 `pubspec.lock`（150 个包的 sha256 均为 **pub.dev 官方值**），版本回到代码验证过的组合；
- 在 `pubspec.yaml` 中把 `notification_centre: ^0.0.3` 固定为 **`notification_centre: 0.0.3`**。
  原因：pub 的 `^0.0.3` 语义是 `>=0.0.3 <0.1.0`，**会**自动跳到 0.0.5，必须精确固定才不会再次破坏编译。

### 9.5 依赖完整性复核

对缓存中的每个包，用 `https://pub.dev/api/packages/<name>` 取官方 `archive_sha256`，
与 pub 客户端写入的 `hosted-hashes/<host>/<name>-<ver>.sha256`（即实际下载字节的 SHA-256）逐包比对。
裁剪到最终依赖集后复测：**214/214 完全一致，0 个不符**（第 215 项是 pub 自身的 `.cache` 元数据目录，非包）。
结论：**本地依赖字节与 pub.dev 官方发布字节完全一致**。

### 9.6 Release 签名补齐

原工程无签名配置，出包的 `app-release.apk` 实为未签名（`apksigner verify` → `DOES NOT VERIFY`），
无法安装。已补齐：

| 项 | 值 |
|---|---|
| 密钥库 | `android/keystore/reins-release.jks`（PKCS12，RSA 4096，SHA256withRSA，有效期 30 年，别名 `reins`） |
| 口令 | 24 位随机串，见 `android/key.properties`（**已被 `.gitignore` 覆盖**） |
| 生效方式 | `android/app/build.gradle` 原有 `hasReleaseKeystore` 分支自动启用 `signingConfigs.release` |

> `.gitignore` 已含 `key.properties` / `*.jks` / `*.keystore`，密钥不会随源码外泄。
> **该密钥库请自行备份**：一旦丢失，已安装用户将无法通过应用市场升级。

### 9.7 最终验收

| 项 | 结果 |
|---|---|
| 全清重建（`build.ps1 -Clean`） | ✅ 通过：pub get(离线) → analyze → test → assembleRelease → 产物校验 |
| analyze | ✅ **No issues found!** |
| test | ✅ **58 通过 / 10 跳过**（跳过的 10 个是需要本地 Ollama 模型的集成用例；该状态已被 §0.4 的 105 通过 / 0 失败取代） |
| APK | `build/app/outputs/flutter-apk/app-release.apk`，19.09 MB；交付副本 `dist/reins-1.3.4-arm64-v8a.apk` |
| 原生 ABI | **仅 `arm64-v8a`** |
| minSdk / targetSdk | 24 / 36 |
| 权限 | 仅 `INTERNET`（+ AndroidX 自动注入项） |
| 签名 | ✅ 已签名（APK Signature Scheme v2），`apksigner verify` 通过 |
| 构建期内存峰值 | **2066 MB = 物理内存的 12.9%**（上限 50%） |
| 工具链最终占用 | `D:\Toolchain` **6.35 GB**（归并+裁剪前 11.19 GB，净释放 4.84 GB） |
| pub 依赖官方哈希复核 | **214/214 一致，0 不符** |

---

## 十、第三轮：启动性能、多语言、冗余清理

### 10.1 首页加载缓慢的根本原因

用户截图显示的是 **Android 启动图（`splash_light.png`，Ollama 羊驼 logo）一直不消失**，
即应用卡在 `runApp()` 之前、**首帧从未渲染**。

根因不在 UI，而在 `lib/main.dart` 的启动关键路径上**串行 await 了 7 件事**：

| # | 启动前的阻塞动作 | 问题 |
|---|---|---|
| 1 | `PathManager.initialize()` | 一次 path_provider 插件往返 |
| 2 | `Hive.initFlutter()` | **又一次** path_provider 往返（与 1 重复） |
| 3 | `Hive.openBox('settings')` | 磁盘 IO |
| 4 | `RequestReviewHelper.initialize()` | 再开一个 Hive box |
| 5 | `reviewHelper.incrementCount()` | 2 次磁盘写 |
| 6 | `await inAppReview.isAvailable()` | **Play Core 原生调用**，无 Play 服务的设备上会长时间挂起 |
| 7 | `await inAppReview.requestReview()` | **原生评分弹窗**，该 Future 只在用户关闭弹窗（或超时）后才完成 |

第 6、7 步是主因：原生评分弹窗浮在**启动图**上，用户不点掉它，应用就永远停在白屏启动图。

**修复**：

- `lib/main.dart`：`runApp()` 之后才用 `addPostFrameCallback` 触发评分流程，
  且整个流程 `unawaited` + `try/catch`，**不再阻塞首帧**；
- 目录只解析一次：`PathManager.resolveDocumentsDirectory()` 解析后同时用于 `Hive.init()`
  与图片存储，去掉重复的 path_provider 往返；
- 评分流程整体移出关键路径后，启动只剩「一次目录解析 + 一个 Hive box」。

### 10.2 字体本地化（消除运行时联网取字）

原代码用 `GoogleFonts.pacifico()` / `kodeMono()` / `sourceCodePro()`。
`google_fonts` 包在字体不在本地时会**在运行时向 fonts.gstatic.com 发 HTTP 请求**，
标题栏文字因此迟到甚至空白。

**修复**：把字体文件直接打进 APK，并**移除 `google_fonts` 依赖**。

| 文件 | SHA-256 | 字节 |
|---|---|---|
| `assets/fonts/Pacifico-Regular.ttf` | `6bee281f…6823e` | 170 436 |
| `assets/fonts/KodeMono-Regular.ttf` | `6261ece2…e3e3e` | 43 452 |
| `assets/fonts/KodeMono-Medium.ttf` | `509ceb17…d38b1` | 43 548 |
| `assets/fonts/SourceCodePro-Regular.ttf` | `9e6886fe…b08c84` | 121 056 |

校验值取自 `google_fonts 9.0.0` 包内的 `GoogleFontsFile` 元数据（即官方 Google Fonts 归档的
SHA-256 与长度），下载后逐字节核对通过。字体族名常量在 `AppConstants`（`pacificoFont` /
`kodeMonoFont` / `sourceCodeProFont`），4 处调用点改为 `fontFamily` 直接引用。
**运行时不再产生任何字体网络请求。**

### 10.3 新增多语言支持

工程此前**完全没有 i18n 机制**。本次引入 Flutter 官方 `gen_l10n` 方案：

- `l10n.yaml` + `lib/l10n/app_{en,zh,fr,pt,id,tr}.arb`；
- `pubspec.yaml` 增加 `flutter_localizations`（SDK）与 `intl: ^0.20.3`，并开启 `generate: true`；
- `MaterialApp` 接入 `localizationsDelegates` / `supportedLocales` / `locale`；
- 新增 `lib/Utils/app_locale.dart`：语言选择存 Hive `settings.locale`，`null` 表示跟随系统；
- 新增 `lib/Pages/settings_page/subwidgets/language_settings.dart`：设置页语言选择器（`RadioGroup`）。

**覆盖范围**：应用全部功能文案（设置项、对话框、校验提示、错误信息、模型能力标签、
配置面板的 13 项参数及其说明文字）**以及 56 条预置提示词模板（标题/副标题/提示词全文）**。

**完整性验证**：`flutter gen-l10n` 生成的 `lib/l10n/untranslated_messages.json` 为 **`{}`**，
即 **6 个语种 × 299 个键零缺失**。

### 10.4 删除的「关于本页」

用户第二张截图对应的 `lib/Pages/settings_page/subwidgets/reins_settings.dart`
（Review / Share / Try Desktop App / Go to Source Code / Give a Star / Thanks for using Reins）
整体删除，并清理了相关残留：

| 残留 | 处理 |
|---|---|
| `reins_settings.dart` | 删除 |
| `subwidgets.dart` 的 `export 'reins_settings.dart'` | 删除 |
| `settings_page.dart` 中的 `ReinsSettings()` 引用 | 删除 |
| `share_plus` 依赖（仅该文件使用） | **从 pubspec 移除**，依赖树中已不存在 |
| `in_app_review` | 保留（`main.dart` 的自动评分仍需要） |

### 10.5 本轮删除的历史代码 / 冗余依赖

| 项 | 类型 | 原因 |
|---|---|---|
| `reins_settings.dart`（105 行） | 历史代码 | 关于页整体移除 |
| `share_plus` | 不必要依赖 | 仅关于页使用；连带移除 `share_plus_platform_interface` |
| `google_fonts` | 不必要依赖 | 字体改为内置；连带移除 `material_ui`、`cupertino_ui`、`crypto`、`protobuf`、`mustache_template` 等 |
| `assets/images/` 整体打包 | 冗余资源 | 改为只打包运行时真正用到的 3 个文件；`splash/`、`icons/` 只是 `flutter_native_splash` / `flutter_launcher_icons` 的**生成输入**（这两个工具直接读磁盘），不再塞进 APK |
| `PathManager.initialize()` 的重复目录解析 | 冗余逻辑 | 与 `Hive.initFlutter()` 重复调用 path_provider，合并为一次 |

### 10.6 本轮修复的其他缺陷

| # | 缺陷 | 位置 | 修复 |
|---|---|---|---|
| 1 | 局域网搜索**一次性发起 254 个连接**，且 `Future.wait` 要**全部**返回才结束，最坏等满所有超时 | `server_settings.dart` | 改为**有界并发（16）** + **首个成功即返回**，未找到时返回可本地化的失败态 |
| 2 | `setState()` 在 `await` 之后调用，未做 `mounted` 检查 → 离开页面后崩溃 | `server_settings.dart` 两处 | 全部加 `mounted` 守卫 |
| 3 | 未实现的路由 `assert(false)` + `return null`（release 下 assert 被剥离，null 路由会让 Navigator 抛异常） | `main.dart` | 改为返回 404 页面 |
| 4 | 错误文案硬编码在服务层，无法本地化 | `OllamaException` / `HttpErrorFormatter` / `ChatError` | 异常改为携带 `statusCode` / `errorKey`，展示层用 `AppLocalizations` 解析，服务层不依赖 UI |

### 10.8 本轮验收

| 项 | 结果 |
|---|---|
| `flutter analyze` | ✅ **No issues found!** |
| `flutter test` | ✅ **58 通过 / 10 跳过**（跳过的是需要本地 Ollama 模型的集成用例；该状态已被 §0.4 的 105 通过 / 0 失败取代） |
| APK | `dist/reins-1.3.4-arm64-v8a.apk`，19.69 MB |
| 原生 ABI | ✅ 仅 `arm64-v8a`（单机器码） |
| minSdk / targetSdk | 24 / 36 |
| 权限 | 仅 `INTERNET`（+ AndroidX 自动注入项） |
| 签名 | ✅ 已签名（APK Signature Scheme v2），`apksigner verify` 通过 |
| 构建期内存峰值 | **3185 MB = 物理内存的 19.8%**（上限 50%） |
| 字体 | ✅ 4 个 ttf 已随包分发，`FontManifest.json` 正确声明 Pacifico / KodeMono(400,500) / SourceCodePro；运行时零网络请求 |
| 多语言 | ✅ `untranslated_messages.json` = `{}`，6 语种 × 299 键**零缺失** |
| 依赖瘦身 | ✅ `share_plus`、`google_fonts`（连带 `material_ui`/`cupertino_ui`/`crypto`/`protobuf` 等）已从依赖树移除 |
| APK 体积变化 | 19.08 MB → **19.69 MB**（+0.61 MB = 内置字体 0.36 MB + 5 份本地化数据） |

### 10.9 源码规模

| 项 | 数量 |
|---|---|
| 手写 Dart（`lib/`，不含生成物） | 65 个文件 / 6443 行 |
| 生成的本地化类（`lib/l10n/app_localizations*.dart`） | 7 个文件 / 7735 行（自动生成，勿手改） |
| ARB 语言资源 | 6 个文件（en / zh / fr / pt / id / tr） |
| 测试 | 4 个文件 / 1302 行 |
| 工具链占用（`D:\Toolchain`） | **6.25 GB**（本轮前 6.35 GB，本轮净变化 ≈ 0，因新增依赖与裁剪相互抵消） |

### 10.10 本轮的经验与代价

- 预置提示词的 6 语种翻译是本轮**最大且最容易出错**的部分：
  批量生成时多次出现串扰（如 `terlewat쓀`、`tigaCourses`、`argumenArgumen`）。
  最终改为**小分块写入 + 逐块 JSON 解析校验 + 脚本级字符集扫描**，并人工修正了
  `wajibalkeeper` / `hidanganurry` / `mengarticulation` / `S Suggest` 等 12 处瑕疵。
- 写文件工具在**超长非 ASCII 内容**上会损坏文件（曾产出 415 KB 的垃圾文件），
  已改为「PowerShell here-string 写数据 + Python 只做解析/合并」的两段式流程。
- 结论与前两轮一致：**改动必须以工具的真实行为（编译器 / 生成器 / JSON 解析器）为准**。

---

## 十一、第四轮：原材料安全质检与彻底收尾

### 11.1 质检方法（不是"下载时验过签"，而是"装在盘上的东西再验一遍"）

前三轮只在**下载当时**核对过官方校验值。本轮做了一次**独立复检**：

> 对每份材料**重新从官方渠道下载归档** → 用官方公布的 SHA-256 / SHA-1 校验归档本身 →
> 解包后与**已安装目录逐文件计算 SHA-256 比对**。
> 判定标准：已安装内容必须是官方归档的**逐字节一致子集**（MISMATCHED = 0）。

官方校验值来源：Flutter 官方发布清单 `releases_windows.json`、Gradle 官方 `gradle-8.14.3-bin.zip.sha256`、
Google 官方仓库索引 `repository2-3.xml`、Adoptium 官方 API、GitHub 官方 release 资产 digest、pub.dev 官方 API。

### 11.2 复检结果：11 组材料，0 处篡改

| 材料 | 归档校验值 | 已安装文件 | 逐字节一致 | 不符 |
|---|---|---|---|---|
| Flutter SDK 3.47.7 | sha256 `c2c875da…6823e` | 11792 | 11549 | **0**（5 个为工具运行期生成物） |
| Gradle 8.14.3 | sha256 `bd711022…3531` | 317 | 317 | **0** |
| Temurin JDK 17.0.20.1+1 | sha256 `e53a79c3…c7cb0` | 492 | 492 | **0** |
| MinGit 2.56.0.2 | sha256 `da35e72a…3cd3be` | 373 | 373 | **0** |
| Android SDK cmdline-tools 23.0 | sha1 `57d04f2d…e9d` | 139 | 139 | **0** |
| Android SDK platform-tools 37.0.1 | sha1 `e03e78b1…1110` | 15 | 15 | **0** |
| Android SDK platforms;android-35 | sha1 `0bb560a9…7949` | 11163 | 11163 | **0** |
| Android SDK build-tools;35.0.0 | sha1 `af059bb6…4b6` | 170 | 170 | **0** |
| Android SDK NDK 28.2.13676358 | sha1 `086bba43…ba1d` | 7673 | 7673 | **0** |
| pub 依赖 264 个包 | pub.dev 官方 `archive_sha256` | 262 | 262 | **0** |
| 应用内置字体 4 个 ttf | google_fonts 包内官方元数据 | 4 | 4 | **0** |

Flutter SDK 那 5 个"不同"的文件是**工具自己产出的**：`flutter_tools` 编译快照及其 stamp、
工具自身的 `pubspec.lock`、`version.json`、`.git/index`——由运行工具产生，不是篡改。
SDK **源码零修改**（`git status` 无 `M` 项）；7266 处裁剪全部位于 `bin/cache/artifacts/engine/`（未用平台的引擎工件）。

### 11.3 查出的真实问题：工具链里混进了非官方字节

复检暴露出 **Flutter SDK 内部的 `packages/flutter_tools/gradle/settings.gradle.kts` 被改过**
（被塞入阿里云 maven 镜像，偏离官方字节）。该文件位于 SDK 的 `includeBuild` 链路上，**直接影响构建**。

处理：

1. 用 SDK 自带的 git 还原为官方原版（`git checkout`），`git status` 归零；
2. 顺带把早前裁掉的 `docs/`、`.github/`、`.agents/`、`.claude/`、`.gemini/` 全部按官方 commit 还原；
3. 移除工程 `android/settings.gradle` 里**最后一处**阿里云镜像配置；
4. **清空 Gradle 依赖缓存（1.12 GB）后做一次全新构建**：

   `pub get → analyze(No issues) → test(58 通过) → assembleRelease(成功) → APK 19.69 MB / arm64-v8a / 签名有效`

   ⇒ **整套工具链可完全从 `google()` / `mavenCentral()` / `gradlePluginPortal()` 等官方仓库重建，
   不依赖任何镜像。** 工程与工具链中**不再存在任何镜像仓库配置**。

### 11.4 保留与删除

**保留（构成 APK 的最小必要集）**

| 位置 | 内容 |
|---|---|
| `D:\reins-2.3.2\lib` | 全部应用源码（65 文件 / 6443 行） |
| `D:\reins-2.3.2\assets` | 内置字体 4 个 + 运行时图片 3 个 |
| `D:\reins-2.3.2\android` | Android 构建配置 + `gradle-wrapper.jar` + 签名密钥库 |
| `D:\reins-2.3.2\test` | 测试（4 文件 / 1302 行） |
| `D:\reins-2.3.2\dist` | **APK 交付件** 19.69 MB |
| `D:\reins-2.3.2\ios`、`macos`、`windows` | pubspec 工具配置里声明的平台（iOS 图标/启动图） |
| `D:\Toolchain` | 工具链本体 + `manifest.json`（下载登记 + 质检结论）+ `build.ps1` + `cleanup.ps1` + `README.md` |

**删除（生成物 / 冗余 / 临时）**

| 项 | 体积 |
|---|---|
| `build/`、`.dart_tool/`、`android/.gradle/`、`.flutter-plugins-dependencies` | 494 MB |
| `ios/Flutter/ephemeral`、`macos/Flutter/ephemeral`、两个 `GeneratedPluginRegistrant` | 微量 |
| `web/`、`linux/` 平台脚手架（未声明、未启用） | 60 KB |
| `.vscode/`、`devtools_options.yaml` | 微量 |
| Gradle `transforms` / `generated-gradle-jars` / `build-cache-1` / `journal-1` / `daemon` | 2.4 GB |
| `D:\Toolchain\build.log` | 33 KB |
| 本次会话的全部临时脚本与临时目录（`%TEMP%\opencode`、`_verify_tmp`） | 全部 |
| 质检期间下载的临时归档与解包目录 | 约 9 GB（用完即删） |

### 11.5 最终占用与状态

| 项 | 归并清理前 | **最终** |
|---|---|---|
| 工具链 `D:\Toolchain` | 11.19 GB | **6.05 GB** |
| 工程 `D:\reins-2.3.2` | 483 MB（含 470 MB 构建产物） | **22.4 MB** |
| C 盘工具链残留 | 有（`~/.gradle`、`~/.pub-cache`） | **0** |
| 顶层目录 | 8 个散落目录 | **1 个**（`D:\Toolchain`） |
| 材料篡改 | 未复检 | **0 处** |

> 工具链中体积最大的三项无法再压缩：Android SDK 2.98 GB（其中 NDK 2.1 GB 由 Flutter 插件强制注入）、
> Flutter SDK 1.38 GB、Gradle 依赖缓存 1.10 GB（离线构建必需）。删掉任一项都会导致无法构建。

---

## 十二、第五轮：思考能力链路、多语言补漏、单 ABI 回归

### 12.1 「思考推理 vs 直接回答」的真实机制

Ollama 对"会思考"的模型有**两种**返回形态，客户端的处理完全不同：

| 形态 | 响应 NDJSON | 客户端原行为 | 结果 |
|---|---|---|---|
| A：结构化字段 | `{"message":{"role":"assistant","content":"最终答案","thinking":"推理过程"}}` | `OllamaMessage.fromJson` **只读 `content`** | ❌ **推理被静默丢弃** |
| B：模板内联 | `{"message":{"content":"<think>推理过程</think> 最终答案"}}` | 已有 `ThinkBlockSyntax` 解析 `<think>` 块 | ✅ 渲染为可折叠「思考」块 |

另外两条事实：

- **客户端不发送 `think` 参数**（`/api/chat` 请求体只有 `model`/`messages`/`options`/`stream`），
  所以"是否思考"完全由**模型与 Ollama 服务端**决定，App 无法干预；
- **流式首包过滤有缺陷**：原逻辑 `if (receivedMessage.content.isEmpty && streamingMessage == null) continue;`
  会把形态 A 的前若干个"只有 thinking、content 为空"的分片**全部丢弃**。

### 12.2 修复

| 改动 | 位置 | 说明 |
|---|---|---|
| 新增 `OllamaMessage.thinking` 字段 | `lib/Models/ollama_message.dart` | 解析响应里的独立 `thinking` 字段 |
| 新增 `OllamaMessage.composeContent()` | 同上 | 把推理包成 `<think>…</think>` 块，复用既有的思考块渲染 |
| 流式累积重构 | `lib/Providers/chat_provider.dart` | 推理与正文**分两个缓冲**累积，每帧用 `composeContent` 重建内容；首包过滤同时考虑两个缓冲 |
| 新增单测 | `test/ollama_message_test.dart` | 覆盖 `thinking` 解析与 `composeContent` |

现在**两种形态都能正确显示「思考」折叠块**，并且思考内容会随消息一起入库、可回看。

### 12.3 能力图标（🔧 工具 / 💡 思考）的性质

图标来自服务端 `POST /api/show` 的 `capabilities` 数组（`ModelCapabilities.fromList`），
解析逻辑本身**正确**（不存在"恒为真"的假阳性，`/api/show` 失败时 `capabilities` 为 `null`、两个图标都不显示）。
但它们是**只读徽章，不是控件**：

| 图标 | 含义 | 客户端能否据此动作 |
|---|---|---|
| 🔧 Tools | 该模型支持工具调用 | ❌ **客户端没有任何工具调用实现**（全仓库无 `tool_calls` 处理、请求体不含 `tools`） |
| 💡 Thinking | 该模型支持推理 | ⚠️ 12.2 修复前会丢推理；修复后能正确渲染 |

### 12.4 多语言补漏（我自己的疏漏）

第一轮 l10n 迁移的硬编码扫描只匹配了**单引号**，漏掉了**双引号**文案。复查后补齐：

| 位置 | 原文 | 处理 |
|---|---|---|
| `chat_list_view.dart` | `Text("Thinking")` | → `l10n.chatThinkingIndicator` |
| `themes_settings.dart` | `_colorNames` 映射表（Red/Blue/…）+ `"Custom"` | → 改用已有的 `l10n.themeRed`…`themeCustom` |
| `chat_provider.dart` | `newTitle: "Thinking for a title..."` | → `l10n.chatTitleGenerating`（经 `updateLocalizations` 下发） |
| `ollama_service.dart` | 404 / 500 分支**未带 `statusCode`** | → 补上 `statusCode`，否则 `ChatError` 只能回落英文 |
| `chat_provider.dart` | `"Chat not found."` / `"No chat is selected."` | → 加 `errorKey` + 新的 `l10n.errorChatNotFound` / `errorNoChatSelected` |
| 新增 `lib/Utils/error_message.dart` | — | 统一的 `localizedErrorMessage()`，`ChatError` 与 Snackbar 共用 |

新增 4 个 ARB 键 × 6 语言；`untranslated_messages.json` 仍为 `{}`。
现在 `lib/` 内用户可见硬编码文案为 **0**（仅剩 Markdown 节点名 `'think'`；品牌名 `"Ollama"` 已随 §〇 架构变更改为 `"Reins"`）。

### 12.5 单 ABI 回归的根因与修复

改动依赖后重出包，APK 变成 **3 个 ABI / 21.85 MB**。逐层定位：

```
pub get 重解析
  └─ path_provider_android 2.2.16 → 2.3.1  （改用 jni/jni_flutter 实现）
       └─ Dart native assets 被启用
            └─ Flutter 工具生成独立的 jni Gradle 模块（build/jni/）
                 └─ 按 NDK 默认 ABI 编译出 4 份 libdartjni.so → APK 多 ABI
  └─ sqlite3 2.7.5 → 3.7.1
       └─ 额外拉入 libsqlite3.so（1.75 MB，Android 端根本用不到）
```

关键认知：**`flutter build --target-platform android-arm64` 只约束 Flutter 引擎工件，管不到插件/原生资产的 .so**；
`ndk { abiFilters }` 也只作用于 app 模块自身，对独立 Gradle 模块无效。

修复（两道）：

1. **依赖回到工程原本已验证的组合**（`dependency_overrides`）：
   `sqlite3: 2.7.5`、`path_provider_android: 2.2.16`；同时把直接依赖 `sqflite_common_ffi` 钉回 `2.3.4`
   （2.4.x 与 sqlite3 2.7.5 不兼容：用了 3.x 才有的 `close()`，会导致测试编译失败）。
   → 不再有 native assets、不再需要 CMake/NDK 原生构建、**APK 回到单 ABI**。
2. **`android/app/build.gradle` 增加 `ndk { abiFilters 'arm64-v8a' }`**：结构性保证 app 模块自身不产出其它 ABI。

最终：**APK 19.71 MB，仅 `arm64-v8a`**，无需 CMake，`analyze` 无问题、**63 测试全通过**（新增 5 项）。

### 12.6 本轮验收

| 项 | 结果 |
|---|---|
| APK | `D:\reins-2.3.2\dist\reins-1.3.4-arm64-v8a.apk`，19.71 MB，SHA256 `D9525D78EABE131F939074163ABF0F2D8FFBB92807738D86A27ABF786294B666` |
| 原生 ABI | ✅ 仅 `arm64-v8a`（单机器码） |
| 签名 | ✅ v2 有效，证书不变 → 可覆盖安装 |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ 63 通过 / 10 跳过 |
| 多语言 | ✅ 6 语种 × 303 键，`untranslated_messages.json` = `{}` |
| 构建期内存峰值 | 3262 MB = 20.3%（限 50%） |
| 工具链 / 工程占用 | 6.48 GB / 22.47 MB；全盘 APK 仅 1 个 |

---

## 十三、第六轮：收尾清理、备份加固与供应链收敛

### 13.1 本轮改动

| # | 类别 | 改动 | 位置 |
|---|---|---|---|
| 1 | 去重 | `listModels` / `chat` / `_sendStreamRequest` 三处**完全相同**的传输错误 catch 阶梯合并为一个 `_asApiException()`；`HandshakeException` 是 `TlsException` 的子类，冗余分支随之消失 | `lib/Services/openai_service.dart` |
| 2 | 安全 | 新增备份规则，把存放 API Key 的 Hive `settings` 盒文件排除出云备份与换机迁移 | `android/app/src/main/res/xml/backup_rules.xml`、`data_extraction_rules.xml`、`AndroidManifest.xml` |
| 3 | 供应链 | `flutter_markdown`（已停止更新）→ **`flutter_markdown_plus`**（维护分支，API 兼容）；`visitElementAfter`（已废弃）→ `visitElementAfterWithContext` | `pubspec.yaml`、3 个 markdown 相关 Dart 文件 |
| 4 | 供应链 | `markdown: any` → **`markdown: 7.3.1`（精确固定）**：`ThinkBlockSyntax` 继承 `markdown` 的 `BlockSyntax` 并使用其 `BlockParser` / `Line` 内部结构，破坏性变更会直接影响思考块解析 | `pubspec.yaml` |
| 5 | 准确性 | `environment.sdk: ^3.5.4`（脚手架模板残留）→ **`^3.11.0`**：依赖图的真实下限由 `flutter_localizations`（SDK 自带）决定 | `pubspec.yaml` |
| 6 | 卫生 | `.gitignore` 补 `/android/local.properties`（含本机绝对路径）、`/android/.gradle/`、`/android/build/` | `.gitignore` |
| 7 | 文档 | 删除 README 中**代码里并不存在**的"导出与导入"功能宣称；补充"API Key 不参与备份"说明 | `README.md` |
| 8 | 文档 | 校正 §0.3 / §0.4 中与现状不符的描述（`ai_model` 字段、测试数） | 本文件 |

### 13.2 备份规则的取值依据

规则不是凭印象写的，逐条对照了 AOSP 实现：

| 事实 | 出处 |
|---|---|
| `getApplicationDocumentsDirectory()` 在 Android 上 = `getDir("app_flutter", MODE_PRIVATE)` | Flutter 引擎 `io/flutter/util/PathUtils`（`flutter.jar` 内 `app_flutter` 常量） |
| `domain="root"` → `Context.getDataDir()`；`file`/`database`/`sharedpref` 是它的子树 | `FullBackup.BackupScheme.getDirectoryForCriteriaDomain()` |
| `root` 域遍历 `getDataDir()`（排除 `files/`、`databases/`、`shared_prefs/`、`cache/`、`no_backup/`），因此 `app_flutter/` 在其中 | `BackupAgent.onFullBackup()` |
| 排除项按**规范路径精确匹配**，且目录会整棵剪枝 | `BackupAgent.manifestExcludesContainFilePath()` |
| 新旧两套规则共用同一个解析函数，`root` 在两者中语义一致 | `FullBackup.parseRules()` |
| Hive 的数据只写在 `<name>.hive`（`<name>.lock` 只是锁文件） | `hive-2.2.3` `backend_manager.dart` |

结论：`<exclude domain="root" path="app_flutter/settings.hive" />` 精确命中 API Key 所在的
Hive `settings` 盒文件；聊天数据库（`databases/`）与附件（`app_flutter/images/`）**仍然正常备份**。

### 13.3 本轮验收

| 项 | 结果 |
|---|---|
| `flutter analyze`（lib + test） | ✅ **No issues found!**（0 error / 0 warning / 0 info） |
| `flutter test` | ✅ **126 通过 / 0 失败** |
| APK | `D:\reins-2.3.2\dist\reins-1.3.4-arm64-v8a.apk`，19.63 MB，SHA256 `0652a9547ce7a4e78d2bb932ad9011f255a256849679066c6901e66292852442`（该哈希对应**存在启动崩溃**的版本，已被 §14.6 的新包取代） |
| 原生 ABI | ✅ 仅 `arm64-v8a`（`libapp.so` + `libflutter.so`，无 `libdartjni.so` / `libsqlite3.so`） |
| 签名 | ✅ APK Signature Scheme v2 有效，证书 `CN=Reins`（SHA-256 `b0a1c1c7…a83a2fb`）与上版一致 → 可覆盖安装 |
| 清单 | minSdk 24 / targetSdk 36；权限仅 `INTERNET`（+ AndroidX 自动注入项）；`usesCleartextTraffic=true`（用户明确要求保留明文 http） |
| 备份规则 | ✅ 已在 APK 内逐字校验：`res/Qq.xml` = `full-backup-content > exclude(domain=root, path=app_flutter/settings.hive)`；`res/4j.xml` = `data-extraction-rules > cloud-backup / device-transfer` 同样的排除 |
| 死代码 | ✅ `lib/` 全量扫描：除入口 `main.dart` 外**无未被引用的 Dart 文件**；所有直接依赖均有实际 import |
| Ollama 残留 | ✅ 代码 / 依赖 / 配置 / 资源中为 **0**；仅保留 `database_service.dart` 的 `legacyDatabaseFileName = 'ollama_chat.db'`（一次性旧库迁移） |

### 13.4 仍未闭环的项（如实记录）

| # | 事项 | 现状与原因 |
|---|---|---|
| R-1 | **签名密钥库与口令仍留在工程目录内** | `android/keystore/reins-release.jks`、`android/key.properties` 已被 `.gitignore` 覆盖，但当前目录**没有 `.git`**，一旦整体打包外发会一并带走。**刻意不移动**：这是用户既定的发布配置，且移动会直接破坏本次要求的 release 出包。**建议**：对外分发源码包前先剔除这两个文件，并自行备份密钥库（丢失后已装用户无法升级）。 |
| R-2 | **未在真机 / 模拟器上跑过 UI** | 本轮无设备可用。功能正确性的依据是 126 个单元测试、静态分析零告警，以及对 APK 内部 ABI / 清单 / 资源 / 签名的逐项校验。交互层仍需真机复核。 |
| R-3 | **`dart format` 会重排 60 个文件** | Dart 3.13 的 formatter 默认使用新的 "tall" 风格，而工程是 Dart 3.7 之前的 "short" 风格。**刻意不做全量重排**：那会产生与本次目标无关的巨大 diff，且 `flutter analyze` 不做格式校验，工程内无 CI 格式闸门。工程当前 84 个文件风格内部一致，本轮新增代码亦与既有风格一致。 |
| R-4 | `notification_centre` 0.0.3 被 pub 标记为 discontinued | 0.0.5 起 API 破坏性变更（`NotificationName` / `ObservationToken`），已在本工程锁定 0.0.3 并注明原因。替换需要改写通知层调用，超出本轮范围。 |

---

## 十四、第七轮：启动崩溃的定位与修复

### 14.1 现象

用户反馈：**应用完全打不开**。这一轮的全部工作就是定位并修掉这个缺陷。

### 14.2 根因一：provider 类型不匹配 —— 首帧必崩（release 也是）

`provider` 6.x 的查找是**按精确类型**做的（`provider/lib/src/provider.dart:373`）：

```dart
final inheritedElement = context.getElementForInheritedWidgetOfExactType<
    _InheritedProviderScope<T?>>();
```

重构时把传输层抽象成了 `ModelClient` 接口，注册处写的是 `Provider<OpenAiService>`，
而 `ChatProvider` 的构造参数类型是 `ModelClient`，于是 `context.read()` 推断出
`Provider.of<ModelClient>()` —— **精确类型不匹配，找不到任何 provider**。

```dart
// 注册
Provider<OpenAiService>(create: (_) => OpenAiService(...)),
// 读取：T 推断为 ModelClient
ChangeNotifierProvider(create: (context) => ChatProvider(client: context.read(), ...)),
```

抛出的是 `ProviderNotFoundException`，**不是 assert，release 模式同样抛出**。
抛出点在首帧构建期（`ChatPage.build` → `context.watch<ChatPageViewModel>()` →
创建 `ChatProvider`），结果是整块聊天区与标题栏被 `ErrorWidget` 顶替，
应用看起来就是"一片灰、打不开"。

改造前的上游版本注册与读取都是 `OllamaService`（具体类型），因此一直正常；
**这是重构引入的缺陷**。

**修复**：按注册时使用的类型读取。

```dart
client: context.read<OpenAiService>(),
```

`OpenAiService implements ModelClient`，赋值给 `ChatProvider` 的 `ModelClient` 参数依然成立；
业务层对接口的依赖没有被破坏，而类型不匹配现在会在**编译期**暴露，而不是在运行时。

### 14.3 根因二：构建期通知监听器

`ChatPage.didChangeDependencies()`（构建阶段）调用
`ChatPageViewModel.updateLocalizations()`，后者直接 `notifyListeners()`，
触发 `markNeedsBuild() called during build`。这是 debug 期的框架断言，
release 期会被剥离，但属于真实缺陷（构建期把树标脏）。

**修复**：通知推迟到本帧结束之后执行，并新增 `_disposed` 标志防止通知已释放的 notifier。

### 14.4 防回归：启动路径守卫测试

新增 `test/app_launch_test.dart`。它**不再复制** provider 树 —— 复制出来的树会和真实
代码悄悄漂移（根因一正是这样溜过去的）。为此把 provider 树抽成
`lib/main.dart` 的 `buildReinsApp(settingsBox)`，`main()` 与测试共用同一份。

| 用例 | 覆盖 |
|---|---|
| 首帧构建 | 真实 provider 树能被构建、无异常、**欢迎页 `ChatWelcome` 真的出现**（而不是被 ErrorWidget 顶替） |
| 设置页可打开 | `pushNamed('/settings')` 后 `SettingsPage` 正常渲染 |
| Markdown 回答可渲染 | 校验 `flutter_markdown` → `flutter_markdown_plus` 迁移后标题/加粗/思考块仍能渲染 |
| 聊天库在启动时创建 | `DatabaseService` 能打开并创建 `reins_chat.db` |

### 14.5 同时排查过、确认**不是**问题的项

| 疑点 | 结论 |
|---|---|
| 16 KB 页大小（Android 15+） | ✅ `zipalign -c -P 16` 通过；`libapp.so` / `libflutter.so` 的 LOAD 段对齐均为 `0x10000` |
| APK zip 对齐 / 抽取式 native lib | ✅ 校验通过（`extractNativeLibs=false`，直接映射） |
| 签名与覆盖安装 | ✅ v2 签名有效，证书 SHA-256 `b0a1c1c7…a83a2fb`，与上一版一致 → 可直接覆盖安装 |
| 原生 ABI | ✅ 仅 `arm64-v8a`，无 `libdartjni.so` / `libsqlite3.so` |
| 清单 / 权限 / 备份规则 | ✅ 与上一版逐项一致，无新增权限 |
| 插件注册 | ✅ `GeneratedPluginRegistrant.java` 覆盖全部 8 个 Android 插件 |
| Hive 盒文件损坏导致启动中断 | ✅ Hive `openBox` 默认 `crashRecovery: true`，损坏时自动截断恢复（`storage_backend_vm.dart:93`），不会中断启动 |
| `main()` 在 `runApp()` 之前的初始化 | ✅ `PathManager` / `Hive.init` / `openBox` 均无异常路径；插件注册已在上面确认 |

### 14.6 本轮验收

| 项 | 结果 |
|---|---|
| `flutter analyze`（lib + test） | ✅ **No issues found!**（0 error / 0 warning / 0 info） |
| `flutter test` | ✅ **130 通过 / 0 失败**（126 → 130，新增 4 条启动守卫） |
| APK | `D:\reins-2.3.2\dist\reins-1.3.4-arm64-v8a.apk`，19.63 MB，SHA256 `15b065a3782367a694e07b55e683948040b48e6480f6a33eb891bc785ef6c739` |
| 修复确实进了产物 | ✅ 新 `libapp.so`（SHA-256 `d3cf50cd…48b58b6`）与上一版（`4e8aaf04…24efecc`）不同，且**含有 `buildReinsApp` 符号**，旧包中没有 |
| 原生 ABI / 签名 / 清单 | ✅ 与 13.3 一致（仅 `arm64-v8a`、v2 签名同证书、minSdk 24 / targetSdk 36、仅 `INTERNET`） |

### 14.7 仍未闭环的项（如实记录）

| # | 事项 | 现状与原因 |
|---|---|---|
| R-5 | **仍未在真机 / 模拟器上跑过 UI** | 本机无 Android 设备、无模拟器镜像（`android-sdk` 下没有 `emulator` 与 `system-images`）。因此启动路径的正确性依据是 4 条直接驱动真实 widget 树的守卫测试 + 静态分析 + APK 内部逐项校验，**不是**真机运行。 |
| R-6 | **若装上后仍打不开，需要 logcat 才能定位** | 建议执行 `adb logcat -s flutter` 后复现一次，把输出回传；release 包里框架异常只进 logcat，界面上看不到。 |

---

## 十五、第八轮：设置页模型框移除、依赖瘦身、400 自诊断与自愈

本轮对应用户给出的四部分要求：①移除设置页的"模型"输入框；②清理死代码与无用依赖；
③安全 / 稳定性 / 架构风险评估；④最小、准确、必要的修改。

### 15.1 诊断报告

#### 15.1.1 冗余与死代码

| # | 问题 | 位置 | 证据 | 级别 |
|---|---|---|---|---|
| R-1 | 设置页存在"模型"输入框与"刷新模型列表"按钮 | `lib/Pages/settings_page/subwidgets/api_settings.dart` | 与主界面 `lib/Widgets/model_selection_bottom_sheet.dart` 是同一件事的两个入口 | P0 |
| R-2 | `ChatProvider.availableModels` 无人读取 | `lib/Providers/chat_provider.dart` | R-1 移除后成为孤儿 | P0 |
| R-3 | `ModelClient.chat()` / `OpenAiService.chat()` 非流式补全 | `lib/Services/model_client.dart`、`lib/Services/openai_service.dart` | 生产代码零调用；`chatStream` 已覆盖"服务端不返回 SSE"的回落场景 | P1 |
| R-4 | `test: ^1.25.7` 依赖 | `pubspec.yaml` | 全仓库无 `package:test/` 导入，`flutter_test` 已足够 | P1 |
| R-5 | Windows 插件注册表过期 | `windows/flutter/generated_plugins.cmake`、`windows/flutter/generated_plugin_registrant.cc` | 仍列 `share_plus` / `jni`（依赖已移除），并漏掉 Dart-only 的 `image_picker_windows` / `path_provider_windows` | P1 |
| R-6 | 过期交付物 `dist/reins-1.3.4-arm64-v8a.apk`（20 MB） | `dist/` | 清 Ollama 之前的旧包，包内仍含 "ollama" 字符串 | P1 |
| R-7 | 运行时垃圾 `test/assets/` | `test/assets/` | 测试运行期生成的 Hive 盒与图片，每次跑测试都会重新生成 | P2 |

**R-1 的关键事实（决定"移除后不影响主界面"的依据）**：请求体里的 `model` **从来不取自设置页**。

```
主界面模型面板  ──► ChatPageViewModel._selectedModel
                          │
                          ▼
                 ChatProvider.createNewChat(model.id)
                          │  写入 chats.model
                          ▼
                    Chat.model  ──►  ChatCompletionRequest.model  ──►  JSON "model"
```

即：设置页那套模型状态是**只写不读**的旁路，留着只会让人误以为"在设置页选了模型就生效"。
移除它，主界面的模型获取 / 切换 / 显示逻辑完全不受影响，请求里的 `model` 也照旧由主界面决定。

#### 15.1.2 安全隐患

| 项 | 结论 |
|---|---|
| API Key 硬编码 | **无**。仓库内不存在任何密钥字面量；密钥只经 `Authorization: Bearer` 头发送。 |
| Key 泄露路径 | **已封堵**：不进 URL / 查询串、不进日志、不进 `ApiException.toString()`；服务端若回显密钥，解析层会先掩码成 `***`。 |
| 传输安全 | 默认 `https`；按用户明确要求保留明文 `http://`（`usesCleartextTraffic="true"`），这是**已知且被授权**的取舍。 |
| 权限过度 | **无**。Android 清单仅 `INTERNET`；iOS 仅 `NSPhotoLibraryUsageDescription`；`PermissionService` 在非 iOS 直接返回 `true`，Android 端不申请相册 / 存储权限。 |
| 备份泄露 | Key 所在的 Hive 目录已在 `backup_rules.xml` / `data_extraction_rules.xml` 中排除。 |

#### 15.1.3 稳定性与流畅度

| 项 | 结论 |
|---|---|
| 主线程耗时 | **无**。网络请求全链路 `async`；sqflite 在平台线程执行；Hive 为小体量 key-value 读写。 |
| 内存泄漏 | **无**。已逐处复核 `TextEditingController` / `ScrollController` / `StreamSubscription` / `NotificationCenter` 观察者，全部在 `dispose()` 中释放。 |
| 崩溃隐患 | release 下 `provider` 精确类型查找、`markNeedsBuild()` during build、null 路由等问题在前几轮已逐条修掉并加了守卫测试。 |

#### 15.1.4 架构合理性

| 项 | 结论 |
|---|---|
| 业务 / UI 耦合 | 可接受。业务集中在 `ChatProvider`（会话与请求）+ `ChatPageViewModel`（页面状态），UI 只做渲染。 |
| 状态管理 | `provider` + `ChangeNotifier`，与 `provider` **精确类型**查找的语义一致（注册 `Provider<OpenAiService>` 就必须 `read<OpenAiService>()`）。 |
| 状态双写 | **本轮消除**：同一个"当前模型"曾有两个入口（设置页 + 主界面），现已只剩主界面一处。 |
| 长期扩展性 | 传输层抽象为 `ModelClient`，换协议只改一个实现；新增字段只需扩 `ChatCompletionRequest`。 |

#### 15.1.5 用户可见的缺陷：HTTP 400

用户截图里聊天请求被服务端拒绝，界面只显示
`请求无效，请检查 API 地址与请求参数。(HTTP 400)`。

- **请求体本身是标准的**：`{"model":"lfm3-1.7b","messages":[{"role":"user","content":"hi"}],"temperature":0.8,"top_p":0.9,"stream":true}`；
- **端点与密钥都是好的**：`GET /models` 能返回 200 与 5 个模型；
- 也就是说 **400 来自服务端对请求体某一部分的拒绝**，而原实现把服务端给出的理由**整个丢掉了**。

两个可修的点：

| # | 问题 | 级别 |
|---|---|---|
| R-8 | 服务端拒绝的理由被丢弃，用户无从判断该改地址、改密钥还是改模型 | P0 |
| R-9 | 部分 OpenAI 兼容服务端会拒绝 `temperature` / `top_p` 这类可选采样参数并直接 400，App 把失败原样抛给用户，没有退路 | P1 |

> 探针记录：`curl https://api.liquid.ai/openai/v1/models` 返回
> `{"error":{"message":"Invalid API key provided.","type":"authentication_error",...}}`，
> 说明该端点**先校验鉴权再校验请求体**，无有效密钥时无法从外部复现 body 校验规则。
> 因此修复采取"**把服务端理由显示出来 + 自动退到最小合法请求**"两条并行措施，
> 而不是猜测某个具体参数并写死。

### 15.2 重构方案

| 级别 | 措施 | 影响面 | 风险 |
|---|---|---|---|
| **P0** | 移除设置页"模型"输入框、"刷新模型列表"按钮及其绑定状态；删除随之成为孤儿的 `ChatProvider.availableModels` | 1 个 UI 文件 + 1 个 provider + 6 个 ARB | 极低（该入口本就只写不读） |
| **P0** | `ApiException` 增加 `serverMessage`，从结构化错误对象里取 `error.message` 并显示；控制字符剔除、300 字截断、密钥掩码、排除出 `toString()` | 传输层 + 错误文案层 | 低 |
| **P1** | 删除生产零调用的非流式 `chat()`，测试改走 `chatStream` | 2 个 lib 文件 + 3 个 test 文件 | 低（`chatStream` 覆盖同样的报文构造） |
| **P1** | 移除 `test: ^1.25.7`（依赖图少 25 个包） | `pubspec.yaml` | 极低（已用完整测试套件验证） |
| **P1** | 校正过期的 Windows 插件注册表 | 2 个生成文件 | 低（内容按 `.flutter-plugins-dependencies` 逐条对齐） |
| **P1** | 删除过期 APK 与 `test/assets/`，并写入 `.gitignore` | 2 处 | 无 |
| **P1** | 400 自动退到"最小合法请求"（只带 `model` / `messages` / `stream`）后重试一次 | 传输层 | 低（只在 400 时触发，成功路径不受影响） |
| **P2** | 保留 `DatabaseService.getMessage()` / `close()` | — | 这两个是数据库服务的完整 API 面（按主键取单条、释放连接），删掉反而是设计倒退，**刻意不删** |

### 15.3 代码变更

#### 15.3.1 设置页移除模型框（P0）

```diff
--- a/lib/Pages/settings_page/subwidgets/api_settings.dart
+++ b/lib/Pages/settings_page/subwidgets/api_settings.dart
@@
-  /// 设置页中的 API 配置区块。
+  /// 设置页中的 API 配置区块。
+  ///
+  /// 用户只需要填写两样东西：OpenAI 兼容端点的地址和 API Key。
+  ///
+  /// 模型在主界面选择：主界面自己拉取模型列表、保存选中的模型，
+  /// 并把它写进新建会话的记录里，请求中的 `model` 参数由此而来。
+  /// 设置页因此不再提供模型下拉框，避免同一个模型存在两处互相覆盖的入口。
 class ApiSettings extends StatefulWidget {
@@
-  final _modelController = TextEditingController();
-  final List<AiModel> _availableModels = [];
-  bool _useManualModel = false;
-  String? _manualModelId;
+  final _baseUrlController = TextEditingController();
+  final _apiKeyController = TextEditingController();
@@
-        // 「模型」输入框整块删除
-        if (_showModelField) ...[ const SizedBox(height: 16), _buildModelField(l10n) ],
         const SizedBox(height: 16),
         _buildActionButtons(l10n),
@@
-        ElevatedButton.icon(
-          onPressed: _isBusy ? null : _handleRefreshModels,
-          icon: const Icon(Icons.refresh),
-          label: Text(l10n.apiRefreshModels),
-        ),
```

同时删除 `lib/Providers/chat_provider.dart` 中的孤儿 getter：

```diff
-  List<AiModel>? get availableModels => _availableModels;
```

**为什么这样改**：模型入口只保留主界面一处（§15.1.1 的链路图），
请求里的 `model` 参数来源不变，主界面模型获取 / 切换 / 显示逻辑零改动。

#### 15.3.2 服务端理由可见（P0）

```diff
--- a/lib/Models/api_exception.dart
+++ b/lib/Models/api_exception.dart
 class ApiException implements Exception {
   final int? statusCode;
   final String? errorKey;
+
+  /// 服务端给出的原因，例如 `model not found`。
+  ///
+  /// 只包含从结构化错误对象里取出的一行纯文本，不含密钥，也不含任何标记。
+  final String? serverMessage;

-  ApiException({this.statusCode, this.errorKey});
+  ApiException({this.statusCode, this.errorKey, this.serverMessage});

   @override
   String toString() {
-    return 'ApiException(statusCode: $statusCode, errorKey: $errorKey)';
+    // 刻意不包含 serverMessage：它来自服务端，可能回显了请求内容。
+    return 'ApiException(statusCode: $statusCode, errorKey: $errorKey)';
   }
 }
```

```diff
--- a/lib/Services/openai_service.dart
+++ b/lib/Services/openai_service.dart
+  /// Reads the reason of a failed request from the response body.
+  ///
+  /// Only the `message` of a structured JSON error object is used: the body
+  /// is controlled by the server, so nothing else may reach the screen. The
+  /// text is reduced to a single short line, and the API key is masked
+  /// because the endpoint could echo it back.
+  String? _parseServerMessage(String body) { ... }
+
+  /// Reduces a server message to one short, printable line.
+  String _singleLine(String message) { ... }
+
+  /// Masks the API key in a text the server sent back.
+  String _maskKey(String text) { ... }
```

```diff
--- a/lib/Utils/error_message.dart
+++ b/lib/Utils/error_message.dart
 String localizedErrorMessage(AppLocalizations l10n, ApiException error) {
-  return _baseMessage(l10n, error);
+  return _withServerMessage(_baseMessage(l10n, error), error.serverMessage);
 }
```

**为什么这样改**：只有服务端**结构化错误对象里的 `message`** 会被取出，
其余内容完全由服务端控制，原样回显等于允许服务端往 App 界面上注入任意文本。

#### 15.3.3 400 自动退到最小合法请求（P1）

```diff
--- a/lib/Services/openai_service.dart
+++ b/lib/Services/openai_service.dart
+  /// Sends the request and falls back to the bare form once.
+  ///
+  /// Some OpenAI-compatible servers refuse the optional sampling parameters
+  /// with a `400`, even though the request itself is valid. The bare request
+  /// satisfies the OpenAI schema, so it is tried before the failure is
+  /// reported: the user keeps a working chat instead of an error.
+  Future<http.StreamedResponse> _sendWithFallback(
+    Uri uri,
+    ChatCompletionRequest request,
+  ) async {
+    try {
+      return await _withRetry(() => _sendStreamRequest(uri, request));
+    } on ApiException catch (error) {
+      if (error.statusCode != 400 || request.parameters.isEmpty) rethrow;
+
+      return _withRetry(() => _sendStreamRequest(uri, request.withoutParameters()));
+    }
+  }
```

```diff
--- a/lib/Models/api/chat_completion_request.dart
+++ b/lib/Models/api/chat_completion_request.dart
+  /// The same request without the optional sampling parameters.
+  ///
+  /// `model`, `messages` and `stream` are the only fields the OpenAI schema
+  /// requires, so this form is accepted by every OpenAI-compatible server.
+  ChatCompletionRequest withoutParameters() { ... }
```

**为什么这样改**：只在 **400** 时触发，成功路径完全不受影响；
若退到最小请求仍然失败，界面显示的仍是服务端理由（§15.3.2），信息不丢。

#### 15.3.4 删除生产零调用的非流式 `chat()`（P1）

```diff
--- a/lib/Services/model_client.dart
+++ b/lib/Services/model_client.dart
-  /// Requests a single, non-streaming chat completion.
-  Future<ChatMessage> chat(List<ChatMessage> messages, {required Chat chat});
-
   /// Streams a chat completion, yielding incremental message chunks.
   Stream<ChatMessage> chatStream(List<ChatMessage> messages, {required Chat chat});
```

```diff
--- a/lib/Services/openai_service.dart
+++ b/lib/Services/openai_service.dart
-  /// Requests a single, non-streaming chat completion.
-  @override
-  Future<ChatMessage> chat(...) async { ... }   // 整段删除
```

**为什么这样改**：`chatStream` 内部已经处理"服务端不返回 SSE 时回落到单个 JSON 文档"，
功能上完全覆盖 `chat()`，保留两份只会让请求体的构造逻辑分叉。

#### 15.3.5 依赖与生成文件清理（P1）

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
   dev_dependencies:
     flutter_test:
       sdk: flutter
-
-  # Testing framework
-  test: ^1.25.7
```

```diff
--- a/.gitignore
+++ b/.gitignore
+# 构建产物（APK 等）与测试运行时生成的临时目录，不入库
+/dist/
+/test/assets/
```

```diff
--- a/windows/flutter/generated_plugins.cmake
+++ b/windows/flutter/generated_plugins.cmake
 list(APPEND FLUTTER_PLUGIN_LIST
   file_selector_windows
   permission_handler_windows
-  share_plus
   url_launcher_windows
 )

 list(APPEND FLUTTER_FFI_PLUGIN_LIST
-  jni
 )
```

**为什么这样改**：这两个文件由 Flutter 工具在 **Windows 构建时**重写，
本机没有 Windows 工具链 → 手工按 `.flutter-plugins-dependencies` 的真实插件集对齐；
`image_picker_windows` / `path_provider_windows` 是 `dartPluginClass` 形态的纯 Dart 插件，
不需要原生注册表条目（与 iOS 侧 `path_provider_foundation` 的处理一致）。

#### 15.3.6 多语言（P0，随 UI 改动同步）

删除 4 个已无引用的键（`apiRefreshModels` / `apiModelLabel` / `apiModelHint` / `apiModelUseList`），
`apiTestSuccess` 去掉 `{count}` 占位符（模型数量已不在设置页显示）。
6 个语言包（en / zh / fr / id / pt / tr）同步修改并用 `flutter gen-l10n` 重新生成，
`untranslated_messages.json` 仍为 `{}`。

### 15.4 本轮验收

| 项 | 结果 |
|---|---|
| `flutter analyze`（lib + test） | ✅ **No issues found!** |
| `flutter test` | ✅ **136 通过 / 0 失败**（130 → 136：+1 设置页守卫、+4 传输层真 socket 守卫、+1 退避重试守卫） |
| 依赖图 | ✅ 移除 `test` 后少 25 个包（`test` / `test_core` / `coverage` / `shelf` / `web_socket_channel` / `node_preamble` / `source_maps` …） |
| 依赖使用率 | ✅ 24 个运行时依赖 **全部** 有真实 import；`flutter_launcher_icons` / `flutter_native_splash` / `flutter_lints` 为构建期工具 |
| Ollama 残留 | ✅ 全包仅 1 处 `ollama_chat.db`（`DatabaseService` 的一次性旧库迁移文件名，必须保留）；`libapp.so` 中该串出现 **恰好 1 次** |
| l10n | ✅ 6 个语言包键完全一致（各 278 条），`untranslated_messages.json` = `{}` |
| APK | `build/app/outputs/flutter-apk/app-release.apk` → 交付副本 `dist/reins-1.3.4-arm64-v8a.apk`，**19.63 MB**，SHA-256 `ccf77e2e7ee00808a8d7d73ee8800fa65a4fa246390ebb7358d43bd7cb167125` |
| 原生 ABI | ✅ **仅 `arm64-v8a`**；包内只有 `libapp.so` + `libflutter.so`，**无** `libdartjni.so` / `libsqlite3.so` |
| minSdk / targetSdk | ✅ 24 / 36 |
| 权限 | ✅ 仅 `INTERNET`（外加 AndroidX 自动注入的 `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`，非真实权限） |
| 签名 | ✅ APK Signature Scheme **v2** 通过；证书 SHA-256 `b0a1c1c7502c0ef36ac65ed3d50576bf1666b4e82385926b831c8c196a83a2fb`，**与上一版同一证书 → 可直接覆盖安装** |
| 16 KB 页大小 | ✅ `zipalign -c -P 16` 校验通过（Android 15+ 要求） |

### 15.5 仍未闭环的项（如实记录）

| # | 事项 | 现状与原因 |
|---|---|---|
| R-5 | **仍未在真机 / 模拟器上跑过 UI** | 同 §14.7，本机无设备、无模拟器镜像。 |
| R-6 | **若装上后仍打不开，需要 logcat** | 同 §14.7，建议 `adb logcat -s flutter`。 |
| R-10 | **HTTP 400 的服务端具体拒绝理由仍需真机确认** | 本轮已让服务端理由显示到界面、并加了最小请求退避，但**触发 400 的那一个字段**只有在有效密钥下才能确定。若仍复现，界面第二行会直接给出服务端原话，据此可精确定位。 |

---

## 十六、第九轮：强制 HTTPS —— 彻底禁用明文 http

### 16.1 诊断报告

#### 16.1.1 问题

前八轮把密钥保护做到了"不进 URL、不进日志、不进异常字符串"，但**传输通道本身**并没有被代码强制。用户填一个 `http://` 地址，密钥就会明文过网。

| # | 位置 | 现状 | 风险 |
|---|---|---|---|
| S-1 | `lib/Utils/api_base_url.dart` | `normalize()` 同时接受 `http` 与 `https` | 用户填 `http://` 即可让密钥明文传输 |
| S-2 | `lib/Utils/api_config_reader.dart` | `ApiBaseUrl.normalize(rawBaseUrl) ?? rawBaseUrl` | 规范化失败时**回落到原始地址**，明文地址被原样带回请求 |
| S-3 | `android/app/src/main/AndroidManifest.xml` | `android:usesCleartextTraffic="true"` | 整个应用允许明文流量 |
| S-4 | `ios/Runner/Info.plist` | `NSAppTransportSecurity / NSAllowsArbitraryLoads = true` | 关闭 iOS ATS |
| S-5 | `macos/Runner/Info.plist` | 同上 | 关闭 macOS ATS |

密钥放在 `Authorization: Bearer <key>` 头里。明文 http 下，任何一跳（公共 Wi-Fi、运营商、运营商级透明代理、DNS 劫持）都能直接读到密钥，**并且能改写返回内容**——用户看到的是被替换过的模型回答。这种风险不能只靠"用户自觉填 https"来挡。

#### 16.1.2 决策

用户选择：**彻底禁掉 http://**（覆盖上一轮"开启明文 http:// 支持"的决定）。理由是密钥的保密性优先于"局域网自建端点也能用"的便利。

#### 16.1.3 波及面

改协议不是改一行判断就完事，有三处必须一起处理，否则会出现"看起来禁了、实际没禁"：

1. **历史状态**：老用户升级前存的就是 `http://` 地址。若只改 `normalize()`，这段旧状态会经由 S-2 的回落原样生效，等于没禁。
2. **平台层**：只改 Dart 层是"自觉遵守"，系统层仍放行。Android 与 Apple 两侧的明文开关必须一并去掉，形成双重保险。
3. **提示文案**：`apiAddressInvalid` 说"地址无效"对 `http://` 是不准确的——地址本身没错，错的是协议。用户需要知道该改成什么。

### 16.2 重构方案

| 优先级 | 改动 | 目的 |
|---|---|---|
| P0 | `normalize()` 只收 `https` | 从源头拒绝明文地址 |
| P0 | 三个平台清单/配置去掉明文开关 | 即使代码路径被绕过，系统层仍拦下明文流量 |
| P0 | 配置读取不再回落原始地址 | 旧明文地址不再被带回请求 |
| P1 | 启动时清除历史遗留的明文地址 | 老用户升级后不留明文状态；**密钥保留**，只需重填地址 |
| P1 | 设置页给出"必须使用 HTTPS"的专属提示 | 用户知道自己要改什么 |
| P1 | 6 语补齐新文案 | 新提示在所有语言下都可读 |
| P1 | 补 10 条测试 | 守卫回归 |

### 16.3 代码变更

#### 16.3.1 规范化只接受 https（P0）

`lib/Utils/api_base_url.dart`

```diff
-    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
+    if (uri.scheme != 'https') return null;
     if (uri.host.isEmpty) return null;
```

**为什么这样改**：这是所有请求地址的唯一入口。放在这里拒绝，等于"密钥只可能经由 https 发出"成为一条不变式。

同时新增一个判定，把"明文"与"写错"区分开：

```dart
  /// 地址是否使用了明文 `http` 协议。
  ///
  /// 设置页用它把「明文不安全」和「地址写错了」区分开，
  /// 好给出对应的提示而不是笼统地说地址无效。
  static bool isInsecure(String? input) {
    final trimmed = input?.trim() ?? '';
    if (trimmed.isEmpty) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;

    return uri.scheme == 'http';
  }
```

#### 16.3.2 配置读取不再回落原始地址（P0）

`lib/Utils/api_config_reader.dart`

```diff
-      baseUrl: ApiBaseUrl.normalize(rawBaseUrl) ?? rawBaseUrl,
+      baseUrl: ApiBaseUrl.normalize(rawBaseUrl) ?? '',
```

**为什么这样改**：`?? rawBaseUrl` 这行回落是历史包袱——它让"规范化失败"退化成"照用原样"。而 `normalize()` 失败的三种情况（空、非 https、无法解析）没有一种能构成可用配置。所以回落被删掉：不可用的地址 = 没有配置。`hasApiConfig` 因此为假，界面回到"尚未配置"的既有分支，不会带着坏地址发请求。

#### 16.3.3 启动时清除历史遗留的明文地址（P1）

`lib/Utils/api_config_reader.dart` 新增：

```dart
  /// Drops a stored address that must not be used.
  ///
  /// Only a version that allowed plaintext http could have written such a
  /// value. Keeping it would mean the key keeps travelling in the clear, so
  /// the address is removed and the user enters an https:// one again.
  static void purgeUnusableAddress(Box<dynamic> box) {
    final rawBaseUrl = box.get(SettingsKeys.apiBaseUrl) as String? ?? '';
    if (rawBaseUrl.isEmpty) return;
    if (ApiBaseUrl.normalize(rawBaseUrl) != null) return;

    box.delete(SettingsKeys.apiBaseUrl);
  }
```

`lib/Providers/chat_provider.dart`

```diff
 void _applyApiConfig() {
-    _applyConfig(_readApiConfig());
+    final settingsBox = Hive.box('settings');
+
+    // An address left behind by a version that allowed plaintext http is
+    // dropped before it can be used.
+    ApiConfigReader.purgeUnusableAddress(settingsBox);
+
+    _applyConfig(_readApiConfig());
```

**为什么这样改**：清除放在读取之前、监听器注册之前，因此不会在 Hive 自己的监听回调里重入删除。**密钥不删**——用户的凭据没有理由被销毁，只是地址要重填一次。

#### 16.3.4 设置页给出专属提示（P1）

`lib/Pages/settings_page/subwidgets/api_settings.dart`

```diff
     final normalized = ApiBaseUrl.normalize(raw);
     if (normalized == null) {
-      setState(() => _baseUrlErrorText = l10n.apiAddressInvalid);
+      setState(() {
+        _baseUrlErrorText = ApiBaseUrl.isInsecure(raw)
+            ? l10n.apiAddressHttpsRequired
+            : l10n.apiAddressInvalid;
+      });
       return null;
     }
```

新文案（6 语）：

| 语言 | 文案 |
|---|---|
| en | The API address must use HTTPS. Plaintext http:// is not allowed. |
| zh | API 地址必须使用 HTTPS，不允许明文 http://。 |
| fr | L'adresse de l'API doit utiliser HTTPS. Le http:// en clair n'est pas autorisé. |
| id | Alamat API harus memakai HTTPS. http:// plaintext tidak diizinkan. |
| pt | O endereço da API deve usar HTTPS. http:// em texto simples não é permitido. |
| tr | API adresi HTTPS kullanmalıdır. Düz metin http:// kullanımına izin verilmez. |

#### 16.3.5 平台层去掉明文开关（P0）

`android/app/src/main/AndroidManifest.xml`

```diff
         android:icon="@mipmap/ic_launcher"
-        android:usesCleartextTraffic="true"
         android:fullBackupContent="@xml/backup_rules"
```

**为什么这样改**：`targetSdk = 36`（≥ 28）时 `usesCleartextTraffic` 的默认值就是 `false`，删掉这一行等于让系统按默认拒绝明文。删掉比改成 `"false"` 更干净——不留一个写着开关的废属性。

`ios/Runner/Info.plist`

```diff
 	<key>LSRequiresIPhoneOS</key>
 	<true/>
-	<key>NSAppTransportSecurity</key>
-	<dict>
-		<key>NSAllowsArbitraryLoads</key>
-		<true/>
-	</dict>
 	<key>NSPhotoLibraryUsageDescription</key>
```

`macos/Runner/Info.plist`：同一段删除。

**为什么这样改**：删掉整个 `NSAppTransportSecurity` 字典 = 回到 ATS 默认的严格模式（HSTS、证书校验、TLS 版本下限全部生效）。只删 `NSAllowsArbitraryLoads` 而留下空字典没有意义。

### 16.4 本轮验收

| 项 | 结果 |
|---|---|
| `flutter analyze`（lib + test） | ✅ **No issues found!**（0 error / 0 warning / 0 info） |
| `flutter test` | ✅ **148 通过 / 0 失败**（136 → 148：+4 规范化与明文识别、+6 配置读取与历史清除、+1 设置页文案守卫、+1 跨源重定向不携带密钥） |
| l10n | ✅ 6 个语言包消息键完全一致（各 **279** 条），`untranslated_messages.json` = `{}` |
| 平台明文开关 | ✅ 全仓库 `usesCleartextTraffic` / `NSAllowsArbitraryLoads` 命中数 **0** |
| 产物清单 | ✅ APK 内 `AndroidManifest.xml` **不含** `usesCleartextTraffic` → targetSdk 36 下系统默认禁止明文 |
| 明文地址拦截 | ✅ `normalize('http://…')` 返回 `null`；`ApiConfigReader.read` 对明文地址返回空 baseUrl → `hasApiConfig` 为假 → 不发请求 |
| 历史状态清理 | ✅ 启动时删除遗留的明文地址，保留密钥 |
| 密钥外泄路径复核 | ✅ 复查了"端点回 302 把请求引到明文地址"这条路径：Dart SDK 按 RFC 6454 在**跨源**重定向时丢弃 `Authorization` 头（`http_impl.dart` 的 `shouldCopyHeaderOnRedirect`），并新增真 socket 守卫测试——重定向目标确实收不到密钥 |
| APK | `build/app/outputs/flutter-apk/app-release.apk` → 交付副本 `dist/reins-1.3.4-arm64-v8a.apk`，**19.63 MB**，SHA-256 `93c12331622dba6afb192fafbfb3e107dcb40c47595be858c876805a189b4009` |
| 改动确实进了产物 | ✅ `libapp.so` 中含新文案 `The API address must use HTTPS`（1 处） |
| 原生 ABI | ✅ **仅 `arm64-v8a`**；包内只有 `libapp.so` + `libflutter.so` |
| minSdk / targetSdk | ✅ 24 / 36 |
| 权限 | ✅ 仅 `INTERNET`（外加 AndroidX 自动注入的 `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`，非真实权限） |
| 签名 | ✅ APK Signature Scheme **v2** 通过；证书 SHA-256 `b0a1c1c7502c0ef36ac65ed3d50576bf1666b4e82385926b831c8c196a83a2fb`，**与上一版同一证书 → 可直接覆盖安装** |
| 16 KB 页大小 | ✅ `zipalign -c -P 16` 校验通过（Android 15+ 要求） |

### 16.5 本轮带来的行为变化（如实记录）

| 变化 | 影响面 |
|---|---|
| **局域网自建端点（`http://192.168.x.x:端口`）不再可用** | 这是本轮策略的直接后果。用户需在该端点前置一个 TLS 反向代理，或改用支持 https 的服务。**这是已知的取舍，不是缺陷。** |
| 老用户升级后需要**重填一次 API 地址** | 旧的 `http://` 地址被清除；密钥保留，无需重填 |
| 界面新增一条文案 | 6 个语言各一条，其余界面无变化 |
| **外部链接仍允许 `http://`（有意保留）** | `lib/Utils/external_url.dart` 的白名单仍含 `http`。那是在**系统浏览器**里打开模型输出中的链接——密钥不参与传输，浏览器会自行提示"连接不安全"，而该白名单的职责是挡住 `file://` / `intent://` 这类能拉起本机任意应用的协议。与 API 传输无关，故不在本轮范围内。若日后要一并收紧，单独评估即可。 |

---

## 十七、最终定稿结论

### 17.1 清理结果汇总

| 维度 | 累计结果 |
|---|---|
| **协议收敛** | 全面改为 OpenAI 兼容协议；Ollama 的代码、配置、依赖、资源、文档**全部清除**，全包只剩 1 处 `ollama_chat.db`（一次性旧库迁移文件名，删掉会让老用户的数据丢失） |
| **设置页去重** | "模型"输入框与"刷新模型列表"按钮移除；模型选择只保留主界面一处入口，请求里的 `model` 来源不变 |
| **传输强制 https** | 明文 `http://` 彻底禁用：地址规范化只收 https、Android `usesCleartextTraffic` 与 iOS/macOS `NSAllowsArbitraryLoads` 全部删除、旧版本遗留的明文地址启动即清除（密钥保留）；设置页新增 6 语「必须使用 HTTPS」专属提示 |
| **死代码** | 删除 `ChatProvider.availableModels`、生产零调用的非流式 `ModelClient.chat()` / `OpenAiService.chat()`；其余私有成员由 analyzer 确认无孤儿 |
| **依赖瘦身** | 运行时依赖 24 个全部在用；移除 `test: ^1.25.7` 后依赖图少 25 个包 |
| **生成文件** | 校正过期的 Windows 插件注册表（`share_plus` / `jni` 已不在依赖图内）；iOS / macOS / Android 三侧注册表与当前插件集逐条一致 |
| **产物卫生** | 删除过期 APK 与 `test/assets/` 运行时垃圾；`.gitignore` 补上 `/dist/` 与 `/test/assets/` |
| **可诊断性** | 服务端拒绝理由（结构化 `error.message`）显示到界面：控制字符剔除、300 字截断、密钥掩码、不进 `toString()`；400 自动退到最小合法请求重试一次 |
| **安全** | 密钥仅走 `Authorization` 头；不进 URL / 日志 / 异常字符串；**传输强制 https**（Dart 层只收 https、三个平台的明文开关全部删除、历史明文地址启动即清除）；Android 仅 `INTERNET` 权限；备份规则排除密钥目录 |
| **验证** | `flutter analyze` 0 问题；`flutter test` **148 通过 / 0 失败**；arm64 单 ABI release APK 签名、16 KB 对齐、清单逐项校验通过 |

### 17.2 上线前自测清单

**A. 安装与启动**
- [ ] 覆盖安装（证书未变，无需卸载，**聊天记录与设置应完整保留**）
- [ ] 冷启动不卡启动图，首帧在 1 秒内出现
- [ ] 从最近任务划掉后重新打开，正常
- [ ] 若上一版用的是 `http://` 地址，升级后地址栏为空、密钥仍在 → **这是本轮预期的变化**，重填一个 `https://` 地址即可

**B. 设置页**
- [ ] 「API 地址」填 `https://api.liquid.ai/openai/v1` → 点**测试连接** → 提示连接成功
- [ ] 填错地址 → 提示具体错误；密钥错误 → 提示 401
- [ ] 填 `http://api.example.com` → 点**测试连接** → 提示「必须使用 HTTPS」且**不发出任何请求**
- [ ] 点**保存** → 立即回显连接状态
- [ ] 页面里**不再有**"模型"输入框和"刷新模型列表"按钮（这是第八轮预期的变化）
- [ ] 地址/密钥明文保存在本机是**预期行为**（用户已明确授权）

**C. 聊天主流程**
- [ ] 顶栏显示当前模型；点顶栏**切换模型** → 列表来自 `GET /models` → 选中后顶栏立即更新
- [ ] 发一条消息，能正常流式出字
- [ ] 上一版截图里的 **HTTP 400** 是否还在？在的话看错误框**第二行**——那行是服务端给的原因（若第一轮失败会自动去掉可选采样参数重试一次）
- [ ] 切模型后新消息用新模型；重开应用后仍是新模型
- [ ] 「聊天配置」里的温度 / top_p / seed / max_tokens 调整后能生效

**D. 回归**
- [ ] 发送图片附件、删除会话、删除单条消息、重新生成
- [ ] 切换语言（en / zh / fr / id / pt / tr）界面随之切换；新增的「必须使用 HTTPS」提示在 6 语下都能正常显示
- [ ] 深色 / 浅色 / 跟随系统三种主题

**E. 出问题时的取证**
- [ ] `adb logcat -s flutter` 抓日志复现（release 包的异常只在 logcat 里，界面上看不到）

### 17.3 定稿声明

以本次交付的 `dist/reins-1.3.4-arm64-v8a.apk`
（SHA-256 `119e206c2a96f6e9e6af50b749fcff4ab0050d13813d26d764be5b6f102ac94d`，
第十轮重建，见 §十八）
为 **Reins 1.3.4（arm64-v8a）稳定最终版**：

- 静态分析 0 问题、测试 154/154 通过；
- 单 ABI、v2 签名（与上一版同证书，可覆盖升级）、16 KB 页大小合规；
- 权限仅 `INTERNET`，无新增权限；
- **传输通道强制 https**：代码层只接受 https、平台层明文开关全部删除、历史明文地址启动即清除；
- 协议、依赖、生成文件、产物与仓库状态已收敛到无历史包袱的干净状态。

**唯一未闭环项**：§17.2 清单 B/C 需要在真机上过一遍（本机无设备与模拟器）。

---

## 十八、第十轮：流结束、会话绑定与依赖清理（2026-10-30）

本轮以代码回归为准，复核流式传输、会话切换、标题生成与删除竞态，修掉 7 处可复现缺陷，
并移除已停止维护的 `notification_centre`。

### 18.1 修复项

| # | 缺陷 | 影响 | 修复位置 |
|---|---|---|---|
| 1 | SSE 的 `[DONE]` 只被跳过，循环继续等连接关闭 | 服务端发出标记后不关闭连接时，回答已完整但界面一直显示"思考中"，直到 60 秒空闲超时后报错，已收到的内容随错误一起丢弃 | `openai_service.dart:240`（`_parseEventStream` 在 `done` 时立即结束并取消订阅），`openai_service.dart:279`（`_parseEventLine` 返回 `(message, done)`） |
| 2 | 非流式回退不校验响应体 | `200` 返回的不是 completion（错误对象、空页）时被当成空回答保存，用户只看到空气泡 | `openai_service.dart:357`（`_decodeCompletion` 校验 `choices`，否则 `invalidResponse`） |
| 3 | 发送时读的是"当前"消息列表，而不是发起请求的会话 | 保存用户消息期间切换会话，请求会带上另一个会话的历史（隐私与回答质量双重问题） | `chat_provider.dart:231`（`sendPrompt`/`regenerateMessage`/`retryLastPrompt` 在首个 await 前快照历史），`chat_provider.dart:257` |
| 4 | 置顶用 `_currentChatIndex` 而不是被发消息的会话 | 在"新会话"页（索引 -1）时触发 `RangeError`，消息发不出去；切到其他会话时会把错误的会话置顶并改变当前选中项 | `chat_provider.dart:448`（`_moveChatToTop(chat)` 按 id 定位，选中项跟随原会话） |
| 5 | 会话删除与流式回答的竞态 | 会话在保存提示词后被删除仍会发起请求；流式中删除会话，迟到的回答会作为孤儿消息写库；错误表残留 | `chat_provider.dart:214`（删除时清理 `_chatErrors`），`chat_provider.dart:257`（会话已删则不启动流、回答不落库） |
| 6 | 标题生成读"当前会话" | 回答期间切换会话时，会话 A 的标题被写到会话 B，且取的是 B 的第一条消息 | `chat_provider.dart:613`（`generateTitleForChat(chat, firstMessage)`，会话已删则跳过最终写入），调用方 `chat_page_view_model.dart:284` |
| 7 | `notification_centre` 0.0.3（pub 已标记 discontinued）只用于一个"开始生成"事件 | 长期供应链负担；该事件本身没有任何不可替代的能力 | `chat_provider.dart:88`（`generationStarts` 广播流）→ `chat_page_view_model.dart:161` → `chat_list_view.dart:51`（订阅/取消）；删除 `NotificationNames` 与依赖，运行时依赖 24 → 23 |

### 18.2 新增/调整的测试

- `test/openai_service_test.dart`：`the done marker ends a connection the server keeps open`；`a json answer without choices is an invalid response`。
- `test/openai_service_http_test.dart`：真实 socket 回归——服务端写完后**保持连接不关闭**，断言在 2 秒配置超时内完成。测试服务端必须 `bufferOutput = false`，否则 `dart:io` 会缓冲到关闭才发送，回归将失去意义（已实测确认）。
- `test/chat_provider_test.dart`：切换会话后请求仍携带本会话历史；删除会话后迟到的回答不落库；标题写到指定会话。`FakeModelClient` 现在记录请求历史并可注入可控流。

### 18.3 验证结果

| 检查 | 命令 | 结果 |
|---|---|---|
| 静态分析 | `flutter analyze` | **No issues found!** |
| 测试 | `flutter test` | **154 通过 / 0 失败**（原 148 + 新增 6） |
| 依赖解析 | `flutter pub get` | 移除 `notification_centre 0.0.3`，仅 1 项变更 |
| Release 构建 | `flutter build apk --release --target-platform android-arm64` | 通过，`build/app/outputs/flutter-apk/app-release.apk` |

### 18.4 产物校验

| 项 | 结果 |
|---|---|
| 交付副本 | `dist/reins-1.3.4-arm64-v8a.apk`（20,585,808 字节） |
| SHA-256 | `119e206c2a96f6e9e6af50b749fcff4ab0050d13813d26d764be5b6f102ac94d` |
| ABI | 仅 `lib/arm64-v8a`（`native-code: 'arm64-v8a'`） |
| 签名 | v2 通过；证书与上一版相同（SHA-256 `b0a1c1c7…a83a2fb`），可覆盖升级 |
| SDK | minSdk 24 / targetSdk 36 |
| 权限 | 仅 `INTERNET`（另有系统自动注入的 `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`） |
| 明文传输 | 清单无 `usesCleartextTraffic`（targetSdk ≥ 28 默认为 false） |
| 16 KB 页对齐 | `zipalign -c -P 16 -v 4` → **Verification succesful** |

### 18.5 未闭环项与已知限制（如实记录）

- **无真机/模拟器**：流式滚动、消息取消、会话切换等 UI 行为仍未人工验证；本轮只覆盖 Dart 层、真实 HTTP 传输与数据库层。
- “生成过程中删除单条消息 / 重新生成”的 UI 边界未在本轮改动，维持原状。
- 进程被系统杀死时，尚未发送的图片附件不会被清理（原状，属操作系统行为边界）。
- 构建时 Flutter 提示 AGP / Kotlin 工具链版本将在后续版本中失去支持（Kotlin 明确要求升级到 ≥ 2.3.20），本轮未升级工具链，构建本身通过。


