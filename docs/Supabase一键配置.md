# Supabase 已就绪（travel-memory-museum）

| 项 | 值 |
|----|-----|
| 项目名 | `travel-memory-museum` |
| Project ID | `ejyjaapbyziwnvotmxrl` |
| 区域 | Tokyo (`ap-northeast-1`) |
| URL | `https://ejyjaapbyziwnvotmxrl.supabase.co` |
| Dashboard | https://supabase.com/dashboard/project/ejyjaapbyziwnvotmxrl |

旧项目 `digital-travel-diary` 已停用超过 90 天无法恢复，已新建本项目。

## 已自动完成

- [x] 创建项目（免费档 $0/月）
- [x] 执行 `supabase/setup.sql`（profiles / diary_* / RLS / Storage / 触发器）
- [x] App 默认写入 URL + anon key（`CloudConfigDefaults.ets`，首次启动自动保存）

## 你只需在 App 里测

1. DevEco 重新 Run（Pura 90 模拟器）
2. 首页 → **登录** → 验证码登录（发到邮箱，站内输入 6 位码）
3. 切 **云端模式** → 写日记 → **同步云端**
4. Dashboard → **Table Editor → diary_entries** 应看到新行

## Email 验证码（建议核对）

Dashboard → **Authentication → Providers → Email**：保持开启。  
若密码注册要求点邮件链接，可关闭 **Confirm email**（OTP 站内验证更省事）。

Site URL 可填 `https://localhost`（App 不依赖邮件跳转）。

## 密钥

Anon key 已写在 `entry/.../CloudConfigDefaults.ets`。  
**不要**把 `service_role` 写进 App。
