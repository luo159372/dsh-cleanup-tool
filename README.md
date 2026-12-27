# dsh-cleanup（便携安装包）

作者：**前FTL土著**  
B站 UID：**515883810**  
主页：https://space.bilibili.com/515883810  
版权：Copyright (c) 2026 前FTL土著

> 这是发布版。代码经过加强混淆，并带有身份标签、发布清单和启动时的完整性自检；请保留 `NOTICE`、`LICENSE` 和本 README 的署名。安装脚本会校验发布清单，修改过的文件不会被安装。

一个 DSH 清理插件：在 **设置 → 清理工具** 中清理 DSH 临时文件、卸载选定的已安装插件、永久删除选定的本地对话，并处理孤立缓存、附件、插件残留和旧备份。

这个文件夹可以直接压缩、复制或作为本地插件安装。安装后 DSH 会以符号链接指向它。

## 包含内容

```
dsh-cleanup/
  package.json
  cordis.patch.yml
  index.js          # Host：临时文件扫描/删除接口（发布版已轻度混淆）
  client.js         # Web UI：设置页（发布版已轻度混淆）
  locale/en.json
  locale/zh.json
  icon.svg
  install.ps1       # 校验 manifest.json 后再安装
  manifest.json     # 发布文件 SHA-256 清单
  LICENSE
  NOTICE
```

无第三方依赖。

适用于提供 `pluginManager` Remote 和 `settings.section` 槽位的 DSH Web 版本（本机为 0.2.2-rc.1）。

## 安装

1. 打开 DSH Web UI 左侧的 **Plugins** 页面。
2. 点 **Add plugin**，填入这个文件夹的绝对路径，例如：
   `C:\path\to\dsh-cleanup`
3. 安装完成后刷新页面，打开 **设置 → 清理工具**。

也可以在有 `dsh` 命令的环境里执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

安装脚本会先校验 `manifest.json` 中每个文件的 SHA-256；如果文件被修改或缺失，会拒绝安装。只校验、不安装：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -VerifyOnly
```

```powershell
dsh plugin add "C:\path\to\dsh-cleanup"
```

或者在当前文件夹运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`install.ps1` 只是调用 `dsh plugin add`；找不到 `dsh` 时会提示改用 UI 安装。

## 卸载

在 DSH 的 **Plugins** 页面卸载 Cleanup 插件即可。卸载后再删除这个文件夹。

## 行为说明

- 删除前会先列出所选分类下的每个临时目录，包括大小、修改时间、重要性、危险性和用途说明。
- 临时文件区点“清理”，插件区点“删除”，各自弹出确认框；确认后才会执行。
- 首次应用会弹出免责声明，必须选择接受或拒绝；拒绝会停用本插件。
- 首次启动同时执行文件哈希自检：文件与 `manifest.json` 一致时只提示一次；发现被修改或无法检查时，每次启动都会警告，并要求额外勾选后才能继续。
- 这是哈希自检，不是私钥签名；如果修改者同时改写 `manifest.json`，自检可能被绕过。
- 仓库包含 `.gitattributes`，避免 Windows 克隆时转换换行符导致发布清单校验失败。
- **对话**：列出本地对话，可多选；点击“显示子对话”可把子代理会话也列出来。正在使用的对话也可以删除，但会再额外确认一次。
- 对话可先“导出选中”为 JSON；删除确认框默认勾选“删除前先导出选中对话”，导出失败会中止删除。
- **残留文件**：位于“临时文件”卡片下方，打开页面时自动扫描；也可用顶部“扫描”按钮统一刷新。可扫描/修复孤立投影缓存和工作区失效引用，清理未被任何会话引用的附件，删除当前依赖图无法到达的插件残留包，删除 7 天前的 `backup-*` 旧备份。扫描不完整时禁止清理附件/插件残留。
- 对话输入框发送按钮旁有垃圾桶图标入口，点击会自动打开设置里的“清理工具”；页面左侧有临时/插件/对话/格式化的快速跳转。
- 对话删除不可恢复，且不会删除工作区里的文件；使用中的对话会额外确认。
- 扫描系统临时目录中以 `dsh-` 或 `liveshare-worker-` 开头的目录。
- 10 分钟内仍在使用的临时目录会标记为“自动保留”，不会删除；`dsh-acl-locks` 不会被删除。
- 插件卸载调用 DSH 官方的 `pluginManager`，需要当前 profile 有写入权限。
- 删除不可撤销，不会进入回收站。
