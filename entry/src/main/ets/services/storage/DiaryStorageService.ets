import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { DiaryEntry, StorageMode, SyncResult, createEmptyDiary } from '../../model/DiaryModels';
import { DiaryComment, DiaryLikeState } from '../../model/SocialModels';
import { PlaceHit, PlaceLookupService } from '../PlaceLookupService';
import { LocalDiaryStore } from './LocalDiaryStore';
import { CloudDiaryStore } from './CloudDiaryStore';
import { DemoDiaryCatalog } from './DemoDiaryCatalog';
import { AuthService } from '../auth/AuthService';

const PREF_NAME: string = 'travel_diary_mode';
const KEY_MODE: string = 'storage_mode';

/**
 * 日记存储门面（对齐原站：本地模式 / 云端模式）
 *
 * 规则：
 * 1. 无论何种模式，先写本地（保证离线可写、可回看）
 * 2. 云端模式：额外尝试上传；失败保留本地，标记 synced=false
 * 3. 「同步到云端」：把本地未同步条目批量上传
 */
export class DiaryStorageService {
  private static instance: DiaryStorageService = new DiaryStorageService();
  private pref: preferences.Preferences | undefined = undefined;
  private mode: StorageMode = StorageMode.LOCAL;
  private ready: boolean = false;
  private local: LocalDiaryStore = LocalDiaryStore.getInstance();
  private cloud: CloudDiaryStore = CloudDiaryStore.getInstance();

  static getInstance(): DiaryStorageService {
    return DiaryStorageService.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    this.pref = await preferences.getPreferences(context, PREF_NAME);
    const modeRaw: string = await this.pref.get(KEY_MODE, StorageMode.LOCAL) as string;
    this.mode = modeRaw === StorageMode.CLOUD ? StorageMode.CLOUD : StorageMode.LOCAL;
    await this.local.init(context);
    await this.cloud.init(context);
    if (this.local.list().length === 0) {
      await this.seedDemoIfEmpty();
    } else {
      await this.ensureMapCoordinates();
    }
    this.ready = true;
  }

  isReady(): boolean {
    return this.ready;
  }

  getMode(): StorageMode {
    return this.mode;
  }

  async setMode(mode: StorageMode): Promise<void> {
    this.mode = mode;
    if (this.pref !== undefined) {
      await this.pref.put(KEY_MODE, mode);
      await this.pref.flush();
    }
  }

  listDiaries(): DiaryEntry[] {
    return this.local.list();
  }

  getDiary(id: string): DiaryEntry | undefined {
    return this.local.get(id);
  }

  /** 保存日记：本地必写；云端模式 upsert（有 cloudId 则改，否则增） */
  async saveDiary(entry: DiaryEntry): Promise<string> {
    entry.updatedAt = new Date().toISOString();
    if (this.mode === StorageMode.CLOUD && AuthService.getInstance().isLoggedIn()) {
      const uploaded: boolean = await this.cloud.upsertDiary(entry);
      entry.synced = uploaded;
    } else if (this.mode === StorageMode.CLOUD) {
      entry.synced = false;
    } else {
      entry.synced = false;
    }
    await this.local.save(entry);
    if (entry.synced) {
      return '已保存并同步云端';
    }
    if (this.mode === StorageMode.CLOUD) {
      return AuthService.getInstance().isLoggedIn() ?
        '已保存本地（云端同步失败，可稍后点同步）' : '已保存本地（登录后可同步云端）';
    }
    return '已保存到本地';
  }

  /** 删除：本地必删；若有 cloudId 且已登录则删云端 */
  async deleteDiary(id: string): Promise<string> {
    const entry: DiaryEntry | undefined = this.local.get(id);
    if (entry === undefined) {
      return '日记不存在';
    }
    let cloudOk: boolean = true;
    if (entry.cloudId !== undefined && entry.cloudId.length > 0 &&
      AuthService.getInstance().isLoggedIn()) {
      cloudOk = await this.cloud.deleteCloudDiary(entry.cloudId);
    }
    await this.local.remove(id);
    if (entry.cloudId !== undefined && entry.cloudId.length > 0) {
      return cloudOk ? '已删除本地与云端' : '已删本地，云端删除失败（可稍后重试）';
    }
    return '已删除';
  }

  /** 将本地未同步日记上传云端（对应原站「同步数据」） */
  async syncToCloud(): Promise<SyncResult> {
    if (!AuthService.getInstance().isLoggedIn()) {
      const needLogin: SyncResult = {
        success: false,
        uploaded: 0,
        failed: 0,
        message: '请先登录再同步'
      };
      return needLogin;
    }
    const pending: DiaryEntry[] = this.local.listUnsynced();
    // 已有 cloudId 但未 synced 的也算待同步；同时把全部公开日记可再 upsert
    if (pending.length === 0) {
      const empty: SyncResult = {
        success: true,
        uploaded: 0,
        failed: 0,
        message: '没有需要同步的日记'
      };
      return empty;
    }
    const result: SyncResult = await this.cloud.uploadMany(pending);
    const all: DiaryEntry[] = this.local.list();
    for (let i = 0; i < pending.length; i++) {
      const p: DiaryEntry = pending[i];
      for (let j = 0; j < all.length; j++) {
        if (all[j].id === p.id) {
          all[j].synced = p.synced;
          all[j].cloudId = p.cloudId;
        }
      }
    }
    await this.local.replaceAll(all);
    return result;
  }

  async loadSharedPublic(): Promise<DiaryEntry[]> {
    return await this.cloud.fetchPublicDiaries();
  }

  async getLikeState(cloudId: string): Promise<DiaryLikeState> {
    return await this.cloud.fetchLikeState(cloudId);
  }

  async toggleCloudLike(cloudId: string, currentlyLiked: boolean): Promise<boolean> {
    if (!AuthService.getInstance().isLoggedIn()) {
      return false;
    }
    if (currentlyLiked) {
      return await this.cloud.unlikeDiary(cloudId);
    }
    return await this.cloud.likeDiary(cloudId);
  }

  async listComments(cloudId: string): Promise<DiaryComment[]> {
    return await this.cloud.listComments(cloudId);
  }

  async addComment(cloudId: string, content: string): Promise<boolean> {
    if (!AuthService.getInstance().isLoggedIn()) {
      return false;
    }
    return await this.cloud.addComment(cloudId, content);
  }

  async deleteComment(commentId: string): Promise<boolean> {
    return await this.cloud.deleteComment(commentId);
  }

  createDraft(): DiaryEntry {
    return createEmptyDiary();
  }

  cloudConfigured(): boolean {
    return this.cloud.isConfigured();
  }

  async saveCloudConfig(url: string, anonKey: string): Promise<void> {
    await this.cloud.saveConfig(url, anonKey);
  }

  async saveCloudToken(token: string): Promise<void> {
    await this.cloud.saveAccessToken(token);
  }

  private async seedDemoIfEmpty(): Promise<void> {
    const demos: DiaryEntry[] = DemoDiaryCatalog.all();
    for (let i = 0; i < demos.length; i++) {
      await this.local.save(demos[i]);
    }
  }

  /** 给缺少经纬度的旧日记补坐标，保证足迹地图能显示 */
  private async ensureMapCoordinates(): Promise<void> {
    const all: DiaryEntry[] = this.local.list();
    const lookup: PlaceLookupService = PlaceLookupService.getInstance();
    let changed: boolean = false;
    for (let i = 0; i < all.length; i++) {
      const d: DiaryEntry = all[i];
      if (d.latitude !== undefined && d.longitude !== undefined) {
        continue;
      }
      if (d.location.length === 0) {
        continue;
      }
      const hits: PlaceHit[] = lookup.search(d.location);
      if (hits.length === 0 && d.title.length > 0) {
        const byTitle: PlaceHit[] = lookup.search(d.title);
        if (byTitle.length > 0) {
          d.latitude = byTitle[0].latitude;
          d.longitude = byTitle[0].longitude;
          changed = true;
          continue;
        }
      }
      if (hits.length > 0) {
        d.latitude = hits[0].latitude;
        d.longitude = hits[0].longitude;
        changed = true;
      }
    }
    // 给旧安装补全 / 刷新示例日记正文（演示内容更丰满）
    const demoDefs: DiaryEntry[] = DemoDiaryCatalog.all();
    for (let d = 0; d < demoDefs.length; d++) {
      const def: DiaryEntry = demoDefs[d];
      let foundIdx: number = -1;
      for (let i = 0; i < all.length; i++) {
        if (all[i].id === def.id) {
          foundIdx = i;
          break;
        }
      }
      if (foundIdx < 0) {
        all.push(def);
        changed = true;
      } else if (all[foundIdx].content.length < 40) {
        // 旧版短示例 → 升级为解谜向长文案，保留用户收藏/同步
        const old: DiaryEntry = all[foundIdx];
        def.favorite = old.favorite;
        def.synced = old.synced;
        def.cloudId = old.cloudId;
        def.createdAt = old.createdAt.length > 0 ? old.createdAt : def.createdAt;
        def.date = old.date.length > 0 ? old.date : def.date;
        all[foundIdx] = def;
        changed = true;
      }
    }
    if (changed) {
      await this.local.replaceAll(all);
    }
  }

  async toggleFavorite(id: string): Promise<void> {
    const entry: DiaryEntry | undefined = this.local.get(id);
    if (entry === undefined) {
      return;
    }
    entry.favorite = !entry.favorite;
    await this.local.save(entry);
  }

  listFavorites(): DiaryEntry[] {
    return this.local.list().filter((d: DiaryEntry) => d.favorite);
  }
}
