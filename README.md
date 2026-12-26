# Rewire

Rewire 将 Pharo 里的消息调用交给执行节点上的会话处理。服务端保存对象和调用上下文，Windows 桌面代理和 Ubuntu 无界面代理在各自的电脑上执行任务。网页、桌面和 Smalltalk 程序可以使用同一批会话。

[Windows 说明](Windows.md) · [Ubuntu 说明](client/packaging/ubuntu/README) · [服务端源码](server/tonel/) · [MIT 许可证](LICENSE)

## 从公开镜像开始

`workbench/clean/` 提供一套没有用户会话和节点记录的 Pharo 14 镜像与变更记录。它由 Pharo 14 构建 825（`223e5fb58c`）加载 Rewire 的四个包和网页资源生成。配套的 `.sources` 和版本文件在 `workbench/`。虚拟机单独安装，本版在 Linux x86-64 上使用的 Pharo VM 版本为 `v12.0.8-beta+0.58b42c9`。

第一次使用时，在项目根目录下准备工作副本。已有运行镜像时跳过这一步。切勿用公开镜像覆盖运行中的文件。

```sh
if [ ! -e workbench/Rewire.image ] && [ ! -e workbench/Rewire.changes ]; then
    cp -n workbench/clean/Rewire.changes workbench/clean/Rewire.image workbench/
fi
```

将兼容的虚拟机放在 `vm/` 下，确认 `vm/pharo` 可执行。可以先用以下命令检查镜像。测试会复制出独立的临时镜像，仅在本机回环地址进行测试，不调用真实代理或模型。

```sh
python3 -B server/test-image-storage.py . --test-snapshot
```

**仅在受信任的开发网络中部署。** MCP 求值可以改变整个镜像。默认配置使用示例局域网地址 `192.168.1.11`，部署前请核对 `RwMcpServer class >> bindingAddress`、客户端地址和本机网络访问规则。不要把求值端口直接暴露到公网。服务启动方式见 [rewire.service](workbench/rewire.service)。独立部署请使用自己的网关密钥和证书，无需信任仓库里的示例 CA。

公开镜像内置的 Windows 代理为 0.21.5。当前代理源码版本为 0.23.5，局域网页下载的版本与校验值见 `agent/lan.json`。在本机验收归档后，可从 `releases/0.23.5/index.html` 查看安装包和校验清单。发布包不随 Git 分发。

Windows 桌面从 0.23.1 起，点左侧主机名可进入独立的灰阶主机状态页。点「返回会话」回到原会话，也可直接选其他会话。主机状态数据需要两端代理均为 0.23.0 或更高版本，远程活动条需要两端均为 0.22.3 或更高版本。两项功能都需要服务端加载对应的中继方法。旧镜像可在项目根目录对应的运行环境中用 Pharo 执行 `server/install-remote-activity.st` 加载这组方法。脚本不保存镜像。运行 `python3 -B server/test-remote-activity.py` 可在独立镜像中用回环地址验证单机状态、并发查看、活动转发、暂停恢复及旧版兼容。

从 0.23.2 起，Windows 和 Ubuntu 代理在心跳超时或连接中断时显示「正在重连」，保留原任务，使用同一租约重试心跳。单次请求最多等 8 秒，重试前依次等 1 秒、2 秒，此后每次等 4 秒。从上次确认租约起总共最多等 40 秒，包含请求和间隔。恢复后继续原轮次，不重新提交任务。收到暂停或撤销指令后立即处理。失联期间远程暂停可能有延迟，到达时限仍未恢复时代理会请求中断该轮。

从 0.23.3 起，Windows 侧栏中已就绪的远程主机名旁也有「＋」。点它可在该主机新建会话。已有镜像可执行 `server/install-remote-create.st` 加载所需的中继方法，脚本不保存镜像。目标代理无需为此升级。上面的回环测试也会验证跨主机新建、重名、重连和并发提交。

从 0.23.4 起，Windows 侧栏的主机名和「＋」共用整行高亮。主机状态页右上角显示所选主机当前上报的代理版本。已有镜像可执行新版 `server/install-remote-create.st` 加载该字段，无需升级被查看的代理。资源区保留图表，隐藏采样时长与刷新间隔。

从 0.23.5 起，在 Windows 桌面活动条或「调用队列」的当前调用旁点「取消本次」即可中断这一条。排队顺序和暂停状态保持不变，已完成的操作不会撤销。查看端需要升级，已支持暂停的执行端可以继续使用。已有镜像可依次执行新版 `server/install-remote-activity.st` 和 `server/install-remote-create.st`，加载取消操作与桌面能力标记。两个脚本都不保存镜像。回环测试覆盖过期点击、结果先返回、暂停后取消和程序调用。

## 在 Ubuntu 上打包

在 Ubuntu 24.04 amd64 上运行。打包时 Windows 电脑可以关机。推荐使用带测试的命令，构建两端的包并检查 Linux 代理、共享核心、本地协议和归档流程。

```sh
cd ~/Rewire
./client/package.sh --test
```

只需构建时可执行 `./client/package.sh`。成功后，最后一行给出 `client/out/<时间戳>/` 的实际路径。每次生成一对包和一份 `SHA256SUMS`，不覆盖先前的构建。

| 产物 | 用途 |
| --- | --- |
| `Rewire-Agent-v<版本>-Windows-x64.exe` | 带窗口和托盘的 Windows x64 代理，使用 MinGW-w64 交叉编译。 |
| `rewire-agent_<版本>_amd64.deb` | Ubuntu 无界面节点，使用 musl 静态链接。 |
| `SHA256SUMS` | 在产物目录运行 `sha256sum -c SHA256SUMS` 核对两个文件。 |

首次构建需要联网。主机需有 Bash、Python 3.11 或更新版本、rustup、C 编译工具、binutils、curl、rsync、tar、dpkg-deb 和 flock。脚本在 `client/out/cache/ubuntu-amd64/` 内准备 Rust 1.100.1、两个目标的标准库、Rune 和 MinGW-w64，不用 sudo，也不改变用户默认工具链。MinGW 软件包和校验值记录在 `client/packaging/mingw-noble-amd64.sha256`。缓存可复用，空闲时清除后下次会重新下载。迁移项目时可以跳过 `client/out/`，请另外保留 `releases/`。

## 验收与归档

1. 升版时同步修改 `client/VERSION`、`client/Cargo.toml`、`client/Cargo.lock` 中三个 Rewire 包的版本，以及 `client/使用说明.txt` 的标题。运行 `./client/package.sh --test`。
2. Windows 上先等任务完成并保存草稿，再运行这一批的 EXE。核对版本、旧版退出、节点重新上线和对话，按改动检查托盘、录音等功能。程序直接从文件所在位置运行。Ubuntu 打包时会解包执行 `--version`，不会安装 DEB 或启动节点。
3. 确认后，在项目根目录将同一批产物归档。把下面的 `<时间戳>` 换成实际目录名。归档不会重新编译，已有同名版本时会停止。

```sh
./client/package.sh --archive 'client/out/<时间戳>'
./client/package.sh --check
```

`--archive` 核验文件名、哈希、版本和格式，再将两个原包、清单、使用说明、默认约定和本地下载页一起写入 `releases/<版本>/`。`--check` 按当前源码、说明和模板核对本版归档。历史版本可在各自目录中运行 `sha256sum -c SHA256SUMS`。归档后的文件应保持不变。

**网页下载单独更新。** 局域网页面提供的是运行中镜像里的 Windows 包。打包和归档都不会更改网页下载、替换正在运行的代理或保存镜像。部署下载包时，同步更新 `agent/lan.json` 的 `download.version` 和 `download.sha256`，再检查 HTTP 和 HTTPS 下载。

```sh
python3 -B agent/test_lan.py LanTests.test_download
python3 -B agent/test_pwa.py server/nginx/public/rewire-ca.pem ChatPwaTests.test_download
```

## 目录

| 路径 | 用途 |
| --- | --- |
| `client/` | 两端代理与共享核心。`package.sh` 是 Ubuntu 主入口，`package.ps1` 保留 Windows 本机构建方式。 |
| `client/packaging/` | 工具准备、格式校验、归档和下载页模板。`windows/` 和 `ubuntu/` 分别存放对应平台的打包材料。 |
| `agent/`、`agent.ps1` | 局域网测试与 Windows 辅助脚本。 |
| `design/`、`prototypes/` | 共享样式、图标和预览生成工具。 |
| `server/` | 网页素材、测试、部署模板、资源生成和历史升级脚本。 |
| `releases/` | 按版本保存验收过的包及其说明。 |
| `workbench/` | `clean/` 下的公开镜像、配套源码和服务配置。运行镜像与私有变更记录仅保留在本机。 |
| `vm/`、`nginx/` | 运行中的虚拟机和网页入口。`server/nginx/` 另存部署材料和公开证书。 |

## 共享镜像

`server/tonel/` 是与公开镜像对应的类源码。发布更新时，在新 Pharo 镜像中装入审阅过的类、网页静态资源和已校验的代理包。不要将运行中的 `workbench/Rewire.image`、`workbench/Rewire.changes`、访问密钥或会话导出复制到公开目录。

服务从 `workbench/Rewire.image` 执行 `Rewire start`。Pharo 代码在镜像内维护，只有明确授权保存后才写入磁盘。镜像含会话和业务对象，回退时会同时回退这些数据。保留与镜像配套的 `Rewire.changes`、`Pharo*.sources`、`pharo.version` 和 `rewire.service`。代理打包只读取 `client/` 和 `design/`，不带入镜像、会话或网关私钥。

## 网页资源核对

需要核对网页或运行依赖 Tonel 的测试时，先在对应的 Pharo 镜像中求值以下代码。

```smalltalk
| server |
server := FileLocator home resolve / 'Rewire' / 'server'.
(Smalltalk compiler evaluate: (server / 'export-web-inputs.st') contents) value: server
```

导出工具只写出 `RwHomePage` 和 `RwSession` 两份临时文本。它会拒绝覆盖内容不同的文件，请先核对并移走上次的临时导出。临时文件放在 `server/src/`。然后在项目根目录运行以下检查。

```sh
python3 -B server/sync-session-web.py --check
node server/test-web-sw.cjs
node design/check.mjs
```

修改页面后，`sync-session-web.py` 生成的类文本只用于检查和准备更新。写回镜像、保存镜像、发布下载包是独立操作。历史升级脚本依赖当时的版本和输入，不能用来直接重建当前服务。

## 许可

Rewire 自有代码使用 [MIT 许可证](LICENSE)。随附的第三方组件沿用各自的许可证，详见 [Pharo 的许可和版权声明](workbench/PHARO-LICENSE.txt) 与 [Marked 的许可声明](server/vendor/marked-16.4.2/LICENSE.md)。
