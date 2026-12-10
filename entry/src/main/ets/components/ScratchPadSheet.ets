interface ScratchPoint {
  x: number;
  y: number;
}

interface ScratchStroke {
  color: string;
  lineWidth: number;
  isEraser: boolean;
  points: ScratchPoint[];
}

@Component
export struct ScratchPadSheet {
  @Prop problemHint: string = '';
  @State private selectedColor: string = '#173F41';
  @State private isEraserMode: boolean = false;
  @State private strokeCount: number = 0;
  onClose: () => void = () => {};

  private bgSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private bgCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.bgSettings);
  private drawSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private drawCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.drawSettings);
  private strokes: ScratchStroke[] = [];
  private activeStroke: ScratchStroke | null = null;
  private drawReady: boolean = false;

  private drawGridBackground(): void {
    const w: number = this.bgCtx.width;
    const h: number = this.bgCtx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.bgCtx.clearRect(0, 0, w, h);
    this.bgCtx.fillStyle = '#FFFDF7';
    this.bgCtx.fillRect(0, 0, w, h);

    this.bgCtx.strokeStyle = '#EFE6D1';
    this.bgCtx.lineWidth = 1;
    this.bgCtx.beginPath();
    for (let x = 24; x < w; x += 24) {
      this.bgCtx.moveTo(x, 0);
      this.bgCtx.lineTo(x, h);
    }
    for (let y = 24; y < h; y += 24) {
      this.bgCtx.moveTo(0, y);
      this.bgCtx.lineTo(w, y);
    }
    this.bgCtx.stroke();
  }

  private applyStrokeStyle(stroke: ScratchStroke): void {
    this.drawCtx.globalCompositeOperation = stroke.isEraser ? 'destination-out' : 'source-over';
    this.drawCtx.strokeStyle = stroke.isEraser ? 'rgba(0,0,0,1)' : stroke.color;
    this.drawCtx.fillStyle = stroke.isEraser ? 'rgba(0,0,0,1)' : stroke.color;
    this.drawCtx.lineWidth = stroke.lineWidth;
    this.drawCtx.lineCap = 'round';
    this.drawCtx.lineJoin = 'round';
  }

  private renderStroke(stroke: ScratchStroke): void {
    if (stroke.points.length === 0) {
      return;
    }
    this.applyStrokeStyle(stroke);

    if (stroke.points.length === 1) {
      this.drawCtx.beginPath();
      this.drawCtx.arc(stroke.points[0].x, stroke.points[0].y, stroke.lineWidth / 2, 0, Math.PI * 2);
      this.drawCtx.fill();
      return;
    }

    this.drawCtx.beginPath();
    this.drawCtx.moveTo(stroke.points[0].x, stroke.points[0].y);
    for (let i = 1; i < stroke.points.length; i += 1) {
      this.drawCtx.lineTo(stroke.points[i].x, stroke.points[i].y);
    }
    this.drawCtx.stroke();
  }

  private redrawAll(): void {
    if (!this.drawReady) {
      return;
    }
    const w: number = this.drawCtx.width;
    const h: number = this.drawCtx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.drawCtx.globalCompositeOperation = 'source-over';
    this.drawCtx.clearRect(0, 0, w, h);
    for (let i = 0; i < this.strokes.length; i += 1) {
      this.renderStroke(this.strokes[i]);
    }
    this.drawCtx.globalCompositeOperation = 'source-over';
  }

  private handleTouch(event: TouchEvent): void {
    if (!this.drawReady || event.touches.length === 0) {
      return;
    }
    const pt: ScratchPoint = {
      x: event.touches[0].x,
      y: event.touches[0].y
    };

    if (event.type === TouchType.Down) {
      const stroke: ScratchStroke = {
        color: this.selectedColor,
        lineWidth: this.isEraserMode ? 22 : 3.5,
        isEraser: this.isEraserMode,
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
      this.applyStrokeStyle(this.activeStroke);
      this.drawCtx.beginPath();
      this.drawCtx.moveTo(prev.x, prev.y);
      this.drawCtx.lineTo(pt.x, pt.y);
      this.drawCtx.stroke();
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      this.activeStroke = null;
      this.drawCtx.globalCompositeOperation = 'source-over';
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
      .layoutWeight(1)
      .height(32)
      .fontSize(12)
      .fontColor(!this.isEraserMode && this.selectedColor === colorHex ? '#FFFFFF' : colorHex)
      .backgroundColor(!this.isEraserMode && this.selectedColor === colorHex ? colorHex : '#FFF8EA')
      .borderRadius(10)
      .border({ width: 1.5, color: colorHex })
      .onClick(() => {
        this.isEraserMode = false;
        this.selectedColor = colorHex;
      })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#800D2628')
        .onClick(() => { this.onClose(); })

      Column({ space: 10 }) {
        Row({ space: 6 }) {
          Column({ space: 2 }) {
            Text('随手演草纸')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#173F41')
            if (this.problemHint !== '') {
              Text(`当前题：${this.problemHint}`)
                .fontSize(11)
                .fontColor('#6E5C3E')
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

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

          Button('收起')
            .height(30)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('#176665')
            .borderRadius(10)
            .onClick(() => { this.onClose(); })
        }
        .width('100%')

        Stack() {
          Canvas(this.bgCtx)
            .width('100%')
            .height(320)
            .onReady(() => {
              this.drawGridBackground();
            })

          Canvas(this.drawCtx)
            .width('100%')
            .height(320)
            .onReady(() => {
              this.drawReady = true;
              this.redrawAll();
            })
            .onTouch((event: TouchEvent) => {
              this.handleTouch(event);
            })
        }
        .width('100%')
        .height(320)
        .borderRadius(14)
        .clip(true)
        .border({ width: 1.5, color: '#D8C59B' })

        Row({ space: 8 }) {
          this.colorDot('#173F41', '墨绿')
          this.colorDot('#B6563F', '批注红')
          this.colorDot('#1F5FA8', '标注蓝')
          Button('橡皮擦')
            .layoutWeight(1)
            .height(32)
            .fontSize(12)
            .fontColor(this.isEraserMode ? '#FFFFFF' : '#806943')
            .backgroundColor(this.isEraserMode ? '#806943' : '#FFF8EA')
            .borderRadius(10)
            .border({ width: 1.5, color: '#806943' })
            .onClick(() => { this.isEraserMode = true; })
        }
        .width('100%')

        Text(this.isEraserMode
          ? '橡皮擦模式：在笔迹上涂抹即可局部擦除（不伤底格）'
          : (this.strokeCount === 0
            ? '直接在方格纸上滑动即可手写推导步骤'
            : `已记录 ${this.strokeCount} 笔 · 可切换橡皮擦局部擦除或撤销`))
          .fontSize(11)
          .fontColor(this.isEraserMode ? '#B6563F' : '#806943')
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
