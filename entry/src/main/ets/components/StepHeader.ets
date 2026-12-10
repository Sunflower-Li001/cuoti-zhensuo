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
      Row({ space: 8 }) {
        if (this.showBackBtn) {
          Button('←')
            .width(34)
            .height(34)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor('#235D5D')
            .borderRadius(12)
            .padding(0)
            .onClick(() => { this.onBack(); })
        }
        Text(this.title)
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        Blank()
        if (this.showScratchBtn) {
          Button('草稿纸')
            .height(34)
            .fontSize(12)
            .fontColor('#173F41')
            .backgroundColor('#D8ECE3')
            .borderRadius(12)
            .onClick(() => { this.onScratch(); })
        }
        if (this.showArchiveBtn) {
          Button('复习本')
            .height(34)
            .fontSize(12)
            .fontColor('#173F41')
            .backgroundColor('#F4D394')
            .borderRadius(12)
            .onClick(() => { this.onArchive(); })
        }
        if (this.showHomeBtn) {
          Button('错题桌')
            .height(34)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#235D5D')
            .borderRadius(12)
            .onClick(() => { this.onHome(); })
        }
      }
      .width('100%')

      if (this.stepText !== '') {
        Text(this.stepText)
          .fontSize(13)
          .fontColor('#E4F0EE')
          .width('100%')
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#D9143F42')
    .borderRadius(18)
  }
}
