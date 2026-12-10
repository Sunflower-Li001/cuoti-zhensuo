import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { ReviewOption } from '../model/ClinicCases';
import { PreferencesLike } from '../storage/ClinicStore';

export interface CloudExtraCase {
  id: string;
  studentName: string;
  topic: string;
  shortTag: string;
  problem: string;
  wrongAnswer: string;
  errorExplain: string;
  takeaway: string;
  reviewQuestion: string;
  options: ReviewOption[];
}

export interface CloudCasePack {
  version: number;
  updatedAt: string;
  cases: CloudExtraCase[];
}

export interface HttpFetchResult {
  ok: boolean;
  statusCode: number;
  body: string;
}

export interface HttpFetcher {
  get(url: string): Promise<HttpFetchResult>;
}

export interface CloudSyncOutcome {
  source: 'cloud' | 'cache' | 'none';
  pack: CloudCasePack;
  message: string;
}

class HarmonyHttpFetcher implements HttpFetcher {
  async get(url: string): Promise<HttpFetchResult> {
    const client: http.HttpRequest = http.createHttp();
    try {
      const resp: http.HttpResponse = await client.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: 6000,
        readTimeout: 6000,
        expectDataType: http.HttpDataType.STRING
      });
      const bodyStr: string = typeof resp.result === 'string' ? resp.result : '';
      return {
        ok: resp.responseCode >= 200 && resp.responseCode < 300,
        statusCode: resp.responseCode,
        body: bodyStr
      };
    } catch (_error) {
      return { ok: false, statusCode: 0, body: '' };
    } finally {
      client.destroy();
    }
  }
}

export class CloudCaseSync {
  static readonly MAX_RAW_LENGTH: number = 16384;
  static readonly CACHE_STORE_NAME: string = 'clinic_cloud_cache';
  static readonly CACHE_KEY: string = 'extra_cases_v1';
  static readonly ENDPOINTS: string[] = [
    'https://cdn.jsdelivr.net/gh/Sunflower-Li001/cuoti-zhensuo@main/cloud/extra-cases.json',
    'https://raw.githubusercontent.com/Sunflower-Li001/cuoti-zhensuo/main/cloud/extra-cases.json'
  ];

  static emptyPack(): CloudCasePack {
    return { version: 1, updatedAt: '', cases: [] };
  }

  static isValidOption(opt: ReviewOption): boolean {
    return opt !== null &&
      typeof opt === 'object' &&
      !Array.isArray(opt) &&
      typeof opt.label === 'string' && opt.label.length > 0 &&
      typeof opt.isCorrect === 'boolean' &&
      typeof opt.feedback === 'string' && opt.feedback.length > 0;
  }

  static isValidCase(item: CloudExtraCase): boolean {
    if (item === null || typeof item !== 'object' || Array.isArray(item)) {
      return false;
    }
    if (typeof item.id !== 'string' || item.id.length === 0 ||
        typeof item.studentName !== 'string' || item.studentName.length === 0 ||
        typeof item.topic !== 'string' || item.topic.length === 0 ||
        typeof item.shortTag !== 'string' ||
        typeof item.problem !== 'string' || item.problem.length === 0 ||
        typeof item.wrongAnswer !== 'string' ||
        typeof item.errorExplain !== 'string' ||
        typeof item.takeaway !== 'string' ||
        typeof item.reviewQuestion !== 'string' ||
        !Array.isArray(item.options) || item.options.length !== 3) {
      return false;
    }
    let correctCount: number = 0;
    for (let i = 0; i < item.options.length; i += 1) {
      if (!CloudCaseSync.isValidOption(item.options[i])) {
        return false;
      }
      if (item.options[i].isCorrect) {
        correctCount += 1;
      }
    }
    return correctCount === 1;
  }

  static parsePack(raw: string): CloudCasePack | null {
    if (typeof raw !== 'string' || raw.length === 0 || raw.length > CloudCaseSync.MAX_RAW_LENGTH) {
      return null;
    }
    try {
      const parsed: CloudCasePack = JSON.parse(raw) as CloudCasePack;
      if (parsed === null || typeof parsed !== 'object' || Array.isArray(parsed) ||
          parsed.version !== 1 ||
          typeof parsed.updatedAt !== 'string' ||
          !Array.isArray(parsed.cases) || parsed.cases.length === 0 || parsed.cases.length > 20) {
        return null;
      }
      for (let i = 0; i < parsed.cases.length; i += 1) {
        if (!CloudCaseSync.isValidCase(parsed.cases[i])) {
          return null;
        }
      }
      return parsed;
    } catch (_error) {
      return null;
    }
  }

  static loadCachedFromPreferences(store: PreferencesLike): CloudCasePack {
    try {
      const raw: preferences.ValueType = store.getSync(CloudCaseSync.CACHE_KEY, '');
      if (typeof raw !== 'string') {
        return CloudCaseSync.emptyPack();
      }
      const parsed: CloudCasePack | null = CloudCaseSync.parsePack(raw as string);
      return parsed !== null ? parsed : CloudCaseSync.emptyPack();
    } catch (_error) {
      return CloudCaseSync.emptyPack();
    }
  }

  static async saveCacheToPreferences(store: PreferencesLike, pack: CloudCasePack): Promise<boolean> {
    try {
      store.putSync(CloudCaseSync.CACHE_KEY, JSON.stringify(pack));
      await store.flush();
      return true;
    } catch (_error) {
      return false;
    }
  }

  static async syncWith(
    fetcher: HttpFetcher,
    store: PreferencesLike,
    endpoints: string[] = CloudCaseSync.ENDPOINTS
  ): Promise<CloudSyncOutcome> {
    for (let i = 0; i < endpoints.length; i += 1) {
      const res: HttpFetchResult = await fetcher.get(endpoints[i]);
      if (res.ok) {
        const pack: CloudCasePack | null = CloudCaseSync.parsePack(res.body);
        if (pack !== null) {
          await CloudCaseSync.saveCacheToPreferences(store, pack);
          return {
            source: 'cloud',
            pack: pack,
            message: `已从云端同步 ${pack.cases.length} 道扩展题（${pack.updatedAt}）`
          };
        }
      }
    }

    const cached: CloudCasePack = CloudCaseSync.loadCachedFromPreferences(store);
    if (cached.cases.length > 0) {
      return {
        source: 'cache',
        pack: cached,
        message: `网络暂不可用，已加载本地缓存的 ${cached.cases.length} 道云端扩展题`
      };
    }

    return {
      source: 'none',
      pack: CloudCaseSync.emptyPack(),
      message: '云端同步失败，请检查网络连接后重试'
    };
  }

  private static getPrefs(context: common.UIAbilityContext): PreferencesLike {
    const options: preferences.Options = { name: CloudCaseSync.CACHE_STORE_NAME };
    return preferences.getPreferencesSync(context, options) as PreferencesLike;
  }

  static loadCached(context: common.UIAbilityContext): CloudCasePack {
    try {
      return CloudCaseSync.loadCachedFromPreferences(CloudCaseSync.getPrefs(context));
    } catch (_error) {
      return CloudCaseSync.emptyPack();
    }
  }

  static async sync(context: common.UIAbilityContext): Promise<CloudSyncOutcome> {
    try {
      const fetcher: HttpFetcher = new HarmonyHttpFetcher();
      return await CloudCaseSync.syncWith(fetcher, CloudCaseSync.getPrefs(context));
    } catch (_error) {
      return {
        source: 'none',
        pack: CloudCaseSync.emptyPack(),
        message: '云端同步异常，请稍后重试'
      };
    }
  }
}
