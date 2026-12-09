import { CaseId, ReviewOption } from '../model/ClinicCases';
import { DrillQuestion, MemoryEvaluation, MemoryModel, MemoryState } from '../model/MemoryModel';

@Component
export struct TargetedDrillSheet {
  @Prop caseId: CaseId = 'lin';
  @Prop memory: MemoryState = MemoryModel.initialState();
  @State private seed: number = 1;
  @State private pickedIndex: number = -1;
  @State private roundCount: number = 0;
  onAnswer: (caseId: CaseId, isCorrect: boolean) => void = () => {};
  onClose: () => void = () => {};

  aboutToAppear(): void {
    const node = MemoryModel.getNode(this.memory, this.caseId);
    this.seed = node.correctCount + node.wrongCount + 1;
    this.pickedIndex = -1;
  }

  private currentQuestion(): DrillQuestion {
    return MemoryModel.generateDrill(this.caseId, this.seed);
  }

  private currentEval(): MemoryEvaluation {
    return MemoryModel.evaluateNode(this.memory, this.caseId, Date.now());
  }

  private optionBg(idx: number, opt: ReviewOption): string {
    if (this.pickedIndex !== idx) {
      return '#FFF8EA';
    }
    return opt.isCorrect ? '#176665' : '#B6563F';
  }

  private selectedOption(): ReviewOption {
    const opts: ReviewOption[] = this.currentQuestion().options;
    if (this.pickedIndex >= 0 && this.pickedIndex < opts.length) {
      return opts[this.pickedIndex];
    }
    return opts[0];
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#800D2628')
        .onClick(() => { this.onClose(); })

      Column({ space: 12 }) {
        Row({ space: 8 }) {
          Column({ space: 2 }) {
            Text(this.currentQuestion().topic)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#173F41')
            Text(`记忆保持率 ${this.currentEval().retentionPercent}% · 稳定性 S=${this.currentEval().stability}h · 累计错 ${this.currentEval().wrongCount} 次`)
              .fontSize(11)
              .fontColor('#6E5C3E')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('结束')
            .height(32)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#235D5D')
            .borderRadius(10)
            .onClick(() => { this.onClose(); })
        }
        .width('100%')

        Column({ space: 6 }) {
          Text(`动态变式 #${this.seed}（算法自动生成系数与干扰项）`)
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor('#176665')
          Text(this.currentQuestion().prompt)
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#173F41')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor('#FFF8EA')
        .borderRadius(14)
        .border({ width: 1, color: '#E2D0AB' })

        ForEach(this.currentQuestion().options, (opt: ReviewOption, idx: number) => {
          Button(opt.label)
            .width('100%')
            .height(46)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.pickedIndex === idx ? '#FFFFFF' : '#173F41')
            .backgroundColor(this.optionBg(idx, opt))
            .opacity(this.pickedIndex >= 0 && this.pickedIndex !== idx ? 0.55 : 1)
            .borderRadius(14)
            .border({ width: 1.5, color: '#D8C59B' })
            .onClick(() => {
              if (this.pickedIndex < 0) {
                this.pickedIndex = idx;
                this.roundCount += 1;
                this.onAnswer(this.caseId, opt.isCorrect);
              }
            })
        }, (opt: ReviewOption, idx: number) => `${this.caseId}_${this.seed}_${idx}`)

        if (this.pickedIndex >= 0) {
          Text(this.selectedOption().feedback)
            .fontSize(13)
            .fontColor(this.selectedOption().isCorrect ? '#176665' : '#B6563F')
            .width('100%')
            .padding(12)
            .backgroundColor(this.selectedOption().isCorrect ? '#D8ECE3' : '#F6DFD8')
            .borderRadius(12)

          Row({ space: 10 }) {
            Button('再来一道新变式')
              .layoutWeight(1)
              .height(44)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor('#176665')
              .borderRadius(14)
              .onClick(() => {
                this.seed += 1;
                this.pickedIndex = -1;
              })

            Button('返回查看记忆图')
              .layoutWeight(1)
              .height(44)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#174749')
              .backgroundColor('#F5E8C9')
              .borderRadius(14)
              .onClick(() => { this.onClose(); })
          }
          .width('100%')
        } else {
          Text('每次作答都会实时更新该易错点的记忆稳定性 S 与遗忘曲线')
            .fontSize(11)
            .fontColor('#806943')
            .width('100%')
            .textAlign(TextAlign.Center)
        }
      }
      .width('94%')
      .padding(16)
      .margin({ bottom: 20 })
      .backgroundColor('#F9F0DB')
      .borderRadius(22)
      .border({ width: 1.5, color: '#E2D0AB' })
    }
    .width('100%')
    .height('100%')
  }
}
