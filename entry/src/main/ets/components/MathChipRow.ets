import { VisualChip } from '../model/ClinicCases';

@Component
export struct MathChipRow {
  @Prop chips: VisualChip[] = [];

  build() {
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
      ForEach(this.chips, (chip: VisualChip, index: number) => {
        if (chip.text === '+' || chip.text === '=' || chip.text === '≠') {
          Text(chip.text)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#173F41')
            .margin({ left: 6, right: 6, top: 4, bottom: 4 })
        } else {
          Text(chip.text)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(chip.highlight ? '#173F41' : '#8D3E2E')
            .backgroundColor(chip.highlight ? '#D8ECE3' : '#F6DFD8')
            .padding({ left: 12, right: 12, top: 8, bottom: 8 })
            .borderRadius(10)
            .margin({ left: 4, right: 4, top: 4, bottom: 4 })
        }
      }, (chip: VisualChip, index: number) => `${index}_${chip.text}`)
    }
    .width('100%')
  }
}
