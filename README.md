# 错题讲堂

小安解方程时得出 `x = 4`，天平两边都是 6，为什么代回原题却差了 0.5？

我把四道常见的初中代数错题做成了一个 HarmonyOS 应用。学习者给四位虚拟同学讲题，先指出第一处错误，再选择试算或拆解，最后用一道同类题检验。这个设计对应课程主题一「交互式剧情探索与多分支决策系统」。

[模拟器操作演示（2 分 14 秒）](screenshots/demo-emulator.mp4) · [项目报告](docs/项目报告.md) · [测试记录](docs/测试记录.md) · [模拟器安装包](dist/错题诊所-模拟器.hap)

我在 `00:35` 从最近任务清除应用，重开后仍能看到刚才选错的式子。`00:54` 的天平解释了为什么两边一样重也可能算错。`01:18` 打开复习本，可以看到两次作答只掌握了一道题。

## 一道题如何走出不同的结果

<table>
  <tr>
    <td align="center"><a href="screenshots/home-v6.jpeg"><img src="screenshots/home-v6.jpeg" width="212" alt="错题桌与进度" /></a><br/>错题桌与进度</td>
    <td align="center"><a href="screenshots/an-wrong-balance.jpeg"><img src="screenshots/an-wrong-balance.jpeg" width="212" alt="x = 4，错式也能平衡" /></a><br/>x = 4，错式也能平衡</td>
    <td align="center"><a href="screenshots/an-verified.jpeg"><img src="screenshots/an-verified.jpeg" width="212" alt="x = 3，代回原式成立" /></a><br/>x = 3，代回原式成立</td>
  </tr>
  <tr>
    <td align="center"><a href="screenshots/an-locked.jpeg"><img src="screenshots/an-locked.jpeg" width="212" alt="选错后看漏乘的那一项" /></a><br/>选错后看漏乘的那一项</td>
    <td align="center"><a href="screenshots/an-summary.jpeg"><img src="screenshots/an-summary.jpeg" width="212" alt="换讲法后答对" /></a><br/>换讲法后答对</td>
    <td align="center"><a href="screenshots/an-archive.jpeg"><img src="screenshots/an-archive.jpeg" width="212" alt="两次练习只掌握一题" /></a><br/>两次练习只掌握一题</td>
  </tr>
</table>

- **找错时可以再试。** 我在小安的题里点步骤 1，页面会提醒我再看整数项。点步骤 2，才出现两种讲法。
- **讲法不同，看到的依据不同。** 试算能看到 `3.5 ≠ 3`。逐项乘 2 能看出漏掉了哪一项。拖动天平还能比较错式与原式。
- **选答案就记一次。** 选错会显示这一步错在哪。等进度保存后重启，原来的选项和解析仍在。换讲法答对会解锁口诀，打开小结不会多记一次。

## 四位同学的错题

| 错题类型 | 原题 | 虚拟同学的错解 | 我设计的关键错误 | 举一反三 |
| --- | --- | --- | --- | --- |
| 乘法分配律 | `2(x + 3)` | 小林写成 `2x + 3` | 括号外的 2 漏乘常数项 3 | 展开 `3(y + 4)` |
| 去括号 | `8 - (x - 2)` | 小周写成 `8 - x - 2` | 括号前的减号没有作用到 `-2` | 化简 `10 - (y - 3)` |
| 移项变号 | `3x - 5 = x + 7` | 小陈写成 `3x + x = 7 - 5` | 跨等号后两项都没变号 | 移项 `4y - 3 = y + 9` |
| 去分母 | `(x + 1) / 2 + 1 = 3` | 小安写成 `x + 1 + 1 = 6` | 两边乘 2 时漏乘整数项 `+1` | 给 `(y - 2) / 3 + 2 = 4` 去分母 |

## 复习时可以做什么

我用 ArkUI Canvas 画面积、数轴、天平和草稿纸。草稿纸的方格和笔迹分两层，擦掉字以后还能看见底下的格子。

复习本按四类错因分别记录作答。图里的百分比是根据答题记录算出的复习参考值。小安第一次答对后模拟推移一天，数值从 100% 降到约 37%。每类错因各有三种变式。特训会更新练习次数和记忆记录，云端扩展题则单独练习。

<table>
  <tr>
    <td align="center"><a href="screenshots/canvas-area-lab.jpeg"><img src="screenshots/canvas-area-lab.jpeg" width="212" alt="小林的面积拼图" /></a><br/>小林的面积拼图</td>
    <td align="center"><a href="screenshots/scratch-pad.jpeg"><img src="screenshots/scratch-pad.jpeg" width="212" alt="分层草稿纸" /></a><br/>分层草稿纸</td>
    <td align="center"><a href="screenshots/an-day-one.jpeg"><img src="screenshots/an-day-one.jpeg" width="212" alt="隔天复习的估计值" /></a><br/>隔天复习的估计值</td>
  </tr>
  <tr>
    <td align="center"><a href="screenshots/drill-v6.jpeg"><img src="screenshots/drill-v6.jpeg" width="212" alt="按错因生成变式" /></a><br/>按错因生成变式</td>
    <td align="center"><a href="screenshots/cloud-sync.jpeg"><img src="screenshots/cloud-sync.jpeg" width="212" alt="同步扩展专题" /></a><br/>同步扩展专题</td>
    <td align="center"><a href="screenshots/lu-cloud.jpeg"><img src="screenshots/lu-cloud.jpeg" width="212" alt="小陆的完全平方公式" /></a><br/>小陆的完全平方公式</td>
  </tr>
</table>

## 运行与测试

我用 DevEco Studio 和 ArkTS 开发，编译 SDK 为 `5.0.5(17)`，目标和兼容版本均为 `5.0.3(15)`。工程放在英文路径下，启动 `Huawei_Phone` 模拟器后，在 DevEco Studio 里运行 `entry` 模块。使用已打包的 HAP 时，我在工程根目录执行以下命令。

```powershell
hdc install -r "dist/错题诊所-模拟器.hap"
hdc shell aa start -a EntryAbility -b com.example.cuoti.clinic
```

12 月 13 日，我用 Node.js `v24.16.0` 重新运行了 5 个测试文件，[29 项全部通过](docs/node-test-1213.txt)。

```powershell
node --test tests/story.test.mjs tests/store.test.mjs tests/mathlab.test.mjs tests/memory.test.mjs tests/cloud.test.mjs
```

## 工程结构

```text
entry/src/main/ets/
├── entryability/EntryAbility.ets    应用启动和窗口生命周期
├── pages/                           Index 讲题、ArchivePage 复习
├── components/                      顶栏、题卡、数学实验、草稿纸和练习浮层
├── model/
│   ├── ClinicCases.ets              四题、讲法和每个选项的解析
│   ├── ClinicStory.ets              状态转移、即时计分及 v5 存档迁移
│   ├── MathLabEngine.ets            面积、数轴和天平两端的数值
│   └── MemoryModel.ets              复习排序和变式题
├── storage/ClinicStore.ets          进度保存与读取
└── network/CloudCaseSync.ets        题包校验、下载和缓存
```

[扩展题库](cloud/extra-cases.json) · [自动化测试](tests/) · [完整截图](screenshots/)
