import { common } from '@kit.AbilityKit';
import { ClinicProgress, ClinicStory } from '../model/ClinicStory';
import { ClinicStore } from '../storage/ClinicStore';

@Entry
@Component
struct Index {
  @State private progress: ClinicProgress = ClinicStory.initial();
  @State private saveMessage: string = '';
  private saveRequestId: number = 0;

  aboutToAppear(): void {
    this.progress = ClinicStore.load(getContext(this) as common.UIAbilityContext);
  }

  private advance(action: string): void {
    const next: ClinicProgress = ClinicStory.choose(this.progress, action);
    if (next === this.progress) { return; }
    this.progress = next;
    this.saveMessage = '正在保存进度';
    this.saveRequestId += 1;
    this.persist(next, this.saveRequestId);
  }

  private async persist(next: ClinicProgress, requestId: number): Promise<void> {
    const saved: boolean = await ClinicStore.save(getContext(this) as common.UIAbilityContext, next);
    if (this.saveRequestId === requestId) {
      this.saveMessage = saved ? '进度已保存' : '保存失败，请检查设备存储';
    }
  }

  private isLin(): boolean { return this.progress.caseId === 'lin'; }
  private person(): string { return this.isLin() ? '小林' : '小周'; }

  private stepTitle(): string {
    if (this.progress.step === 'home') { return '候诊室'; }
    if (this.progress.step === 'case') { return '查看病例'; }
    if (this.progress.step === 'choose') { return '选择辅导方法'; }
    if (this.progress.step === 'guide') { return '一起找错因'; }
    if (this.progress.step === 'review') { return '复诊挑战'; }
    return '诊疗记录';
  }

  private stepNumber(): number {
    if (this.progress.step === 'home') { return 0; }
    if (this.progress.step === 'case') { return 1; }
    if (this.progress.step === 'choose') { return 2; }
    if (this.progress.step === 'guide') { return 3; }
    if (this.progress.step === 'review') { return 4; }
    return 5;
  }

  @Builder
  private actionButton(label: string, action: string, isPrimary: boolean = true) {
    Button(label)
      .width('100%').height(52)
      .fontSize(16).fontWeight(FontWeight.Medium)
      .fontColor(isPrimary ? '#FFFFFF' : '#174749')
      .backgroundColor(isPrimary ? '#176665' : '#F5E8C9')
      .borderRadius(16)
      .onClick(() => { this.advance(action); })
  }

  @Builder
  private portrait(size: number) {
    Image(this.isLin() ? $r('app.media.student') : $r('app.media.student_zhou'))
      .width(size).height(size).objectFit(ImageFit.Cover)
      .borderRadius(size / 2)
      .border({ width: 3, color: '#F4D394' })
  }

  @Builder
  private caseCard(title: string, name: string, imageId: number, status: string, action: string) {
    Row({ space: 14 }) {
      Image(imageId === 1 ? $r('app.media.student') : $r('app.media.student_zhou'))
        .width(76).height(76).objectFit(ImageFit.Cover).borderRadius(20)
      Column({ space: 7 }) {
        Text(name + ' · ' + title)
          .fontSize(18).fontWeight(FontWeight.Bold).fontColor('#173F41')
        Text(status).fontSize(13).fontColor('#806943')
        Text('进入病例  →').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#176665')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%').padding(16).backgroundColor('#FFF8EA').borderRadius(20)
    .onClick(() => { this.advance(action); })
  }

  @Builder
  private homePage() {
    Column({ space: 18 }) {
      Text('错题诊所')
        .fontSize(32).fontWeight(FontWeight.Bold).fontColor('#173F41')
      Text('每道错题背后，都有不同的想法。')
        .fontSize(16).fontColor('#48605E').textAlign(TextAlign.Center)
      Image($r('app.media.clinic_room'))
        .width('100%').height(148).objectFit(ImageFit.Cover).borderRadius(20)
      Text('今天的候诊名单')
        .fontSize(18).fontWeight(FontWeight.Bold).fontColor('#173F41')
        .width('100%')
      this.caseCard('分配律', '小林', 1,
        this.progress.completedLin ? '已完成 · 可以再次体验' : '待接诊 · 漏乘一项', 'start_lin')
      this.caseCard('去括号', '小周', 2,
        this.progress.completedZhou ? '已完成 · 可以再次体验' : '待接诊 · 符号方向', 'start_zhou')
      Text('选择一位同学，开始图文互动诊疗。')
        .fontSize(13).fontColor('#637773').textAlign(TextAlign.Center)
    }
    .width('100%').padding(22).backgroundColor('#F9F0DB').borderRadius(24)
  }

  @Builder
  private casePage() {
    Column({ space: 18 }) {
      Text(this.isLin() ? '病例 01 · 分配律' : '病例 02 · 去括号')
        .fontSize(15).fontColor('#806943')
      this.portrait(110)
      Text(this.isLin() ? '“括号外的 2，只乘前面的 x 吧？”' : '“括号前有减号，我只改了 x 的符号。”')
        .fontSize(18).fontColor('#173F41').textAlign(TextAlign.Center)
      Column({ space: 8 }) {
        Text('题目').fontSize(14).fontColor('#8B744C')
        Text(this.isLin() ? '展开 2(x + 3)' : '化简 8 - (x - 2)')
          .fontSize(25).fontWeight(FontWeight.Bold).fontColor('#173F41')
        Text(this.isLin() ? '小林写成 2x + 3' : '小周写成 8 - x - 2')
          .fontSize(18).fontColor('#B6563F')
      }
      .width('100%').padding(18).backgroundColor('#FFF8EA').borderRadius(18)
      this.actionButton('观察错因', 'inspect')
    }
    .width('100%').padding(24).backgroundColor('#F9F0DB').borderRadius(24)
  }

  @Builder
  private choosePage() {
    Column({ space: 18 }) {
      this.portrait(100)
      Text('怎样引导' + this.person() + '？')
        .fontSize(25).fontWeight(FontWeight.Bold).fontColor('#173F41')
      Text('你的选择会改变后续解释和复诊记录。')
        .fontSize(15).fontColor('#48605E').textAlign(TextAlign.Center)
      this.actionButton('代入 x = 0，核对两边', 'verify')
      this.actionButton(this.isLin() ? '画出两组 x + 3' : '画出括号里的正负卡片', 'visual', false)
    }
    .width('100%').padding(24).backgroundColor('#F9F0DB').borderRadius(24)
  }

  @Builder
  private guidePage() {
    Column({ space: 18 }) {
      Text(this.progress.path === 'verify' ? '方法一 · 代入验证' : '方法二 · 图像拆解')
        .fontSize(15).fontColor('#806943')
      Image($r('app.media.notebook'))
        .width('100%').height(120).objectFit(ImageFit.Cover).borderRadius(18)
      if (this.isLin() && this.progress.path === 'verify') {
        Text('让 x = 0').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#173F41')
        Text('原式 = 6，错解 = 3').fontSize(20).fontColor('#B6563F')
        Text('小林发现两边不相等，还想知道漏掉的 3 怎样处理。')
          .fontSize(16).fontColor('#48605E').textAlign(TextAlign.Center)
      } else if (this.isLin()) {
        Text('两组 x + 3').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#173F41')
        Row({ space: 8 }) {
          Text('x + 3').padding(10).backgroundColor('#D8ECE3').borderRadius(10)
          Text('+').fontSize(20)
          Text('x + 3').padding(10).backgroundColor('#D8ECE3').borderRadius(10)
        }
        Text('每组都有 3，所以是 2x + 6。')
          .fontSize(17).fontColor('#176665').textAlign(TextAlign.Center)
      } else if (this.progress.path === 'verify') {
        Text('让 x = 0').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#173F41')
        Text('原式 = 10，错解 = 6').fontSize(20).fontColor('#B6563F')
        Text('小周发现答案不对，开始重新检查括号前的减号。')
          .fontSize(16).fontColor('#48605E').textAlign(TextAlign.Center)
      } else {
        Text('减去一组 x - 2').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#173F41')
        Row({ space: 8 }) {
          Text('−x').padding(10).backgroundColor('#D8ECE3').borderRadius(10)
          Text('+').fontSize(20)
          Text('2').padding(10).backgroundColor('#D8ECE3').borderRadius(10)
        }
        Text('减去负 2，就是加 2；结果是 10 - x。')
          .fontSize(17).fontColor('#176665').textAlign(TextAlign.Center)
      }
      this.actionButton('进入复诊', 'continue')
    }
    .width('100%').padding(22).backgroundColor('#F9F0DB').borderRadius(24)
  }

  @Builder
  private reviewPage() {
    Column({ space: 18 }) {
      Text('复诊挑战').fontSize(15).fontColor('#806943')
      this.portrait(106)
      Text(this.person() + '遇到了新题')
        .fontSize(23).fontWeight(FontWeight.Bold).fontColor('#173F41')
      Text(this.isLin() ? '3(y + 4) 怎样展开？' : '10 - (y - 3) 怎样化简？')
        .fontSize(21).fontColor('#173F41').textAlign(TextAlign.Center)
      this.actionButton(this.isLin() ? '3y + 12' : '13 - y', 'correct')
      this.actionButton(this.isLin() ? '3y + 4' : '7 - y', 'incorrect', false)
    }
    .width('100%').padding(24).backgroundColor('#F9F0DB').borderRadius(24)
  }

  @Builder
  private resultPage() {
    Column({ space: 18 }) {
      this.portrait(124)
      if (this.progress.outcome === 'understood') {
        Text('理解了错因').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#176665')
        Text(this.isLin() ? '小林看清每一项都要乘 3，复诊题答对了。' :
          '小周看清减号作用于括号里的每一项，复诊题答对了。')
          .fontSize(16).fontColor('#48605E').textAlign(TextAlign.Center)
      } else if (this.progress.outcome === 'checked') {
        Text('学会了核对').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#176665')
        Text(this.person() + '用代入法发现错解，复诊题答对了。还可以试试图像拆解。')
          .fontSize(16).fontColor('#48605E').textAlign(TextAlign.Center)
      } else {
        Text('需要再试一次').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#B6563F')
        Text(this.isLin() ? '括号外的数要乘每一项。换一种方法再帮助小林。' :
          '括号前的减号要改变两项的符号。换一种方法再帮助小周。')
          .fontSize(16).fontColor('#48605E').textAlign(TextAlign.Center)
      }
      this.actionButton('换一种方法再试', 'restart')
      this.actionButton('返回候诊室', 'home', false)
    }
    .width('100%').padding(24).backgroundColor('#F9F0DB').borderRadius(24)
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Image(this.progress.step === 'home' ? $r('app.media.clinic_room') : $r('app.media.notebook'))
        .width('100%').height('100%').objectFit(ImageFit.Cover)
      Column({ space: 16 }) {
        Row() {
          Text('错题诊所').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
          Blank()
          if (this.progress.step !== 'home') {
            Button('候诊室')
              .fontSize(13).fontColor('#FFFFFF')
              .backgroundColor('#235D5D')
              .onClick(() => { this.advance('home'); })
          }
        }
        .width('100%')
        Text(`${this.stepNumber()} / 5  ·  ${this.stepTitle()}`)
          .fontSize(14).fontColor('#FFFFFF').width('100%')
        Scroll() {
          Column() {
            if (this.progress.step === 'home') {
              this.homePage()
            } else if (this.progress.step === 'case') {
              this.casePage()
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
        Text(this.saveMessage)
          .fontSize(12).fontColor('#FFFFFF')
          .width('100%').textAlign(TextAlign.Center)
      }
      .width('92%').height('92%')
    }
    .width('100%').height('100%').backgroundColor('#143F42')
  }
}
