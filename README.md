# 雾港来信（Mydazuoye）

一封迟到七年的信，把江舟带回海边小城。调查失踪姐姐留下的证据，在午夜潮水到来以前，决定你愿意相信谁、愿意公开什么。

使用 **ArkTS + ArkUI** 原生开发的 HarmonyOS 互动叙事应用，对应主题一「交互式剧情探索与多分支决策系统」。

**[▶ 观看 74 秒演示视频](https://bao-baoyi.github.io/hello-test/Mydazuoye/docs/%E9%9B%BE%E6%B8%AF%E6%9D%A5%E4%BF%A1-%E6%BC%94%E7%A4%BA%E8%A7%86%E9%A2%91.mp4)**

---

## 演示视频

[雾港来信-演示视频.mp4](https://bao-baoyi.github.io/hello-test/Mydazuoye/docs/%E9%9B%BE%E6%B8%AF%E6%9D%A5%E4%BF%A1-%E6%BC%94%E7%A4%BA%E8%A7%86%E9%A2%91.mp4) · 74 秒 / 720×1560 / H.264，录制自 DevEco Studio 原生预览器的实际运行画面：

1. 首页封面与「故事目录」六章标题
2. 「继续我的旅程」→ 第 01 章「来自七年前的昨天」正文阅读与滑动
3. 做出选择「带着信，走进雾港」→ 新节点「无人认领的站台」，林澈出场、帆布包线索
4. 继续选择「问他为什么认识姐姐」→「镜头背后的人」
5. 线索簿（已发现 1/12 件线索）与雾中之人（人物关系 2/5 渐渐靠近）

## 界面预览

以下为 DevEco Studio 原生预览器的实际渲染，非网页概念图。

| 剧情阅读 | 线索与联动规则 | 巡检台 |
| --- | --- | --- |
| ![剧情阅读](Mydazuoye/docs/screenshots/剧情阅读.png) | ![联动规则](Mydazuoye/docs/screenshots/联动规则.png) | ![巡检台](Mydazuoye/docs/screenshots/巡检台.png) |

## 内容规模

- **6 章** 主线剧情，**28 个** 剧情节点，**45 个** 行动选项
- **12 件** 可调查线索，**4 名** 关键人物，**2 道** 互动谜题，**5 种** 结局
- 离线原创 SVG 场景插画，无外部资源依赖

## 可玩的内容

- **选择影响剧情**：信任与勇气在 0—5 之间变化，钥匙、录音、账本、证言和电台状态共同决定可执行操作。锁定选项给出具体原因。
- **调查有代价**：调查收集线索，但会消耗故事分钟；重复调查不重复扣时，阅读本身不计时。
- **午夜潮汐**：从 22:30 开始，累计行动超过 90 分钟触发遗憾结局；恰好 90 分钟仍可进行即时的最终选择。
- **可推理的谜题**：船票日期对应四位密码，值班手记对应电台呼号。错误答案真实扣时，同时提供撬盒、跳过、重新联络等替代路径。
- **独立存档**：行动后自动保存；三个手动书签保留独立快照。读档后可改选分支，新旅程保留结局收藏。
- **人物与线索**：未遇到的人物、未发现的线索隐藏正文；人物关系实时变化，线索可重读并查看推想。
- **阅读设置**：四档字号、探索提示开关、原生线索弹层、选择足迹与关于页面。

## 目录结构

```
Mydazuoye/
├── AppScope/                 # 应用级配置与资源
├── entry/                    # 主模块
│   └── src/main/ets/
│       ├── pages/            # Index（主页面与状态协调）、About（关于页）
│       ├── components/       # StoryLibrary（线索/人物/档案）、StoryVisuals（场景插画）、PatrolMap（巡检台）
│       ├── model/            # StoryEngine（状态机）、StoryData（剧情与选项）、StoryTypes、PatrolEngine、FloorPlan
│       ├── data/             # StoryStorage（串行写入 Preferences）、PatrolStorage
│       └── entryability/     # EntryAbility 应用入口
├── docs/                     # 需求说明书、测试结果、界面截图、演示视频
├── hvigor/                   # 构建配置
└── scripts/                  # build.ps1 本地构建脚本、测试脚本、资源生成脚本
```

## 本地运行

1. 用 DevEco Studio 打开 `Mydazuoye` 工程，等待同步完成。
2. 打开 `entry/src/main/ets/pages/Index.ets`，点击右侧 **Previewer** 查看手机页面；资源或代码变更后点击预览面板的重新加载。
3. 真机或模拟器运行需在 DevEco 中配置本人调试签名，选择 API 17 或更高版本的设备，运行 `entry` 模块。

开发环境：DevEco Studio 5.1 工具链，HarmonyOS 5.1.0 / API 18，最低 API 17。

```powershell
# 本地构建
powershell -NoProfile -ExecutionPolicy Bypass -File Mydazuoye/scripts/build.ps1

# DevEco 原生 ArkTS/Hypium 本地测试
powershell -NoProfile -ExecutionPolicy Bypass -File Mydazuoye/scripts/build.ps1 -Task test
```

## 架构

```mermaid
flowchart TD
  A[EntryAbility] --> UI[Index 页面与状态协调]
  D[StoryData 剧情与选项] --> E[StoryEngine 状态机]
  UI -->|选择 调查 解谜| E
  E -->|独立 StorySnapshot| UI
  UI --> V[场景与阅读界面]
  UI --> L[StoryLibrary 线索 人物 档案 设置]
  L -->|操作回调| UI
  UI -->|StoryBook| S[StoryStorage 串行写入]
  S --> P[ArkData Preferences]
  P -->|启动读取与 decodeBook 校验| E
```

## 文档

- [软件需求说明书](Mydazuoye/docs/软件需求说明书.md)
- [剧情测试结果](Mydazuoye/docs/story-test-results.txt) · [Hypium 测试结果](Mydazuoye/docs/story-hypium-results.txt) · [巡检台测试结果](Mydazuoye/docs/patrol-test-results.txt)
- 工程内说明：[Mydazuoye/README.md](Mydazuoye/README.md)
