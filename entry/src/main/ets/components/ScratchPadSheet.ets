interface ScratchPoint {
  x: number;
  y: number;
}

interface ScratchStroke {
  color: string;
  lineWidth: number;
  points: ScratchPoint[];
}

@Component
export struct ScratchPadSheet {
  @Prop problemHint: string = '';
  @State private selectedColor: string = '#173F41';
  @State private strokeCount: number = 0;
  onClose: () => void = () => {};

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private strokes: ScratchStroke[] = [];
  private activeStroke: ScratchStroke | null = null;
  private canvasReady: boolean = false;

  private drawGridBackground(): void {
    const w: number = this.ctx.width;
    const h: number = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);
    this.ctx.fillStyle = '#FFFDF7';
    this.ctx.fillRect(0, 0, w, h);

    this.ctx.strokeStyle = '#EFE6D1';
    this.ctx.lineWidth = 1;
    this.ctx.beginPath();
    for (let x = 24; x < w; x += 24) {
      this.ctx.moveTo(x, 0);
      this.ctx.lineTo(x, h);
    }
    for (let y = 24; y < h; y += 24) {
      this.ctx.moveTo(0, y);
      this.ctx.lineTo(w, y);
    }
    this.ctx.stroke();
  }

  private renderStroke(stroke: ScratchStroke): void {
    if (stroke.points.length === 0) {
      return;
    }
    this.ctx.strokeStyle = stroke.color;
    this.ctx.fillStyle = stroke.color;
    this.ctx.lineWidth = stroke.lineWidth;
    this.ctx.lineCap = 'round';
    this.ctx.lineJoin = 'round';

    if (stroke.points.length === 1) {
      this.ctx.beginPath();
      this.ctx.arc(stroke.points[0].x, stroke.points[0].y, stroke.lineWidth / 2, 0, Math.PI * 2);
      this.ctx.fill();
      return;
    }

    this.ctx.beginPath();
    this.ctx.moveTo(stroke.points[0].x, stroke.points[0].y);
    for (let i = 1; i < stroke.points.length; i += 1) {
      this.ctx.lineTo(stroke.points[i].x, stroke.points[i].y);
    }
    this.ctx.stroke();
  }

  private redrawAll(): void {
    if (!this.canvasReady) {
      return;
    }
    this.drawGridBackground();
    for (let i = 0; i < this.strokes.length; i += 1) {
      this.renderStroke(this.strokes[i]);
    }
  }

  private handleTouch(event: TouchEvent): void {
    if (!this.canvasReady || event.touches.length === 0) {
      return;
    }
    const pt: ScratchPoint = {
      x: event.touches[0].x,
      y: event.touches[0].y
    };

    if (event.type === TouchType.Down) {
      const stroke: ScratchStroke = {
        color: this.selectedColor,
        lineWidth: 3.5,
        points: [pt]
      };
      this.activeStroke = stroke;
      this.strokes.push(stroke);
      this.strokeCount = this.strokes.length;
      this.renderStroke(stroke);
    } else if (event.type === TouchType.Move && this.activeStroke !== null) {
      const pts: ScratchPoint[] = this.activeStroke.points;
      const prev: ScratchPoint = pts[pts.length - 1];
      pts.push(pt);
      this.ctx.strokeStyle = this.activeStroke.color;
      this.ctx.lineWidth = this.activeStroke.lineWidth;
      this.ctx.lineCap = 'round';
      this.ctx.lineJoin = 'round';
      this.ctx.beginPath();
      this.ctx.moveTo(prev.x, prev.y);
      this.ctx.lineTo(pt.x, pt.y);
      this.ctx.stroke();
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      this.activeStroke = null;
    }
  }

  private undoLastStroke(): void {
    if (this.strokes.length === 0) {
      return;
    }
    this.strokes.pop();
    this.strokeCount = this.strokes.length;
    this.redrawAll();
  }

  private clearAll(): void {
    this.strokes = [];
    this.activeStroke = null;
    this.strokeCount = 0;
    this.redrawAll();
  }

  @Builder
  private colorDot(colorHex: string, label: string) {
    Button(label)
      .height(30)
      .fontSize(12)
      .fontColor(this.selectedColor === colorHex ? '#FFFFFF' : colorHex)
      .backgroundColor(this.selectedColor === colorHex ? colorHex : '#FFF8EA')
      .borderRadius(10)
      .border({ width: 1.5, color: colorHex })
      .padding({ left: 10, right: 10 })
      .onClick(() => { this.selectedColor = colorHex; })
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
            Text('随手演草纸')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#173F41')
            if (this.problemHint !== '') {
              Text(`当前题：${this.problemHint}`)
                .fontSize(12)
                .fontColor('#6E5C3E')
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('收起')
            .height(32)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#176665')
            .borderRadius(10)
            .onClick(() => { this.onClose(); })
        }
        .width('100%')

        Canvas(this.ctx)
          .width('100%')
          .height(320)
          .borderRadius(14)
          .border({ width: 1.5, color: '#D8C59B' })
          .onReady(() => {
            this.canvasReady = true;
            this.redrawAll();
          })
          .onTouch((event: TouchEvent) => {
            this.handleTouch(event);
          })

        Row({ space: 8 }) {
          this.colorDot('#173F41', '墨绿')
          this.colorDot('#B6563F', '批注红')
          this.colorDot('#1F5FA8', '标注蓝')
          Blank()
          Button('撤销')
            .height(30)
            .fontSize(12)
            .fontColor('#174749')
            .backgroundColor('#F5E8C9')
            .borderRadius(10)
            .opacity(this.strokeCount > 0 ? 1 : 0.45)
            .onClick(() => { this.undoLastStroke(); })
          Button('清空')
            .height(30)
            .fontSize(12)
            .fontColor('#B6563F')
            .backgroundColor('#F6DFD8')
            .borderRadius(10)
            .opacity(this.strokeCount > 0 ? 1 : 0.45)
            .onClick(() => { this.clearAll(); })
        }
        .width('100%')

        Text(this.strokeCount === 0
          ? '直接在方格纸上滑动即可手写推导步骤'
          : `已书写 ${this.strokeCount} 笔 · 支持随时撤销或清空`)
          .fontSize(11)
          .fontColor('#806943')
          .width('100%')
          .textAlign(TextAlign.Center)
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
