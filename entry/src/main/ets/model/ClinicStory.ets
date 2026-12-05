export interface ClinicProgress {
  version: number;
  step: string;
  caseId: string;
  path: string;
  outcome: string;
  completedLin: boolean;
  completedZhou: boolean;
}

export class ClinicStory {
  static initial(): ClinicProgress {
    return {
      version: 2, step: 'home', caseId: '', path: '', outcome: '',
      completedLin: false, completedZhou: false
    };
  }

  static isValid(progress: ClinicProgress): boolean {
    if (progress === null || typeof progress !== 'object' || progress.version !== 2 ||
        typeof progress.completedLin !== 'boolean' || typeof progress.completedZhou !== 'boolean' ||
        !['home', 'case', 'choose', 'guide', 'review', 'result'].includes(progress.step) ||
        !['', 'lin', 'zhou'].includes(progress.caseId) ||
        !['', 'verify', 'visual'].includes(progress.path) ||
        !['', 'understood', 'checked', 'retry'].includes(progress.outcome)) {
      return false;
    }
    if (progress.step === 'home') {
      return progress.caseId === '' && progress.path === '' && progress.outcome === '';
    }
    if (progress.caseId === '') { return false; }
    if (progress.step === 'case' || progress.step === 'choose') {
      return progress.path === '' && progress.outcome === '';
    }
    if (progress.path === '') { return false; }
    if (progress.step === 'guide' || progress.step === 'review') {
      return progress.outcome === '';
    }
    return progress.outcome !== '';
  }

  static restore(raw: string): ClinicProgress {
    if (raw.length > 2048) { return ClinicStory.initial(); }
    try {
      const progress: ClinicProgress = JSON.parse(raw) as ClinicProgress;
      return ClinicStory.isValid(progress) ? progress : ClinicStory.initial();
    } catch (_error) {
      return ClinicStory.initial();
    }
  }

  private static state(current: ClinicProgress, step: string, caseId: string,
    path: string, outcome: string): ClinicProgress {
    return {
      version: 2, step: step, caseId: caseId, path: path, outcome: outcome,
      completedLin: current.completedLin, completedZhou: current.completedZhou
    };
  }

  static choose(current: ClinicProgress, action: string): ClinicProgress {
    if (!ClinicStory.isValid(current)) { return ClinicStory.initial(); }
    if (action === 'home') {
      return {
        version: 2, step: 'home', caseId: '', path: '', outcome: '',
        completedLin: current.completedLin, completedZhou: current.completedZhou
      };
    }
    if (current.step === 'home' && (action === 'start_lin' || action === 'start_zhou')) {
      return ClinicStory.state(current, 'case', action === 'start_lin' ? 'lin' : 'zhou', '', '');
    }
    if (current.step === 'result' && action === 'restart') {
      return ClinicStory.state(current, 'case', current.caseId, '', '');
    }
    if (current.step === 'case' && action === 'inspect') {
      return ClinicStory.state(current, 'choose', current.caseId, '', '');
    }
    if (current.step === 'choose' && (action === 'verify' || action === 'visual')) {
      return ClinicStory.state(current, 'guide', current.caseId, action, '');
    }
    if (current.step === 'guide' && action === 'continue') {
      return ClinicStory.state(current, 'review', current.caseId, current.path, '');
    }
    if (current.step === 'review' && (action === 'correct' || action === 'incorrect')) {
      const outcome: string = action === 'incorrect' ? 'retry' :
        current.path === 'visual' ? 'understood' : 'checked';
      return {
        version: 2, step: 'result', caseId: current.caseId, path: current.path, outcome: outcome,
        completedLin: current.completedLin || (current.caseId === 'lin' && action === 'correct'),
        completedZhou: current.completedZhou || (current.caseId === 'zhou' && action === 'correct')
      };
    }
    return current;
  }
}
