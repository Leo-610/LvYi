/**
 * 高德开放平台 · Web 端（JS API）配置
 * 控制台：数字旅行记忆馆 → Key「旅行记忆馆Web」
 *
 * 说明：Web Key + 安全密钥用于 WebView 内嵌卫星实景图。
 * 若控制台开启了域名白名单，请放行本地 WebView（或改为不限制域名）。
 */
export class AmapConfig {
  static readonly WEB_KEY: string = '014815678eb1b4a4bf6508bb84fd4b62';
  static readonly SECURITY_JS_CODE: string = '49afb19817ab68d0c4f8017e31f0a838';
}
