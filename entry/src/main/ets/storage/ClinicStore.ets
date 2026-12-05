import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { ClinicProgress, ClinicStory } from '../model/ClinicStory';

export class ClinicStore {
  private static store(context: common.UIAbilityContext): preferences.Preferences {
    const options: preferences.Options = { name: 'clinic_progress' };
    return preferences.getPreferencesSync(context, options);
  }

  static load(context: common.UIAbilityContext): ClinicProgress {
    try {
      const raw: preferences.ValueType = ClinicStore.store(context).getSync('current', '');
      if (typeof raw !== 'string') { return ClinicStory.initial(); }
      return ClinicStory.restore(raw as string);
    } catch (_error) {
      return ClinicStory.initial();
    }
  }

  static async save(context: common.UIAbilityContext, progress: ClinicProgress): Promise<boolean> {
    if (!ClinicStory.isValid(progress)) { return false; }
    try {
      const store: preferences.Preferences = ClinicStore.store(context);
      store.putSync('current', JSON.stringify(progress));
      await store.flush();
      return true;
    } catch (_error) {
      return false;
    }
  }
}
