/**
 * 默认云端配置（travel-memory-museum / Tokyo）
 * anon key 本就可公开用于客户端；切勿把 service_role 写进来。
 */
export class CloudConfigDefaults {
  static readonly SUPABASE_URL: string = 'https://ejyjaapbyziwnvotmxrl.supabase.co';
  static readonly SUPABASE_ANON_KEY: string =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVqeWphYXBieXppd252b3RteHJsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyMzIwMTksImV4cCI6MjA5OTgwODAxOX0.g6HsREO6HhiGETlsLc1SUE-AXcHDs2XGdGWlM1cnHxQ';
}
