# 签名密钥更换与迁移说明（2026-12-02）

## 为什么要换签名

原发布密钥 `android/keystore/reins-release.jks` 和明文口令 `android/key.properties`
随源码一起暴露，不能继续视为安全。本次已生成全新发布密钥，旧密钥立即作废。

## 新旧证书对比

| | 旧证书（已作废） | 新证书（本次启用） |
|---|---|---|
| 别名 | reins | reins2026 |
| DN | CN=Reins, OU=App, O=Reins, L=Shenzhen, ST=Guangdong, C=CN | CN=Reins, OU=App, O=Reins, L=Shenzhen, ST=Guangdong, C=CN |
| SHA-256 | B0:A1:C1:C7:50:2C:0E:F3:6A:C6:5E:D3:D5:05:76:BF:16:66:B4:E8:23:85:92:6B:83:1C:8C:19:6A:83:A2:FB | 48:F5:34:17:D8:A5:6D:FF:74:FB:4E:00:F8:9D:19:0D:A7:B7:80:A6:9B:7C:EE:FD:F2:17:5B:07:3E:A6:A3:31 |
| 算法 | RSA 4096 / SHA384withRSA | RSA 4096 / SHA384withRSA |
| 有效期 | 2026-10-21 ~ 2056-10-13 | 2026-12-02 ~ 2056-11-26 |

新密钥文件：`android/keystore/reins-release-2026.jks`（被 `.gitignore` 的 `*.jks` 排除）

## 版本号

- `pubspec.yaml`: `version: 1.3.4+2`
- 最终 arm64-v8a APK: versionName `1.3.4`，versionCode **`2002`**
- 说明：使用 `--split-per-abi` 时，Flutter 会为每个 ABI 的 versionCode 加前缀
  （armeabi-v7a=1002、arm64-v8a=2002、x86_64=4002，基础 build number 为 2）。
  我们只保留 arm64-v8a 包，因此它的 versionCode 是 2002，大于手机上旧版的 1。

## 构建方法

签名口令不再写入源码，保存在源码目录之外：

```
%LOCALAPPDATA%\ReinsSigning\signing.env
```

内容为三行环境变量：

```
REINS_KEY_ALIAS=reins2026
REINS_STORE_PASSWORD=<28 位随机口令>
REINS_KEY_PASSWORD=<28 位随机口令>
```

该文件已设置仅当前 Windows 用户可访问。构建时先在 PowerShell 里把口令注入当前进程，再调用工具链的出包脚本：

```powershell
Get-Content "$env:LOCALAPPDATA\ReinsSigning\signing.env" | ForEach-Object {
  if ($_ -match '^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
    [Environment]::SetEnvironmentVariable($Matches[1], $Matches[2], 'Process')
  }
}
powershell.exe -NoProfile -ExecutionPolicy Bypass -File D:\Toolchain\build.ps1 -ProjectRoot 'D:\reins\reins-2.3.2'
```

`D:\Toolchain\build.ps1` 会依次执行 `pub get`（离线优先 + 锁定）→ `analyze` → `test` →
`flutter build apk --release --target-platform android-arm64` → aapt2 校验。
产物在 `build\app\outputs\flutter-apk\app-release.apk`（单 ABI）；交付时再复制到
`dist\reins-1.3.4-arm64-v8a-newsig-20261206.apk`。

> 注意：原项目内的 `build_release.ps1` 已删除。它原来用 `--split-per-abi` 并只保留 arm64-v8a；
> 现在改由 `build.ps1` 的 `--target-platform android-arm64` 产出单架构包，脚本会用 aapt2 校验 ABI。
> `android/app/build.gradle` 里的 `ndk.abiFilters 'arm64-v8a'` 目前仍是注释状态，
> 若发现产物出现多 ABI，再取消注释。

> 注意：`android/key.properties` 现在只保存 keystore 路径，不再含任何口令。
> 换台机器构建时，需要先在新的用户目录下创建同样的 `signing.env` 并把
> `reins-release-2026.jks` 拷贝过去。

## 已安装手机端必须做的事

Android 不允许用不同签名的包覆盖安装同一个应用。因此：

1. **先备份聊天数据**（如果开启了云备份，聊天数据库会备份；但 `settings.hive`
   按备份规则被排除，不会备份 API Key）。
2. **卸载手机上的旧版 Reins**（这也会清除本地应用数据）。
3. 安装 `dist\reins-1.3.4-arm64-v8a-newsig-20261206.apk`。
4. **重新填写 API Key 和 API 地址**（旧数据不会随新签名自动继承）。

## 安全注意事项

- 旧密钥 `reins-release.jks` 与旧口令即使仍留在磁盘上，也应视为已泄露，
  不要再用于任何新包签名。
- 不要再把 `signing.env`、`*.jks` 或任何口令文件放进源码目录或发给他人。
- 如果之前把旧源码发给过别人，对方理论上可以签出“看起来一样”的假包。
  请只从可信渠道获取安装包，并用上面的 SHA-256 指纹核对签名。
- 安装新包后可用以下命令核对签名：

```
D:\Toolchain\android-sdk\build-tools\36.0.0\apksigner.bat verify --print-certs <APK路径>
```
