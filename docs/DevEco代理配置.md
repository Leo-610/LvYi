# DevEco 代理配置（Clash 混合端口）

本机 Clash 混合端口：`7890`

## DevEco Studio

1. DevEco Studio → Settings → Appearance & Behavior → System Settings → HTTP Proxy
2. 选择 **Manual proxy configuration**
3. Host: `127.0.0.1`  Port: `7890`
4. Apply → OK，必要时重启 DevEco

## 终端（命令行 hdc / ohpm）

```bash
export https_proxy=http://127.0.0.1:7890
export http_proxy=http://127.0.0.1:7890
```
