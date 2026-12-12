export type LabVisualType = 'area' | 'numberline' | 'balance';

export interface MathLabRange {
  min: number;
  max: number;
  defaultValue: number;
  supportsFixToggle: boolean;
}

export interface MathLabSnapshot {
  caseId: string;
  visualType: LabVisualType;
  title: string;
  xValue: number;
  showFixed: boolean;
  correctExpr: string;
  wrongExpr: string;
  correctValue: number;
  wrongValue: number;
  diffValue: number;
  leftPanLabel: string;
  rightPanLabel: string;
  leftBalance: number;
  rightBalance: number;
  isBalanced: boolean;
  insight: string;
}

export class MathLabEngine {
  static getRange(caseId: string): MathLabRange {
    if (caseId === 'lin') {
      return { min: 1, max: 6, defaultValue: 2, supportsFixToggle: false };
    }
    if (caseId === 'zhou') {
      return { min: -2, max: 6, defaultValue: 2, supportsFixToggle: false };
    }
    if (caseId === 'chen') {
      return { min: 1, max: 8, defaultValue: 6, supportsFixToggle: true };
    }
    return { min: 1, max: 6, defaultValue: 3, supportsFixToggle: true };
  }

  static clampX(caseId: string, rawX: number): number {
    const range: MathLabRange = MathLabEngine.getRange(caseId);
    const rounded: number = Math.round(rawX);
    if (rounded < range.min) {
      return range.min;
    }
    if (rounded > range.max) {
      return range.max;
    }
    return rounded;
  }

  static evaluate(caseId: string, rawX: number, showFixed: boolean = false): MathLabSnapshot {
    const x: number = MathLabEngine.clampX(caseId, rawX);

    if (caseId === 'lin') {
      const correctVal: number = 2 * (x + 3);
      const wrongVal: number = 2 * x + 3;
      const diff: number = correctVal - wrongVal;
      return {
        caseId: 'lin',
        visualType: 'area',
        title: '动态面积拼图 · 拖动 x 看漏乘面积',
        xValue: x,
        showFixed: false,
        correctExpr: `2 × (${x} + 3) = ${correctVal}`,
        wrongExpr: `2 × ${x} + 3 = ${wrongVal}`,
        correctValue: correctVal,
        wrongValue: wrongVal,
        diffValue: diff,
        leftPanLabel: '',
        rightPanLabel: '',
        leftBalance: correctVal,
        rightBalance: wrongVal,
        isBalanced: false,
        insight: `x = ${x} 时，完整面积 ${correctVal}，小林漏掉了红色斜线块（恒差 ${diff}）`
      };
    }

    if (caseId === 'zhou') {
      const correctVal: number = 8 - (x - 2);
      const wrongVal: number = 8 - x - 2;
      const diff: number = correctVal - wrongVal;
      return {
        caseId: 'zhou',
        visualType: 'numberline',
        title: '动态数轴对比尺 · 观察恒定符号误差',
        xValue: x,
        showFixed: false,
        correctExpr: `8 - (${x} - 2) = ${correctVal}`,
        wrongExpr: `8 - ${x} - 2 = ${wrongVal}`,
        correctValue: correctVal,
        wrongValue: wrongVal,
        diffValue: diff,
        leftPanLabel: '',
        rightPanLabel: '',
        leftBalance: correctVal,
        rightBalance: wrongVal,
        isBalanced: false,
        insight: `x = ${x} 时，正确点(${correctVal})与错解点(${wrongVal})在数轴上恒差 ${diff} 格`
      };
    }

    if (caseId === 'chen') {
      const leftVal: number = showFixed ? (3 * x - x) : (3 * x + x);
      const rightVal: number = showFixed ? (7 + 5) : (7 - 5);
      const balanced: boolean = leftVal === rightVal;
      return {
        caseId: 'chen',
        visualType: 'balance',
        title: showFixed ? '方程天平 · 正确移项变号' : '方程天平 · 小陈错解演示',
        xValue: x,
        showFixed: showFixed,
        correctExpr: `3×${x} - ${x} = 7 + 5`,
        wrongExpr: `3×${x} + ${x} = 7 - 5`,
        correctValue: 2 * x,
        wrongValue: 4 * x,
        diffValue: Math.abs(leftVal - rightVal),
        leftPanLabel: showFixed ? `3x - x = ${leftVal}` : `3x + x = ${leftVal}`,
        rightPanLabel: showFixed ? `7 + 5 = ${rightVal}` : `7 - 5 = ${rightVal}`,
        leftBalance: leftVal,
        rightBalance: rightVal,
        isBalanced: balanced,
        insight: balanced
          ? `x = ${x} 时左右托盘均为 ${leftVal}，移项变号后方程天平完美平衡！`
          : (showFixed
            ? `x = ${x} 时左盘 ${leftVal} ≠ 右盘 ${rightVal}，试着把 x 拖到方程真解 6`
            : `x = ${x} 时左盘 ${leftVal}、右盘 ${rightVal}，未变号导致天平严重失衡`)
      };
    }

    const leftVal: number = showFixed ? (x + 1 + 2) : (x + 1 + 1);
    const rightVal: number = 6;
    const balanced: boolean = leftVal === rightVal;
    return {
      caseId: 'an',
      visualType: 'balance',
      title: showFixed ? '方程天平 · 全项乘 2 去分母' : '方程天平 · 小安漏乘整数项',
      xValue: x,
      showFixed: showFixed,
      correctExpr: `${x} + 1 + 2 = 6`,
      wrongExpr: `${x} + 1 + 1 = 6`,
      correctValue: x + 3,
      wrongValue: x + 2,
      diffValue: Math.abs(leftVal - rightVal),
      leftPanLabel: showFixed ? `x + 1 + 2 = ${leftVal}` : `x + 1 + 1 = ${leftVal}`,
      rightPanLabel: `3 × 2 = ${rightVal}`,
      leftBalance: leftVal,
      rightBalance: rightVal,
      isBalanced: balanced,
      insight: showFixed
        ? (balanced
          ? 'x = 3 时两边都等于 6。代回原方程，(3 + 1) ÷ 2 + 1 = 3，验算通过。'
          : `x = ${x} 时左盘 ${leftVal} ≠ 右盘 ${rightVal}，把 x 拖到 3 再比较。`)
        : (balanced
          ? 'x = 4 只让错式平衡。代回原方程，(4 + 1) ÷ 2 + 1 = 3.5 ≠ 3。试试把整数项也乘 2。'
          : `x = ${x} 时左盘 ${leftVal} ${leftVal < rightVal ? '轻于' : '重于'}右盘 ${rightVal}。小安漏乘了整数项 +1。`)
    };
  }
}
