import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { http } from '@kit.NetworkKit';
import { DiaryEntry, SyncResult } from '../../model/DiaryModels';
import { DiaryComment, DiaryLikeState } from '../../model/SocialModels';
import { AuthService } from '../auth/AuthService';
import { CloudConfigDefaults } from './CloudConfigDefaults';

const PREF_NAME: string = 'travel_diary_cloud_cfg';
const KEY_URL: string = 'supabase_url';
const KEY_ANON: string = 'supabase_anon_key';
const KEY_TOKEN: string = 'access_token';

/**
 * 云端：日记增删改查 + 点赞评论（Supabase REST）
 */
export class CloudDiaryStore {
  private static instance: CloudDiaryStore = new CloudDiaryStore();
  private pref: preferences.Preferences | undefined = undefined;
  private baseUrl: string = '';
  private anonKey: string = '';
  private accessToken: string = '';

  static getInstance(): CloudDiaryStore {
    return CloudDiaryStore.instance;
  }

  async init(context: common.Context): Promise<void> {
    this.pref = await preferences.getPreferences(context, PREF_NAME);
    this.baseUrl = await this.pref.get(KEY_URL, '') as string;
    this.anonKey = await this.pref.get(KEY_ANON, '') as string;
    this.accessToken = await this.pref.get(KEY_TOKEN, '') as string;
    if (this.baseUrl.length === 0 || this.anonKey.length === 0) {
      await this.saveConfig(CloudConfigDefaults.SUPABASE_URL, CloudConfigDefaults.SUPABASE_ANON_KEY);
    }
  }

  isConfigured(): boolean {
    return this.baseUrl.length > 0 && this.anonKey.length > 0;
  }

  async saveConfig(url: string, anonKey: string): Promise<void> {
    this.baseUrl = url.trim();
    this.anonKey = anonKey.trim();
    if (this.pref === undefined) {
      return;
    }
    await this.pref.put(KEY_URL, this.baseUrl);
    await this.pref.put(KEY_ANON, this.anonKey);
    await this.pref.flush();
  }

  async saveAccessToken(token: string): Promise<void> {
    this.accessToken = token.trim();
    if (this.pref === undefined) {
      return;
    }
    await this.pref.put(KEY_TOKEN, this.accessToken);
    await this.pref.flush();
  }

  getBaseUrl(): string {
    return this.baseUrl;
  }

  getAnonKey(): string {
    return this.anonKey;
  }

  /** 有 cloudId 则 PATCH，否则 POST；成功写回 cloudId */
  async upsertDiary(entry: DiaryEntry): Promise<boolean> {
    if (!this.isConfigured()) {
      return false;
    }
    if (entry.cloudId !== undefined && entry.cloudId.length > 0) {
      return await this.patchDiary(entry);
    }
    return await this.insertDiary(entry);
  }

  async uploadDiary(entry: DiaryEntry): Promise<boolean> {
    return await this.upsertDiary(entry);
  }

  async deleteCloudDiary(cloudId: string): Promise<boolean> {
    if (!this.isConfigured() || cloudId.length === 0) {
      return false;
    }
    const endpoint: string = this.rest('/diary_entries?id=eq.' + encodeURIComponent(cloudId));
    const code: number = await this.request(endpoint, http.RequestMethod.DELETE, undefined, 'return=minimal');
    return code >= 200 && code < 300;
  }

  async uploadMany(entries: DiaryEntry[]): Promise<SyncResult> {
    let uploaded: number = 0;
    let failed: number = 0;
    if (!this.isConfigured()) {
      const result: SyncResult = {
        success: false,
        uploaded: 0,
        failed: entries.length,
        message: '未配置云端地址，请先在存储设置中填写 Supabase URL / Anon Key'
      };
      return result;
    }
    for (let i = 0; i < entries.length; i++) {
      const ok: boolean = await this.upsertDiary(entries[i]);
      if (ok) {
        uploaded += 1;
        entries[i].synced = true;
      } else {
        failed += 1;
      }
    }
    const result: SyncResult = {
      success: failed === 0,
      uploaded: uploaded,
      failed: failed,
      message: '同步完成：成功 ' + uploaded.toString() + '，失败 ' + failed.toString()
    };
    return result;
  }

  async fetchPublicDiaries(): Promise<DiaryEntry[]> {
    const empty: DiaryEntry[] = [];
    if (!this.isConfigured()) {
      return empty;
    }
    const endpoint: string = this.rest(
      '/diary_entries?is_public=eq.true&select=*&order=created_at.desc&limit=80'
    );
    const text: string = await this.requestText(endpoint, http.RequestMethod.GET);
    if (text.length === 0) {
      return empty;
    }
    return this.parsePublicList(text);
  }

  async fetchLikeState(diaryCloudId: string): Promise<DiaryLikeState> {
    const state: DiaryLikeState = new DiaryLikeState();
    state.diaryId = diaryCloudId;
    if (!this.isConfigured() || diaryCloudId.length === 0) {
      return state;
    }
    const listUrl: string = this.rest(
      '/diary_likes?diary_id=eq.' + encodeURIComponent(diaryCloudId) + '&select=id,user_id'
    );
    const text: string = await this.requestText(listUrl, http.RequestMethod.GET);
    if (text.length === 0) {
      return state;
    }
    try {
      const arr = JSON.parse(text) as Object[];
      if (!Array.isArray(arr)) {
        return state;
      }
      state.likeCount = arr.length;
      const me: string = AuthService.getInstance().getUserId();
      if (me.length > 0) {
        for (let i = 0; i < arr.length; i++) {
          const row = arr[i] as Record<string, Object>;
          if (String(row['user_id'] ?? '') === me) {
            state.likedByMe = true;
            break;
          }
        }
      }
    } catch (_e) {
      return state;
    }
    return state;
  }

  async likeDiary(diaryCloudId: string): Promise<boolean> {
    const userId: string = AuthService.getInstance().getUserId();
    if (!this.isConfigured() || diaryCloudId.length === 0 || userId.length === 0) {
      return false;
    }
    const body: string = '{"diary_id":' + JSON.stringify(diaryCloudId) +
      ',"user_id":' + JSON.stringify(userId) + '}';
    const code: number = await this.request(
      this.rest('/diary_likes'),
      http.RequestMethod.POST,
      body,
      'return=minimal'
    );
    return code >= 200 && code < 300;
  }

  async unlikeDiary(diaryCloudId: string): Promise<boolean> {
    const userId: string = AuthService.getInstance().getUserId();
    if (!this.isConfigured() || diaryCloudId.length === 0 || userId.length === 0) {
      return false;
    }
    const endpoint: string = this.rest(
      '/diary_likes?diary_id=eq.' + encodeURIComponent(diaryCloudId) +
        '&user_id=eq.' + encodeURIComponent(userId)
    );
    const code: number = await this.request(endpoint, http.RequestMethod.DELETE, undefined, 'return=minimal');
    return code >= 200 && code < 300;
  }

  async listComments(diaryCloudId: string): Promise<DiaryComment[]> {
    const out: DiaryComment[] = [];
    if (!this.isConfigured() || diaryCloudId.length === 0) {
      return out;
    }
    const endpoint: string = this.rest(
      '/diary_comments?diary_id=eq.' + encodeURIComponent(diaryCloudId) +
        '&select=*&order=created_at.asc&limit=100'
    );
    const text: string = await this.requestText(endpoint, http.RequestMethod.GET);
    if (text.length === 0) {
      return out;
    }
    try {
      const arr = JSON.parse(text) as Object[];
      if (!Array.isArray(arr)) {
        return out;
      }
      for (let i = 0; i < arr.length; i++) {
        const row = arr[i] as Record<string, Object>;
        const c: DiaryComment = new DiaryComment();
        c.id = String(row['id'] ?? '');
        c.diaryId = String(row['diary_id'] ?? '');
        c.userId = String(row['user_id'] ?? '');
        c.content = String(row['content'] ?? '');
        c.createdAt = String(row['created_at'] ?? '');
        c.nickname = '旅友';
        out.push(c);
      }
    } catch (_e) {
      return out;
    }
    return out;
  }

  async addComment(diaryCloudId: string, content: string): Promise<boolean> {
    const userId: string = AuthService.getInstance().getUserId();
    const text: string = content.trim();
    if (!this.isConfigured() || diaryCloudId.length === 0 || userId.length === 0 || text.length === 0) {
      return false;
    }
    const body: string = '{"diary_id":' + JSON.stringify(diaryCloudId) +
      ',"user_id":' + JSON.stringify(userId) +
      ',"content":' + JSON.stringify(text) + '}';
    const code: number = await this.request(
      this.rest('/diary_comments'),
      http.RequestMethod.POST,
      body,
      'return=minimal'
    );
    return code >= 200 && code < 300;
  }

  async deleteComment(commentId: string): Promise<boolean> {
    if (!this.isConfigured() || commentId.length === 0) {
      return false;
    }
    const endpoint: string = this.rest('/diary_comments?id=eq.' + encodeURIComponent(commentId));
    const code: number = await this.request(endpoint, http.RequestMethod.DELETE, undefined, 'return=minimal');
    return code >= 200 && code < 300;
  }

  private async insertDiary(entry: DiaryEntry): Promise<boolean> {
    const endpoint: string = this.rest('/diary_entries');
    const payload: string = this.toJson(entry);
    const text: string = await this.requestText(
      endpoint,
      http.RequestMethod.POST,
      payload,
      'return=representation'
    );
    if (text.length === 0) {
      return false;
    }
    try {
      const arr = JSON.parse(text) as Object[];
      if (Array.isArray(arr) && arr.length > 0) {
        const row = arr[0] as Record<string, Object>;
        const id: string = String(row['id'] ?? '');
        if (id.length > 0) {
          entry.cloudId = id;
        }
        return true;
      }
      // 有的网关直接回对象
      const row = JSON.parse(text) as Record<string, Object>;
      if (row['id'] !== undefined) {
        entry.cloudId = String(row['id']);
        return true;
      }
    } catch (_e) {
      return text.indexOf('id') >= 0;
    }
    return false;
  }

  private async patchDiary(entry: DiaryEntry): Promise<boolean> {
    const cloudId: string = entry.cloudId !== undefined ? entry.cloudId : '';
    if (cloudId.length === 0) {
      return false;
    }
    const endpoint: string = this.rest('/diary_entries?id=eq.' + encodeURIComponent(cloudId));
    // 部分 Harmony 版本 RequestMethod 无 PATCH，用字符串强转
    const patchMethod: http.RequestMethod = 'PATCH' as http.RequestMethod;
    const code: number = await this.request(
      endpoint,
      patchMethod,
      this.toJson(entry),
      'return=minimal'
    );
    return code >= 200 && code < 300;
  }

  private parsePublicList(text: string): DiaryEntry[] {
    const out: DiaryEntry[] = [];
    try {
      const arr = JSON.parse(text) as Object[];
      if (!Array.isArray(arr)) {
        return out;
      }
      for (let i = 0; i < arr.length; i++) {
        const row = arr[i] as Record<string, Object>;
        const cloudId: string = String(row['id'] ?? '');
        const created: string = String(row['created_at'] ?? '');
        const dateField: string = String(row['date'] ?? '');
        const entry: DiaryEntry = {
          id: 'shared_' + cloudId,
          cloudId: cloudId,
          title: String(row['title'] ?? ''),
          content: String(row['content'] ?? ''),
          date: dateField.length >= 10 ? dateField.substring(0, 10) :
            (created.length >= 10 ? created.substring(0, 10) : ''),
          location: String(row['location'] ?? ''),
          imageUris: [],
          tags: [],
          weather: String(row['weather'] ?? ''),
          mood: String(row['mood'] ?? ''),
          isPublic: true,
          favorite: false,
          createdAt: created,
          updatedAt: String(row['updated_at'] ?? ''),
          synced: true,
          fromShared: true,
          ownerNickname: '旅友'
        };
        if (row['latitude'] !== undefined && row['latitude'] !== null) {
          entry.latitude = Number(row['latitude']);
        }
        if (row['longitude'] !== undefined && row['longitude'] !== null) {
          entry.longitude = Number(row['longitude']);
        }
        const tagsObj = row['tags'];
        if (Array.isArray(tagsObj)) {
          const tags: string[] = [];
          for (let t = 0; t < tagsObj.length; t++) {
            tags.push(String(tagsObj[t]));
          }
          entry.tags = tags;
        }
        out.push(entry);
      }
    } catch (_e) {
      return out;
    }
    return out;
  }

  private toJson(entry: DiaryEntry): string {
    const images: string = JSON.stringify(entry.imageUris);
    const tags: string = JSON.stringify(entry.tags);
    const lat: string = entry.latitude !== undefined ? entry.latitude.toString() : 'null';
    const lng: string = entry.longitude !== undefined ? entry.longitude.toString() : 'null';
    const userId: string = AuthService.getInstance().getUserId();
    const dateStr: string = entry.date.length >= 10 ? entry.date.substring(0, 10) : '';
    let json: string = '{';
    if (userId.length > 0) {
      json += '"user_id":' + JSON.stringify(userId) + ',';
    }
    json +=
      '"title":' + JSON.stringify(entry.title) + ',' +
      '"content":' + JSON.stringify(entry.content) + ',' +
      '"location":' + JSON.stringify(entry.location) + ',' +
      '"latitude":' + lat + ',' +
      '"longitude":' + lng + ',' +
      '"images":' + images + ',' +
      '"tags":' + tags + ',' +
      '"weather":' + JSON.stringify(entry.weather) + ',' +
      '"mood":' + JSON.stringify(entry.mood) + ',' +
      '"is_public":' + (entry.isPublic ? 'true' : 'false');
    if (dateStr.length > 0) {
      json += ',"date":' + JSON.stringify(dateStr);
    }
    json += '}';
    return json;
  }

  private rest(path: string): string {
    return this.stripSlash(this.baseUrl) + '/rest/v1' + path;
  }

  private bearer(): string {
    return this.accessToken.length > 0 ? this.accessToken : this.anonKey;
  }

  private async request(
    endpoint: string,
    method: http.RequestMethod,
    body?: string,
    prefer: string = 'return=minimal'
  ): Promise<number> {
    try {
      const request: http.HttpRequest = http.createHttp();
      const headers: Record<string, string> = {};
      headers['Content-Type'] = 'application/json';
      headers['apikey'] = this.anonKey;
      headers['Authorization'] = 'Bearer ' + this.bearer();
      headers['Prefer'] = prefer;
      const options: http.HttpRequestOptions = {
        method: method,
        header: headers,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 15000
      };
      if (body !== undefined) {
        options.extraData = body;
      }
      const response = await request.request(endpoint, options);
      request.destroy();
      return response.responseCode;
    } catch (_e) {
      return 0;
    }
  }

  private async requestText(
    endpoint: string,
    method: http.RequestMethod,
    body?: string,
    prefer: string = 'return=representation'
  ): Promise<string> {
    try {
      const request: http.HttpRequest = http.createHttp();
      const headers: Record<string, string> = {};
      headers['Content-Type'] = 'application/json';
      headers['apikey'] = this.anonKey;
      headers['Authorization'] = 'Bearer ' + this.bearer();
      headers['Prefer'] = prefer;
      const options: http.HttpRequestOptions = {
        method: method,
        header: headers,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 15000
      };
      if (body !== undefined) {
        options.extraData = body;
      }
      const response = await request.request(endpoint, options);
      request.destroy();
      if (response.responseCode < 200 || response.responseCode >= 300) {
        return '';
      }
      return typeof response.result === 'string' ?
        response.result as string : JSON.stringify(response.result);
    } catch (_e) {
      return '';
    }
  }

  private stripSlash(url: string): string {
    if (url.endsWith('/')) {
      return url.substring(0, url.length - 1);
    }
    return url;
  }
}
