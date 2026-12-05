# 错题诊所

面向初中生的图文互动学习应用。用户选择一位虚拟同学，观察错解，决定辅导方法，再通过复诊题看到不同结局。作品对应课程主题一“交互式剧情探索与多分支决策系统”。

## 体验内容

| 病例 | 错因 | 两条辅导路线 | 复诊题 |
| --- | --- | --- | --- |
| 小林 · 分配律 | `2(x + 3)` 漏乘常数项 | 代入验证 / 两组图像拆解 | `3(y + 4)` |
| 小周 · 去括号 | `8 - (x - 2)` 漏改第二项符号 | 代入验证 / 正负卡片拆解 | `10 - (y - 3)` |

每个病例按“查看病例 → 选择方法 → 图文解释 → 复诊 → 结果”分页。选择会改变解释和结局；答错可重试。应用会保存当前病例、辅导路径和两个病例的完成状态，关闭后重新打开可继续。

![模拟器候诊室](screenshots/clinic_home.jpeg)

更多模拟器截图见 [screenshots](screenshots)。[查看 24 秒操作演示](screenshots/demo-emulator.mp4)。演示由 HarmonyOS 模拟器实际画面逐帧采集，无语音。

## 运行与测试

在 DevEco Studio 中打开本目录，使用 HarmonyOS 5.0.3（API 15）模拟器运行 `entry`。已验证的模拟器安装包放在 `dist/错题诊所-模拟器.hap`。工程不依赖网络、麦克风、STM32 或星闪。命令行构建前需配置本机的 `DEVECO_SDK_HOME`；`local.properties` 由本机生成，不纳入版本库。

```powershell
node --test tests/story.test.mjs
```

应用采用 ArkTS / ArkUI。剧情状态与规则在 `entry/src/main/ets/model/ClinicStory.ets`，本地保存与恢复在 `entry/src/main/ets/storage/ClinicStore.ets`，分页界面在 `entry/src/main/ets/pages/Index.ets`。测试覆盖正常分支、提前点击、错误答案、完成状态、损坏存档和超长存档。

项目说明与测试证据见 [项目报告](docs/项目报告.md) 和 [测试记录](docs/测试记录.md)。插画由 GPT 为本作品生成；原有学习助手项目只作为需求参考，业务代码和页面代码重新编写。

## 提交提醒

课程评分标准要求在学习通同时填写**有效的个人 GitHub 仓库地址和本人 GitHub 用户名**。提交前请用本人账号上传本目录源码、README、截图、演示视频和项目报告，并保留个人提交记录。不要把 `local.properties`、构建缓存或本机签名材料上传。

