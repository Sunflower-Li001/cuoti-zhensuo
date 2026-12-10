# 错题讲堂（错题诊所）

基于 **HarmonyOS ArkTS + ArkUI + Canvas + ArkData Preferences** 开发的初中代数错题互动诊断与学习应用（移动应用开发基础期末大作业，对应课程主题一「交互式剧情探索与多分支决策系统」，仓库名保留为 `cuoti-zhensuo`）。

---

## 一、项目概述与核心亮点

学生整理代数错题时，往往只抄正确答案，却说不清“哪一步开始算错、为什么错”。本应用将错题复习重构为一条**状态机驱动、可动手实验、可随手打草稿、可跨重启恢复**的五步互动闭环：

> **错题桌（`home`） → 找错步（`spot`） → 选讲法（`choose`） → 分步拆解 + Canvas 动态实验（`guide`） → 举一反三（`review`） → 学习小结（`result`） & 我的复习本（`ArchivePage`）**

### 核心亮点
1. **艾宾浩斯遗忘曲线 + SM-2「个人易错点记忆模型」与参数化靶向特训**：`MemoryModel.ets` 为 4 类代数易错点独立维护记忆稳定性 $S$、易错难度 $D$、连对/出错次数与上次练习时间戳，按 $R(t) = e^{-t/S}$ 实时计算各易错点的保持率与紧迫度排名；首页与复习本自动置顶最薄弱错因，复习本内嵌 `MemoryRadarCanvas` 绘制四维保持率柱图并提供 **`模拟 +1天` / `模拟 +3天`** 遗忘曲线衰减演示；点击「靶向特训」由算法动态生成新系数变式题与专属干扰项解析，答完即时更新记忆模型并落盘。
2. **ArkUI `Canvas` 动态数学实验室（真算法实时可视化）**：在分步拆解页内置由 `MathLabEngine.ets` 驱动的交互式 `Canvas` 图形，拖动 `x` 滑块即可实时重绘——小林的**动态面积拼图**（红色斜线标出漏乘面积）、小周的**动态数轴对比尺**（直观展示恒定 `+4` 符号误差）、小陈与小安的**实时倾斜方程天平**（一键对比错解失衡 vs 修正后恢复水平平衡）。
3. **随时呼出的悬浮「随手演草纸」（Canvas 触控画板）**：学习流程任意页面点击顶栏「草稿纸」，即可弹出半透明方格演草纸，支持手指/鼠标流畅书写、墨绿/批注红/标注蓝三色切换、按笔撤销与一键清空，并同步提示当前题目。
4. **云端扩展题库同步（`@kit.NetworkKit` + 离线缓存）**：通过鸿蒙原生 `http` 模块从 GitHub / jsDelivr 双源 HTTPS 拉取 [cloud/extra-cases.json](cloud/extra-cases.json) 扩展错题（如「完全平方公式」「合并同类项」），自动缓存至 `Preferences`，断网也能无缝加载。
5. **严格状态机、跨重启持久化与 23 项源码级自动化测试**：`ClinicStory` 有限状态机升级至 `version: 5`，支持每页 `←` 逐级返回与系统返回手势；与 `MemoryState` 一同通过 `ArkData Preferences` 持久化；直接剥离 `.ets` 类型在 Node 中运行 23 项自动化单元测试（含内存 Mock Preferences、遗忘曲线时间推进与 HTTP 双源/离线缓存 Mock 测试），全部通过。

---

## 二、四道典型错题与双路径设计

| 虚拟同学 | 知识点与原题 | 同学错解 | 核心错因 | Canvas 动态实验 | 举一反三 |
| --- | --- | --- | --- | --- | --- |
| **小林** | 乘法分配律 `2(x + 3)` | `2x + 3` | 括号外 `2` 漏乘常数项 `3` | 动态面积拼图（红斜线缺块） | 展开 `3(y + 4)` |
| **小周** | 去括号 `8 - (x - 2)` | `8 - x - 2` | 括号前减号未作用到 `-2` | 动态数轴对比尺（恒差 `+4`） | 化简 `10 - (y - 3)` |
| **小陈** | 移项变号 `3x - 5 = x + 7` | `3x + x = 7 - 5` | 跨等号两项均未变号 | 方程动态天平（错解倾斜/修正平衡） | 移项 `4y - 3 = y + 9` |
| **小安** | 去分母 `(x + 1)/2 + 1 = 3` | `x + 1 + 1 = 6` | 两边乘 `2` 漏乘整数项 `+1` | 方程动态天平（错解倾斜/修正平衡） | `(y - 2)/3 + 2 = 4` |

每道题均提供**「特值试算检验」**与**「拆解图示」**两条讲解路径，复习本汇总已弄懂题数（`/4`）、已探索讲法（`/8`）、累计练题次数、已解锁避坑口诀及二次确认清空功能。

---

## 三、界面展示与实机录屏

<table>
  <tr>
    <td align="center"><b>首页 · 错题桌与记忆推荐</b></td>
    <td align="center"><b>找错步 · 即时引导提示</b></td>
    <td align="center"><b>Canvas 动态面积拼图</b></td>
    <td align="center"><b>Canvas 方程动态天平</b></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/home.jpeg" width="195" alt="错题讲堂首页" /></td>
    <td align="center"><img src="screenshots/spot-hint.png" width="195" alt="找错步提示" /></td>
    <td align="center"><img src="screenshots/canvas-area-lab.jpeg" width="195" alt="Canvas动态面积拼图" /></td>
    <td align="center"><img src="screenshots/canvas-balance-lab.jpeg" width="195" alt="Canvas动态方程天平" /></td>
  </tr>
  <tr>
    <td align="center"><b>随手演草纸 · 橡皮擦/三色笔</b></td>
    <td align="center"><b>练习锁定 · 强杀重启恢复</b></td>
    <td align="center"><b>学习小结 · 答对解锁口诀</b></td>
    <td align="center"><b>已掌握换讲法答错提示</b></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/scratch-pad.jpeg" width="195" alt="悬浮手写演草纸" /></td>
    <td align="center"><img src="screenshots/review-restored.png" width="195" alt="练习锁定重启后" /></td>
    <td align="center"><img src="screenshots/result.png" width="195" alt="答对解锁避坑口诀" /></td>
    <td align="center"><img src="screenshots/retry-after-mastered.png" width="195" alt="已掌握换讲法答错" /></td>
  </tr>
  <tr>
    <td align="center"><b>易错点记忆模型与遗忘曲线</b></td>
    <td align="center"><b>12 套模板随机变式特训</b></td>
    <td align="center"><b>云端扩展题库同步与缓存</b></td>
    <td align="center"><b>云端专题诊断与错因反馈</b></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/memory-model.jpeg" width="195" alt="易错点记忆模型" /></td>
    <td align="center"><img src="screenshots/targeted-drill.jpeg" width="195" alt="随机变式靶向特训" /></td>
    <td align="center"><img src="screenshots/cloud-sync.jpeg" width="195" alt="云端扩展题库同步" /></td>
    <td align="center"><img src="screenshots/cloud-case.jpeg" width="195" alt="云端专题练习" /></td>
  </tr>
</table>

- **真实模拟器操作录屏（约 126 秒）**：[screenshots/demo-emulator.mp4](screenshots/demo-emulator.mp4)（涵盖找错提示、双讲法切换、三选一作答锁定、强杀重启恢复与复习本统计）。
- **全部验证截图目录**：[screenshots/](screenshots/)。

---

## 四、工程结构

```text
cuoti-zhensuo/
├── entry/src/main/ets/
│   ├── entryability/EntryAbility.ets      # UIAbility 完整生命周期 + hilog 日志与启动预读
│   ├── model/
│   │   ├── ClinicCases.ets                # 四道代数错题、双路径讲解与三选一解析数据
│   │   ├── ClinicStory.ets                # 六状态有限状态机（v5）、作答锁定与存档校验
│   │   ├── MathLabEngine.ets              # Canvas 动态实验纯 ArkTS 数学计算引擎
│   │   └── MemoryModel.ets                # 遗忘曲线 + SM-2 易错点记忆模型与动态变式出题引擎
│   ├── storage/ClinicStore.ets            # ArkData Preferences 读写、flush 与异常容错
│   ├── network/CloudCaseSync.ets          # @kit.NetworkKit 双源 HTTPS 云端同步与离线缓存
│   ├── pages/
│   │   ├── Index.ets                      # 错题桌、记忆推荐、云端扩展题与五步互动主页面
│   │   └── ArchivePage.ets                # 我的复习本（记忆保持率图、时间模拟与避坑口诀）
│   └── components/
│       ├── StepHeader.ets                 # 顶部导航栏（← 返回 / 草稿纸 / 复习本 / 错题桌）
│       ├── CaseCard.ets                   # 错题卡片与双路径解锁状态
│       ├── MathChipRow.ets                # 动态公式标签行
│       ├── MathLabCanvas.ets              # Canvas 动态面积拼图 / 数轴 / 倾斜天平
│       ├── ScratchPadSheet.ets            # 双层 Canvas 触控演草纸（三色笔/局部橡皮擦/撤销）
│       ├── MemoryRadarCanvas.ets          # Canvas 四维易错点记忆保持率柱图
│       ├── TargetedDrillSheet.ets         # 12 套多模板真随机变式靶向特训浮层
│       └── CloudCaseSheet.ets             # 云端扩展专题练习浮层
├── cloud/extra-cases.json                 # 公开只读云端扩展题库 JSON
├── tests/                                 # 23 项 Node 源码级单元测试与 Mock 持久化/网络测试
│   ├── story.test.mjs
│   ├── store.test.mjs
│   ├── mathlab.test.mjs
│   ├── memory.test.mjs
│   └── cloud.test.mjs
├── dist/错题诊所-模拟器.hap                # 最新编译好的 HarmonyOS 模拟器安装包
└── docs/                                  # 详细项目报告（含架构/数据流/状态图）与测试记录
```

---

## 五、开发环境、运行与测试

- **开发环境**：DevEco Studio 5.x，编译 SDK `5.0.5(17)`，目标/兼容版本 `5.0.3(15)`，验收设备 `Huawei_Phone`（HarmonyOS 5.0.3 模拟器），Node.js `v24.16.0`。

### 1. 在 DevEco Studio 中运行
1. 将仓库放在**纯英文路径**下（`hvigorw` 对中文目录会报 `Invalid project path`）。
2. 用 DevEco Studio 打开工程，启动 `Huawei_Phone` 模拟器后直接运行 `entry` 模块。

### 2. 直接安装预编译 HAP 到模拟器
```powershell
hdc install -r dist/错题诊所-模拟器.hap
hdc shell aa start -a EntryAbility -b com.example.cuoti.clinic
```

### 3. 运行 23 项源码级自动化单元测试
```powershell
node --test tests/story.test.mjs tests/store.test.mjs tests/mathlab.test.mjs tests/memory.test.mjs tests/cloud.test.mjs
```

---

## 六、相关文档与作者信息

- **完整项目报告（需求、三层架构图、接口约定与迭代记录）**：[docs/项目报告.md](docs/项目报告.md)
- **自动化测试与模拟器验收记录**：[docs/测试记录.md](docs/测试记录.md)
- **GitHub 账号**：`Sunflower-Li001`
- **仓库地址**：[https://github.com/Sunflower-Li001/cuoti-zhensuo](https://github.com/Sunflower-Li001/cuoti-zhensuo)
