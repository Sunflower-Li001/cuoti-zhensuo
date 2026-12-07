# 错题讲堂

这是我用 ArkTS 和 ArkUI 完成的移动应用开发基础期末大作业，仓库名保留为“错题诊所”。作品对应课程主题一“交互式剧情探索与多分支决策系统”。我把一次错题复习拆成五步：找出同学哪一步算错、选择讲法、看分步推导、做一道同类题、查看学习小结。答题结果会改变小结和复习本中的进度。

## 四道错题

| 虚拟同学 | 原题与错解 | 要找出的错误 | 举一反三 |
| --- | --- | --- | --- |
| 小林 · 乘法分配律 | `2(x + 3) → 2x + 3` | 括号外的 2 漏乘常数项 3 | 展开 `3(y + 4)` |
| 小周 · 去括号 | `8 - (x - 2) → 8 - x - 2` | 括号前的减号没有作用到 `-2` | 化简 `10 - (y - 3)` |
| 小陈 · 移项变号 | `3x - 5 = x + 7 → 3x + x = 7 - 5` | 两项跨过等号后都没有变号 | 移项 `4y - 3 = y + 9` |
| 小安 · 去分母 | `(x + 1) / 2 + 1 = 3 → x + 1 + 1 = 6` | 两边乘 2 时漏乘整数项 `+1` | 给 `(y - 2) / 3 + 2 = 4` 去分母 |

我为每道题写了“试算检验”和“拆解图示”两条讲解路径。找错步时先点对的步骤会得到提示，点到真正的错步才进入讲法选择。讲解页可以展开详细推导；举一反三有三个选项，错误选项各有针对性解析。答对后才解锁对应讲法和避坑口诀，复习本会统计已弄懂题数、已探索讲法和练习次数。应用用 ArkData Preferences 保存当前题目、步骤、讲法和已完成记录；我在模拟器中验证了强制关闭后的恢复。

## 模拟器画面

首页的进度条与错题卡片：

![错题讲堂首页](screenshots/home.jpeg)

展开后的分步推导：

![分步推导](screenshots/guide-detail.jpg)

复习本中的口诀与统计：

![我的复习本](screenshots/archive-updated.jpeg)

我在 2026 年 12 月 7 日重录了约 126 秒的 [模拟器实际操作视频](screenshots/demo-emulator.mp4)：从找错、换讲法到三选一作答，并在提交小结前强制关闭应用，重开后检查已锁定选项。第一次答错的[待解锁小结](screenshots/retry-before-mastered.png)和掌握后换讲法再答错的[复习提示](screenshots/retry-after-mastered.png)都保留了画面；其余截图在 [screenshots](screenshots/) 中。

## 运行与测试

我在本机使用 DevEco Studio 的 `D:\100\DevEco Studio\DevEco Studio\sdk`（`5.0.5(17)`）编译，目标和兼容版本均为 `5.0.3(15)`；验收设备是 `Huawei_Phone` 手机模拟器。DevEco Studio 打开工程后可运行 `entry`。我也用以下命令复测模型和存储，13 项测试全部通过：

```powershell
node --test tests/story.test.mjs tests/store.test.mjs
```

工程目录含中文字符时，直接在目录中运行 `hvigorw` 会报 `Invalid project path`。我把 `AppScope`、`entry`、`hvigor`、`build-profile.json5`、`hvigorfile.ts`、`oh-package.json5` 复制到纯英文临时目录，在那里执行 `assembleHap`，再把生成的 HAP 复制到 [dist/错题诊所-模拟器.hap](dist/错题诊所-模拟器.hap)。本机使用的核心命令如下：

```powershell
$env:DEVECO_SDK_HOME = 'D:\100\DevEco Studio\DevEco Studio\sdk'
& 'D:\100\DevEco Studio\DevEco Studio\tools\node\node.exe' `
  'D:\100\DevEco Studio\DevEco Studio\tools\hvigor\bin\hvigorw.js' `
  --no-daemon --mode module -p module=entry@default -p product=default assembleHap
& 'D:\dev\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe' `
  install -r 'D:\错题诊所-期末大作业\dist\错题诊所-模拟器.hap'
```

我将题目数据放在 `ClinicCases.ets`，状态转移放在 `ClinicStory.ets`，持久化放在 `ClinicStore.ets`；`Index.ets` 与 `ArchivePage.ets` 负责两页交互。实现过程、接口和验证证据见 [项目报告](docs/项目报告.md) 与 [测试记录](docs/测试记录.md)。背景和人物插画由我用 GPT 生成，公式、选项和反馈由 ArkUI 组件绘制。

我的 GitHub 账号是 `Sunflower-Li001`，仓库地址是 [Sunflower-Li001/cuoti-zhensuo](https://github.com/Sunflower-Li001/cuoti-zhensuo)。
