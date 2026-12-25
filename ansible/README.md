# Ubuntu Ansible Automation

面向多台 Ubuntu（22.04 / 24.04）主机的自动化初始化配置。

## 目录结构

```text
ansible/
├── ansible.cfg
├── requirements.yml            # 外部 Galaxy collection 依赖
├── inventory/
│   ├── hosts.yml.example       # 主机清单模板（真实 hosts.yml 不进 Git）
│   └── group_vars/
│       ├── all.yml             # 全局 fail-safe 默认变量（全部 opt-in 关闭）
│       ├── region_cn.yml       # 中国大陆区域配置（国内 APT 源、Asia/Shanghai）
│       ├── region_global.yml   # 海外区域配置（官方源、UTC、禁用 CN 代理）
│       ├── hw_laptop.yml       # 笔记本服务器硬件组（禁休眠、控制台息屏）
│       ├── net_ipv6_only.yml   # IPv6-only 出口能力组（默认不启用 warp_proxy）
│       └── prod_web.yml        # 生产 Web 用途组变量
├── playbooks/
│   ├── bootstrap.yml           # 初始化入口
│   └── init_ansible_user.yml   # 单独初始化 ansible 用户与 sudo 免密
└── roles/
    ├── apt_mirror/             # 1. 切换 Ubuntu APT 国内镜像（兼容 DEB822 与 sources.list）
    ├── base_system/            # 2. 系统升级、基础 CLI、时区与时间同步、Locale、journald 限制
    ├── system_tuning/          # 3. 可选 Swap、TCP BBR 与基础 sysctl
    ├── security/               # 4. sudo 用户与公钥、SSH 加固、UFW、fail2ban、安全更新
    ├── docker/                 # 5. 按需安装 Docker Engine + Compose v2（支持国内 APT 源与镜像加速）
    ├── proxy_cn/               # 6. 中国大陆环境下按需开启的显式代理配置（默认关闭）
    ├── warp_proxy/             # 7. IPv6-only 主机按需启用的 Cloudflare WARP 本地 SOCKS5（IPv4 出口）
    └── monitoring_agent/       # 8. 按需启用的 systemd node_exporter 与可选 NVMe SMART 采集器
```

## 快速开始

### 初始化 `ansible` 用户（可选，针对新主机或尚未创建 `ansible` 用户的节点）

`playbooks/init_ansible_user.yml` 不再默认匹配 `all`，必须显式传入 `-e target_hosts=<主机或组名>`。此外，由于 inventory 全局设置了 `ansible_user: ansible`，首次初始化时必须通过 `-e ansible_user=<已有sudo用户>` 覆盖（`-u` 参数优先级低于 inventory 变量，不会生效）：

```bash
cd ansible
ansible-playbook playbooks/init_ansible_user.yml \
  -e target_hosts=gvps \
  -e ansible_user=<已有sudo用户> \
  --check --diff -K
ansible-playbook playbooks/init_ansible_user.yml \
  -e target_hosts=gvps \
  -e ansible_user=<已有sudo用户> \
  -K
```

默认创建 `ansible` 用户、加入 `sudo` 组、安装 `~/.ssh/id_ed25519_ansible.pub`，并配置 `/etc/sudoers.d/90-ansible-nopasswd`（经 `visudo -cf` 校验）。可通过 `-e ansible_bootstrap_pubkey_file=...` 或 `-e ansible_bootstrap_sudo_nopasswd=false` 覆盖。

1. 安装 Ansible 与依赖 collections：

   ```bash
   brew install ansible
   # 或
   uv tool install ansible-core

   cd ansible
   ansible-galaxy collection install -r requirements.yml
   ```

2. 准备真实主机清单（已在 `.gitignore` 中忽略）：

   ```bash
   cp inventory/hosts.yml.example inventory/hosts.yml
   ```

   每台主机必须且只能属于 `region_cn` 或 `region_global` 之一（`bootstrap.yml` 会在 `pre_tasks` 中强制断言）；IPv6-only 主机可额外加入 `net_ipv6_only` 组，该组默认不自动启用 `warp_proxy`，仅在需要 IPv4 出口时通过 `-e warp_proxy_enabled=true` 或主机变量显式开启。

3. 预演（不修改远端）：

   ```bash
   ansible-playbook playbooks/bootstrap.yml --check --diff -K
   ```

4. 实际执行：

   ```bash
   # 全量主机
   ansible-playbook playbooks/bootstrap.yml -K

   # 仅指定主机
   ansible-playbook playbooks/bootstrap.yml --limit lab-01 -K

   # 临时覆盖镜像或协议（如新装机缺少 ca-certificates 时）
   ansible-playbook playbooks/bootstrap.yml -e apt_mirror_scheme=http -e apt_mirror_host=mirrors.aliyun.com -K
   ```

## 按模块执行与代理回滚

`playbooks/bootstrap.yml` 中每个 role 都绑定了同名 tag：

```bash
# 仅执行安全加固
ansible-playbook playbooks/bootstrap.yml --tags security -K

# 仅安装 Docker + Compose v2（国内主机默认复用 apt_mirror 国内源，可按需传入 registry-mirrors）
ansible-playbook playbooks/bootstrap.yml --tags docker \
  --limit <target-host> \
  -e docker_enabled=true \
  -e '{"docker_registry_mirrors":["https://docker.m.daocloud.io"]}' \
  -K

# 安装 Docker 并叠加 proxy_cn（为 ghcr.io / gcr.io / quay.io 等非 Docker Hub 镜像走 HTTP 代理）
ansible-playbook playbooks/bootstrap.yml --tags docker,proxy_cn \
  --limit <target-host> \
  -e docker_enabled=true \
  -e proxy_cn_enabled=true \
  -e proxy_cn_http_url=http://127.0.0.1:7890 \
  -K

# 仅执行按需代理配置
ansible-playbook playbooks/bootstrap.yml --tags proxy_cn \
  -e proxy_cn_enabled=true \
  -e proxy_cn_http_url=http://127.0.0.1:7890 \
  -K

# 回滚并清理 proxy_cn 管理的全部代理配置
ansible-playbook playbooks/bootstrap.yml --tags proxy_cn \
  -e proxy_cn_enabled=true \
  -e proxy_cn_state=absent \
  -K

# 在 IPv6-only 主机上部署 Cloudflare WARP 本地 SOCKS5 (127.0.0.1:40000)
ansible-playbook playbooks/bootstrap.yml --tags warp_proxy \
  --limit <target-host> \
  -e warp_proxy_enabled=true \
  -K

# 部署后可随时在目标机运行健康检查
/usr/local/bin/check-warp.sh

# 回滚并彻底移除 Cloudflare WARP
ansible-playbook playbooks/bootstrap.yml --tags warp_proxy \
  --limit <target-host> \
  -e warp_proxy_enabled=true \
  -e warp_proxy_state=absent \
  -K

# 部署 systemd 版 node_exporter（默认仅监听 127.0.0.1:9100；物理 NVMe 主机可叠加开启 SMART 采集）
ansible-playbook playbooks/bootstrap.yml --tags monitoring_agent \
  --limit <target-host> \
  -e monitoring_agent_enabled=true \
  -e monitoring_agent_nvme_enabled=true

# 回滚并移除 monitoring_agent
ansible-playbook playbooks/bootstrap.yml --tags monitoring_agent \
  --limit <target-host> \
  -e monitoring_agent_enabled=true \
  -e monitoring_agent_state=absent
```

## 安全说明

- `security` role 在执行 SSH 加固前会校验目标登录用户的 `~/.ssh/authorized_keys` 存在且非空，写入 `00-hardening.conf` 后依次执行 `sshd -t` 与 `sshd -T` 校验；失败时自动回滚且不 reload SSH。
- 变更 `security_ssh_port`（非 22）时，UFW 默认同时放行 22 与新端口（`security_ssh_keep_legacy_port: true`）；确认新端口可登录后，再通过 `-e security_ssh_keep_legacy_port=false` 或手动删规则收敛 22 端口。
- Docker 发布的端口会绕过 UFW。
- `docker` role 默认关闭，启用时自动跟随 `apt_mirror_enabled` 选择国内镜像或官方 Docker CE APT 源；`registry-mirrors` 默认留空（公共镜像站波动较大，建议按主机填写已验证或自建的加速源），如需拉取 `ghcr.io`/`gcr.io`/`quay.io` 等非 Docker Hub 镜像，请配合 `proxy_cn` 使用（`docker` 排在 `proxy_cn` 之前执行，由 `proxy_cn` 统一管理 `docker.service.d/http-proxy.conf`）。
- 将用户加入 `docker_users`（`docker` 用户组）等价于授予 root 权限，请按最小权限原则配置。
- `proxy_cn` role 默认关闭，不修改 `/etc/environment`，不配置透明代理或 TUN。
- `warp_proxy` role 默认关闭，仅启用 `warp-cli` Proxy 模式并强制校验绑定 `127.0.0.1`、不改变原生 IPv6 默认路由，不使用 Docker 或第三方脚本。如需向 Docker 网桥容器暴露 SOCKS5，可显式开启 `warp_proxy_docker_bridge_enabled: true` 并配置 RFC1918 私网 `warp_proxy_docker_bridge_ip`（通过系统自带 `systemd-socket-proxyd` 按需转发）；启用 UFW 时建议同时设置 `warp_proxy_docker_bridge_subnet` 以最小范围放行入站流量，且关闭/回滚时若需自动清理对应 UFW 规则应保留这两个变量。
- `monitoring_agent` role 默认关闭，通过 systemd 管理 `prometheus-node-exporter`（`install_recommends: false`），默认仅监听 `127.0.0.1:9100`；textfile 指标目录放在 `/run/prometheus-node-exporter/textfile`（`tmpfs` 内存盘），避免定时写盘消耗 SSD 寿命。
- 真实清单 `inventory/hosts.yml` 不提交到 Git。
