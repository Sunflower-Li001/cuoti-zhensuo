import { ReviewOption } from '../model/ClinicCases';
import { CloudExtraCase } from '../network/CloudCaseSync';

@Component
export struct CloudCaseSheet {
  @Prop item: CloudExtraCase = {
    id: '',
    studentName: '',
    topic: '',
    shortTag: '',
    problem: '',
    wrongAnswer: '',
    errorExplain: '',
    takeaway: '',
    reviewQuestion: '',
    options: []
  };
  @State private pickedIndex: number = -1;
  onClose: () => void = () => {};

  private optionBg(idx: number, opt: ReviewOption): string {
    if (this.pickedIndex !== idx) {
      return '#FFF8EA';
    }
    return opt.isCorrect ? '#176665' : '#B6563F';
  }

  private selectedOption(): ReviewOption {
    if (this.pickedIndex >= 0 && this.pickedIndex < this.item.options.length) {
      return this.item.options[this.pickedIndex];
    }
    return this.item.options[0];
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#800D2628')
        .onClick(() => { this.onClose(); })

      Column({ space: 10 }) {
        Row({ space: 8 }) {
          Column({ space: 2 }) {
            Row({ space: 6 }) {
              Text('云端扩展题')
                .fontSize(10)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
                .backgroundColor('#1F5FA8')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(6)
              Text(`${this.item.studentName} · ${this.item.topic}`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#173F41')
            }
            Text(`易错点：${this.item.shortTag}`)
              .fontSize(11)
              .fontColor('#6E5C3E')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('关闭')
            .height(30)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#235D5D')
            .borderRadius(10)
            .onClick(() => { this.onClose(); })
        }
        .width('100%')

        Column({ space: 4 }) {
          Text(`原题：${this.item.problem}`)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#173F41')
          Text(this.item.wrongAnswer)
            .fontSize(13)
            .fontColor('#B6563F')
          Text(this.item.errorExplain)
            .fontSize(12)
            .fontColor('#48605E')
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(12)
        .backgroundColor('#FFF8EA')
        .borderRadius(14)
        .border({ width: 1, color: '#E2D0AB' })

        Text(this.item.reviewQuestion)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#173F41')
          .width('100%')

        ForEach(this.item.options, (opt: ReviewOption, idx: number) => {
          Button(opt.label)
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.pickedIndex === idx ? '#FFFFFF' : '#173F41')
            .backgroundColor(this.optionBg(idx, opt))
            .opacity(this.pickedIndex >= 0 && this.pickedIndex !== idx ? 0.55 : 1)
            .borderRadius(12)
            .border({ width: 1.5, color: '#D8C59B' })
            .onClick(() => {
              if (this.pickedIndex < 0) {
                this.pickedIndex = idx;
              }
            })
        }, (opt: ReviewOption, idx: number) => `${this.item.id}_opt_${idx}`)

        if (this.pickedIndex >= 0) {
          Text(this.selectedOption().feedback)
            .fontSize(13)
            .fontColor(this.selectedOption().isCorrect ? '#176665' : '#B6563F')
            .width('100%')
            .padding(10)
            .backgroundColor(this.selectedOption().isCorrect ? '#D8ECE3' : '#F6DFD8')
            .borderRadius(10)

          if (this.selectedOption().isCorrect) {
            Text(`避坑口诀：${this.item.takeaway}`)
              .fontSize(12)
              .fontColor('#176665')
              .width('100%')
              .padding(10)
              .backgroundColor('#E6F3EE')
              .borderRadius(10)
          }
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
