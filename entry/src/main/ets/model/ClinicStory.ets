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
  static readonly CURRENT_VERSION: number = 4;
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
      an: emptyCaseStats()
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
        !isValidCaseStats(progress.an)) {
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
    selectedOption: number = -1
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
      an: updatedCaseId === 'an' && updatedStats ? updatedStats : copyCaseStats(current.an)
    };
  }

  static choose(current: ClinicProgress, action: string): ClinicProgress {
    if (!ClinicStory.isValid(current)) {
      return ClinicStory.initial();
    }
    if (action === 'home') {
      return ClinicStory.cloneWith(current, 'home', '', '', '');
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
    if (current.step === 'review' && current.selectedOption === -1 &&
        (action === 'select_0' || action === 'select_1' || action === 'select_2')) {
      const idx: number = action === 'select_0' ? 0 : (action === 'select_1' ? 1 : 2);
      return ClinicStory.cloneWith(
        current, 'review', current.caseId, current.path, '', undefined, undefined, idx
      );
    }
    if (current.step === 'review' && (action === 'correct' || action === 'incorrect')) {
      const prev: CaseStats = ClinicStory.getStats(current, current.caseId);
      const nextAttempts: number = prev.attempts < 9999 ? prev.attempts + 1 : 9999;
      const nextStats: CaseStats = {
        verifyDone: prev.verifyDone || (action === 'correct' && current.path === 'verify'),
        visualDone: prev.visualDone || (action === 'correct' && current.path === 'visual'),
        attempts: nextAttempts
      };
      const outcome: ClinicOutcome = action === 'incorrect'
        ? 'retry'
        : (current.path === 'visual' ? 'understood' : 'checked');
      return ClinicStory.cloneWith(
        current, 'result', current.caseId, current.path, outcome, current.caseId, nextStats
      );
    }
    if (current.step === 'result' && action === 'restart') {
      return ClinicStory.cloneWith(current, 'choose', current.caseId, '', '');
    }
    return current;
  }
}
