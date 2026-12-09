import { CaseId, ReviewOption } from './ClinicCases';

export interface MemoryNode {
  stability: number;
  difficulty: number;
  streak: number;
  correctCount: number;
  wrongCount: number;
  lastReviewMs: number;
}

export interface MemoryState {
  lin: MemoryNode;
  zhou: MemoryNode;
  chen: MemoryNode;
  an: MemoryNode;
  simulatedOffsetHours: number;
}

export interface MemoryEvaluation {
  caseId: CaseId;
  shortName: string;
  retention: number;
  retentionPercent: number;
  errorRate: number;
  urgency: number;
  levelLabel: string;
  nextReviewHours: number;
  wrongCount: number;
  correctCount: number;
  stability: number;
}

export interface DrillQuestion {
  caseId: CaseId;
  seed: number;
  topic: string;
  prompt: string;
  options: ReviewOption[];
}

export class MemoryModel {
  static readonly MS_PER_HOUR: number = 3600000;
  static readonly MAX_OFFSET_HOURS: number = 720;

  static emptyNode(): MemoryNode {
    return {
      stability: 12,
      difficulty: 1.5,
      streak: 0,
      correctCount: 0,
      wrongCount: 0,
      lastReviewMs: 0
    };
  }

  static copyNode(src: MemoryNode): MemoryNode {
    return {
      stability: src.stability,
      difficulty: src.difficulty,
      streak: src.streak,
      correctCount: src.correctCount,
      wrongCount: src.wrongCount,
      lastReviewMs: src.lastReviewMs
    };
  }

  static initialState(): MemoryState {
    return {
      lin: MemoryModel.emptyNode(),
      zhou: MemoryModel.emptyNode(),
      chen: MemoryModel.emptyNode(),
      an: MemoryModel.emptyNode(),
      simulatedOffsetHours: 0
    };
  }

  static copyState(src: MemoryState): MemoryState {
    return {
      lin: MemoryModel.copyNode(src.lin),
      zhou: MemoryModel.copyNode(src.zhou),
      chen: MemoryModel.copyNode(src.chen),
      an: MemoryModel.copyNode(src.an),
      simulatedOffsetHours: src.simulatedOffsetHours
    };
  }

  static isValidNode(node: MemoryNode): boolean {
    return node !== null &&
      typeof node === 'object' &&
      !Array.isArray(node) &&
      typeof node.stability === 'number' && Number.isFinite(node.stability) &&
      node.stability >= 4 && node.stability <= 1000 &&
      typeof node.difficulty === 'number' && Number.isFinite(node.difficulty) &&
      node.difficulty >= 1.0 && node.difficulty <= 3.5 &&
      typeof node.streak === 'number' && Number.isInteger(node.streak) &&
      node.streak >= 0 && node.streak <= 9999 &&
      typeof node.correctCount === 'number' && Number.isInteger(node.correctCount) &&
      node.correctCount >= 0 && node.correctCount <= 9999 &&
      typeof node.wrongCount === 'number' && Number.isInteger(node.wrongCount) &&
      node.wrongCount >= 0 && node.wrongCount <= 9999 &&
      typeof node.lastReviewMs === 'number' && Number.isFinite(node.lastReviewMs) &&
      node.lastReviewMs >= 0;
  }

  static isValidState(state: MemoryState): boolean {
    return state !== null &&
      typeof state === 'object' &&
      !Array.isArray(state) &&
      typeof state.simulatedOffsetHours === 'number' &&
      Number.isFinite(state.simulatedOffsetHours) &&
      state.simulatedOffsetHours >= 0 &&
      state.simulatedOffsetHours <= MemoryModel.MAX_OFFSET_HOURS &&
      MemoryModel.isValidNode(state.lin) &&
      MemoryModel.isValidNode(state.zhou) &&
      MemoryModel.isValidNode(state.chen) &&
      MemoryModel.isValidNode(state.an);
  }

  static getNode(state: MemoryState, id: string): MemoryNode {
    if (id === 'lin') { return state.lin; }
    if (id === 'zhou') { return state.zhou; }
    if (id === 'chen') { return state.chen; }
    if (id === 'an') { return state.an; }
    return MemoryModel.emptyNode();
  }

  static withNode(state: MemoryState, id: string, node: MemoryNode): MemoryState {
    return {
      lin: id === 'lin' ? node : MemoryModel.copyNode(state.lin),
      zhou: id === 'zhou' ? node : MemoryModel.copyNode(state.zhou),
      chen: id === 'chen' ? node : MemoryModel.copyNode(state.chen),
      an: id === 'an' ? node : MemoryModel.copyNode(state.an),
      simulatedOffsetHours: state.simulatedOffsetHours
    };
  }

  static recordReview(node: MemoryNode, isCorrect: boolean, nowMs: number): MemoryNode {
    const safeNow: number = nowMs >= 0 ? nowMs : 0;
    if (isCorrect) {
      const nextStreak: number = node.streak < 9999 ? node.streak + 1 : 9999;
      const nextCorrect: number = node.correctCount < 9999 ? node.correctCount + 1 : 9999;
      const nextDiff: number = Math.max(1.0, Math.round((node.difficulty - 0.15) * 100) / 100);
      let nextStability: number = 24;
      if (node.correctCount > 0) {
        const factor: number = (1.6 + 0.25 * Math.min(nextStreak, 4)) / (0.85 + 0.15 * nextDiff);
        nextStability = Math.min(720, Math.max(12, Math.round(node.stability * factor)));
      }
      return {
        stability: nextStability,
        difficulty: nextDiff,
        streak: nextStreak,
        correctCount: nextCorrect,
        wrongCount: node.wrongCount,
        lastReviewMs: safeNow
      };
    }

    const nextWrong: number = node.wrongCount < 9999 ? node.wrongCount + 1 : 9999;
    const nextDiff: number = Math.min(3.0, Math.round((node.difficulty + 0.35) * 100) / 100);
    const nextStability: number = Math.max(6, Math.round(node.stability * 0.45));
    return {
      stability: nextStability,
      difficulty: nextDiff,
      streak: 0,
      correctCount: node.correctCount,
      wrongCount: nextWrong,
      lastReviewMs: safeNow
    };
  }

  static computeRetention(node: MemoryNode, nowMs: number, offsetHours: number = 0): number {
    const total: number = node.correctCount + node.wrongCount;
    if (total === 0) {
      return 0;
    }
    if (node.correctCount === 0) {
      return 0.12;
    }
    const baseElapsed: number = node.lastReviewMs > 0
      ? Math.max(0, (nowMs - node.lastReviewMs) / MemoryModel.MS_PER_HOUR)
      : 0;
    const elapsedHours: number = baseElapsed + Math.max(0, offsetHours);
    const raw: number = Math.exp(-elapsedHours / Math.max(4, node.stability));
    const penalty: number = node.streak === 0 ? 0.65 : 1.0;
    return Math.max(0.05, Math.min(1.0, raw * penalty));
  }

  static shortNameOf(id: CaseId): string {
    if (id === 'lin') { return '分配律'; }
    if (id === 'zhou') { return '去括号'; }
    if (id === 'chen') { return '移项变号'; }
    return '去分母';
  }

  static evaluateNode(state: MemoryState, id: CaseId, nowMs: number): MemoryEvaluation {
    const node: MemoryNode = MemoryModel.getNode(state, id);
    const total: number = node.correctCount + node.wrongCount;
    const retention: number = MemoryModel.computeRetention(node, nowMs, state.simulatedOffsetHours);
    const retentionPercent: number = Math.round(retention * 100);
    const errorRate: number = total > 0 ? node.wrongCount / total : 0;

    // Urgency: practiced weak/decayed points get highest priority; unpracticed gets medium-high
    let urgency: number = 0.55;
    if (total > 0) {
      urgency = (1 - retention) * 0.55 + errorRate * 0.35 + (node.streak === 0 ? 0.15 : 0);
    }
    urgency = Math.max(0, Math.min(1, Math.round(urgency * 1000) / 1000));

    let levelLabel: string = '待建档';
    if (total > 0) {
      if (retentionPercent >= 75 && node.streak > 0) {
        levelLabel = '记忆稳固';
      } else if (retentionPercent >= 45) {
        levelLabel = '建议巩固';
      } else {
        levelLabel = '高危易错';
      }
    }

    // Estimate hours until retention drops to 70% threshold: t = -S * ln(0.7) ≈ 0.356 * S
    const nextReviewHours: number = total === 0
      ? 0
      : Math.max(1, Math.round(node.stability * 0.356));

    return {
      caseId: id,
      shortName: MemoryModel.shortNameOf(id),
      retention: retention,
      retentionPercent: retentionPercent,
      errorRate: errorRate,
      urgency: urgency,
      levelLabel: levelLabel,
      nextReviewHours: nextReviewHours,
      wrongCount: node.wrongCount,
      correctCount: node.correctCount,
      stability: node.stability
    };
  }

  static evaluateAll(state: MemoryState, nowMs: number): MemoryEvaluation[] {
    return [
      MemoryModel.evaluateNode(state, 'lin', nowMs),
      MemoryModel.evaluateNode(state, 'zhou', nowMs),
      MemoryModel.evaluateNode(state, 'chen', nowMs),
      MemoryModel.evaluateNode(state, 'an', nowMs)
    ];
  }

  static rankWeakPoints(state: MemoryState, nowMs: number): MemoryEvaluation[] {
    const list: MemoryEvaluation[] = MemoryModel.evaluateAll(state, nowMs);
    list.sort((a: MemoryEvaluation, b: MemoryEvaluation) => b.urgency - a.urgency);
    return list;
  }

  static generateDrill(caseId: CaseId, seed: number): DrillQuestion {
    const s: number = Math.abs(Math.floor(seed));
    let topic: string = '';
    let prompt: string = '';
    let rawOptions: ReviewOption[] = [];

    if (caseId === 'lin') {
      const a: number = 2 + (s % 5);      // 2..6
      const b: number = 2 + ((s * 3) % 6); // 2..7
      const ab: number = a * b;
      topic = '乘法分配律 · 靶向变式';
      prompt = `展开 ${a}(y + ${b})，正确结果是？`;
      rawOptions = [
        {
          label: `${a}y + ${ab}`,
          isCorrect: true,
          feedback: `答对了！${a} 分别乘 y 和 ${b}，得到 ${a}y + ${ab}，没有漏乘常数项。`
        },
        {
          label: `${a}y + ${b}`,
          isCorrect: false,
          feedback: `漏乘常数项了！只把 ${a} 乘给了 y，忘了把 ${b} 也乘以 ${a}（应为 ${ab}）。`
        },
        {
          label: `${a}y + ${a + b}`,
          isCorrect: false,
          feedback: `这里把乘法当加法算了：${a} × ${b} = ${ab}，而不是 ${a} + ${b} = ${a + b}。`
        }
      ];
    } else if (caseId === 'zhou') {
      const a: number = 9 + (s % 6);       // 9..14
      const b: number = 2 + ((s * 5) % 5); // 2..6
      topic = '去括号变号 · 靶向变式';
      prompt = `化简 ${a} - (y - ${b})，去括号后应为？`;
      rawOptions = [
        {
          label: `${a} - y + ${b}`,
          isCorrect: true,
          feedback: `答对了！括号前是减号，里面的 -${b} 翻转成 +${b}，结果是 ${a} - y + ${b}。`
        },
        {
          label: `${a} - y - ${b}`,
          isCorrect: false,
          feedback: `漏变号了！只变了 y 的符号，括号里的 -${b} 也要翻转成 +${b}。`
        },
        {
          label: `${a} + y - ${b}`,
          isCorrect: false,
          feedback: `符号全反了！括号前是减号，去括号后 y 变 -y，-${b} 变 +${b}。`
        }
      ];
    } else if (caseId === 'chen') {
      const a: number = 3 + (s % 4);       // 3..6
      const b: number = 2 + ((s * 3) % 6); // 2..7
      const c: number = 4 + ((s * 7) % 6); // 4..9
      topic = '移项变号 · 靶向变式';
      prompt = `把 ${a}y - ${b} = y + ${c} 移项合并，哪一步正确？`;
      rawOptions = [
        {
          label: `${a}y - y = ${c} + ${b}`,
          isCorrect: true,
          feedback: `答对了！右边的 +y 移到左边变 -y，左边的 -${b} 移到右边变 +${b}。`
        },
        {
          label: `${a}y + y = ${c} - ${b}`,
          isCorrect: false,
          feedback: `两项跨过等号都没变号！移项必须“过桥变号”：+y 变 -y，-${b} 变 +${b}。`
        },
        {
          label: `${a}y - y = ${c} - ${b}`,
          isCorrect: false,
          feedback: `只变了一半！+y 移过去变了号，但左边的 -${b} 移到右边也要变成 +${b}。`
        }
      ];
    } else {
      const denom: number = 2 + (s % 3);   // 2..4
      const a: number = 1 + ((s * 3) % 4); // 1..4
      const c: number = 1 + ((s * 5) % 3); // 1..3
      const d: number = c + 2;             // 3..5
      const cMul: number = c * denom;
      const dMul: number = d * denom;
      topic = '去分母全项乘 · 靶向变式';
      prompt = `给 (y - ${a}) / ${denom} + ${c} = ${d} 两边同乘 ${denom} 去分母，应得？`;
      rawOptions = [
        {
          label: `y - ${a} + ${cMul} = ${dMul}`,
          isCorrect: true,
          feedback: `答对了！每一项都乘了 ${denom}，整数项 +${c} 变成 +${cMul}，右边变成 ${dMul}。`
        },
        {
          label: `y - ${a} + ${c} = ${dMul}`,
          isCorrect: false,
          feedback: `漏乘整数项了！+${c} 也要乘以 ${denom} 变成 +${cMul}。`
        },
        {
          label: `y - ${a} + ${cMul} = ${d}`,
          isCorrect: false,
          feedback: `右边常数项忘了乘 ${denom}！等号两边每一项都要同乘 ${denom}（${d} × ${denom} = ${dMul}）。`
        }
      ];
    }

    // Rotate option order deterministically by seed so correct answer position varies
    const shift: number = s % 3;
    const rotated: ReviewOption[] = [
      rawOptions[shift],
      rawOptions[(shift + 1) % 3],
      rawOptions[(shift + 2) % 3]
    ];

    return {
      caseId: caseId,
      seed: s,
      topic: topic,
      prompt: prompt,
      options: rotated
    };
  }
}
