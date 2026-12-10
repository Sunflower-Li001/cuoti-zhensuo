@Component
export struct StepHeader {
  @Prop title: string = '错题讲堂';
  @Prop stepText: string = '';
  @Prop showBackBtn: boolean = false;
  @Prop showHomeBtn: boolean = false;
  @Prop showArchiveBtn: boolean = true;
  @Prop showScratchBtn: boolean = false;
  onBack: () => void = () => {};
  onHome: () => void = () => {};
  onArchive: () => void = () => {};
  onScratch: () => void = () => {};

  build() {
    Column({ space: 6 }) {
      Row({ space: 6 }) {
        if (this.showBackBtn) {
          Button('←')
            .width(30)
            .height(30)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor('#235D5D')
            .borderRadius(10)
            .padding(0)
            .onClick(() => { this.onBack(); })
        }
        Text(this.title)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .maxLines(1)
        Blank()
        if (this.showScratchBtn) {
          Button('草稿纸')
            .height(30)
            .fontSize(11)
            .fontColor('#173F41')
            .backgroundColor('#D8ECE3')
            .borderRadius(10)
            .padding({ left: 9, right: 9 })
            .onClick(() => { this.onScratch(); })
        }
        if (this.showArchiveBtn) {
          Button('复习本')
            .height(30)
            .fontSize(11)
            .fontColor('#173F41')
            .backgroundColor('#F4D394')
            .borderRadius(10)
            .padding({ left: 9, right: 9 })
            .onClick(() => { this.onArchive(); })
        }
        if (this.showHomeBtn) {
          Button('错题桌')
            .height(30)
            .fontSize(11)
            .fontColor('#FFFFFF')
            .backgroundColor('#235D5D')
            .borderRadius(10)
            .padding({ left: 9, right: 9 })
            .onClick(() => { this.onHome(); })
        }
      }
      .width('100%')

      if (this.stepText !== '') {
        Text(this.stepText)
          .fontSize(12)
          .fontColor('#E4F0EE')
          .width('100%')
      }
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor('#D9143F42')
    .borderRadius(18)
  }
}
