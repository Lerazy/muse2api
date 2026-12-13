# muse2api 便携版（Windows / macOS 通用）

把 muse.ai 包成 OpenAI 兼容接口的本地服务：`/v1/images/generations`、`/v1/videos`、`/v1/chat/completions` 等。
这一份是**跨平台便携版**：代码里没有写死任何一台机器的路径，Windows 和 macOS 克隆下来直接跑。

---

## 一、装之前先确认两件事

1. **Python 3.10 或更新版本**
   - Windows：到 python.org 下载安装，安装界面**必须勾选 `Add python.exe to PATH`**
   - macOS：`python3 -V` 看看，没有就 `brew install python@3.13`
2. **本机装了 Chrome 或 Edge**（程序要用它登录 muse.ai）
   - 会自动探测，不用手动填路径；探测不到才需要改 `.env`

ffmpeg 可选，只影响视频缩略图，没有也能正常出图出片。

---

## 二、启动（两条命令都不用记，双击即可）

### Windows

双击 **`start.bat`**。

首次运行会自动：建虚拟环境 → 装依赖（1~2 分钟）→ 复制配置 → 启动。
看到 `Uvicorn running on http://127.0.0.1:18610` 就成功了。

> 关掉那个黑窗口 = 服务停止。想后台常驻，可以把这个 bat 做个快捷方式放进启动项。

### macOS

双击 **`start.command`**。

第一次可能被系统拦一下：右键 → 打开 → 仍要打开。或者终端里执行一次：

```bash
chmod +x start.sh start.command
./start.sh
```

Linux 一样用 `./start.sh`。

---

## 三、第一次使用

1. 启动日志里会有一行 `🔑 未检测到 MUSE2API_KEY，已自动生成初始密钥: m2a_...`
   这个 Key 同时写进了 `.env` 的 `MUSE2API_KEY`，随时能查。
2. 浏览器打开管理页（把 KEY 换成你的）：

```
http://127.0.0.1:18610/admin?key=m2a_你的密钥
```

3. 在管理页里导入 muse.ai 的 cookie（用 `extension/` 目录里的浏览器插件，或 `tools/get_muse_cookie.py`）。
   一个账号都没有的时候，生成会报「没有可用账号」。

管理页地址、API 地址、Key 三样齐了，就能接任何 OpenAI 格式的客户端。

---

## 四、配置怎么改

所有配置都在 **`.env`**（首次启动自动从 `.env.example` 复制）。改完重启生效。

最常改的三个：

| 配置 | 说明 |
|---|---|
| `MUSE2API_HOST` | 默认 `127.0.0.1` 只本机可用；要让局域网别的设备访问改成 `0.0.0.0` |
| `MUSE2API_PORT` | 默认 18610，被占用就换一个 |
| `MUSE2API_HOME` | 数据放哪。留空 = 程序目录下的 `data/`；Windows 想放 D 盘就填 `D:\muse2api-data` |

数据都在 `data/` 里：`accounts.json`（账号与 cookie）、`media/`（生成的图/视频）、`tasks.json`（任务记录）。
**换电脑或重装前，备份整个 `data/` 就等于备份了一切。**

> 填了 `MUSE2API_HOME` 之后，密钥会自动存到那个目录下的 `.env` 里；
> 程序目录的 `.env` 仍然生效（两边同时有同一个配置时，数据目录优先），所以端口、Chrome 路径这些照旧在这里改。

---

## 五、换电脑 / 新机器怎么装

```bash
git clone https://github.com/Lerazy/muse2api-portable.git
cd muse2api-portable
```

然后 Windows 双击 `start.bat`，macOS 双击 `start.command`。

把旧机器的 `data/` 整个拷到新机器的同目录下，账号和登录态就跟着过去了
（cookie 有时和出口 IP 绑定，换了网络可能要在管理页重新导入一次）。

---

## 六、跨平台都改了什么

原版能跑，但路径和编码是按 Linux/macOS 写的。这一版做了这些事，保证 Windows 不出错：

- Chrome 探测补齐 Windows 的**仅当前用户安装**路径（`%LOCALAPPDATA%`）和 Edge，macOS 补上 Chromium / Edge
- `/snap/bin` 只在 snap 真实存在时才进 PATH，不再往 Windows 塞无效路径
- 所有文本读写显式 `encoding="utf-8"`，避免 Windows 默认 GBK 解码中文报错
- 子进程调 git 时强制 UTF-8 解码，防止中文提交信息触发 `UnicodeDecodeError`
- ffmpeg 可配置（`MUSE2API_FFMPEG`），找不到就优雅降级，不影响生成
- 启动脚本自动建虚拟环境、装依赖、生成配置，并统一 `PYTHONUTF8=1`
- 管理页「检查更新」默认指向本仓库，不会把便携版的改动冲掉
- 默认监听地址改为 `127.0.0.1`（原版是 `0.0.0.0` 即对局域网开放）；要共享再手动改回
- `.env` 支持「数据目录 + 程序目录」合并读取，数据目录挪到别的盘后配置依然生效

---

## 七、常见问题

**端口被占用**：`MUSE2API_PORT` 换一个，比如 18611。

**提示找不到浏览器**：`.env` 里填 `MUSE2API_CHROMIUM=` 完整路径。
Windows 常见位置：`C:\Program Files\Google\Chrome\Application\chrome.exe`
macOS：`/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`

**Windows 防火墙弹窗**：只本机用的话选「取消」也能用；要让局域网访问才需要允许。

**生成的视频没有预览图**：没装 ffmpeg，不影响下载和播放。

**项目路径别太深、别有特殊符号**（尤其是 Windows），放到 `D:\muse2api` 这种短路径最稳。

---

## 八、说明

- 这是 [czg86389-hub/muse2api](https://github.com/czg86389-hub/muse2api) 的便携改造版，基于 v1.6.11，遵循原项目 AGPL-3.0 协议。
- 本项目不存储、不提供任何影视/图片内容，只做接口适配；账号与内容合规由使用者自行负责。
- 仓库不含任何账号、cookie、密钥；`.env` 与 `data/` 已在 `.gitignore` 中排除。
