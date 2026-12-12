import { MathLabEngine, MathLabRange, MathLabSnapshot } from '../model/MathLabEngine';

@Component
export struct MathLabCanvas {
  @Prop @Watch('onCaseChanged') caseId: string = 'lin';
  @State private xValue: number = 2;
  @State private showFixed: boolean = false;
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasReady: boolean = false;

  aboutToAppear(): void {
    const range: MathLabRange = MathLabEngine.getRange(this.caseId);
    this.xValue = range.defaultValue;
    this.showFixed = false;
  }

  private onCaseChanged(): void {
    const range: MathLabRange = MathLabEngine.getRange(this.caseId);
    this.xValue = range.defaultValue;
    this.showFixed = false;
    this.redraw();
  }

  private currentRange(): MathLabRange {
    return MathLabEngine.getRange(this.caseId);
  }

  private currentSnapshot(): MathLabSnapshot {
    return MathLabEngine.evaluate(this.caseId, this.xValue, this.showFixed);
  }

  private redraw(): void {
    if (!this.canvasReady) {
      return;
    }
    const w: number = this.ctx.width;
    const h: number = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }

    this.ctx.clearRect(0, 0, w, h);
    this.ctx.fillStyle = '#FFFDF7';
    this.ctx.fillRect(0, 0, w, h);

    const snap: MathLabSnapshot = this.currentSnapshot();
    if (snap.visualType === 'area') {
      this.drawAreaModel(w, h, snap);
    } else if (snap.visualType === 'numberline') {
      this.drawNumberLineModel(w, h, snap);
    } else {
      this.drawBalanceModel(w, h, snap);
    }
  }

  private drawAreaModel(w: number, h: number, snap: MathLabSnapshot): void {
    const padX: number = 22;
    const topY: number = 30;
    const availW: number = w - padX * 2;
    const rectH: number = h - 62;
    const halfH: number = rectH / 2;

    const totalUnits: number = snap.xValue + 3;
    const xW: number = availW * (snap.xValue / totalUnits);
    const cW: number = availW - xW;

    // 2x block (teal)
    this.ctx.fillStyle = '#CFE8DF';
    this.ctx.fillRect(padX, topY, xW, rectH);
    this.ctx.strokeStyle = '#176665';
    this.ctx.lineWidth = 2;
    this.ctx.strokeRect(padX, topY, xW, rectH);

    // Top-right 1x3 block (included by Lin)
    this.ctx.fillStyle = '#E6F3EE';
    this.ctx.fillRect(padX + xW, topY, cW, halfH);
    this.ctx.strokeStyle = '#176665';
    this.ctx.strokeRect(padX + xW, topY, cW, halfH);

    // Bottom-right 1x3 block (MISSED by Lin - coral hatched)
    this.ctx.fillStyle = '#FADAD2';
    this.ctx.fillRect(padX + xW, topY + halfH, cW, halfH);
    this.ctx.strokeStyle = '#B6563F';
    this.ctx.lineWidth = 2;
    this.ctx.strokeRect(padX + xW, topY + halfH, cW, halfH);

    // Hatch lines on missed block
    this.ctx.beginPath();
    this.ctx.strokeStyle = '#D98571';
    this.ctx.lineWidth = 1;
    for (let sx = -halfH; sx < cW; sx += 10) {
      const x1: number = Math.max(0, sx);
      const y1: number = sx < 0 ? -sx : 0;
      const x2: number = Math.min(cW, sx + halfH);
      const y2: number = sx + halfH > cW ? (cW - sx) : halfH;
      this.ctx.moveTo(padX + xW + x1, topY + halfH + y1);
      this.ctx.lineTo(padX + xW + x2, topY + halfH + y2);
    }
    this.ctx.stroke();

    // Dimension labels
    this.ctx.fillStyle = '#173F41';
    this.ctx.font = 'bold 13vp sans-serif';
    this.ctx.textAlign = 'center';
    this.ctx.fillText(`x = ${snap.xValue}`, padX + xW / 2, topY - 10);
    this.ctx.fillText('3', padX + xW + cW / 2, topY - 10);
    this.ctx.fillText('2', padX - 10, topY + rectH / 2 + 4);

    // Area values inside blocks
    this.ctx.fillStyle = '#176665';
    this.ctx.font = 'bold 15vp sans-serif';
    this.ctx.fillText(`2x = ${2 * snap.xValue}`, padX + xW / 2, topY + rectH / 2 + 5);
    this.ctx.font = 'bold 13vp sans-serif';
    this.ctx.fillText('+3', padX + xW + cW / 2, topY + halfH / 2 + 5);

    this.ctx.fillStyle = '#B6563F';
    this.ctx.fillText('漏乘 +3', padX + xW + cW / 2, topY + halfH + halfH / 2 + 5);

    // Bottom summary bar
    this.ctx.fillStyle = '#48605E';
    this.ctx.font = '12vp sans-serif';
    this.ctx.fillText(`完整面积 ${snap.correctValue}   vs   错解面积 ${snap.wrongValue}`, w / 2, h - 10);
  }

  private drawNumberLineModel(w: number, h: number, snap: MathLabSnapshot): void {
    const padX: number = 24;
    const axisY: number = h * 0.58;
    const minTick: number = -2;
    const maxTick: number = 14;
    const span: number = maxTick - minTick;
    const axisW: number = w - padX * 2;

    const toX = (val: number): number => padX + ((val - minTick) / span) * axisW;

    // Axis line
    this.ctx.strokeStyle = '#6E5C3E';
    this.ctx.lineWidth = 2;
    this.ctx.beginPath();
    this.ctx.moveTo(padX - 6, axisY);
    this.ctx.lineTo(w - padX + 8, axisY);
    this.ctx.stroke();

    // Ticks
    this.ctx.fillStyle = '#6E5C3E';
    this.ctx.font = '11vp sans-serif';
    this.ctx.textAlign = 'center';
    for (let t = minTick; t <= maxTick; t += 2) {
      const tx: number = toX(t);
      this.ctx.beginPath();
      this.ctx.moveTo(tx, axisY - 5);
      this.ctx.lineTo(tx, axisY + 5);
      this.ctx.stroke();
      this.ctx.fillText(`${t}`, tx, axisY + 20);
    }

    const wrongX: number = toX(snap.wrongValue);
    const correctX: number = toX(snap.correctValue);

    // Red gap arc between wrong & correct
    this.ctx.strokeStyle = '#B6563F';
    this.ctx.lineWidth = 2.5;
    this.ctx.beginPath();
    this.ctx.moveTo(wrongX, axisY - 12);
    this.ctx.quadraticCurveTo((wrongX + correctX) / 2, axisY - 56, correctX, axisY - 12);
    this.ctx.stroke();

    // Gap badge text
    this.ctx.fillStyle = '#B6563F';
    this.ctx.font = 'bold 13vp sans-serif';
    this.ctx.fillText(`恒差 +${snap.diffValue}`, (wrongX + correctX) / 2, axisY - 40);

    // Wrong dot
    this.ctx.fillStyle = '#B6563F';
    this.ctx.beginPath();
    this.ctx.arc(wrongX, axisY, 7, 0, Math.PI * 2);
    this.ctx.fill();
    this.ctx.font = 'bold 12vp sans-serif';
    this.ctx.fillText(`错解 ${snap.wrongValue}`, wrongX, axisY + 38);

    // Correct dot
    this.ctx.fillStyle = '#176665';
    this.ctx.beginPath();
    this.ctx.arc(correctX, axisY, 7, 0, Math.PI * 2);
    this.ctx.fill();
    this.ctx.fillText(`原式 ${snap.correctValue}`, correctX, axisY - 18);
  }

  private drawBalanceModel(w: number, h: number, snap: MathLabSnapshot): void {
    const cx: number = w / 2;
    const pivotY: number = h * 0.48;
    const halfBeam: number = Math.min(w * 0.34, 105);

    // Clamp tilt angle in radians (-0.28 to +0.28)
    const rawDiff: number = snap.rightBalance - snap.leftBalance;
    const clampedRatio: number = Math.max(-1, Math.min(1, rawDiff / 12));
    const angle: number = clampedRatio * 0.28;

    // Stand / fulcrum triangle
    this.ctx.fillStyle = '#806943';
    this.ctx.beginPath();
    this.ctx.moveTo(cx, pivotY);
    this.ctx.lineTo(cx - 22, h - 18);
    this.ctx.lineTo(cx + 22, h - 18);
    this.ctx.closePath();
    this.ctx.fill();

    // Base line
    this.ctx.strokeStyle = '#6E5C3E';
    this.ctx.lineWidth = 3;
    this.ctx.beginPath();
    this.ctx.moveTo(cx - 48, h - 18);
    this.ctx.lineTo(cx + 48, h - 18);
    this.ctx.stroke();

    // Beam endpoints
    const dx: number = Math.cos(angle) * halfBeam;
    const dy: number = Math.sin(angle) * halfBeam;
    const lx: number = cx - dx;
    const ly: number = pivotY - dy;
    const rx: number = cx + dx;
    const ry: number = pivotY + dy;

    const verified: boolean = snap.isBalanced && snap.showFixed;
    const beamColor: string = verified ? '#176665' : '#B6563F';
    this.ctx.strokeStyle = beamColor;
    this.ctx.lineWidth = 5;
    this.ctx.beginPath();
    this.ctx.moveTo(lx, ly);
    this.ctx.lineTo(rx, ry);
    this.ctx.stroke();

    // Center pivot dot
    this.ctx.fillStyle = '#F4D394';
    this.ctx.beginPath();
    this.ctx.arc(cx, pivotY, 6, 0, Math.PI * 2);
    this.ctx.fill();

    // Left & Right hanging pans
    this.drawPan(lx, ly, snap.leftPanLabel, verified ? '#D8ECE3' : '#FADAD2', beamColor);
    this.drawPan(rx, ry, snap.rightPanLabel, verified ? '#D8ECE3' : '#F5E8C9', beamColor);

    // Status badge at top
    this.ctx.fillStyle = beamColor;
    this.ctx.font = 'bold 14vp sans-serif';
    this.ctx.textAlign = 'center';
    this.ctx.fillText(
      snap.isBalanced
        ? (verified ? '✓ 修正后平衡，原式成立' : '错式平衡，原式不成立')
        : '天平倾斜，左右不等',
      cx,
      22
    );
  }

  private drawPan(x: number, y: number, label: string, bg: string, border: string): void {
    const panY: number = y + 32;
    this.ctx.strokeStyle = '#806943';
    this.ctx.lineWidth = 1.5;
    this.ctx.beginPath();
    this.ctx.moveTo(x, y);
    this.ctx.lineTo(x - 24, panY);
    this.ctx.moveTo(x, y);
    this.ctx.lineTo(x + 24, panY);
    this.ctx.stroke();

    const boxW: number = 96;
    const boxH: number = 28;
    this.ctx.fillStyle = bg;
    this.ctx.fillRect(x - boxW / 2, panY, boxW, boxH);
    this.ctx.strokeStyle = border;
    this.ctx.lineWidth = 1.5;
    this.ctx.strokeRect(x - boxW / 2, panY, boxW, boxH);

    this.ctx.fillStyle = '#173F41';
    this.ctx.font = 'bold 11vp sans-serif';
    this.ctx.textAlign = 'center';
    this.ctx.fillText(label, x, panY + 18);
  }

  build() {
    Column({ space: 10 }) {
      Row() {
        Text('Canvas 动态实验')
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .backgroundColor('#176665')
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
        Text(this.currentSnapshot().title)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor('#173F41')
          .margin({ left: 8 })
          .layoutWeight(1)
      }
      .width('100%')

      Canvas(this.ctx)
        .width('100%')
        .height(176)
        .borderRadius(12)
        .border({ width: 1.5, color: '#E2D0AB' })
        .onReady(() => {
          this.canvasReady = true;
          this.redraw();
        })

      Row({ space: 8 }) {
        Text(`x = ${this.xValue}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#176665')
          .width(48)

        Slider({
          value: this.xValue,
          min: this.currentRange().min,
          max: this.currentRange().max,
          step: 1,
          style: SliderStyle.OutSet
        })
          .layoutWeight(1)
          .blockColor('#176665')
          .trackColor('#E5D8BC')
          .selectedColor('#176665')
          .onChange((val: number) => {
            const clamped: number = MathLabEngine.clampX(this.caseId, val);
            if (clamped !== this.xValue) {
              this.xValue = clamped;
              this.redraw();
            }
          })
      }
      .width('100%')

      if (this.currentRange().supportsFixToggle) {
        Row({ space: 8 }) {
          Button('看同学错解')
            .layoutWeight(1)
            .height(34)
            .fontSize(12)
            .fontColor(!this.showFixed ? '#FFFFFF' : '#8D3E2E')
            .backgroundColor(!this.showFixed ? '#B6563F' : '#F6DFD8')
            .borderRadius(10)
            .onClick(() => {
              this.showFixed = false;
              this.redraw();
            })
          Button('修正后看平衡')
            .layoutWeight(1)
            .height(34)
            .fontSize(12)
            .fontColor(this.showFixed ? '#FFFFFF' : '#176665')
            .backgroundColor(this.showFixed ? '#176665' : '#D8ECE3')
            .borderRadius(10)
            .onClick(() => {
              this.showFixed = true;
              this.redraw();
            })
        }
        .width('100%')
      }

      Text(this.currentSnapshot().insight)
        .fontSize(12)
        .fontColor('#48605E')
        .width('100%')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFF8EA')
    .borderRadius(16)
    .border({ width: 1, color: '#E2D0AB' })
  }
}
