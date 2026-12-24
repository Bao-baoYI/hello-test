# 雾港来信

一封迟到七年的信，把江舟带回海边小城。调查失踪姐姐留下的证据，在午夜潮水到来以前，决定你愿意相信谁、愿意公开什么。

这是使用 ArkTS 与 ArkUI 开发的原生 HarmonyOS 互动叙事应用，对应主题一「交互式剧情探索与多分支决策系统」。当前内容包含 **6 章、28 个剧情节点、45 个行动选项、12 件线索、4 名关键人物、2 道互动谜题、5 种结局**，配有离线原创 SVG 场景插画。

## 本地查看

1. 用 DevEco Studio 打开工程，等待同步。
2. 打开 `entry/src/main/ets/pages/Index.ets`，点击右侧 **Previewer** 查看手机页面。资源或代码变更后，点击预览面板的重新加载。
3. 点击「拆开来信，进入雾港」。向下滚动阅读正文，在底部做出选择。场景上的调查标记与正文后的调查入口均可使用。
4. 返回首页可进入「线索」「人物」「档案」。档案中有自动存档、三个手动书签、结局收藏、选择足迹、字号与提示设置。
5. 真机或模拟器运行需要在 DevEco 中配置本人的调试签名，选择 API 17 或更高版本的设备，再运行 `entry`。

开发环境：DevEco Studio 5.1 工具链，HarmonyOS 5.1.0 API 18，最低 API 17。`scripts/build.ps1` 默认使用 `C:/Program Files/Huawei/DevEco Studio`，安装位置不同时修改该脚本中的路径。

```powershell
# 本地构建
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build.ps1

# DevEco 原生 ArkTS/Hypium 本地测试
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build.ps1 -Task test

# 同一测试文件的主机复核，仅适配 Hypium 断言
& 'C:/Program Files/Huawei/DevEco Studio/tools/node/node.exe' scripts/test-story.cjs
```

## 实际运行画面

以下来自 DevEco 原生 Previewer 的实际渲染，非网页概念图。

![剧情阅读](docs/screenshots/剧情阅读.png)

已验证首页封面与阅读页的原生渲染。应用操作演示视频见 [https://bao-baoyi.github.io/hello-test/Mydazuoye/docs/%E9%9B%BE%E6%B8%AF%E6%9D%A5%E4%BF%A1-%E6%BC%94%E7%A4%BA%E8%A7%86%E9%A2%91.mp4](https://bao-baoyi.github.io/hello-test/Mydazuoye/docs/%E9%9B%BE%E6%B8%AF%E6%9D%A5%E4%BF%A1-%E6%BC%94%E7%A4%BA%E8%A7%86%E9%A2%91.mp4)（74 秒，720×1560，录制自 DevEco Studio 原生预览器的实际运行画面）。

## 可玩的内容

- **选择影响剧情**：信任与勇气在 0—5 之间变化，钥匙、录音、账本、证言和电台状态共同决定可执行操作。锁定选项给出具体原因。
- **调查有代价**：调查收集线索，但会消耗故事分钟。重复调查不重复扣时。阅读本身不计时。
- **午夜潮汐**：从 22:30 开始，累计行动超过 90 分钟触发遗憾结局；恰好 90 分钟仍可进行即时的最终选择。
- **可推理的谜题**：船票日期对应四位密码，值班手记对应电台呼号。错误答案真实扣时，也提供撬盒、跳过和重新联络等其他路径。
- **独立存档**：行动后自动保存；三个手动书签保留独立快照。读档后可以改选分支，新旅程保留结局收藏。
- **人物与线索**：未遇到的人物和未发现的线索隐藏正文；人物关系实时变化，线索可重读并查看推想。
- **阅读设置**：四档字号、探索提示开关、原生线索弹层、选择足迹与关于页面。

## 架构和数据流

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
  UI -->|UIContext Router| B[About 页面]
```

| 文件 | 职责 |
| --- | --- |
| `model/StoryTypes.ets` | 剧情节点、选项、线索、人物、快照、书签等接口 |
| `model/StoryData.ets` | 原创剧情、人物、十二件线索及分支条件 |
| `model/StoryEngine.ets` | 选择校验、属性更新、调查去重、谜题、潮汐判定、快照校验 |
| `data/StoryStorage.ets` | Preferences 读取、串行保存、flush 和错误传播 |
| `pages/Index.ets` | 旅程首页、阅读页、界面状态、存读档与交互反馈 |
| `components/StoryLibrary.ets` | 线索、人物、存档、结局、足迹和设置组件 |
| `components/StoryVisuals.ets` | 统一颜色、图标与场景资源映射 |
| `pages/About.ets` | 原生页面导航与作品说明 |
| `scripts/generate-assets.cjs` | 可重新生成场景、图标和应用图标的矢量源代码 |

完整需求、数据结构、接口约定和测试矩阵见 [软件需求说明书](docs/软件需求说明书.md)。旧巡检模型保留为迁移前参考，不再由应用主界面或测试入口调用；旧工程源代码另备份在本地 `.local-backup/before-fog-harbor.zip`，该目录已忽略。

## 验证结果和范围

- DevEco 完整 HAP 构建通过，输出位于 `entry/build/default/outputs/default/entry-default-unsigned.hap`。
- DevEco 真实 ArkTS/Hypium 本地测试：**24 项通过，0 Failure，0 Error**。原始结果见 [story-hypium-results.txt](docs/story-hypium-results.txt)。
- 同一业务源代码和测试文件在主机适配器中复核：24 项通过。见 [story-test-results.txt](docs/story-test-results.txt)。
- 覆盖正常、边界、异常、恢复四类情形：五种结局、证据门槛、信任和勇气门槛、90/91 分钟边界、两种谜题、非法输入、重复调查、损坏存档、快照独立性和剧情图引用完整性。
- 已在原生 Previewer 看到首页和阅读页实际运行。JSON 往返及读档逻辑已经测试；**真实设备杀进程重启后的 Preferences 持久化仍需签名部署后验证**。当前工程没有设备调试签名，HAP 为未签名包，不能直接安装到普通真机。
- 尚未制作正式设备操作录屏；没有创建 GitHub 仓库或上传代码。本人账号与实质性提交记录需后续由实际提交人完成，文档不代替个人贡献证明。

## 建议演示路线

拆信 → 旧车站调查帆布包 → 询问林澈并展示来信 → 雨巷调查公告栏 → 茶馆听完老周证言 → 接过钥匙 → 打开档案馆侧门 → 调查账本 → 密码盒输入 `0317` → 备份录音 → 地下通道调查刻痕并走东侧 → 扶林澈过闸 → 调查手记 → 电台发送长短长 `-.-` → 听完沈岚证言 → 最终选择。

在关键选择前手动存入书签，再读档改走其他路线，可以展示不同结局和状态恢复。
