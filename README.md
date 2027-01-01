<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="client/assets/rewire-dark.png">
    <img src="client/assets/rewire.png" width="76" alt="">
  </picture>
  <br>
  Rewire
</h1>

<p align="center">
  <strong>让网页、桌面和 Smalltalk 程序共享会话</strong><br>
  Pharo 在服务端保留对象和调用上下文，把任务交给 Windows 或 Ubuntu 节点上的代理执行。
</p>

<p align="center">
  <a href="workbench/clean/"><img alt="Pharo 14" src="https://img.shields.io/badge/Pharo-14-067491?style=flat-square"></a>
  <a href="Windows.md"><img alt="Windows x64" src="https://img.shields.io/badge/Windows-x64-0969da?style=flat-square"></a>
  <a href="client/packaging/ubuntu/README"><img alt="Ubuntu amd64" src="https://img.shields.io/badge/Ubuntu-amd64-c25121?style=flat-square"></a>
  <a href="LICENSE"><img alt="MIT 许可证" src="https://img.shields.io/badge/License-MIT-18795d?style=flat-square"></a>
</p>

<p align="center">
  <a href="#从公开镜像开始"><strong>快速开始</strong></a> ·
  <a href="#版本与兼容性">版本要求</a> ·
  <a href="#在-ubuntu-上打包">打包与归档</a> ·
  <a href="server/tonel/">服务端源码</a>
</p>

<p align="center">
  <img src="client/packaging/release/header-cancel-paused.png" width="720" alt="Windows 桌面左侧列出办公室电脑和笔记本，右侧显示笔记本上已暂停的开发会话及两条调用">
  <br>
  <em>在已暂停的会话中点「取消本次」，下一条仍会留在队列里。</em>
</p>

## 一次调用怎么走

在网页或桌面上，你给会话发一条消息，收到文字答复。在 Smalltalk 里，程序可以向同一个会话传入对象，拿回布尔值、字典，甚至原对象本身。

例如，校对程序把草稿对象 `draft` 交给会话 `reviewer`，请它判断草稿能否发布。

```smalltalk
checkChange: draft with: reviewer
    "请判断草稿能否发布，返回 true 或 false。"
    ^ reviewer shouldPublish: draft
```

`shouldPublish:` 是这个业务程序自定义的消息。即使会话没有实现它，Rewire 也能接住调用，在 Pharo 镜像里保留消息、实参和调用栈。节点代理领取调用编号后，执行器按编号读取上下文。会话交回 `true` 或 `false`，原程序就能继续运行。

请在独立的业务进程中等待同步调用的结果。在界面进程和 `rewire_eval` 中提问时，使用 `askAsync:`。详见[调用流程](Windows.md#一次调用怎么走)和[方法与返回值](Windows.md#方法和返回值)。

## 从公开镜像开始

> [!WARNING]
> **只在受信任的开发网络中部署。** MCP 求值可以改变整个共享镜像，不要把求值端口直接暴露到公网。
> 默认地址 `192.168.1.11` 是局域网示例。部署前请核对 `RwMcpServer class >> bindingAddress`、客户端地址和网络访问规则。独立部署时使用自己的网关密钥与证书，无需信任仓库里的示例 CA。

### 1. 准备工作副本

[公开镜像](workbench/clean/) 不含用户会话和节点记录。首次使用时，在项目根目录执行以下命令。**已有运行镜像时跳过这一步，切勿覆盖运行中的文件。**

```sh
if [ ! -e workbench/Rewire.image ] && [ ! -e workbench/Rewire.changes ]; then
    cp -n workbench/clean/Rewire.changes workbench/clean/Rewire.image workbench/
fi
```

### 2. 安装虚拟机并检查镜像

单独安装兼容的 Pharo VM，将它放在 `vm/` 下，确认 `vm/pharo` 可执行。下面的测试只在临时镜像副本上运行，使用本机回环地址，不会调用真实代理或模型。

```sh
python3 -B server/test-image-storage.py . --test-snapshot
```

<details>
<summary>公开镜像与虚拟机的版本</summary>

- **镜像**由 Pharo 14 构建 825（`223e5fb58c`）加载 [Rewire 的四个包](server/tonel/)和网页资源生成。
- **配套文件**包括 [`workbench/clean/`](workbench/clean/) 中的 `Rewire.image`、`Rewire.changes`，以及 [`workbench/`](workbench/) 中的 `.sources` 和 `pharo.version`。
- **虚拟机**在 Linux x86-64 上使用的版本为 `v12.0.8-beta+0.58b42c9`。

</details>

### 3. 启动服务并接入节点

按 [`rewire.service`](workbench/rewire.service) 的配置启动服务。Pharo 加载 `workbench/Rewire.image` 并执行 `Rewire start`。然后按运行任务的电脑选择代理。

| 节点 | 使用方式 | 说明 |
| --- | --- | --- |
| Windows x64 | 桌面窗口与托盘，可切换本机和远程会话 | [Windows 代理指南](Windows.md) |
| Ubuntu amd64 | 无界面运行，由用户服务管理 | [Ubuntu 节点指南](client/packaging/ubuntu/README) |

## 版本与兼容性

| 版本来源 | 版本与核对方式 |
| --- | --- |
| 公开镜像内置的 Windows 代理 | **0.21.5**，随 [`workbench/clean/`](workbench/clean/) 分发 |
| 当前代理源码 | **0.43.0**，见 [`client/VERSION`](client/VERSION) |
| 局域网页提供的 Windows 代理 | 由运行中的镜像提供，版本和 SHA-256 记录在 [`agent/lan.json`](agent/lan.json) |

安装包不随 Git 分发。完成[验收与归档](#验收与归档)后，打开本机的 `releases/0.43.0/index.html` 即可查看两端的安装包和校验清单。

### 桌面功能

| 功能与预览 | 操作 | 代理版本要求 |
| --- | --- | --- |
| [会话时间线](#会话时间线) | 按调用查看已记录的活动，切换执行器或上下文后仍可回看。 | 服务端加载第八项。执行节点 ≥ 0.41.0，Windows 查看「活动」需 ≥ 0.42.0，网页刷新即可。 |
| [回复中的图片和文件](Windows.md#回复中的图片和文件) | 在回复中查看缩略图、放大图片和下载原件，支持跨设备回看。 | 执行节点和 Windows 查看端 ≥ 0.33.0，服务端加载第七项，网页刷新后生效 |
| [只读项目目录](Windows.md#只读项目目录) | 在任一主机下选择已有目录，按需展开文件树。手机、桌面网页和 Windows 代理共享项目。 | 目标节点和 Windows 查看端 ≥ 0.30.0，服务端加载第六项。显示盘符需 Windows 目标节点 ≥ 0.30.1 |
| [下载远程项目文件](Windows.md#下载远程项目文件) | 在 Windows 代理里点远程文件名，选择本机保存位置。点眼睛图标可单独预览。 | 两端代理 ≥ 0.39.0，服务端加载新版项目和 Web 账号支持 |
| [用本机应用打开项目文件](Windows.md#只读项目目录) | 单击本机项目中的 PDF、Office、WPS、音视频或压缩包，用默认应用打开只读副本。从 v0.39.0 起，常见图片和 CSV、TSV 也能单击打开，源码和脚本交给记事本。 | Windows 代理 ≥ 0.37.0，沿用已有项目目录服务 |
| [只读文件预览](server/web-https.md#只读项目目录) | 点项目里的文件查看 Markdown、源码、纯文本和图片。手机可直接返回原目录。Windows 查看端从 v0.36.1 起可在左侧文件树直接切换预览。 | 目标节点及 Windows 查看端 ≥ 0.36.0，服务端加载最新第六项，手机和桌面网页刷新后生效 |
| [本机 MCP 服务](Windows.md#本机-mcp-服务) | Windows 在「本机设置」添加 HTTP 服务、本地命令或粘贴 JSON。[Ubuntu](client/packaging/ubuntu/README) 读取本机文件。Codex、Pi 和 OpenCode 共用，OpenCode 跳过指定独立工作目录的本地命令，内置 Rewire 始终保留。 | 执行节点 ≥ 0.32.0，无需升级服务端 |
| [侧栏操作](client/packaging/release/host-project-host-menu.png) | 鼠标移到主机、项目、分组或会话行上即可看到「⋯」。选中、键盘聚焦或打开菜单时按钮保持可见。分组收起后仍提示运行状态。 | Windows 查看端 ≥ 0.36.2，目标代理无需为此升级 |
| [项目下的会话和分组](Windows.md#项目下的会话和分组) | 点[项目旁的「⋯」](client/packaging/release/host-project-actions.png)，可新建会话或分组，也可拖入或移出同一主机的会话和整组。展开「项目文件」浏览目录。 | 手机、桌面网页或 Windows 查看端 ≥ 0.31.0，服务端加载最新第六项。整理已有会话无需升级目标节点 |
| [会话分组和排序](Windows.md#会话分组和排序) | 在主机下建分组、嵌套子分组，桌面可拖动会话或整组排序，手机点「⋯ → 调整顺序」。 | Windows 查看端 ≥ 0.29.0，服务端需加载最新第六步，目标代理无需升级 |
| [会话概览](Windows.md#会话概览) | Windows 工作区和[桌面网页](server/web-https.md#会话概览)左上角汇总进行中、待看和需关注的会话。点开后可按主机、项目和分组定位。 | Windows ≥ 0.38.0 或桌面浏览器，服务端启用新版 Web 账号，已登录的网页需刷新 |
| [一对一聊天](Windows.md#一对一聊天) | 普通用户可在 Windows 或网页上选择联系人，按主题聊天。拥有者可在手机网页私聊，桌面网页和新版 Windows 代理均隐藏私聊入口。 | Windows ≥ 0.34.0，服务端启用 Web 聊天 |
| [桌面登录](Windows.md#桌面登录) | 用 Web 账号进入，本机后台接单独立运行。「视图 → 退出登录」锁定窗口。 | Windows ≥ 0.28.0，服务端需启用新版 [Web 账号](server/web-https.md#web-账号) |
| [回复通知](Windows.md#回复通知) | 从 Windows 代理发送消息后，收到正式回复会自动提醒。点通知回到会话。 | Windows ≥ 0.27.0 |
| 执行器与模型 | 空闲时可按会话切换 Codex、Pi 和 OpenCode。Pi 与 OpenCode 都能使用 OpenRouter。每次切换都会开启新上下文，保留聊天记录。配置见 [Windows](Windows.md#执行器与模型) 和 [Ubuntu](client/packaging/ubuntu/README)。 | Pi 要求两端 ≥ 0.24.0，OpenCode 要求两端 ≥ 0.40.0、服务端重载第四项，网页刷新 |
| [取消本次](client/packaging/release/header-cancel-running.png) | 在活动条或「调用队列」中取消当前调用。保留排队顺序和暂停状态，已完成的操作不会撤销。 | Windows 查看端 ≥ 0.23.5，执行端支持暂停即可 |
| [主机版本](client/packaging/release/host-windows.png) | 在状态页右上角查看主机上报的代理版本。鼠标移到主机上时整行高亮，资源图表隐藏采样时长和刷新间隔。 | Windows 查看端 ≥ 0.23.4，目标代理无需为此升级 |
| [远程新建会话](client/packaging/release/host-project-host-menu.png) | 点侧栏中已就绪的远程主机旁的「⋯ → 新建会话」。 | Windows 查看端 ≥ 0.23.3，目标代理无需升级 |
| [主机状态](client/packaging/release/host-linux.png) | 点主机名折叠列表。点主机旁的「⋯ → 查看主机状态」。点「返回会话」回到原会话，也可以直接切换会话。 | 独立页面从 0.23.1 起提供，状态数据要求两端 ≥ 0.23.0 |
| 远程活动条 | 在 Windows 桌面查看其他节点上当前调用的进度。 | 两端 ≥ 0.22.3 |

<details>
<summary><strong>旧镜像升级</strong> · 加载桌面功能并验证兼容性</summary>

上述功能还需要服务端加载相应的中继方法。在项目对应的 Pharo 运行环境中按顺序执行新版脚本。

1. [`server/install-remote-activity.st`](server/install-remote-activity.st) 加载主机状态、远程活动条和取消当前调用的操作。
2. [`server/install-remote-create.st`](server/install-remote-create.st) 加载远程新建会话、主机版本和桌面端显示取消按钮所需的能力标记。
3. [`server/install-web-activity.st`](server/install-web-activity.st) 加载手机网页的[主机状态](server/web-https.md#手机查看主机状态)、[远程活动](server/web-https.md#手机活动条)和取消操作。
4. [`server/install-executors.st`](server/install-executors.st) 加载执行器设置、代理能力协商和网页选项。更新网页后请刷新页面。
5. [`server/install-agent-reconnect.st`](server/install-agent-reconnect.st) 更新代理接入和注册超时处理。已安装前四项的镜像可直接执行第五项，运行中的代理会在下次连接时使用新设置。
6. [`server/install-session-archive.st`](server/install-session-archive.st) 加载[只读项目目录](server/web-https.md#只读项目目录)、[桌面网页会话分组和拖动排序](server/web-https.md#桌面网页的会话分组)、[手机分组与排序](server/web-https.md#在手机上整理会话和项目)、[手机网页会话置顶](server/web-https.md#置顶会话)、[桌面网页归档](server/web-https.md#归档和移回会话)和 Windows 代理的对应接口。Windows 代理从 v0.25.0 起支持[归档](Windows.md#归档会话)，从 v0.29.0 起与桌面网页共享[分组和排序](Windows.md#会话分组和排序)。已安装网页分组、归档或置顶的镜像可重新执行这一步。前几项也会加载当前源码，请在完成第七项后再开放服务。
7. [`server/install-reply-files.st`](server/install-reply-files.st) 加载回复文件的发布、会话内读取和网页预览。已安装第六项的镜像可直接执行此脚本。服务端将正文引用的原件和预览保存在镜像同目录的 `reply-files/`，备份和恢复时请和镜像一并保管，勿放进静态网站或公开目录。
8. 按[会话时间线](#会话时间线)部署独立写入服务，再加载 [install-activity-journal.st](server/install-activity-journal.st)。

第七项也会加载[聊天录音存储](#聊天录音存储)。已支持回复文件的服务端可以单独运行 [`server/install-voice-files.st`](server/install-voice-files.st)，无需更新代理或网页。旧录音按下文单独迁移。

从 0.28.0 起，Windows 桌面窗口额外依赖 [HTTPS 和 Web 账号](server/web-https.md#web-账号)。已有账号的部署也需加载新版 `server/install-web-users.st`，以支持桌面身份查询。未配置登录服务时，窗口无法登录，后台节点仍能运行。

以上脚本共享最新源码，旧镜像请依次执行完再接入客户端。脚本都不会保存镜像。下面的回环测试使用临时镜像。第二项还需要本机 Pi、Node.js 和构建后的 Linux 代理，模型由本机模拟，无需密钥。

```sh
python3 -B server/test-remote-activity.py
python3 -B server/test-pi.py /path/to/rewire-agent
# 单独安装 OpenCode CLI 2.7.0 后，可在临时镜像中通过本地模拟模型检查 ACP 和 MCP
python3 -B server/test-opencode.py /path/to/rewire-agent
python3 -B server/test-agent-reconnect.py
python3 -B server/test-session-archive.py
python3 -B server/test-reply-files.py
python3 -B server/test-voice-files.py
python3 -B server/test-session-groups.py
python3 -B server/test-projects.py
```

归档和分组测试加上 `--browser` 会用 Playwright Core 的 Chromium 和 WebKit 访问临时镜像，检查桌面拖动排序、手机按位置排序、跨端分组同步、手机置顶、长列表定位、跨标签页同步、草稿、归档撤销和恢复，以及分组嵌套、拖放、组内新建和解散。

项目测试在临时镜像中检查项目内新建、整组移动、只读权限、离线整理、请求隔离、重连和旧版兼容。要验证真实文件系统，可把 `REWIRE_PROJECT_NODE` 设为 `cargo test -p rewire-core --lib --no-run` 输出的测试程序绝对路径。此时加 `--browser` 还会用 Chromium 和 WebKit 在一次性目录中验证拖放、折叠、文件树、分页、Markdown 与源码切换、语法高亮、图片预览、草稿保留和错误提示。

测试使用独立镜像，覆盖单机状态、并发查看、活动转发、暂停与继续、旧版兼容、跨主机新建、重名、重连和并发提交。取消测试还覆盖过期点击、结果先返回、暂停后取消和程序调用。

</details>

<details>
<summary><strong>断线重连</strong> · Windows 和 Ubuntu 代理从 0.23.2 起支持</summary>

代理启动或重新连接时，先登记主机，再发送可用模型列表。服务端提前增大 TCP 接收缓冲区。读完注册请求头后，正文读取耗时达到 8 秒的注册会被拒绝，避免旧请求占住在线记录。此限制只适用于注册，语音和附件沿用原来的超时时间。

执行任务期间心跳超时或连接中断时，代理显示「正在重连」，保留当前任务并使用同一租约重试。恢复后继续原轮次，不重复提交。

- 单次请求最多等待 8 秒。重试前依次等待 1 秒、2 秒，此后每次等待 4 秒。
- 从上次确认租约起，包含请求和等待在内，最多重试 40 秒。超时仍未恢复时，代理请求中断当前轮次。
- 失联期间远程暂停可能延迟。收到暂停或撤销指令后，代理会立即处理。

</details>

## 会话时间线

**每个 Rewire 会话共用一条按序号追加的时间线。** 桌面网页和 Windows 代理可点击或上拉输入框上沿的短条，在「活动」「时间线」「调用队列」之间切换。桌面网页首次打开默认显示「活动」，标题旁的「时间线」可直达同一面板的时间线页签。只读网页保留调用队列。手机网页从「更多操作 → 会话时间线」查看活动和时间线。同一调用暂停、恢复时保留调用编号，每次领取另有执行编号。时间来自各节点，跨设备排序请用服务端序号。每页最多 60 条记录。

**Windows 代理 0.43.0 和网页的「活动」与「时间线」在底部自动跟随新记录。** 向上滚动即可暂停跟随。接近顶部时会自动加载上一页，并保留当前阅读位置。滚到底部就会恢复跟随。离开底部较远时，也可以点面板下方的「回到最新」。Windows 代理 0.42.0 仍通过「查看更早记录」和「回到最新」切换。

Windows 代理 0.43.0 和网页的时间线用与活动条相同的图标标记操作，把同一步的开始和结束合在一行。一次执行中，连续成功的同类工具操作会折叠显示次数和累计耗时。点击分组查看每一步，再点某一步查看原始记录、时间和序号。进行中、失败和中断的步骤分别显示。

**「活动」是同一条时间线的消息视图。** Windows 查看端从 0.42.0 起支持该视图。服务端按会话筛选请求、可见进度、执行器回复及重要状态，再按原序号分页。两个视图共用权限和脱敏规则。本机和远端的操作相同，无需导入执行器的 JSONL。0.41.0 已写入的时间线可直接使用，升级服务端时需重启独立的写入服务并重新加载下面的脚本。

升级时先在运行镜像的 Ubuntu 用户下启动写入服务。默认仓库目录为 `~/Rewire`，路径不同时需相应调整服务里的两个路径。服务只读写本机私有目录，不开放网络端口。

```sh
cd ~/Rewire
systemctl --user enable "$PWD/server/rewire-activity.service"
systemctl --user restart rewire-activity.service
systemctl --user is-active rewire-activity.service
```

再在目标 Pharo 镜像里执行以下脚本。加载完成后刷新网页。旧代理仍可使用，时间线只记录服务端可见的阶段。节点升级并重新连接后，新领取的调用会持续上传。升级前未采集的活动无法回填。

```smalltalk
Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-activity-journal.st') contents
```

- **保留内容**包括调用和执行编号、执行器、工具起止、步骤编号、耗时、可见进度说明、结果状态与执行器结束。说明和本地确认最多约 4 KiB，节点会过滤常见敏感字段。思考只记阶段，不采集内部正文、原始工具参数、命令、文件补丁或工具返回内容。请勿在进度说明中填写凭据。
- **完整性**依靠节点的 `activity-outbox-v1` 待发送目录和服务端 SQLite 事务。不要手动清除待发送内容。服务端按每次领取的连续序号确认，重复上报不会重复展示。已交回结果但 30 秒内未同步执行尾部时，会标记记录可能不完整。后续迟到的活动会标明补传。执行器未提供的步骤、节点写入前发生的故障无法还原。
- **存储与恢复**使用 `workbench/activity-v1/events.sqlite3`，与镜像分开保存，默认不自动清理。按私有会话数据管理，监控磁盘空间。在线备份请使用 SQLite 备份接口，避免只拷贝主文件而漏掉 WAL。恢复旧镜像后需重新加载脚本和发布相应的下载包。
- **受信任的 Pharo 查询**可向相应会话发送 `activityAfter: 0` 读取最新一页，再用末条 `seq` 续读，或用 `activityBefore:` 回看。可用 `activityForCall:before:`、`activityRelatedTo:before:` 和 `activityIssuesBefore:` 按调用、明确的 Rowboat 引用和异常查询，初始游标为 0。仅在授权的会话、空间或私聊范围内调查。Rowboat 的 `mentionIds` 表示调用方收到的交接请求，实际投递和对外发布仍需向 Rowboat 核实。
- **回归测试**可运行 `python3 -B server/test-activity-journal.py` 以及 `node server/test-web-journal.cjs`。后者需要 Playwright Core，可通过 `CHROME_BIN` 指定 Chrome。运行 `python3 -B server/test-activity-journal.py /path/to/rewire-agent pi` 或将末项改为 `opencode`，可在独立镜像用本地模拟模型验证代理上报。

## 在 Ubuntu 上打包

在 **Ubuntu 24.04 amd64** 上运行一条命令，即可构建 Windows 和 Ubuntu 两个包。首次构建需要联网，Windows 电脑可以关机。

```sh
cd ~/Rewire
./client/package.sh --test
```

推荐使用 `--test`，它还会检查 Linux 代理、共享核心、本地协议和归档流程。只需构建时运行 `./client/package.sh`。最后一行会打印本次产物目录 `client/out/<时间戳>/`，每次构建都保留之前的结果。

| 产物 | 用途 |
| --- | --- |
| `Rewire-Agent-v<版本>-Windows-x64.exe` | Windows x64 桌面代理，使用 MinGW-w64 交叉编译 |
| `rewire-agent_<版本>_amd64.deb` | Ubuntu 无界面代理，使用 musl 静态链接 |
| `SHA256SUMS` | 在产物目录运行 `sha256sum -c SHA256SUMS` 校验两个包 |

<details>
<summary>构建依赖、工具链缓存与迁移</summary>

主机需要 Bash、Python 3.11 或更高版本、rustup、C 编译工具、binutils、curl、rsync、tar、dpkg-deb 和 flock。

[打包脚本](client/package.sh)在 `client/out/cache/ubuntu-amd64/` 中准备 Rust 1.100.1、两个目标的标准库、Rune 和 MinGW-w64。无需 sudo，也不会改变用户默认工具链。MinGW 软件包及其校验值见 [`mingw-noble-amd64.sha256`](client/packaging/mingw-noble-amd64.sha256)。

缓存可以复用。空闲时清除缓存，下次构建会重新下载。迁移项目时可以跳过 `client/out/`，请另外保留 `releases/`。

</details>

## 验收与归档

升版时，在 [`client/VERSION`](client/VERSION) 和 [`client/Cargo.toml`](client/Cargo.toml) 中更新版本号，同步修改 [`client/Cargo.lock`](client/Cargo.lock) 中三个 Rewire 包的版本和 [`client/使用说明.txt`](client/使用说明.txt) 的标题。运行 `./client/package.sh --test` 后，验收同一批产物。

- 在 **Windows** 上，先等任务完成并保存草稿，再运行新版 EXE。确认版本正确、旧版退出、节点重新上线且对话正常。按改动检查托盘、录音等功能。EXE 直接从文件所在位置运行。
- 在 **Ubuntu** 上，打包脚本会自动解包执行 `--version`，不会安装 DEB 或启动节点。

验收通过后，在项目根目录执行以下命令，将 `<时间戳>` 换成构建输出的实际目录名。归档不会重新编译，已有同名版本时会停止。

```sh
./client/package.sh --archive 'client/out/<时间戳>'
./client/package.sh --check
```

- `--archive` 核验文件名、哈希、版本和格式，再将两个原包、清单、使用说明、默认约定和本地下载页写入 `releases/<版本>/`。
- `--check` 按当前源码、说明和模板核对本版归档。归档后请保持文件不变。历史版本可在各自目录中运行 `sha256sum -c SHA256SUMS`。

### 更新局域网页下载

> [!IMPORTANT]
> 打包和归档不会更新网页下载、替换正在运行的代理或保存镜像。局域网页下载的是运行中镜像内的 Windows 包。

部署下载包时，同步更新 [`agent/lan.json`](agent/lan.json) 的 `download.version` 和 `download.sha256`。运行 `python3 -B server/test-agent-reconnect.py --with-package` 可以在临时镜像中验证发布时的接单响应。

在项目对应的镜像中执行以下代码，从已归档的 Windows 包更新下载页。脚本先检查文件大小、格式和 SHA-256，校验过程中定期让其他请求运行，失败时保留原下载。

```smalltalk
| root |
root := Smalltalk imageDirectory parent.
(Smalltalk compiler evaluate: (root / 'server' / 'publish-agent.st') contents) value: root
```

然后分别检查 HTTP 和 HTTPS 下载。

```sh
python3 -B agent/test_lan.py LanTests.test_download
python3 -B agent/test_pwa.py server/nginx/public/rewire-ca.pem ChatPwaTests.test_download
```

## 共享镜像

Pharo 代码在镜像中维护。运行中的修改立即生效，只有明确授权保存后才写入磁盘。**回退镜像会同时回退会话和业务对象。** 请保留配套的 `Rewire.changes`、`Pharo*.sources`、`pharo.version` 和 `rewire.service`。

公开镜像对应的类源码位于 [`server/tonel/`](server/tonel/)。发布更新时，在新的 Pharo 镜像中加载审阅过的类、网页静态资源和已校验的代理包。不要将运行中的 `workbench/Rewire.image`、`workbench/Rewire.changes`、访问密钥或会话导出复制到公开目录。

代理打包读取 `client/`、`design/` 和 `server/nginx/public/rewire-ca.pem` 中的局域网公开根证书。更换 CA 后需重新构建 Windows 包。安装包不含镜像、会话、账号文件或网关私钥。

### 聊天录音存储

Windows 代理和网页聊天发送的录音保存在镜像旁的私有目录 `voice-files/`。服务端用原有的录音编号命名 WAV 文件。会话保留编号、时长、大小、原始转写和重试所需的订单信息。回放先校验会话访问权限，长录音按需分块读取。普通文件附件、Rowboat、Logseq 和 Excalidraw 的处理方式保持不变。

安装后新录音自动写入。迁移历史录音时，在运行中的镜像执行以下表达式，返回本次成功迁移的段数。迁移包含已归档会话，跳过正在转写的消息。转写结束后可重复执行。

```smalltalk
Rewire sessions sumNumbers: [ :session | session migrateVoiceFiles ]
```

服务端逐段写入临时文件，关闭后逐字节校验，再改名并移除历史中的原始字节。遇到相同编号的文件时，只复用内容一致的文件。写盘或校验失败会保留镜像中的原件，可检查服务日志、空间和目录权限后重试。运行 `python3 -B server/test-voice-files.py` 可在独立镜像里验证迁移、回放、转写重试和重启恢复。

**备份和恢复时，镜像、`voice-files/` 和 `reply-files/` 要配套保管。** 这两个目录只供服务账号访问，不能从静态网站提供下载。保存镜像不会打包这些文件，仓库里的加密镜像分卷也不含它们。

### 恢复加密备份

首次部署请使用 [`workbench/clean/`](workbench/clean/)。[`workbench/backup/`](workbench/backup/) 保存同一次备份中的 `Rewire.image` 和 `Rewire.changes`。两个文件打包后用 Zstandard 压缩、GnuPG 加密，再按 45 MiB 分卷。Git 只跟踪加密分卷和校验清单，原地保存镜像不会自动更新备份。解密密钥需要在仓库外另行保管。

在受信任的主机上，将环境变量 `REWIRE_IMAGE_KEY` 设为密钥文件的绝对路径。在仓库根目录用 Bash 执行以下命令。命令只解包到新建的私有目录，不启动或覆盖服务。

```bash
(
  set -euo pipefail
  umask 077
  test -r "${REWIRE_IMAGE_KEY:?请先指定密钥文件路径}"
  restore=$(mktemp -d "${TMPDIR:-/tmp}/rewire-restore-XXXXXXXX")
  cd workbench/backup
  sha256sum --strict -c SHA256SUMS
  cat Rewire.image.tar.zst.gpg.part-[0-9][0-9][0-9] |
    gpg --batch --no-symkey-cache --pinentry-mode loopback --passphrase-fd 3 \
        --output "$restore/pair.tar.zst" --decrypt 3<"$REWIRE_IMAGE_KEY"
  tar --zstd --keep-old-files --no-same-owner --no-same-permissions \
      -xf "$restore/pair.tar.zst" -C "$restore" Rewire.image Rewire.changes
  unlink "$restore/pair.tar.zst"
  printf '已恢复到 %s\n' "$restore"
)
```

## 网页资源核对

核对网页或运行依赖 Tonel 的测试前，先在对应的 Pharo 镜像中求值。

```smalltalk
| server |
server := FileLocator home resolve / 'Rewire' / 'server'.
(Smalltalk compiler evaluate: (server / 'export-web-inputs.st') contents) value: server
```

[导出工具](server/export-web-inputs.st)只将 `RwHomePage` 和 `RwSession` 两份临时文本写入 `server/src/`。如果已有文件内容不同，工具会拒绝覆盖。请先核对并移走旧文件，再重新导出。

导出成功后，在项目根目录运行检查。

```sh
python3 -B server/sync-session-web.py --check
node server/test-web-sw.cjs
node design/check.mjs
```

修改页面后，`sync-session-web.py` 生成的类文本只用于检查和准备更新。写回镜像、保存镜像、发布下载包是三个独立操作。历史升级脚本依赖当时的版本和输入，不能直接用来重建当前服务。

## 目录

| 路径 | 用途 |
| --- | --- |
| [`client/`](client/) | 两端代理与共享核心。Ubuntu 上使用 [`package.sh`](client/package.sh)，Windows 本机构建使用 [`package.ps1`](client/package.ps1) |
| [`client/packaging/`](client/packaging/) | 工具准备、格式校验、归档和下载页模板。平台打包材料分别放在 [`windows/`](client/packaging/windows/) 和 [`ubuntu/`](client/packaging/ubuntu/) |
| [`server/`](server/) | [服务端类源码](server/tonel/)、网页素材、测试、部署模板、资源生成和历史升级脚本 |
| [`workbench/`](workbench/) | [`clean/`](workbench/clean/) 下的公开镜像、配套源码和服务配置，以及 [`backup/`](workbench/backup/) 下的加密运行镜像备份 |
| [`agent/`](agent/) · [`agent.ps1`](agent.ps1) | 局域网测试和 Windows 辅助脚本 |
| [`design/`](design/) · [`prototypes/`](prototypes/) | 共享样式、图标和预览生成工具 |
| `releases/` | 本机按版本归档的安装包和说明 |
| `vm/` · `nginx/` | 本机虚拟机和网页入口。[`server/nginx/`](server/nginx/) 存放部署材料和公开证书 |

## 许可

Rewire 自有代码使用 [MIT 许可证](LICENSE)。第三方组件沿用各自的许可证，详见 [Pharo 许可与版权声明](workbench/PHARO-LICENSE.txt)和 [Marked 许可声明](server/vendor/marked-16.4.2/LICENSE.md)。
