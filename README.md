# 旅忆・鸿蒙旅行数字记忆馆

HarmonyOS 原生应用 + 原子化元服务工程骨架（应用创新赛道）。

> 本仓库为 **ArkTS / Stage 模型** 原生工程，不是 Web / 小程序移植。

## 真机部署（推荐）

```bash
# 可视化向导
open "./preview/deploy.html"
# 或 http://127.0.0.1:8765/deploy.html

# 已装 DevEco：一键打开工程
zsh ./scripts/setup-deveco.sh

# 还在下载：装好后自动打开
zsh ./scripts/wait-and-open-deveco.sh
```

详细步骤：`docs/真机元服务部署.md`、`docs/真机签名与运行.md`

若本机使用 Clash，代理：`127.0.0.1:7890`。

## 工程结构

```text
TravelMemoryMuseum/
├── AppScope/                 # 应用全局配置
├── docs/                     # 初赛申报文案与演示提纲
└── entry/src/main/ets/
    ├── entryability/         # UIAbility 入口
    ├── formability/          # 元服务 FormExtensionAbility
    ├── widgets/              # 三张桌面卡片
    ├── pages/                # 手机/平板/手表自适应页面
    ├── services/             # 分布式 / 端侧 AI / 围栏 / 安全
    ├── model/                # 数据模型
    └── viewmodel/            # 首页业务编排
```

## 四步演示主线（已落地）

| 顺序 | 能力 | 入口 |
| --- | --- | --- |
| 0 | **本地 / 云端双存储** | 首页模式切换 + [存储方案](./docs/存储方案.md) |
| 1 | 真机元服务三卡片 | Form 卡片 + [真机部署清单](./docs/真机元服务部署.md) |
| 2 | 手机→平板分布式流转 | `pages/DistributedFlowPage.ets` |
| 3 | 端侧离线图像分类 | `pages/OnDeviceClassifyPage.ets` |
| 4 | 答辩流程图 | [docs/答辩流程图.md](./docs/答辩流程图.md) |

### 日记存储（对齐原站）

- **本地模式**：Preferences JSON（≈ IndexedDB）
- **云端模式**：本地必写 + Supabase REST 上传
- 页面：写日记 / 存储设置 / 同步云端

## 已落地的赛事要点

| 评审点 | 落地位置 |
| --- | --- |
| 原子化元服务 | `TravelFormAbility` + 三张卡片（含打卡/跳转事件） |
| 分布式协同 | `DistributedService.runPhoneToTabletFlow` + 流转页 |
| 端侧离线 AI | `OnDeviceAIService.classifyDetailed` + 分类页 |
| 多端自适应 | `BreakpointSystem` + `Index` |
| 生物认证 / 围栏 | `SecureArchiveService` / `GeofenceService` |

真机可将本地规则引擎替换为 CoreVision，将流转同步段替换为分布式文件 API（接口已留好）。

## 浏览器预览（无 DevEco 时）

```bash
cd preview && python3 -m http.server 8765
# 打开 http://127.0.0.1:8765/ 与 http://127.0.0.1:8765/defense.html
```

## 文档

- [初赛申报方案](./docs/初赛申报方案.md)
- [真机元服务部署](./docs/真机元服务部署.md)
- [答辩流程图](./docs/答辩流程图.md)
- [原型演示提纲](./docs/原型演示提纲.md)

## 与旧 Web 仓库关系

同级目录 `digital-travel-diary` 仅作交互参考，**不作为参赛提交主体**。
