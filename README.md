# Codex 视频制作工具

这个仓库配置了六个视频制作项目。OpenChatCut 的官方 Skill 随仓库提交。其他官方 Skill 由安装脚本按固定版本下载到 `.agents/skills/`。Whisper 是转录命令行工具，和 video-use 的 Python 依赖安装到仓库内的独立环境。

| 项目 | 用途 |
| --- | --- |
| [OpenChatCut](https://github.com/0xsline/OpenChatCut) | 通过 MCP 操作编辑器的时间轴、字幕、素材和导出 |
| [HyperFrames](https://github.com/heygen-com/hyperframes) | 用 HTML 制作动画、字幕和视频，安装官方核心 Skill |
| [video-use](https://github.com/browser-use/video-use) | 整理和剪辑口播素材，保留上游编辑脚本 |
| [video-shotcraft](https://github.com/Vincentwei1021/video-shotcraft) | 镜头设计、产品视频、转场和音效 |
| [Remotion](https://github.com/remotion-dev/remotion) | 用 React 制作动画与视频，使用官方发布的 Skill |
| [Whisper](https://github.com/openai/whisper) | 本地语音识别和字幕转录 |

## 用在网页版 Codex

把本仓库选为云端环境的仓库，在环境的安装脚本里加入：

```bash
bash scripts/setup-video-tools.sh
```

需要 Git、FFmpeg（含 ffprobe）和 uv，以及访问 GitHub、PyPI 和 PyTorch CPU 软件包源的权限。制作 Remotion 和 HyperFrames 视频时还需要 Node.js 和对应项目的渲染依赖。安装脚本可在同一工作区重跑。只安装 Skill 文件时，可传 `--skills-only`。

- 烧录字幕或转录时，Whisper 的命令路径是 `.video-tools/venv/bin/whisper`。首次转录需要下载所选模型。
- video-use 的上游 Scribe 工作流需要 ElevenLabs 凭据。用 Whisper 转录时，可让 Codex 按项目需求另行生成字幕。
- OpenChatCut 的 Skill 需要连接正在运行的 OpenChatCut MCP 服务。按[官方连接说明](.agents/skills/openchatcut/references/getting-started.md)配置。云端任务里的 `localhost` 指云端运行环境。把令牌保存在环境的秘密配置里。
- 官方 OpenChatCut Skill 来自 [1d555c2](https://github.com/0xsline/OpenChatCut/tree/1d555c2b0684fd765a97652e5ce59989cb8cfed2/skills/openchatcut)，[授权文件](licenses/openchatcut.txt)随仓库保留。

安装后，可发给 Codex：

> 请用 HyperFrames 做一段 5 秒、竖屏的口播动画 B-roll，导出 MP4。先检查渲染工具，再实际渲染和验证成片。
