import { common } from '@kit.AbilityKit';
import { CaseId, CLINIC_CASES, ClinicCase } from '../model/ClinicCases';
import { CaseStats, ClinicProgress, ClinicStory } from '../model/ClinicStory';
import { MemoryEvaluation, MemoryModel } from '../model/MemoryModel';
import { ClinicStore } from '../storage/ClinicStore';
import { StepHeader } from '../components/StepHeader';
import { MemoryRadarCanvas } from '../components/MemoryRadarCanvas';
import { TargetedDrillSheet } from '../components/TargetedDrillSheet';
import { getStudentMedia } from '../components/MediaHelper';

@Entry
@Component
struct ArchivePage {
  @State private progress: ClinicProgress = ClinicStory.initial();
  @State private statusTip: string = '';
  @State private chartTick: number = 0;
  @State private showDrillSheet: boolean = false;
  @State private drillCaseId: CaseId = 'lin';

  onPageShow(): void {
    this.progress = ClinicStore.load(getContext(this) as common.UIAbilityContext);
    this.chartTick += 1;
  }

  private topWeakPoint(): MemoryEvaluation {
    return MemoryModel.rankWeakPoints(this.progress.memory, Date.now())[0];
  }

  private async shiftSimulatedTime(deltaHours: number): Promise<void> {
    const nextOffset: number = deltaHours === 0
      ? 0
      : this.progress.memory.simulatedOffsetHours + deltaHours;
    const next: ClinicProgress = ClinicStory.setSimulatedOffset(this.progress, nextOffset);
    const ok: boolean = await ClinicStore.save(getContext(this) as common.UIAbilityContext, next);
    this.progress = next;
    this.chartTick += 1;
    if (ok) {
      this.statusTip = next.memory.simulatedOffsetHours === 0
        ? '已恢复实时遗忘曲线'
        : `已模拟时间推移 +${next.memory.simulatedOffsetHours} 小时`;
    }
  }

  private async handleDrillAnswer(caseId: CaseId, isCorrect: boolean): Promise<void> {
    const next: ClinicProgress = ClinicStory.recordDrill(this.progress, caseId, isCorrect, Date.now());
    this.progress = next;
    this.chartTick += 1;
    const ok: boolean = await ClinicStore.save(getContext(this) as common.UIAbilityContext, next);
    this.statusTip = ok ? '记忆模型已实时更新并保存' : '保存失败，请检查设备存储';
  }

  private async resetAllRecords(): Promise<void> {
    const fresh: ClinicProgress = ClinicStory.initial();
    const ok: boolean = await ClinicStore.save(getContext(this) as common.UIAbilityContext, fresh);
    if (ok) {
      this.progress = fresh;
      this.chartTick += 1;
      this.statusTip = '已清空全部学习记录';
    } else {
      this.statusTip = '重置失败，请检查设备存储';
    }
  }

  private confirmReset(): void {
    this.getUIContext().showAlertDialog({
      title: '清空学习记录',
      message: '会清除所有同学的讲法解锁进度和练习次数，确定要重新开始吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确定清空',
        fontColor: '#B6563F',
        action: () => {
          this.resetAllRecords();
        }
      }
    });
  }

  @Builder
  private summaryCard() {
    Column({ space: 12 }) {
      Text('学习进展总览')
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .fontColor('#173F41')
        .width('100%')

      Row({ space: 10 }) {
        Column({ space: 4 }) {
          Text(`${ClinicStory.masteredCount(this.progress)} / ${CLINIC_CASES.length}`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
          Text('已弄懂错题')
            .fontSize(12)
            .fontColor('#6E5C3E')
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor('#FFF8EA')
        .borderRadius(14)

        Column({ space: 4 }) {
          Text(`${ClinicStory.exploredMethodCount(this.progress)} / ${CLINIC_CASES.length * 2}`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
          Text('已探索讲法')
            .fontSize(12)
            .fontColor('#6E5C3E')
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor('#FFF8EA')
        .borderRadius(14)

        Column({ space: 4 }) {
          Text(`${ClinicStory.totalAttempts(this.progress)}`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
          Text('累计练题次')
            .fontSize(12)
            .fontColor('#6E5C3E')
        }
        .layoutWeight(1)
        .padding(12)
        .backgroundColor('#FFF8EA')
        .borderRadius(14)
      }
      .width('100%')

      Progress({
        value: ClinicStory.exploredMethodCount(this.progress),
        total: CLINIC_CASES.length * 2,
        type: ProgressType.Linear
      })
        .width('100%')
        .color('#176665')
        .backgroundColor('#E5D8BC')
    }
    .width('100%')
    .padding(18)
    .backgroundColor('#F9F0DB')
    .borderRadius(20)
  }

  @Builder
  private memoryModelCard() {
    Column({ space: 10 }) {
      Row() {
        Text('易错点记忆模型')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#173F41')
        Blank()
        Text(`优先特训：${this.topWeakPoint().shortName}`)
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .backgroundColor('#B6563F')
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
      }
      .width('100%')

      MemoryRadarCanvas({
        memory: this.progress.memory,
        refreshTick: this.chartTick
      })

      Row({ space: 8 }) {
        Button('模拟 +1天')
          .layoutWeight(1)
          .height(32)
          .fontSize(11)
          .fontColor('#174749')
          .backgroundColor('#FFF8EA')
          .borderRadius(10)
          .border({ width: 1, color: '#D8C59B' })
          .onClick(() => { this.shiftSimulatedTime(24); })
        Button('模拟 +3天')
          .layoutWeight(1)
          .height(32)
          .fontSize(11)
          .fontColor('#174749')
          .backgroundColor('#FFF8EA')
          .borderRadius(10)
          .border({ width: 1, color: '#D8C59B' })
          .onClick(() => { this.shiftSimulatedTime(72); })
        Button('重置时间')
          .layoutWeight(1)
          .height(32)
          .fontSize(11)
          .fontColor('#806943')
          .backgroundColor('#F5E8C9')
          .borderRadius(10)
          .onClick(() => { this.shiftSimulatedTime(0); })
      }
      .width('100%')

      Button(`针对「${this.topWeakPoint().shortName}」开始靶向变式特训`)
        .width('100%')
        .height(42)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor('#176665')
        .borderRadius(12)
        .onClick(() => {
          this.drillCaseId = this.topWeakPoint().caseId;
          this.showDrillSheet = true;
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#F9F0DB')
    .borderRadius(20)
  }

  @Builder
  private notebookCard(item: ClinicCase) {
    Column({ space: 10 }) {
      Row({ space: 12 }) {
        Image(getStudentMedia(item.id))
          .width(52)
          .height(52)
          .objectFit(ImageFit.Cover)
          .borderRadius(14)
        Column({ space: 3 }) {
          Text(item.studentName + ' · ' + item.topic)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#173F41')
          Text('原题：' + item.problem)
            .fontSize(13)
            .fontColor('#48605E')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      Text('常见误区：' + item.wrongAnswer)
        .fontSize(13)
        .fontColor('#B6563F')
        .width('100%')

      if (ClinicStory.isCaseMastered(this.progress, item.id)) {
        Column({ space: 6 }) {
          Text('避坑口诀')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
          Text(item.takeaway)
            .fontSize(13)
            .fontColor('#173F41')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(10)
        .backgroundColor('#D8ECE3')
        .borderRadius(12)
      } else {
        Text('完成该题的任意一种讲法与练习后，即可解锁这里的避坑口诀。')
          .fontSize(12)
          .fontColor('#806943')
          .width('100%')
      }

      this.cardFooter(item.id)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFF8EA')
    .borderRadius(18)
  }

  @Builder
  private cardFooter(caseId: string) {
    Row({ space: 8 }) {
      Text(this.statsFor(caseId).verifyDone ? '✓ 试算检验' : '○ 试算检验')
        .fontSize(12)
        .fontColor(this.statsFor(caseId).verifyDone ? '#176665' : '#7B8A88')
      Text(this.statsFor(caseId).visualDone ? '✓ 拆解图示' : '○ 拆解图示')
        .fontSize(12)
        .fontColor(this.statsFor(caseId).visualDone ? '#176665' : '#7B8A88')
      Blank()
      Text(`练习 ${this.statsFor(caseId).attempts} 次`)
        .fontSize(12)
        .fontColor('#6E5C3E')
    }
    .width('100%')
  }

  private statsFor(caseId: string): CaseStats {
    return ClinicStory.getStats(this.progress, caseId);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Image($r('app.media.notebook'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      Column({ space: 14 }) {
        StepHeader({
          title: '我的复习本',
          stepText: '已解锁避坑口诀与练习统计',
          showBackBtn: true,
          showHomeBtn: false,
          showArchiveBtn: false,
          onBack: () => {
            this.getUIContext().getRouter().back();
          }
        })

        Scroll() {
          Column({ space: 14 }) {
            this.summaryCard()

            this.memoryModelCard()

            ForEach(CLINIC_CASES, (item: ClinicCase) => {
              this.notebookCard(item)
            }, (item: ClinicCase) => item.id)

            Button('清空学习记录')
              .width('100%')
              .height(48)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#B6563F')
              .backgroundColor('#F9F0DB')
              .borderRadius(16)
              .onClick(() => { this.confirmReset(); })
          }
          .width('100%')
        }
        .layoutWeight(1)

        if (this.statusTip !== '') {
          Text(this.statusTip)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .backgroundColor('#CC143F42')
            .borderRadius(12)
        }
      }
      .width('92%')
      .height('92%')

      if (this.showDrillSheet) {
        TargetedDrillSheet({
          caseId: this.drillCaseId,
          memory: this.progress.memory,
          onAnswer: (cid: CaseId, isCorrect: boolean) => {
            this.handleDrillAnswer(cid, isCorrect);
          },
          onClose: () => { this.showDrillSheet = false; }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#143F42')
  }
}
