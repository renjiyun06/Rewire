# Rewire 网页与手机安装

已启用 Web 账号的服务使用 [HTTPS 登录入口](https://192.168.1.11:47664/)。原来的 [HTTP 首页](http://192.168.1.11:47663/) 会转到 HTTPS。手机与电脑使用相同的账号，手机无需运行代理。首次连接请先[核对局域网证书](#第一次用手机打开)。

## Web 账号

一套服务有一位系统拥有者。拥有者登录后可以打开原有工作区，操作仍受设备写入范围限制。普通用户登录后只能看到自己的账号和“暂无可访问的内容”。只知道会话编号无法看到标题、历史、附件或执行状态，也无法发送请求。系统不开放自助注册。

桌面浏览器点侧栏底部的「⋯」可退出登录或下载代理。手机从首页右上方或会话的「更多」退出。登录最长保留 12 小时。退出会同时让这个浏览器的其他标签页重新登录，不会停掉已发出的任务。刷新、退出或切换账号前请先保留草稿。首次启用时请关闭或刷新所有旧页面，之前已经显示的内容无法远程收回。

**账号同时用于 Rewire 网页、PWA 和 0.28.0 起的 Windows 桌面窗口。** 网页与桌面各自登录。旧版 HTTP 网页会话接口关闭。Windows 后台接单、Ubuntu 代理、MCP 和独立的画布服务网关仍使用各自的接入方式。保留原有的可信网络边界，不要把代理和 MCP 端口开放给不受信任的设备。

### 在已有部署上启用

以下步骤适用于配置好 HTTPS 的 Ubuntu 服务，依赖 `libsodium.so.23`。使用运行服务的本机账号，在项目根目录执行。用户名可用字母、数字、点、下划线和短横线。将示例中的 `example-owner` 和 `example-member` 换成实际用户名。密码从终端隐藏输入。

```sh
python3 -B server/web-users.py owner example-owner
mkdir -p ~/.config/systemd/user/rewire.service.d
ln -s "$PWD/server/rewire-web-users.conf" ~/.config/systemd/user/rewire.service.d/40-web-users.conf
systemctl --user daemon-reload
```

首次设置只允许执行一次 `owner`。后续用 `python3 -B server/web-users.py add example-member` 增加普通用户，或用 `python3 -B server/web-users.py passwd example-member` 修改已有密码。账号文件 `workbench/web/users.json` 仅服务账号可读写，位于 Git 跟踪范围外。它保存唯一拥有者的用户名和各账号的 [Argon2id 密码哈希](https://doc.libsodium.org/password_hashing/default_phf)。不要发布此文件。

服务启动时通过 `server/start-with-web-users.st` 载入账号和网页代码。账号配置读取失败时，网页返回 503，代理仍可连接。要在运行中启用或更新账号，在该服务端的 Pharo 镜像中求值以下表达式。重新加载会让原有网页登录失效，无需重启或保存共享镜像。

```smalltalk
Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-web-users.st') contents
```

凭据只经 HTTPS 提交。服务器校验来源、登录状态和拥有者身份，使用 [Secure、HttpOnly 和 SameSite Cookie](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html) 标识登录。短时间内多次登录失败会限流。运行 `python3 -B server/test-web-users.py` 可在一次性回环镜像验证访问边界。加 `--browser` 可用项目内 Nginx、OpenSSL 和 Playwright Core 的 Chromium、WebKit 验证桌面与手机页面。

## 桌面浏览器

需要录音时，请用可信的 HTTPS 入口打开会话并允许麦克风权限。

- 点侧栏顶部 Rewire 标识右侧的按钮收起侧栏，点页面左上角的按钮重新展开。窗口较窄时，左上角的按钮打开全屏会话列表。
- 点侧栏主机名可在右侧查看主机状态。点「返回会话」、按 Esc 或直接选会话返回。主机旁的「＋」用于新建会话。
- 会话顶栏右侧依次是模型、上下文用量和暂停或继续按钮。Pi 按厂商选择模型。收起侧栏后，等待数量显示在会话名旁。
- 在输入框里按 Ctrl + V 或 ⌘ + V 粘贴文字、截图或浏览器提供的文件，也可点左下角「＋」多选文件。只有文件路径文字时会按原文粘贴。每条最多 16 个附件（含录音），普通文件合计最大 8 MiB。
- 点麦克风录音，可以暂停、继续、取消或结束并插入。录音和文件在光标处插入，发送前可删除或试听。切换会话会结束当前录音并把草稿留在原会话。刷新或关闭页面会丢失未发送的草稿。
- Enter 发送，Shift + Enter 换行。文字、文件和语音按排列顺序一起提交。点历史消息中的语音条可回放，点文件名可下载。
- 点输入框上方的活动条查看步骤与耗时，点输入框上沿的短条查看队列。「取消本次」只停止当前调用，已完成的操作保留。

### 桌面网页的会话分组

在主机旁点「＋ → 新建分组」。把鼠标移到分组上，点「⋯」可以在里面新建会话、建子分组、重命名、移动或解散分组。点分组名展开或折叠，浏览器会记住折叠状态。解散前会提示确认，会话和子分组会移到上一级。

按住会话或分组直接拖动，在目标行上半部或下半部松开，按横线指示插到它的前面或后面。横线的缩进表示目标层级。拖到分组名中央，整行高亮时松开即可移入。拖到主机名上可移回主机下。靠近列表边缘时会自动滚动，拖到列表外松开可取消。移动分组会连同其中的会话和子组一起移动。

主会话也能排序，没有分组也可以直接拖动。用 Tab 聚焦后，按 Alt + ↑ 或 Alt + ↓ 可在同一层移动一行。也可以在会话的「⋯ → 移动到分组」里选目标位置。每条会话只有一个位置。分组只改变列表里的归类，不创建磁盘目录，不改变会话的工作目录、上下文或运行状态。

分组和排序保存在服务端的主机对象上，各桌面网页共享。只有可写设备才能调整分组和顺序。归档会话移回时保留分组，若分组已解散则按解散时的位置恢复。手机网页和桌面代理继续显示平铺列表。

### 置顶会话

在手机首页或「切换会话」菜单中，点会话右侧的「⋯ → 置顶会话」。会话名旁会出现图钉。每台电脑可以置顶多个会话，最近置顶的排在这台电脑的列表最前面。点「⋯ → 取消置顶」即可恢复原来的排序。

桌面网页使用独立的拖动顺序。置顶状态由服务端记录，手机网页和 [Windows 代理](../Windows.md#置顶会话)（v0.26.0 及以上）共享。每台电脑的主会话也参与置顶排序，Windows 代理从 v0.26.1 起支持在「⋯」里操作主会话。通过网页调整顺序需要写入权限。运行中的会话和离线电脑上的会话也能置顶，操作不会切换当前对话。归档时自动取消置顶，移回列表后按普通会话排列。

### 归档和移回会话

桌面浏览器中，把鼠标移到会话上，或用 Tab 聚焦这一行，点右侧的「⋯」再选「归档会话」。操作后可立即撤销。侧栏底部的「已归档」按电脑列出会话，点开可查阅记录，点「移回列表」即可继续使用原会话。已归档的会话仍占用原来的名称。当前标签页的草稿会保留到页面关闭或刷新。

归档状态由共享镜像管理，所有设备同步。手机网页、桌面网页和 Windows 代理（v0.25.0 及以上）均可归档和移回会话。主会话始终保留。会话有任务正在运行、排队、暂停待续或收尾时不能归档。空闲时即使电脑离线也可整理会话。

归档期间服务端拒绝新的聊天、语音重试和程序调用，恢复后不会补跑。历史、附件、执行器设置、线程关联和暂停状态都保留。读写权限沿用现有设置。

## 第一次用手机打开

1. 从可信来源取得本次部署的公开根证书。可通过 [局域网下载](http://192.168.1.11:47663/rewire-ca.cer) 取得候选文件。此链接是明文 HTTP，请通过已确认的独立渠道核对完整 SHA-256 指纹。可在「Rewire 对话 · 手机安装与验收」制品中选取下载的文件，在本地逐字节比对。无法确认来源或内容时不要安装。
2. 仅在设备允许且确认信任该证书时操作。安装根证书会影响设备的信任设置。iPhone 在 Safari 下载后，安装描述文件并按 [Apple 的证书说明](https://support.apple.com/zh-cn/102390) 开启该证书的完全信任。Android 在系统设置里搜索「安装证书」，按设备提示导入 CA 证书。不同设备的菜单可能不同，参阅 [Google 的证书管理说明](https://support.google.com/pixelphone/answer/2844832?hl=zh-Hans)。
3. 打开上面的 HTTPS 地址。如果仍显示证书警告，停止操作并检查地址、手机时间与信任设置。点「更多 → 添加到主屏幕」。[iPhone](https://support.apple.com/zh-cn/guide/iphone/iphea86e5236/ios) 从 Safari 分享菜单添加，[Android](https://support.google.com/chrome/answer/9658361?co=GENIE.Platform%3DAndroid&hl=zh-Hans) 可用 Chrome 提示或菜单安装。独立窗口会隐藏此入口。

## 手机切换会话和查看主机状态

手机在新标签页打开 Rewire 时，如果有多台主机，首页会显示在线主机数和会话总数。点会话行直接进入对话，上滑可以看完整列表。横屏时列表在右侧。点主机名查看状态，点旁边的「＋」新建会话。系统开启「减少动态效果」时，首页的光轨保持静止。

刷新当前标签页会回到上次选中的会话。如果只有一台主机且有主会话，首次打开会直接进入主会话。要看首页，可以在手机浏览器新开一个空白标签页，输入同一个地址。

点顶栏会话名或下箭头，底部会弹出「切换会话」菜单。左侧的 Rewire 图标仅作标识。菜单按主机分组，与 Windows 代理共享置顶顺序，图钉标出已置顶的会话，对勾标出当前会话。长列表可上下滑动，隐藏滚动条。点会话名即可切换，点菜单外或右上角的「×」可直接收起。点「更多 → 会话详情」查看会话状态、模型和用量。

在首页或「切换会话」中，点会话右侧的「⋯」，可以置顶或取消置顶。普通会话还可以归档。归档后可立即点「撤销」。点列表底部的「已归档」可查看历史，点「⋯ → 移回列表」或记录下方的「移回列表」即可恢复。只读设备可查看归档，不能修改。

点顶栏、切换菜单或会话详情里的主机名，可查看系统、代理版本、CPU 和内存曲线、磁盘用量及 Codex 周额度。Linux 主机还会显示交换区。点右上角的「×」返回原处。点切换菜单里主机旁的「＋」可新建会话。

主机需运行 0.23.0 或更高版本的代理。有写入权限的页面通过 `web-host` 按主机的主会话编号读取数据。面板在前台打开时约每两秒刷新一次，关闭或切到后台即停止请求。主机状态只包含代理上报的资源摘要和额度信息，账号仅显示八位标记。只读设备无法读取这些数据。运行 `node server/test-web-phone-host.cjs` 可用模拟数据检查手机布局与交互。

## 手机活动条

手机上的每个会话都按远端会话显示。点输入框上方的活动条查看步骤和用时，连续完成的同类操作可以点开逐条查看。向上翻看后，点「回到最新」恢复跟随。点输入框上沿的短横条查看调用队列。执行节点支持暂停时，可在活动条或队列中点「取消本次」。已完成的操作会保留，排队顺序和会话暂停状态不变。

有写入权限的页面通过 `web-activity` 按需读取当前调用的摘要，进度说明统一显示为「更新进度」。手机无法读取本机线程记录。只读页面或不支持活动转发的执行节点保留基本状态提示。

## 手机语音与附件

在有写入权限的手机上，点输入框左下角的「＋」选择文件，点发送键左侧的麦克风录音。右上角「更多」菜单里的「暂停会话」和「继续会话」控制会话。录音条里的暂停键只控制录音。

麦克风需要浏览器认可的安全连接和录音权限。暂停录音、进入后台或离开会话时都会释放麦克风。录音插入后仍可试听或移除，点发送才上传。网页可在同一会话中回放原音、下载文件，原始录音发给讯飞转录，浏览器不接收转录正文。

桌面和手机网页通过同一个 `/node/sessions` 和 `chat-controls-v1` 提交。只有带 `X-Rewire-Upload: block-v1` 的 `web-block` 可使用 530000 字符的 JSON 上限，其他请求保持 65536。每块最多 384 KiB 原始数据。上传按当前连接、上下文、来源设备、会话和请求编号区分，服务端核对位置、类型、总长和偏移。仅在 `web-send` 核验整条消息后入队。未提交的块可用 `web-discard` 丢弃，闲置 5 分钟后清理。回放与下载使用 `web-media` 分块读取，转录重试使用 `web-retry`。这些请求需要网页写入权限。服务端只在当前会话查找附件。

编辑网页活动、语音附件或聊天页面后，按[网页资源核对](../README.md#网页资源核对)准备输入，再运行 `python3 -B server/sync-session-web.py`。核对 `server/src/Rewire-Home/RwHomePage.class.st` 中的 `chatLayout`、`chatStyles`、`chatScript`、`script` 四个方法并同步到对应的 `server/tonel/` 类。若修改了 `web-home.css`，还需单独同步 `styles` 方法中的共享样式。用 `node server/test-web-phone-activity.cjs`、`node server/test-web-phone-media.cjs`、`node server/test-web-phone-host.cjs` 和 `node server/test-web-phone.cjs` 运行桌面与手机隔离浏览器测试。用 `server/test-web-media.st` 检查服务端混排、分块和权限。测试不调用实际转录服务。

## 网页的设备写入范围

启用账号后，先检查拥有者身份，再按原有设备范围决定是否可写。未启用账号的旧版部署仍允许开发局域网内的设备读取会话，请勿将其作为带登录限制的部署使用。

使用 `Rewire relay webChatScope` 和 `Rewire relay executionPeers` 查看当前网页权限和设备名单。`Rewire relay executionPeers: Rewire relay executionPeers webChat: 'devices'` 把网页写入改回名单模式。最后一个参数改为 `'lan'` 可启用开发网段写入。更新设备名单时将第一项参数换为核对过的完整地址数组。两个设置一起在内存中生效，重启后恢复部署镜像中的设置。保留当前管理设备的地址以免失去管理入口。

该设置只影响网页会话。同源校验、目标会话校验和请求去重照常生效。网页登录启用后，HTTP 的 `/node/main` 和 `/node/sessions` 均不可用。此设置不控制代理注册或 MCP。

当前标签页的 sessionStorage 只记录所选会话 ID。草稿在页面内存中。登录变化时，页面通过本地存储事件通知同一浏览器的其他标签页，该事件不含账号或凭据。

Service Worker 只在浏览器报告离线、直接打开根路径且网络请求失败时给出重连页。联网、状态未知和带查询参数的导航都交给浏览器处理。“重新连接”打开 [直接重试入口](https://192.168.1.11:47664/?reconnect=1)，让浏览器显示实际连接错误。旧版离线页仍出现时，可在新的隐私标签页打开同一地址。遇到证书警告请停止访问，按上面的安装说明核对。Service Worker 不缓存记录、请求、安装包或 API 响应，也不会在后台重发消息。运行 `node server/test-web-sw.cjs` 可离线验证这些分支。

## 服务组成

- `rewire.service` 运行共享 Pharo 镜像。HTTP、MCP、代理入口仍为 `192.168.1.11:47663`，使用原有设备权限。网页专用 HTTP 监听器只绑定 `127.0.0.1:47665`。
- `rewire-web.service` 运行项目内的 Nginx，在 `192.168.1.11:47664` 接收局域网 TLS 连接，仅代理对话页、PWA 资源、公开 CA、当前 Windows 下载与 `/node/sessions`。未开放 `/agent`、`/mcp`、`/health` 或 `/node/main`。保持原 HTTPS 地址和证书即可继续使用已安装的 PWA。
- Nginx 保留带端口的 Host 和 Origin，用连接地址覆盖 X-Real-IP，并用本机凭据覆盖 X-Rewire-Bridge。Pharo 对每个请求核验回环来源、凭据和设备网段，再执行原有同源及会话检查。保留 `X-Rewire-Access`、`X-Rewire-Chat-Scope`。避免将请求转到通用端口 47663。
- 两个运行进程都不需要 Python。账号配置、接口测试及离线签发工具使用 Python。不要在日志或工单中输出 `nginx -T`、私有 include 或任何私钥。

### 项目内的文件

| 位置 | 用途 |
|---|---|
| Windows `D:\Rewire\server\src\` | 网页工具使用的临时源码 |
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
