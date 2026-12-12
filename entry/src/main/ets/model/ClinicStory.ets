import { ClinicCase, getCaseById } from './ClinicCases';
import { MemoryModel, MemoryNode, MemoryState } from './MemoryModel';

export type ClinicStep = 'home' | 'spot' | 'choose' | 'guide' | 'review' | 'result';
export type ActiveCaseId = '' | 'lin' | 'zhou' | 'chen' | 'an';
export type ActiveGuidePath = '' | 'verify' | 'visual';
export type ClinicOutcome = '' | 'understood' | 'checked' | 'retry';

export interface CaseStats {
  verifyDone: boolean;
  visualDone: boolean;
  attempts: number;
}

export interface ClinicProgress {
  version: number;
  step: ClinicStep;
  caseId: ActiveCaseId;
  path: ActiveGuidePath;
  outcome: ClinicOutcome;
  selectedOption: number;
  lin: CaseStats;
  zhou: CaseStats;
  chen: CaseStats;
  an: CaseStats;
  memory: MemoryState;
}

function emptyCaseStats(): CaseStats {
  return { verifyDone: false, visualDone: false, attempts: 0 };
}

function copyCaseStats(src: CaseStats): CaseStats {
  return {
    verifyDone: src.verifyDone,
    visualDone: src.visualDone,
    attempts: src.attempts
  };
}

function isValidCaseStats(stats: CaseStats): boolean {
  return stats !== null &&
    typeof stats === 'object' &&
    typeof stats.verifyDone === 'boolean' &&
    typeof stats.visualDone === 'boolean' &&
    typeof stats.attempts === 'number' &&
    Number.isInteger(stats.attempts) &&
    stats.attempts >= 0 &&
    stats.attempts <= 9999;
}

export class ClinicStory {
  static readonly CURRENT_VERSION: number = 6;
  static readonly MAX_RAW_LENGTH: number = 4096;

  static initial(): ClinicProgress {
    return {
      version: ClinicStory.CURRENT_VERSION,
      step: 'home',
      caseId: '',
      path: '',
      outcome: '',
      selectedOption: -1,
      lin: emptyCaseStats(),
      zhou: emptyCaseStats(),
      chen: emptyCaseStats(),
      an: emptyCaseStats(),
      memory: MemoryModel.initialState()
    };
  }

  static getStats(progress: ClinicProgress, id: string): CaseStats {
    if (id === 'lin') { return progress.lin; }
    if (id === 'zhou') { return progress.zhou; }
    if (id === 'chen') { return progress.chen; }
    if (id === 'an') { return progress.an; }
    return emptyCaseStats();
  }

  static isCaseMastered(progress: ClinicProgress, id: string): boolean {
    const stats: CaseStats = ClinicStory.getStats(progress, id);
    return stats.verifyDone || stats.visualDone;
  }

  static isCaseFullyExplored(progress: ClinicProgress, id: string): boolean {
    const stats: CaseStats = ClinicStory.getStats(progress, id);
    return stats.verifyDone && stats.visualDone;
  }

  static masteredCount(progress: ClinicProgress): number {
    let count: number = 0;
    if (ClinicStory.isCaseMastered(progress, 'lin')) { count += 1; }
    if (ClinicStory.isCaseMastered(progress, 'zhou')) { count += 1; }
    if (ClinicStory.isCaseMastered(progress, 'chen')) { count += 1; }
    if (ClinicStory.isCaseMastered(progress, 'an')) { count += 1; }
    return count;
  }

  static exploredMethodCount(progress: ClinicProgress): number {
    const ids: string[] = ['lin', 'zhou', 'chen', 'an'];
    let count: number = 0;
    for (let i = 0; i < ids.length; i += 1) {
      const stats: CaseStats = ClinicStory.getStats(progress, ids[i]);
      if (stats.verifyDone) { count += 1; }
      if (stats.visualDone) { count += 1; }
    }
    return count;
  }

  static totalAttempts(progress: ClinicProgress): number {
    return progress.lin.attempts + progress.zhou.attempts +
      progress.chen.attempts + progress.an.attempts;
  }

  static isValid(progress: ClinicProgress): boolean {
    if (progress === null || typeof progress !== 'object' || Array.isArray(progress) ||
        progress.version !== ClinicStory.CURRENT_VERSION ||
        !['home', 'spot', 'choose', 'guide', 'review', 'result'].includes(progress.step) ||
        !['', 'lin', 'zhou', 'chen', 'an'].includes(progress.caseId) ||
        !['', 'verify', 'visual'].includes(progress.path) ||
        !['', 'understood', 'checked', 'retry'].includes(progress.outcome) ||
        typeof progress.selectedOption !== 'number' ||
        !Number.isInteger(progress.selectedOption) ||
        progress.selectedOption < -1 ||
        progress.selectedOption > 2 ||
        !isValidCaseStats(progress.lin) ||
        !isValidCaseStats(progress.zhou) ||
        !isValidCaseStats(progress.chen) ||
        !isValidCaseStats(progress.an) ||
        !MemoryModel.isValidState(progress.memory)) {
      return false;
    }
    if (progress.step !== 'review' && progress.selectedOption !== -1) {
      return false;
    }
    if (progress.step === 'home') {
      return progress.caseId === '' && progress.path === '' && progress.outcome === '';
    }
    if (progress.caseId === '') { return false; }
    if (progress.step === 'spot' || progress.step === 'choose') {
      return progress.path === '' && progress.outcome === '';
    }
    if (progress.path === '') { return false; }
    if (progress.step === 'guide' || progress.step === 'review') {
      return progress.outcome === '';
    }
    return progress.outcome !== '';
  }

  static restore(raw: string): ClinicProgress {
    if (typeof raw !== 'string' || raw.length === 0 || raw.length > ClinicStory.MAX_RAW_LENGTH) {
      return ClinicStory.initial();
    }
    try {
      const progress: ClinicProgress = JSON.parse(raw) as ClinicProgress;
      // v5 counted a locked answer only when the summary opened. Regrade
      // that pending selection once, preserving all previous attempts.
      if (progress !== null && progress.version === 5) {
        progress.version = ClinicStory.CURRENT_VERSION;
        if (!ClinicStory.isValid(progress)) { return ClinicStory.initial(); }
        if (progress.step === 'review' && progress.selectedOption >= 0) {
          const index: number = progress.selectedOption;
          progress.selectedOption = -1;
          return ClinicStory.choose(progress, 'select_' + index.toString());
        }
        return progress;
      }
      return ClinicStory.isValid(progress) ? progress : ClinicStory.initial();
    } catch (_error) {
      return ClinicStory.initial();
    }
  }

  private static cloneWith(
    current: ClinicProgress,
    step: ClinicStep,
    caseId: ActiveCaseId,
    path: ActiveGuidePath,
    outcome: ClinicOutcome,
    updatedCaseId?: ActiveCaseId,
    updatedStats?: CaseStats,
    selectedOption: number = -1,
    updatedMemory?: MemoryState
  ): ClinicProgress {
    return {
      version: ClinicStory.CURRENT_VERSION,
      step: step,
      caseId: caseId,
      path: path,
      outcome: outcome,
      selectedOption: selectedOption,
      lin: updatedCaseId === 'lin' && updatedStats ? updatedStats : copyCaseStats(current.lin),
      zhou: updatedCaseId === 'zhou' && updatedStats ? updatedStats : copyCaseStats(current.zhou),
      chen: updatedCaseId === 'chen' && updatedStats ? updatedStats : copyCaseStats(current.chen),
      an: updatedCaseId === 'an' && updatedStats ? updatedStats : copyCaseStats(current.an),
      memory: updatedMemory ? updatedMemory : MemoryModel.copyState(current.memory)
    };
  }

  static choose(current: ClinicProgress, action: string, nowMs: number = Date.now()): ClinicProgress {
    if (!ClinicStory.isValid(current)) {
      return ClinicStory.initial();
    }
    if (action === 'home') {
      return ClinicStory.cloneWith(current, 'home', '', '', '');
    }
    if (action === 'back') {
      if (current.step === 'spot') {
        return ClinicStory.cloneWith(current, 'home', '', '', '');
      }
      if (current.step === 'choose') {
        return ClinicStory.cloneWith(current, 'spot', current.caseId, '', '');
      }
      if (current.step === 'guide') {
        return ClinicStory.cloneWith(current, 'choose', current.caseId, '', '');
      }
      if (current.step === 'review' && current.selectedOption === -1) {
        return ClinicStory.cloneWith(current, 'guide', current.caseId, current.path, '');
      }
      if (current.step === 'result') {
        return ClinicStory.cloneWith(current, 'choose', current.caseId, '', '');
      }
      return current;
    }
    if (action === 'reset_all' && current.step === 'home') {
      return ClinicStory.initial();
    }
    if (current.step === 'home') {
      if (action === 'start_lin') { return ClinicStory.cloneWith(current, 'spot', 'lin', '', ''); }
      if (action === 'start_zhou') { return ClinicStory.cloneWith(current, 'spot', 'zhou', '', ''); }
      if (action === 'start_chen') { return ClinicStory.cloneWith(current, 'spot', 'chen', '', ''); }
      if (action === 'start_an') { return ClinicStory.cloneWith(current, 'spot', 'an', '', ''); }
    }
    if (current.step === 'spot' && action === 'spot_found') {
      return ClinicStory.cloneWith(current, 'choose', current.caseId, '', '');
    }
    if (current.step === 'choose' && (action === 'verify' || action === 'visual')) {
      return ClinicStory.cloneWith(current, 'guide', current.caseId, action, '');
    }
    if (current.step === 'guide' && action === 'continue') {
      return ClinicStory.cloneWith(current, 'review', current.caseId, current.path, '');
    }
    if (current.step === 'review') {
      const item: ClinicCase | undefined = getCaseById(current.caseId);
      if (!item) { return current; }
      if (current.selectedOption >= 0) {
        if (action !== 'summary') { return current; }
        const correct: boolean = item.reviewOptions[current.selectedOption].isCorrect;
        const outcome: ClinicOutcome = !correct ? 'retry'
          : (current.path === 'visual' ? 'understood' : 'checked');
        return ClinicStory.cloneWith(current, 'result', current.caseId, current.path, outcome);
      }
      if (action !== 'select_0' && action !== 'select_1' && action !== 'select_2') {
        return current;
      }
      const idx: number = action === 'select_0' ? 0 : (action === 'select_1' ? 1 : 2);
      const correct: boolean = item.reviewOptions[idx].isCorrect;
      const prev: CaseStats = ClinicStory.getStats(current, current.caseId);
      const nextStats: CaseStats = {
        verifyDone: prev.verifyDone || (correct && current.path === 'verify'),
        visualDone: prev.visualDone || (correct && current.path === 'visual'),
        attempts: Math.min(9999, prev.attempts + 1)
      };
      const prevNode: MemoryNode = MemoryModel.getNode(current.memory, current.caseId);
      const nextNode: MemoryNode = MemoryModel.recordReview(prevNode, correct, nowMs);
      const nextMemory: MemoryState = MemoryModel.withNode(current.memory, current.caseId, nextNode);
      return ClinicStory.cloneWith(
        current, 'review', current.caseId, current.path, '', current.caseId, nextStats, idx, nextMemory
      );
    }
    if (current.step === 'result' && action === 'restart') {
      return ClinicStory.cloneWith(current, 'choose', current.caseId, '', '');
    }
    return current;
  }

  static recordDrill(
    current: ClinicProgress,
    caseId: ActiveCaseId,
    isCorrect: boolean,
    nowMs: number = Date.now()
  ): ClinicProgress {
    if (!ClinicStory.isValid(current) || caseId === '') {
      return ClinicStory.isValid(current) ? current : ClinicStory.initial();
    }
    const prev: CaseStats = ClinicStory.getStats(current, caseId);
    const nextStats: CaseStats = {
      verifyDone: prev.verifyDone,
      visualDone: prev.visualDone,
      attempts: prev.attempts < 9999 ? prev.attempts + 1 : 9999
    };
    const prevNode: MemoryNode = MemoryModel.getNode(current.memory, caseId);
    const nextNode: MemoryNode = MemoryModel.recordReview(prevNode, isCorrect, nowMs);
    const nextMemory: MemoryState = MemoryModel.withNode(current.memory, caseId, nextNode);
    return ClinicStory.cloneWith(
      current, current.step, current.caseId, current.path, current.outcome,
      caseId, nextStats, current.selectedOption, nextMemory
    );
  }

  static setSimulatedOffset(current: ClinicProgress, offsetHours: number): ClinicProgress {
    if (!ClinicStory.isValid(current)) {
      return ClinicStory.initial();
    }
    const clamped: number = Math.max(0, Math.min(MemoryModel.MAX_OFFSET_HOURS, Math.round(offsetHours)));
    const nextMemory: MemoryState = MemoryModel.copyState(current.memory);
    nextMemory.simulatedOffsetHours = clamped;
    return ClinicStory.cloneWith(
      current, current.step, current.caseId, current.path, current.outcome,
      undefined, undefined, current.selectedOption, nextMemory
    );
  }
}
