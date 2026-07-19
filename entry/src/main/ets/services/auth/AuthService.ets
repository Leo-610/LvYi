import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { http } from '@kit.NetworkKit';
import { AuthResult, AuthSession, AuthUser, AuthHttpResponse } from '../../model/AuthModels';
import { CloudDiaryStore } from '../storage/CloudDiaryStore';

const PREF_NAME: string = 'travel_diary_auth';
const KEY_ACCESS: string = 'access_token';
const KEY_REFRESH: string = 'refresh_token';
const KEY_USER_ID: string = 'user_id';
const KEY_EMAIL: string = 'user_email';
const KEY_NICK: string = 'user_nickname';

/**
 * 登录注册（参考 https://shiji.ink/ ）
 * 主路径：邮箱验证码（首次验证即注册）
 * 兼容：邮箱密码登录 / 注册
 */
export class AuthService {
  private static instance: AuthService = new AuthService();
  private pref: preferences.Preferences | undefined = undefined;
  private session: AuthSession | undefined = undefined;

  static getInstance(): AuthService {
    return AuthService.instance;
  }

  async init(context: common.Context): Promise<void> {
    this.pref = await preferences.getPreferences(context, PREF_NAME);
    const access: string = await this.pref.get(KEY_ACCESS, '') as string;
    const refresh: string = await this.pref.get(KEY_REFRESH, '') as string;
    const id: string = await this.pref.get(KEY_USER_ID, '') as string;
    const email: string = await this.pref.get(KEY_EMAIL, '') as string;
    const nick: string = await this.pref.get(KEY_NICK, '') as string;
    if (access.length > 0 && id.length > 0) {
      const user: AuthUser = {
        id: id,
        email: email,
        nickname: nick.length > 0 ? nick : email
      };
      this.session = {
        accessToken: access,
        refreshToken: refresh,
        user: user
      };
      await CloudDiaryStore.getInstance().saveAccessToken(access);
    }
  }

  isLoggedIn(): boolean {
    return this.session !== undefined && this.session.accessToken.length > 0;
  }

  getEmail(): string {
    return this.session !== undefined ? this.session.user.email : '';
  }

  getNickname(): string {
    return this.session !== undefined ? this.session.user.nickname : '';
  }

  getUserId(): string {
    return this.session !== undefined ? this.session.user.id : '';
  }

  async sendEmailOtp(emailRaw: string): Promise<AuthResult> {
    const email: string = emailRaw.trim().toLowerCase();
    if (!this.validEmail(email)) {
      return this.fail('请输入有效的邮箱地址');
    }
    if (!CloudDiaryStore.getInstance().isConfigured()) {
      return this.fail('请先在「存储设置」填写 Supabase URL 与 Anon Key');
    }
    const body: string = '{"email":' + JSON.stringify(email) + ',"create_user":true}';
    const response = await this.postAuth('/auth/v1/otp', body);
    if (response.code >= 200 && response.code < 300) {
      return {
        success: true,
        message: '验证码已发送，请查收邮箱（含垃圾箱）。请在本站输入验证码，无需点击邮件链接。',
        needVerify: true,
        email: email
      };
    }
    return this.fail(this.pickError(response.body, '验证码发送失败'));
  }

  async verifyEmailOtp(emailRaw: string, codeRaw: string): Promise<AuthResult> {
    const email: string = emailRaw.trim().toLowerCase();
    const code: string = codeRaw.trim();
    if (!this.validEmail(email) || code.length < 4) {
      return this.fail('请输入邮箱与验证码');
    }
    if (!CloudDiaryStore.getInstance().isConfigured()) {
      return this.fail('请先配置云端');
    }
    const body: string = '{"email":' + JSON.stringify(email) +
      ',"token":' + JSON.stringify(code) +
      ',"type":"email"}';
    const response = await this.postAuth('/auth/v1/verify', body);
    if (response.code >= 200 && response.code < 300) {
      if (await this.persistFromAuthJson(response.body, email)) {
        return this.ok('登录成功');
      }
      return this.fail('登录响应解析失败');
    }
    return this.fail(this.pickError(response.body, '验证码错误或已过期'));
  }

  async signInWithPassword(emailRaw: string, password: string): Promise<AuthResult> {
    const email: string = emailRaw.trim().toLowerCase();
    if (!this.validEmail(email) || password.length < 6) {
      return this.fail('请输入邮箱与至少 6 位密码');
    }
    if (!CloudDiaryStore.getInstance().isConfigured()) {
      return this.fail('请先配置云端');
    }
    const body: string = '{"email":' + JSON.stringify(email) +
      ',"password":' + JSON.stringify(password) + '}';
    const response = await this.postAuth('/auth/v1/token?grant_type=password', body);
    if (response.code >= 200 && response.code < 300) {
      if (await this.persistFromAuthJson(response.body, email)) {
        return this.ok('登录成功');
      }
      return this.fail('登录响应解析失败');
    }
    return this.fail(this.pickError(response.body, '邮箱或密码错误'));
  }

  async signUpWithPassword(emailRaw: string, password: string, nickname: string): Promise<AuthResult> {
    const email: string = emailRaw.trim().toLowerCase();
    if (!this.validEmail(email) || password.length < 6) {
      return this.fail('请输入邮箱与至少 6 位密码');
    }
    if (!CloudDiaryStore.getInstance().isConfigured()) {
      return this.fail('请先配置云端');
    }
    const nick: string = nickname.trim().length > 0 ? nickname.trim() : email.split('@')[0];
    const body: string = '{"email":' + JSON.stringify(email) +
      ',"password":' + JSON.stringify(password) +
      ',"data":{"nickname":' + JSON.stringify(nick) + '}}';
    const response = await this.postAuth('/auth/v1/signup', body);
    if (response.code >= 200 && response.code < 300) {
      const parsed = this.safeParse(response.body);
      if (parsed !== undefined && parsed['access_token'] !== undefined) {
        if (await this.persistFromAuthJson(response.body, email)) {
          return this.ok('注册并登录成功');
        }
      }
      const otp = await this.sendEmailOtp(email);
      if (otp.success) {
        return {
          success: true,
          message: '注册成功，请输入邮箱验证码完成登录',
          needVerify: true,
          email: email
        };
      }
      return this.ok('注册成功，请使用验证码或密码登录');
    }
    return this.fail(this.pickError(response.body, '注册失败'));
  }

  async signOut(): Promise<void> {
    this.session = undefined;
    if (this.pref !== undefined) {
      await this.pref.put(KEY_ACCESS, '');
      await this.pref.put(KEY_REFRESH, '');
      await this.pref.put(KEY_USER_ID, '');
      await this.pref.put(KEY_EMAIL, '');
      await this.pref.put(KEY_NICK, '');
      await this.pref.flush();
    }
    await CloudDiaryStore.getInstance().saveAccessToken('');
  }

  private async persistFromAuthJson(body: string, fallbackEmail: string): Promise<boolean> {
    const parsed = this.safeParse(body);
    if (parsed === undefined) {
      return false;
    }
    const access: string = String(parsed['access_token'] ?? '');
    const refresh: string = String(parsed['refresh_token'] ?? '');
    if (access.length === 0) {
      return false;
    }
    let id: string = '';
    let email: string = fallbackEmail;
    let nick: string = '';
    const userObj = parsed['user'] as Record<string, Object> | undefined;
    if (userObj !== undefined) {
      id = String(userObj['id'] ?? '');
      email = String(userObj['email'] ?? fallbackEmail);
      const meta = userObj['user_metadata'] as Record<string, Object> | undefined;
      if (meta !== undefined && meta['nickname'] !== undefined) {
        nick = String(meta['nickname']);
      }
    }
    if (id.length === 0) {
      id = 'user_' + Date.now().toString();
    }
    if (nick.length === 0) {
      nick = email.split('@')[0];
    }
    const user: AuthUser = { id: id, email: email, nickname: nick };
    this.session = { accessToken: access, refreshToken: refresh, user: user };
    if (this.pref !== undefined) {
      await this.pref.put(KEY_ACCESS, access);
      await this.pref.put(KEY_REFRESH, refresh);
      await this.pref.put(KEY_USER_ID, id);
      await this.pref.put(KEY_EMAIL, email);
      await this.pref.put(KEY_NICK, nick);
      await this.pref.flush();
    }
    await CloudDiaryStore.getInstance().saveAccessToken(access);
    return true;
  }

  private async postAuth(path: string, body: string): Promise<AuthHttpResponse> {
    const cloud: CloudDiaryStore = CloudDiaryStore.getInstance();
    const url: string = this.stripSlash(cloud.getBaseUrl()) + path;
    const anon: string = cloud.getAnonKey();
    try {
      const request: http.HttpRequest = http.createHttp();
      const headers: Record<string, string> = {};
      headers['Content-Type'] = 'application/json';
      headers['apikey'] = anon;
      headers['Authorization'] = 'Bearer ' + anon;
      const response = await request.request(url, {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: body,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 15000
      });
      request.destroy();
      const text: string = typeof response.result === 'string' ?
        response.result as string : JSON.stringify(response.result);
      const ok: AuthHttpResponse = new AuthHttpResponse();
      ok.code = response.responseCode;
      ok.body = text;
      return ok;
    } catch (_e) {
      const fail: AuthHttpResponse = new AuthHttpResponse();
      fail.code = 0;
      fail.body = '';
      return fail;
    }
  }

  private stripSlash(url: string): string {
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  private validEmail(email: string): boolean {
    return email.indexOf('@') > 0 && email.indexOf('.') > email.indexOf('@');
  }

  private safeParse(text: string): Record<string, Object> | undefined {
    try {
      return JSON.parse(text) as Record<string, Object>;
    } catch (_e) {
      return undefined;
    }
  }

  private pickError(body: string, fallback: string): string {
    const parsed = this.safeParse(body);
    if (parsed !== undefined) {
      if (parsed['error_description'] !== undefined) {
        return String(parsed['error_description']);
      }
      if (parsed['msg'] !== undefined) {
        return String(parsed['msg']);
      }
      if (parsed['error'] !== undefined) {
        return String(parsed['error']);
      }
      if (parsed['message'] !== undefined) {
        return String(parsed['message']);
      }
    }
    if (body.length === 0) {
      return fallback + '（网络异常）';
    }
    return fallback;
  }

  private ok(message: string): AuthResult {
    return { success: true, message: message };
  }

  private fail(message: string): AuthResult {
    return { success: false, message: message };
  }
}
