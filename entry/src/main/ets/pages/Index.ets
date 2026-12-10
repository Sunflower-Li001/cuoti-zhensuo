import { common } from '@kit.AbilityKit';
import { CaseId, CLINIC_CASES, ClinicCase, GuideContent, ReviewOption, SolveStep } from '../model/ClinicCases';
import { ClinicProgress, ClinicStory } from '../model/ClinicStory';
import { MemoryEvaluation, MemoryModel } from '../model/MemoryModel';
import { ClinicStore } from '../storage/ClinicStore';
import { CaseCard } from '../components/CaseCard';
import { StepHeader } from '../components/StepHeader';
import { MathChipRow } from '../components/MathChipRow';
import { MathLabCanvas } from '../components/MathLabCanvas';
import { ScratchPadSheet } from '../components/ScratchPadSheet';
import { TargetedDrillSheet } from '../components/TargetedDrillSheet';
import { CloudCaseSheet } from '../components/CloudCaseSheet';
import { CloudCasePack, CloudCaseSync, CloudExtraCase, CloudSyncOutcome } from '../network/CloudCaseSync';
import { getStudentMedia } from '../components/MediaHelper';

@Entry
@Component
struct Index {
  @State private progress: ClinicProgress = ClinicStory.initial();
  @State private saveMessage: string = '';
  @State private spotFeedback: string = '';
  @State private spotHintIsSuccess: boolean = false;
  @State private guideExpanded: boolean = false;
  @State private showScratchPad: boolean = false;
  @State private showDrillSheet: boolean = false;
  @State private drillCaseId: CaseId = 'lin';
  @State private cloudPack: CloudCasePack = CloudCaseSync.emptyPack();
  @State private cloudSyncing: boolean = false;
  @State private cloudStatus: string = '支持联网拉取 GitHub 云端扩展题库';
  @State private activeCloudCase: CloudExtraCase | null = null;
  private saveRequestId: number = 0;

  aboutToAppear(): void {
    const ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    this.progress = ClinicStore.load(ctx);
    const cached: CloudCasePack = CloudCaseSync.loadCached(ctx);
    if (cached.cases.length > 0) {
      this.cloudPack = cached;
      this.cloudStatus = `已加载本地缓存 ${cached.cases.length} 道云端扩展题`;
    }
  }

  onPageShow(): void {
    const loaded: ClinicProgress = ClinicStore.load(getContext(this) as common.UIAbilityContext);
    if (loaded.step !== this.progress.step ||
        loaded.caseId !== this.progress.caseId ||
        loaded.path !== this.progress.path) {
      this.resetLocalUiState();
      this.saveMessage = '';
    }
    this.progress = loaded;
  }

  private canGoBack(): boolean {
    if (this.progress.step === 'home') {
      return false;
    }
    if (this.progress.step === 'review' && this.progress.selectedOption >= 0) {
      return false;
    }
    return true;
  }

  onBackPress(): boolean {
    if (this.showScratchPad) {
      this.showScratchPad = false;
      return true;
    }
    if (this.showDrillSheet) {
      this.showDrillSheet = false;
      return true;
    }
    if (this.activeCloudCase !== null) {
      this.activeCloudCase = null;
      return true;
    }
    if (this.canGoBack()) {
      this.advance('back');
      return true;
    }
    return false;
  }

  private resetLocalUiState(): void {
    this.spotFeedback = '';
    this.spotHintIsSuccess = false;
    this.guideExpanded = false;
    this.showScratchPad = false;
  }

  private advance(action: string): void {
    const next: ClinicProgress = ClinicStory.choose(this.progress, action);
    if (next === this.progress) {
      return;
    }
    this.progress = next;
    this.resetLocalUiState();
    this.saveMessage = '正在保存进度...';
    this.saveRequestId += 1;
    this.persist(next, this.saveRequestId);
  }

  private async persist(next: ClinicProgress, requestId: number): Promise<void> {
    const saved: boolean = await ClinicStore.save(getContext(this) as common.UIAbilityContext, next);
    if (this.saveRequestId === requestId) {
      this.saveMessage = saved ? '学习进度已保存' : '保存失败，请检查设备存储';
    }
  }

  private async syncCloudCases(): Promise<void> {
    if (this.cloudSyncing) {
      return;
    }
    this.cloudSyncing = true;
    this.cloudStatus = '正在连接云端拉取最新扩展题...';
    const outcome: CloudSyncOutcome = await CloudCaseSync.sync(getContext(this) as common.UIAbilityContext);
    this.cloudSyncing = false;
    if (outcome.pack.cases.length > 0) {
      this.cloudPack = outcome.pack;
    }
    this.cloudStatus = outcome.message;
  }

  private topWeakPoint(): MemoryEvaluation {
    return MemoryModel.rankWeakPoints(this.progress.memory, Date.now())[0];
  }

  private handleDrillAnswer(caseId: CaseId, isCorrect: boolean): void {
    const next: ClinicProgress = ClinicStory.recordDrill(this.progress, caseId, isCorrect, Date.now());
    this.progress = next;
    this.saveMessage = '记忆模型已更新...';
    this.saveRequestId += 1;
    this.persist(next, this.saveRequestId);
  }

  private currentCase(): ClinicCase {
    for (let i = 0; i < CLINIC_CASES.length; i += 1) {
      if (CLINIC_CASES[i].id === this.progress.caseId) {
        return CLINIC_CASES[i];
      }
    }
    return CLINIC_CASES[0];
  }

  private currentGuide(): GuideContent {
    const item: ClinicCase = this.currentCase();
    return this.progress.path === 'verify' ? item.verifyGuide : item.visualGuide;
  }

  private stepTitle(): string {
    if (this.progress.step === 'home') { return '错题桌'; }
    if (this.progress.step === 'spot') { return '找出出错步骤'; }
    if (this.progress.step === 'choose') { return '选择讲解方法'; }
    if (this.progress.step === 'guide') { return '分步拆解'; }
    if (this.progress.step === 'review') { return '举一反三'; }
    return '学习小结';
  }

  private stepNumber(): number {
    if (this.progress.step === 'home') { return 0; }
    if (this.progress.step === 'spot') { return 1; }
    if (this.progress.step === 'choose') { return 2; }
    if (this.progress.step === 'guide') { return 3; }
    if (this.progress.step === 'review') { return 4; }
    return 5;
  }

  @Builder
  private actionButton(label: string, action: string, isPrimary: boolean = true) {
    Button(label)
      .width('100%')
      .height(50)
      .fontSize(15)
      .fontWeight(FontWeight.Medium)
      .fontColor(isPrimary ? '#FFFFFF' : '#174749')
      .backgroundColor(isPrimary ? '#176665' : '#F5E8C9')
      .borderRadius(16)
      .onClick(() => { this.advance(action); })
  }

  @Builder
  private portrait(size: number) {
    Image(getStudentMedia(this.currentCase().id))
      .width(size)
      .height(size)
      .objectFit(ImageFit.Cover)
      .borderRadius(size / 2)
      .border({ width: 3, color: '#F4D394' })
  }

  @Builder
  private homePage() {
    Column({ space: 14 }) {
      Text('错题讲堂')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#173F41')
      Text('挑一道同学的卡壳题，先找哪一步算错了，再用不同思路讲明白。')
        .fontSize(14)
        .fontColor('#48605E')
        .textAlign(TextAlign.Center)

      Image($r('app.media.clinic_room'))
        .width('100%')
        .height(132)
        .objectFit(ImageFit.Cover)
        .borderRadius(18)

      Column({ space: 6 }) {
        Row() {
          Text(`已弄懂 ${ClinicStory.masteredCount(this.progress)} / ${CLINIC_CASES.length} 题`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#173F41')
          Blank()
          Text(`讲法探索 ${ClinicStory.exploredMethodCount(this.progress)} / ${CLINIC_CASES.length * 2}`)
            .fontSize(12)
            .fontColor('#176665')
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
      .padding(12)
      .backgroundColor('#FFF8EA')
      .borderRadius(14)

      Row({ space: 10 }) {
        Column({ space: 3 }) {
          Row({ space: 6 }) {
            Text('记忆模型推荐')
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .backgroundColor('#B6563F')
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
              .borderRadius(8)
            Text(`薄弱项：${this.topWeakPoint().shortName}`)
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor('#173F41')
          }
          Text(`状态：${this.topWeakPoint().levelLabel} · 保持率 ${this.topWeakPoint().retentionPercent}% · 错 ${this.topWeakPoint().wrongCount} 次`)
            .fontSize(11)
            .fontColor('#6E5C3E')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('靶向特训')
          .height(34)
          .fontSize(12)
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
      .padding(12)
      .backgroundColor('#FFF2DF')
      .borderRadius(14)
      .border({ width: 1, color: '#E8C99E' })

      ForEach(CLINIC_CASES, (item: ClinicCase) => {
        CaseCard({
          caseId: item.id,
          topic: item.topic,
          studentName: item.studentName,
          shortTag: item.shortTag,
          verifyDone: ClinicStory.getStats(this.progress, item.id).verifyDone,
          visualDone: ClinicStory.getStats(this.progress, item.id).visualDone,
          onSelect: () => { this.advance('start_' + item.id); }
        })
      }, (item: ClinicCase) => item.id)

      Column({ space: 8 }) {
        Row({ space: 8 }) {
          Column({ space: 2 }) {
            Row({ space: 6 }) {
              Text('云端题库')
                .fontSize(10)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
                .backgroundColor('#1F5FA8')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(6)
              Text('在线扩展专题')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#173F41')
            }
            Text(this.cloudStatus)
              .fontSize(11)
              .fontColor('#6E5C3E')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button(this.cloudSyncing ? '同步中...' : '同步云端')
            .height(32)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#1F5FA8')
            .borderRadius(10)
            .opacity(this.cloudSyncing ? 0.6 : 1)
            .onClick(() => { this.syncCloudCases(); })
        }
        .width('100%')

        ForEach(this.cloudPack.cases, (cItem: CloudExtraCase) => {
          Row({ space: 10 }) {
            Column({ space: 2 }) {
              Text(`${cItem.studentName} · ${cItem.topic}`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#173F41')
              Text(`${cItem.problem}  ·  ${cItem.shortTag}`)
                .fontSize(12)
                .fontColor('#6E5C3E')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('去练习 →')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F5FA8')
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFDF7')
          .borderRadius(12)
          .border({ width: 1, color: '#D7E2EE' })
          .onClick(() => { this.activeCloudCase = cItem; })
        }, (cItem: CloudExtraCase) => cItem.id)
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#EEF4FA')
      .borderRadius(14)
      .border({ width: 1, color: '#C8D9EB' })
    }
    .width('100%')
    .padding(18)
    .backgroundColor('#F9F0DB')
    .borderRadius(24)
  }

  @Builder
  private spotPage() {
    Column({ space: 14 }) {
      Text(this.currentCase().indexLabel)
        .fontSize(14)
        .fontColor('#806943')
      this.portrait(96)
      Text(this.currentCase().quote)
        .fontSize(16)
        .fontColor('#173F41')
        .textAlign(TextAlign.Center)

      Column({ space: 6 }) {
        Text('原题')
          .fontSize(12)
          .fontColor('#8B744C')
        Text(this.currentCase().problem)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#173F41')
        Text(this.currentCase().wrongAnswer)
          .fontSize(16)
          .fontColor('#B6563F')
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#FFF8EA')
      .borderRadius(16)

      Text('点一点：下面哪一步开始算错了？')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#173F41')
        .width('100%')

      ForEach(this.currentCase().steps, (stepItem: SolveStep, idx: number) => {
        Column({ space: 4 }) {
          Text(stepItem.label)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
          Text(stepItem.detail)
            .fontSize(14)
            .fontColor('#173F41')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor('#FFF8EA')
        .borderRadius(14)
        .border({ width: 1.5, color: '#E2D0AB' })
        .onClick(() => {
          this.spotFeedback = stepItem.hint;
          this.spotHintIsSuccess = stepItem.isErrorStep;
        })
      }, (stepItem: SolveStep, idx: number) => `${this.currentCase().id}_step_${idx}`)

      if (this.spotFeedback !== '') {
        Text(this.spotFeedback)
          .fontSize(13)
          .fontColor(this.spotHintIsSuccess ? '#176665' : '#B6563F')
          .width('100%')
          .padding(12)
          .backgroundColor(this.spotHintIsSuccess ? '#D8ECE3' : '#F6DFD8')
          .borderRadius(12)
      }

      if (this.spotHintIsSuccess) {
        this.actionButton('选一种讲法帮他弄懂', 'spot_found')
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#F9F0DB')
    .borderRadius(24)
  }

  @Builder
  private choosePage() {
    Column({ space: 16 }) {
      this.portrait(96)
      Text('准备怎么给' + this.currentCase().studentName + '讲明白？')
        .fontSize(21)
        .fontWeight(FontWeight.Bold)
        .fontColor('#173F41')
        .textAlign(TextAlign.Center)
      Text('两种方法都可以试试，都会记入你的复习本进度。')
        .fontSize(14)
        .fontColor('#48605E')
        .textAlign(TextAlign.Center)

      this.actionButton(this.currentCase().verifyButtonLabel, 'verify')
      this.actionButton(this.currentCase().visualButtonLabel, 'visual', false)
    }
    .width('100%')
    .padding(22)
    .backgroundColor('#F9F0DB')
    .borderRadius(24)
  }

  @Builder
  private guidePage() {
    Column({ space: 14 }) {
      Text(this.currentGuide().methodTitle)
        .fontSize(14)
        .fontColor('#806943')
      Image($r('app.media.notebook'))
        .width('100%')
        .height(104)
        .objectFit(ImageFit.Cover)
        .borderRadius(16)

      Text(this.currentGuide().headline)
        .fontSize(21)
        .fontWeight(FontWeight.Bold)
        .fontColor('#173F41')
        .textAlign(TextAlign.Center)

      Text(this.currentGuide().subtitle)
        .fontSize(13)
        .fontColor('#6E5C3E')
        .textAlign(TextAlign.Center)

      MathChipRow({ chips: this.currentGuide().chips })

      MathLabCanvas({ caseId: this.currentCase().id })

      Text(this.currentGuide().summary)
        .fontSize(15)
        .fontColor('#48605E')
        .textAlign(TextAlign.Center)

      if (!this.guideExpanded) {
        Button('点开看详细推导')
          .width('100%')
          .height(44)
          .fontSize(14)
          .fontColor('#174749')
          .backgroundColor('#F5E8C9')
          .borderRadius(14)
          .onClick(() => { this.guideExpanded = true; })
      } else {
        Column({ space: 6 }) {
          Text(this.currentGuide().expandedSummary)
            .fontSize(14)
            .fontColor('#173F41')
          Text('关键结论：' + this.currentGuide().conclusion)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor('#D8ECE3')
        .borderRadius(14)

        this.actionButton('做一道同类题检验', 'continue')
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#F9F0DB')
    .borderRadius(24)
  }

  @Builder
  private reviewPage() {
    Column({ space: 14 }) {
      Text('举一反三练习')
        .fontSize(14)
        .fontColor('#806943')
      this.portrait(88)
      Text(this.currentCase().reviewQuestion)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#173F41')
        .textAlign(TextAlign.Center)
      Text('选定后将锁定本轮作答并显示解析')
        .fontSize(12)
        .fontColor('#806943')
        .textAlign(TextAlign.Center)

      ForEach(this.currentCase().reviewOptions, (opt: ReviewOption, idx: number) => {
        Button(opt.label)
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.progress.selectedOption === idx ? '#FFFFFF' : '#173F41')
          .backgroundColor(this.optionBackground(idx, opt.isCorrect))
          .opacity(this.progress.selectedOption >= 0 && this.progress.selectedOption !== idx ? 0.55 : 1)
          .borderRadius(14)
          .border({ width: 1.5, color: '#D8C59B' })
          .onClick(() => {
            if (this.progress.selectedOption < 0) {
              this.advance(`select_${idx}`);
            }
          })
      }, (opt: ReviewOption, idx: number) => `${this.currentCase().id}_opt_${idx}`)

      if (this.progress.selectedOption >= 0) {
        Text(this.selectedOption().feedback)
          .fontSize(14)
          .fontColor(this.selectedOption().isCorrect ? '#176665' : '#B6563F')
          .width('100%')
          .padding(12)
          .backgroundColor(this.selectedOption().isCorrect ? '#D8ECE3' : '#F6DFD8')
          .borderRadius(12)

        this.actionButton(
          this.selectedOption().isCorrect ? '记录成果并查看小结' : '记下错因，先看小结',
          this.selectedOption().isCorrect ? 'correct' : 'incorrect'
        )
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#F9F0DB')
    .borderRadius(24)
  }

  private selectedOption(): ReviewOption {
    const opts: ReviewOption[] = this.currentCase().reviewOptions;
    if (this.progress.selectedOption >= 0 && this.progress.selectedOption < opts.length) {
      return opts[this.progress.selectedOption];
    }
    return opts[0];
  }

  private optionBackground(idx: number, isCorrect: boolean): string {
    if (this.progress.selectedOption !== idx) {
      return '#FFF8EA';
    }
    return isCorrect ? '#176665' : '#B6563F';
  }

  @Builder
  private resultPage() {
    Column({ space: 16 }) {
      this.portrait(110)
      if (this.progress.outcome === 'understood') {
        Text('用拆解讲透了')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#176665')
        Text(`${this.currentCase().studentName}看清了每一步变形的原因，同类题也做对了。`)
          .fontSize(15)
          .fontColor('#48605E')
          .textAlign(TextAlign.Center)
      } else if (this.progress.outcome === 'checked') {
        Text('用试算查清了')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#176665')
        Text(`${this.currentCase().studentName}学会了代数字快速验算，还可以试试“拆解图示”思路。`)
          .fontSize(15)
          .fontColor('#48605E')
          .textAlign(TextAlign.Center)
      } else {
        Text('这道题还差一步')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#B6563F')
        Text(`先记住刚才的错因，换一种讲法再帮${this.currentCase().studentName}练一次吧。`)
          .fontSize(15)
          .fontColor('#48605E')
          .textAlign(TextAlign.Center)
      }

      if (this.progress.outcome !== 'retry' ||
          ClinicStory.isCaseMastered(this.progress, this.progress.caseId)) {
        Column({ space: 4 }) {
          Text(this.progress.outcome === 'retry' ? '已解锁避坑口诀（复习提示）' : '本轮避坑口诀')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
          Text(this.currentCase().takeaway)
            .fontSize(14)
            .fontColor('#173F41')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor('#D8ECE3')
        .borderRadius(14)
      } else {
        Column({ space: 4 }) {
          Text('避坑口诀待解锁')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#8B5A2B')
          Text('答对这道举一反三练习后，即可解锁并收录到「我的复习本」。')
            .fontSize(14)
            .fontColor('#48605E')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor('#F5E8C9')
        .borderRadius(14)
      }

      this.actionButton('换一种讲法再试试', 'restart')
      this.actionButton('回到错题桌', 'home', false)
    }
    .width('100%')
    .padding(22)
    .backgroundColor('#F9F0DB')
    .borderRadius(24)
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Image(this.progress.step === 'home' ? $r('app.media.clinic_room') : $r('app.media.notebook'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      Column({ space: 14 }) {
        StepHeader({
          title: '错题讲堂',
          stepText: `${this.stepNumber()} / 5  ·  ${this.stepTitle()}`,
          showBackBtn: this.canGoBack(),
          showHomeBtn: this.progress.step !== 'home',
          showArchiveBtn: true,
          showScratchBtn: this.progress.step !== 'home',
          onBack: () => { this.advance('back'); },
          onHome: () => { this.advance('home'); },
          onArchive: () => {
            this.getUIContext().getRouter().pushUrl({ url: 'pages/ArchivePage' });
          },
          onScratch: () => { this.showScratchPad = true; }
        })

        Scroll() {
          Column() {
            if (this.progress.step === 'home') {
              this.homePage()
            } else if (this.progress.step === 'spot') {
              this.spotPage()
            } else if (this.progress.step === 'choose') {
              this.choosePage()
            } else if (this.progress.step === 'guide') {
              this.guidePage()
            } else if (this.progress.step === 'review') {
              this.reviewPage()
            } else {
              this.resultPage()
            }
          }
          .width('100%')
        }
        .layoutWeight(1)

        if (this.saveMessage !== '') {
          Text(this.saveMessage)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .backgroundColor('#CC143F42')
            .borderRadius(12)
        }
      }
      .width('92%')
      .height('92%')

      if (this.showScratchPad) {
        ScratchPadSheet({
          problemHint: this.progress.step === 'review'
            ? this.currentCase().reviewQuestion
            : this.currentCase().problem,
          onClose: () => { this.showScratchPad = false; }
        })
      }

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

      if (this.activeCloudCase !== null) {
        CloudCaseSheet({
          item: this.activeCloudCase,
          onClose: () => { this.activeCloudCase = null; }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#143F42')
  }
}
