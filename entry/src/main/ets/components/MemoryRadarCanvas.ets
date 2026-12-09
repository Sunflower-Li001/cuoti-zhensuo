import { MemoryEvaluation, MemoryModel, MemoryState } from '../model/MemoryModel';

@Component
export struct MemoryRadarCanvas {
  @Prop @Watch('onStateChanged') memory: MemoryState = MemoryModel.initialState();
  @Prop @Watch('onStateChanged') refreshTick: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasReady: boolean = false;

  private onStateChanged(): void {
    this.redraw();
  }

  private barColor(ev: MemoryEvaluation): string {
    if (ev.correctCount + ev.wrongCount === 0) {
      return '#C7BDA7';
    }
    if (ev.retentionPercent >= 75) {
      return '#176665';
    }
    if (ev.retentionPercent >= 45) {
      return '#C98A2B';
    }
    return '#B6563F';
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

    const evals: MemoryEvaluation[] = MemoryModel.evaluateAll(this.memory, Date.now());
    const ranked: MemoryEvaluation[] = MemoryModel.rankWeakPoints(this.memory, Date.now());
    const topWeakId: string = ranked[0].caseId;

    this.ctx.clearRect(0, 0, w, h);
    this.ctx.fillStyle = '#FFFDF7';
    this.ctx.fillRect(0, 0, w, h);

    const padLeft: number = 28;
    const padRight: number = 16;
    const topY: number = 24;
    const bottomY: number = h - 38;
    const chartH: number = bottomY - topY;
    const chartW: number = w - padLeft - padRight;

    // Horizontal reference grid lines (0%, 50%, 75%, 100%)
    const levels: number[] = [0, 50, 75, 100];
    this.ctx.font = '10vp sans-serif';
    this.ctx.textAlign = 'right';
    for (let i = 0; i < levels.length; i += 1) {
      const pct: number = levels[i];
      const ly: number = bottomY - (pct / 100) * chartH;
      this.ctx.strokeStyle = pct === 75 ? '#D8ECE3' : '#EFE6D1';
      this.ctx.lineWidth = pct === 75 ? 1.5 : 1;
      this.ctx.beginPath();
      this.ctx.moveTo(padLeft, ly);
      this.ctx.lineTo(w - padRight, ly);
      this.ctx.stroke();

      this.ctx.fillStyle = pct === 75 ? '#176665' : '#8B744C';
      this.ctx.fillText(`${pct}%`, padLeft - 4, ly + 3);
    }

    // 4 bars for the 4 error archetypes
    const slotW: number = chartW / 4;
    const barW: number = Math.min(34, slotW * 0.48);

    for (let i = 0; i < evals.length; i += 1) {
      const ev: MemoryEvaluation = evals[i];
      const cx: number = padLeft + slotW * (i + 0.5);
      const valPct: number = ev.correctCount + ev.wrongCount === 0 ? 8 : ev.retentionPercent;
      const barH: number = Math.max(8, (valPct / 100) * chartH);
      const bx: number = cx - barW / 2;
      const by: number = bottomY - barH;

      this.ctx.fillStyle = this.barColor(ev);
      this.ctx.fillRect(bx, by, barW, barH);

      // Highlight #1 priority weak point with coral frame
      if (ev.caseId === topWeakId) {
        this.ctx.strokeStyle = '#B6563F';
        this.ctx.lineWidth = 2;
        this.ctx.strokeRect(bx - 2, by - 2, barW + 4, barH + 4);
      }

      // Top retention percentage
      this.ctx.fillStyle = '#173F41';
      this.ctx.font = 'bold 11vp sans-serif';
      this.ctx.textAlign = 'center';
      const topLabel: string = (ev.correctCount + ev.wrongCount === 0)
        ? '未练'
        : `${ev.retentionPercent}%`;
      this.ctx.fillText(topLabel, cx, by - 6);

      // Bottom archetype label + wrong count
      this.ctx.fillStyle = ev.caseId === topWeakId ? '#B6563F' : '#173F41';
      this.ctx.font = 'bold 11vp sans-serif';
      this.ctx.fillText(ev.shortName, cx, bottomY + 15);

      this.ctx.fillStyle = '#6E5C3E';
      this.ctx.font = '10vp sans-serif';
      this.ctx.fillText(`错${ev.wrongCount} · S=${ev.stability}h`, cx, bottomY + 30);
    }
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Text('遗忘曲线记忆保持率')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#173F41')
        Blank()
        Text(this.memory.simulatedOffsetHours > 0
          ? `已模拟推移 +${this.memory.simulatedOffsetHours}h`
          : '实时状态 · R(t)=e^(-t/S)')
          .fontSize(11)
          .fontColor('#176665')
      }
      .width('100%')

      Canvas(this.ctx)
        .width('100%')
        .height(172)
        .borderRadius(12)
        .border({ width: 1.5, color: '#E2D0AB' })
        .onReady(() => {
          this.canvasReady = true;
          this.redraw();
        })
    }
    .width('100%')
  }
}
