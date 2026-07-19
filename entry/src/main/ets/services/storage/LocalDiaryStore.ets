import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { DiaryEntry } from '../../model/DiaryModels';

const PREF_NAME: string = 'travel_diary_local';
const KEY_DIARIES: string = 'diaries_json';

/**
 * 本地存储：Preferences JSON（对应原站 IndexedDB）
 * 日记正文与元数据落盘；图片 URI 指向应用沙箱 / media 路径
 */
export class LocalDiaryStore {
  private static instance: LocalDiaryStore = new LocalDiaryStore();
  private pref: preferences.Preferences | undefined = undefined;
  private cache: DiaryEntry[] = [];

  static getInstance(): LocalDiaryStore {
    return LocalDiaryStore.instance;
  }

  async init(context: common.Context): Promise<void> {
    this.pref = await preferences.getPreferences(context, PREF_NAME);
    await this.reload();
  }

  async reload(): Promise<void> {
    if (this.pref === undefined) {
      this.cache = [];
      return;
    }
    const raw: string = await this.pref.get(KEY_DIARIES, '[]') as string;
    try {
      this.cache = JSON.parse(raw) as DiaryEntry[];
      if (!Array.isArray(this.cache)) {
        this.cache = [];
      }
      for (let i = 0; i < this.cache.length; i++) {
        const d: DiaryEntry = this.cache[i];
        if (d.date === undefined || d.date.length === 0) {
          d.date = d.createdAt !== undefined && d.createdAt.length >= 10 ?
            d.createdAt.substring(0, 10) : new Date().toISOString().substring(0, 10);
        }
        if (d.tags === undefined) {
          d.tags = [];
        }
        if (d.imageUris === undefined) {
          d.imageUris = [];
        }
        if (d.isPublic === undefined) {
          d.isPublic = true;
        }
        if (d.favorite === undefined) {
          d.favorite = false;
        }
      }
    } catch (_e) {
      this.cache = [];
    }
  }

  list(): DiaryEntry[] {
    return this.cache.slice();
  }

  get(id: string): DiaryEntry | undefined {
    return this.cache.find((d: DiaryEntry) => d.id === id);
  }

  async save(entry: DiaryEntry): Promise<void> {
    entry.updatedAt = new Date().toISOString();
    const idx: number = this.cache.findIndex((d: DiaryEntry) => d.id === entry.id);
    if (idx >= 0) {
      this.cache[idx] = entry;
    } else {
      this.cache.unshift(entry);
    }
    await this.persist();
  }

  async remove(id: string): Promise<void> {
    this.cache = this.cache.filter((d: DiaryEntry) => d.id !== id);
    await this.persist();
  }

  async replaceAll(entries: DiaryEntry[]): Promise<void> {
    this.cache = entries.slice();
    await this.persist();
  }

  listUnsynced(): DiaryEntry[] {
    return this.cache.filter((d: DiaryEntry) => !d.synced);
  }

  private async persist(): Promise<void> {
    if (this.pref === undefined) {
      return;
    }
    await this.pref.put(KEY_DIARIES, JSON.stringify(this.cache));
    await this.pref.flush();
  }
}
