import { getStudentMedia } from './MediaHelper';

@Component
export struct CaseCard {
  @Prop caseId: string = 'lin';
  @Prop topic: string = '';
  @Prop studentName: string = '';
  @Prop shortTag: string = '';
  @Prop verifyDone: boolean = false;
  @Prop visualDone: boolean = false;
  onSelect: () => void = () => {};

  private isMastered(): boolean {
    return this.verifyDone || this.visualDone;
  }

  private statusText(): string {
    if (this.verifyDone && this.visualDone) {
      return '两种讲法都已掌握 · 可随时复习';
    }
    if (this.isMastered()) {
      return '已弄懂 1 种讲法 · 可试试另一种';
    }
    return '待一起找错 · ' + this.shortTag;
  }

  build() {
    Row({ space: 14 }) {
      Image(getStudentMedia(this.caseId))
        .width(72)
        .height(72)
        .objectFit(ImageFit.Cover)
        .borderRadius(18)
        .border({ width: 2, color: this.isMastered() ? '#176665' : '#F4D394' })

      Column({ space: 6 }) {
        Row({ space: 8 }) {
          Text(this.studentName + ' · ' + this.topic)
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#173F41')
          Blank()
          Text(this.isMastered() ? '已掌握' : '待拆解')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.isMastered() ? '#176665' : '#8B5A2B')
            .backgroundColor(this.isMastered() ? '#D8ECE3' : '#F5E8C9')
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(10)
        }
        .width('100%')

        Text(this.statusText())
          .fontSize(12)
          .fontColor('#6E5C3E')

        Row({ space: 6 }) {
          Text(this.verifyDone ? '✓ 试算检验' : '○ 试算检验')
            .fontSize(11)
            .fontColor(this.verifyDone ? '#176665' : '#7B8A88')
          Text(this.visualDone ? '✓ 拆解图示' : '○ 拆解图示')
            .fontSize(11)
            .fontColor(this.visualDone ? '#176665' : '#7B8A88')
          Blank()
          Text('去看看 →')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#176665')
        }
        .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFF8EA')
    .borderRadius(18)
    .onClick(() => { this.onSelect(); })
  }
}
