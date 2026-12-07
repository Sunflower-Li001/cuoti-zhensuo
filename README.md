# 错题讲堂

我用 ArkTS 和 ArkUI 做了一款初中代数错题复习应用，作为移动应用开发基础期末大作业。它对应课程主题一“交互式剧情探索与多分支决策系统”：学习者先判断虚拟同学在哪一步算错，再选讲法、做同类题；每次作答都会改变进度和学习小结。

## 一次复习怎么进行

1. **找错步**：我把同学的计算拆成两个可点步骤。点到正确步骤会得到提示，找出真正的错步才进入下一步。
2. **选讲法**：每题有“试算检验”和“拆解图示”两条路径，共八条讲法。
3. **看推导**：讲解页先给出关键算式，点开“详细推导”后显示每一步为什么成立。
4. **举一反三**：新题有三个选项。点选后立即锁定并显示对应解析；即使提交小结前关闭应用，重开后仍保留这一选择。
5. **看小结与复习本**：答对才解锁当前讲法和避坑口诀。答错可以换讲法再试；已掌握的题目再次答错时，口诀仍作为复习提示显示。复习本汇总四题的掌握数、讲法探索数和练习次数。

我用 `ClinicStory` 处理步骤转移与统计，用 ArkData Preferences 保存完整进度；页面内容随进度变化。在 `Huawei_Phone` 模拟器上，我验证了练习页锁定、强制关闭后的恢复和两种错答小结。

## 四道错题

| 虚拟同学 | 原题与错解 | 要找出的错误 | 举一反三 |
| --- | --- | --- | --- |
| 小林 · 乘法分配律 | `2(x + 3) → 2x + 3` | 括号外的 2 漏乘常数项 3 | 展开 `3(y + 4)` |
| 小周 · 去括号 | `8 - (x - 2) → 8 - x - 2` | 括号前的减号没有作用到 `-2` | 化简 `10 - (y - 3)` |
| 小陈 · 移项变号 | `3x - 5 = x + 7 → 3x + x = 7 - 5` | 两项跨过等号后都没有变号 | 移项 `4y - 3 = y + 9` |
| 小安 · 去分母 | `(x + 1) / 2 + 1 = 3 → x + 1 + 1 = 6` | 两边乘 2 时漏乘整数项 `+1` | 给 `(y - 2) / 3 + 2 = 4` 去分母 |

## 模拟器画面

我把六张关键页面按同一宽度排在一起；约 126 秒的[实际操作录屏](screenshots/demo-emulator.mp4)包含错答锁定、强制重启、换讲法答对和已掌握后再次答错的过程。

| 错题桌与进度 | 展开的分步推导 | 错答后锁定选项 |
| :---: | :---: | :---: |
| <img src="screenshots/home.jpeg" alt="四道错题卡片与进度条" width="210" /> | <img src="screenshots/guide-detail.jpg" alt="展开后的详细推导" width="210" /> | <img src="screenshots/review-locked-before.png" alt="错答后的选项锁定和针对性解析" width="210" /> |

| 未掌握时的错答小结 | 已掌握后的复习提示 | 我的复习本 |
| :---: | :---: | :---: |
| <img src="screenshots/retry-before-mastered.png" alt="避坑口诀待解锁" width="210" /> | <img src="screenshots/retry-after-mastered.png" alt="已解锁避坑口诀作为复习提示" width="210" /> | <img src="screenshots/archive-updated.jpeg" alt="复习本统计与已解锁口诀" width="210" /> |

其余找错提示、讲法选择和重启前后画面保存在 [screenshots](screenshots/) 中。

## 工程结构

```text
entry/src/main/ets/
├─ model/
│  ├─ ClinicCases.ets       四题内容与选项反馈
│  └─ ClinicStory.ets       状态机、作答锁定与统计
├─ storage/
│  └─ ClinicStore.ets       Preferences 读写与异常恢复
├─ components/              StepHeader、CaseCard、MathChipRow 等组件
├─ pages/
│  ├─ Index.ets             错题桌与五步学习流程
│  └─ ArchivePage.ets       复习本与清空确认
└─ entryability/
   └─ EntryAbility.ets      页面加载与 Ability 生命周期
tests/                       状态机和存储的 13 项 Mock 测试
dist/                        模拟器 HAP 安装包
screenshots/                 实际运行截图与录屏
docs/                        项目报告和测试记录
```

## 运行与测试

1. 我在 DevEco Studio 中打开本工程，选择 `entry`，在 `Huawei_Phone` 模拟器上运行。编译 SDK 为 `5.0.5(17)`，目标和兼容版本为 `5.0.3(15)`。
2. 也可以在已连接的模拟器上安装[预编译 HAP](dist/错题诊所-模拟器.hap)，再启动应用：

   ```powershell
   hdc install -r .\dist\错题诊所-模拟器.hap
   hdc shell aa start -a EntryAbility -b com.example.cuoti.clinic
   ```

3. 我用 Node.js `v24.16.0` 运行模型与存储测试，13 项全部通过：

   ```powershell
   node --test tests/story.test.mjs tests/store.test.mjs
   ```

工程目录含中文字符时，直接运行 `hvigorw` 会报 `Invalid project path`。我把构建所需目录和配置复制到纯英文临时目录执行 `assembleHap`，再将产物放回 `dist/`；具体构建与模拟器操作记录在[测试记录](docs/测试记录.md)中。

实现过程、数据模型、接口和架构图见[项目报告](docs/项目报告.md)。背景和人物插画由我用 GPT 生成；公式、选项与反馈由 ArkUI 组件绘制。我的 GitHub 账号是 `Sunflower-Li001`，仓库为 [Sunflower-Li001/cuoti-zhensuo](https://github.com/Sunflower-Li001/cuoti-zhensuo)。
