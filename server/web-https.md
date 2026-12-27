# Rewire 网页与手机安装

同一局域网内，电脑沿用 [47663 对话入口](http://192.168.1.11:47663/)，点侧栏底部的「⋯」→「下载代理」获取 Windows x64 版。浏览器提供安装提示时，菜单中也会显示「添加到主屏幕」。手机无需运行代理。[PWA 安装](https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps/Guides/Making_PWAs_installable)使用 [47664 HTTPS 入口](https://192.168.1.11:47664/)。

## 桌面浏览器

需要录音时，请先用可信的 HTTPS 入口打开会话并允许麦克风权限。HTTP 页面点麦克风会提供 HTTPS 入口，当前标签页的草稿不会跟随跳转。

- 点侧栏顶部 Rewire 标识右侧的按钮收起侧栏，点页面左上角的按钮重新展开。窗口较窄时，左上角的按钮打开全屏会话列表。
- 点侧栏主机名可在右侧查看主机状态。点「返回会话」、按 Esc 或直接选会话返回。主机旁的「＋」用于新建会话。
- 会话顶栏右侧依次是模型、上下文用量和暂停或继续按钮。Pi 按厂商选择模型。收起侧栏后，等待数量显示在会话名旁。
- 在输入框里按 Ctrl + V 或 ⌘ + V 粘贴文字、截图或浏览器提供的文件，也可点左下角「＋」多选文件。只有文件路径文字时会按原文粘贴。每条最多 16 个附件（含录音），普通文件合计最大 8 MiB。
- 点麦克风录音，可以暂停、继续、取消或结束并插入。录音和文件在光标处插入，发送前可删除或试听。切换会话会结束当前录音并把草稿留在原会话。刷新或关闭页面会丢失未发送的草稿。
- Enter 发送，Shift + Enter 换行。文字、文件和语音按排列顺序一起提交。点历史消息中的语音条可回放，点文件名可下载。
- 点输入框上方的活动条查看步骤与耗时，点输入框上沿的短条查看队列。「取消本次」只停止当前调用，已完成的操作保留。

### 置顶会话

在桌面或手机网页的会话列表中，点普通会话右侧的「⋯ → 置顶会话」。会话名旁会出现图钉。每台电脑可以置顶多个会话，最近置顶的排在这台电脑的列表最前面。点「⋯ → 取消置顶」即可恢复原来的排序。

置顶状态由服务端记录，各网页和 [Windows 代理](../Windows.md#置顶会话)（v0.26.0 及以上）共享。旧版代理保留原来的列表顺序。通过网页调整顺序需要写入权限。运行中的会话和离线电脑上的会话也能置顶，操作不会切换当前对话。归档时自动取消置顶，移回列表后按普通会话排列。

### 归档和移回会话

桌面浏览器中，把鼠标移到会话上，或用 Tab 聚焦这一行，点右侧的「⋯」再选「归档会话」。操作后可立即撤销。侧栏底部的「已归档」按电脑列出会话，点开可查阅记录，点「移回列表」即可继续使用原会话。已归档的会话仍占用原来的名称。当前标签页的草稿会保留到页面关闭或刷新。

归档状态由共享镜像管理，所有设备同步。桌面网页和 Windows 代理（v0.25.0 及以上）可归档和移回会话。手机网页的会话行菜单只提供置顶和取消置顶。主会话始终保留。会话有任务正在运行、排队、暂停待续或收尾时不能归档。空闲时即使电脑离线也可整理会话。

归档期间服务端拒绝新的聊天、语音重试和程序调用，恢复后不会补跑。历史、附件、执行器设置、线程关联和暂停状态都保留。读写权限沿用现有设置。

## 第一次用手机打开

1. 从可信来源取得本次部署的公开根证书。可通过 [局域网下载](http://192.168.1.11:47663/rewire-ca.cer) 取得候选文件。此链接是明文 HTTP，请通过已确认的独立渠道核对完整 SHA-256 指纹。可在「Rewire 对话 · 手机安装与验收」制品中选取下载的文件，在本地逐字节比对。无法确认来源或内容时不要安装。
2. 仅在设备允许且确认信任该证书时操作。安装根证书会影响设备的信任设置。iPhone 在 Safari 下载后，安装描述文件并按 [Apple 的证书说明](https://support.apple.com/zh-cn/102390) 开启该证书的完全信任。Android 在系统设置里搜索「安装证书」，按设备提示导入 CA 证书。不同设备的菜单可能不同，参阅 [Google 的证书管理说明](https://support.google.com/pixelphone/answer/2844832?hl=zh-Hans)。
3. 打开上面的 HTTPS 地址。如果仍显示证书警告，停止操作并检查地址、手机时间与信任设置。点「更多 → 添加到主屏幕」。[iPhone](https://support.apple.com/zh-cn/guide/iphone/iphea86e5236/ios) 从 Safari 分享菜单添加，[Android](https://support.google.com/chrome/answer/9658361?co=GENIE.Platform%3DAndroid&hl=zh-Hans) 可用 Chrome 提示或菜单安装。独立窗口会隐藏此入口。

## 手机查看主机状态

点顶栏、会话列表或会话详情里的主机名，可查看系统、代理版本、CPU 和内存曲线、磁盘用量及 Codex 周额度。Linux 主机还会显示交换区。点右上角的「×」返回原处。点会话名仍打开会话详情，列表里主机旁的「＋」仍用于新建会话。

主机需运行 0.23.0 或更高版本的代理。有写入权限的页面通过 `web-host` 按主机的主会话编号读取数据。面板在前台打开时约每两秒刷新一次，关闭或切到后台即停止请求。主机状态只包含代理上报的资源摘要和额度信息，账号仅显示八位标记。只读设备无法读取这些数据。运行 `node server/test-web-phone-host.cjs` 可用模拟数据检查手机布局与交互。

## 手机活动条

手机上的每个会话都按远端会话显示。点输入框上方的活动条查看步骤和用时，连续完成的同类操作可以点开逐条查看。向上翻看后，点「回到最新」恢复跟随。点输入框上沿的短横条查看调用队列。执行节点支持暂停时，可在活动条或队列中点「取消本次」。已完成的操作会保留，排队顺序和会话暂停状态不变。

有写入权限的页面通过 `web-activity` 按需读取当前调用的摘要，进度说明统一显示为「更新进度」。手机无法读取本机线程记录。只读页面或不支持活动转发的执行节点保留基本状态提示。

## 手机语音与附件

在有写入权限的手机上，点输入框左下角的「＋」选择文件，点发送键左侧的麦克风录音。右上角「更多」菜单里的「暂停会话」和「继续会话」控制会话。录音条里的暂停键只控制录音。

麦克风需要浏览器认可的安全连接和录音权限。HTTP 页面会提供 HTTPS 入口，不会自动切换或带走草稿。暂停录音、进入后台或离开会话时都会释放麦克风。录音插入后仍可试听或移除，点发送才上传。网页可在同一会话中回放原音、下载文件，原始录音发给讯飞转录，浏览器不接收转录正文。

桌面和手机网页通过同一个 `/node/sessions` 和 `chat-controls-v1` 提交。只有带 `X-Rewire-Upload: block-v1` 的 `web-block` 可使用 530000 字符的 JSON 上限，其他请求保持 65536。每块最多 384 KiB 原始数据。上传按当前连接、上下文、来源设备、会话和请求编号区分，服务端核对位置、类型、总长和偏移。仅在 `web-send` 核验整条消息后入队。未提交的块可用 `web-discard` 丢弃，闲置 5 分钟后清理。回放与下载使用 `web-media` 分块读取，转录重试使用 `web-retry`。这些请求需要网页写入权限。服务端只在当前会话查找附件。

编辑网页活动、语音附件或聊天页面后，按[网页资源核对](../README.md#网页资源核对)准备输入，再运行 `python3 -B server/sync-session-web.py`。核对 `server/src/Rewire-Home/RwHomePage.class.st` 中的 `chatLayout`、`chatStyles`、`chatScript`、`script` 四个方法并同步到对应的 `server/tonel/` 类。用 `node server/test-web-phone-activity.cjs`、`node server/test-web-phone-media.cjs`、`node server/test-web-phone-host.cjs` 和 `node server/test-web-phone.cjs` 运行桌面与手机隔离浏览器测试。用 `server/test-web-media.st` 检查服务端混排、分块和权限。测试不调用实际转录服务。

## 开发期网页权限

局域网内所有设备都可以读取节点会话，包括已离线节点的历史和调用队列。当前部署在开发期打开网页读写，手机和电脑不用登记 IP 就能在已就绪的电脑上新建会话、调整模型、思考强度和 Fast，也能发消息、暂停、继续或开启新上下文。切回名单模式后，名单外设备只能查看会话和当前配置。任务在目标电脑上以当前用户的完整权限执行。仅限可信开发网段，不得转发到公网。证书只负责验证 HTTPS 服务。

使用 `Rewire relay webChatScope` 和 `Rewire relay executionPeers` 查看当前网页权限和设备名单。`Rewire relay executionPeers: Rewire relay executionPeers webChat: 'devices'` 把网页写入改回名单模式。最后一个参数改为 `'lan'` 可启用开发网段写入。更新设备名单时将第一项参数换为核对过的完整地址数组。两个设置一起在内存中生效，重启后恢复部署镜像中的设置。保留当前管理设备的地址以免失去管理入口。

该设置只影响 47663 和 47664 的网页会话。同源校验、目标会话校验和请求去重照常生效。代理注册、MCP 和原 HTTP 接口 `/node/main` 始终检查镜像中的设备名单。

浏览器只在当前标签页的 sessionStorage 记录所选会话 ID。草稿在页面内存中。切换 HTTP 与 HTTPS、刷新或关闭页面前，先复制未发送的文字。

Service Worker 只在浏览器报告离线、直接打开根路径且网络请求失败时给出重连页。联网、状态未知和带查询参数的导航都交给浏览器处理。“重新连接”打开 [直接重试入口](https://192.168.1.11:47664/?reconnect=1)，让浏览器显示实际连接错误。旧版离线页仍出现时，可在新的隐私标签页打开同一地址。遇到证书警告请停止访问，按上面的安装说明核对。Service Worker 不缓存记录、请求、安装包或 API 响应，也不会在后台重发消息。运行 `node server/test-web-sw.cjs` 可离线验证这些分支。

## 服务组成

- `rewire.service` 运行共享 Pharo 镜像。HTTP、MCP、代理入口仍为 `192.168.1.11:47663`，使用原有设备权限。网页专用 HTTP 监听器只绑定 `127.0.0.1:47665`。
- `rewire-web.service` 运行项目内的 Nginx，在 `192.168.1.11:47664` 接收局域网 TLS 连接，仅代理对话页、PWA 资源、公开 CA、当前 Windows 下载与 `/node/sessions`。未开放 `/agent`、`/mcp`、`/health` 或 `/node/main`。保持原 HTTPS 地址和证书即可继续使用已安装的 PWA。
- Nginx 保留带端口的 Host 和 Origin，用连接地址覆盖 X-Real-IP，并用本机凭据覆盖 X-Rewire-Bridge。Pharo 对每个请求核验回环来源、凭据和设备网段，再执行原有同源及会话检查。保留 `X-Rewire-Access`、`X-Rewire-Chat-Scope`。避免将请求转到通用端口 47663。
- 两个运行进程都不需要 Python。Windows 接口测试及离线签发工具仍使用 Python。不要在日志或工单中输出 `nginx -T`、私有 include 或任何私钥。

### 项目内的文件

| 位置 | 用途 |
|---|---|
| Windows `D:\Rewire\server\src\` | 当前 4 个包的 Tonel 源码 |
| Windows `D:\Rewire\server\nginx\` | Nginx 模板和 `public/rewire-ca.pem` 公开证书 |
| Ubuntu `~/Rewire/vm/` | Pharo 虚拟机和运行库 |
| `~/Rewire/workbench/` | 当前镜像、代码变更记录、Pharo 源码和主服务定义。镜像内含服务端业务数据、网页、PWA 资源和当前代理安装包 |
| `~/Rewire/nginx/` | Nginx、配置、`prepare.sh`、运行目录、日志和网页服务定义 |
| `~/Rewire/nginx/tls/` | Nginx 读取 `server.pem`，`prepare.sh` 和 Rewire 启动时共用 `relay.key`。此目录不通过网页提供。仅 `rewire-ca.cer` 和 `rewire-ca.pem` 可分发。目录 0700，文件 0600。保持 `server.pem` 和 `relay.key` 在服务器本地 |

## 更新与回退

Ubuntu 用户级服务使用以下两个链接。主服务随用户管理器启动，按 `Wants=rewire-web.service` 启动 Nginx。原先的发布目录、版本覆盖项和逐版加载步骤已经退役，Windows 上按历史版本号组织的脚本仅供查阅。

```text
~/.config/systemd/user/rewire.service      → ~/Rewire/workbench/rewire.service
~/.config/systemd/user/rewire-web.service  → ~/Rewire/nginx/rewire-web.service
```

开发阶段，Rewire 没有自动或手动保存镜像的入口。运行时的聊天、会话、线程绑定、配置和在线代码变更只在内存中生效。重启会重新加载 `workbench/Rewire.image`，清除旧连接和任务租约，代理需要重新登记。外部操作可能已经执行，而部署镜像里没有对应的记录或去重编号。重新提交前先核对实际执行情况。

更新时从当前部署镜像制作独立副本，在副本上应用源码并用 Pharo 生成新镜像，保持 `.changes` 和 `.sources` 配套。另用测试副本验收。切换前暂停写入并等任务结束，核对运行时新增的数据，先迁移需要保留的内容。不要用包含测试数据的镜像覆盖部署镜像。验收期间临时保留原配套文件。直接修改 Windows 工作区的文件不会自动更新服务。

将 Windows 项目中的 `server/test-image-storage.py` 复制到 Ubuntu，运行 `python3 -B test-image-storage.py ~/Rewire`。脚本在临时目录准备隔离镜像，只监听本机回环地址的 47667 和 47669 端口。测试覆盖会话、路由、设置、重复提交和上下文切换，检查运行时镜像文件保持不变，重启后新增记录消失且旧租约失效。结束时清理测试副本。

在 Ubuntu 端检查服务与 HTTPS。

```bash
cd "$HOME/Rewire"
systemctl --user is-active rewire.service rewire-web.service
nginx/sbin/nginx -p "$PWD/nginx/" -c nginx.conf -t
curl --noproxy '*' --cacert nginx/tls/rewire-ca.pem -fsS https://192.168.1.11:47664/manifest.webmanifest
```

在 Windows 项目根目录执行 `python.exe -B agent/test_pwa.py server/nginx/public/rewire-ca.pem lan` 和 `python.exe -B agent/test_lan.py`。若网页采用设备名单模式，把最后的 `lan` 改为 `devices`。服务端安装的 Nginx 由项目单独维护，更新时从 Ubuntu 软件源取得适用的二进制并在项目内验证。完成后清理临时解包目录。

## 证书轮换

用 `openssl x509 -in ~/Rewire/nginx/tls/server.pem -noout -enddate` 核对有效期。根证书 DER 指纹可通过 `sha256sum ~/Rewire/nginx/tls/rewire-ca.cer` 独立核对。

完整换发时，先在新私有目录离线生成凭据。将新公开根证书同步到准备部署的镜像中 `RwHomePage webResources` 的 `/rewire-ca.cer`、Windows 验收证书和手机安装说明。维护窗口内切换证书、镜像及凭据，重新启动主服务与网页服务。核对手机和服务器所用证书指纹，验证后再移除停用的旧证书。
