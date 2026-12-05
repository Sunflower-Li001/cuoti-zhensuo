import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { ClinicProgress, ClinicStory } from '../model/ClinicStory';

export interface PreferencesLike {
  getSync(key: string, defValue: preferences.ValueType): preferences.ValueType;
  putSync(key: string, value: preferences.ValueType): void;
  flush(): Promise<void>;
}

export class ClinicStore {
  private static readonly STORE_NAME: string = 'clinic_progress';
  private static readonly KEY_CURRENT: string = 'current';

  private static store(context: common.UIAbilityContext): PreferencesLike {
    const options: preferences.Options = { name: ClinicStore.STORE_NAME };
    return preferences.getPreferencesSync(context, options) as PreferencesLike;
  }

  static loadFromPreferences(store: PreferencesLike): ClinicProgress {
    try {
      const raw: preferences.ValueType = store.getSync(ClinicStore.KEY_CURRENT, '');
      if (typeof raw !== 'string') {
        return ClinicStory.initial();
      }
      return ClinicStory.restore(raw as string);
    } catch (_error) {
      return ClinicStory.initial();
    }
  }

  static async saveToPreferences(store: PreferencesLike, progress: ClinicProgress): Promise<boolean> {
    if (!ClinicStory.isValid(progress)) {
      return false;
    }
    try {
      store.putSync(ClinicStore.KEY_CURRENT, JSON.stringify(progress));
      await store.flush();
      return true;
    } catch (_error) {
      return false;
    }
  }

  static load(context: common.UIAbilityContext): ClinicProgress {
    try {
      return ClinicStore.loadFromPreferences(ClinicStore.store(context));
    } catch (_error) {
      return ClinicStory.initial();
    }
  }

  static async save(context: common.UIAbilityContext, progress: ClinicProgress): Promise<boolean> {
    if (!ClinicStory.isValid(progress)) {
      return false;
    }
    try {
      return await ClinicStore.saveToPreferences(ClinicStore.store(context), progress);
    } catch (_error) {
      return false;
    }
  }
}
