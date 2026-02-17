# 提交日志

## OpenIM Server 改动汇总

### 1. 功能概述

**设计目标**
- 在 `msgtransfer` 链路新增 Java 侧 MQ 转发能力。
- 为虚拟角色/梦境卡场景预留 Kafka Topic 与 Group 配置。
- 统一本地联调环境（Mongo/Redis/Kafka/Etcd/MinIO）地址与容器启动脚本。

**影响范围**
- 消息转发主链路：`internal/msgtransfer`、`pkg/common/storage/controller`。
- 配置层：`config/*.yml`、`pkg/common/config/config.go`、`pkg/mqbuild/builder.go`。
- 运行与运维：`Dockerfile`、`docker-compose.yml`、`scripts/*.sh`。

---

### 2. 消息转发链路改造（MsgTransfer → Java MQ）

**核心改动文件（已修改）**
- `internal/msgtransfer/init.go`
- `internal/msgtransfer/online_history_msg_handler.go`
- `pkg/common/storage/controller/msg_transfer.go`
- `pkg/common/config/config.go`
- `pkg/mqbuild/builder.go`

**改动说明**
- 新增 Java 相关 Producer 初始化（普通/VC/DC 预留）。
- `MsgTransferDatabase` 新增 `MsgToJavaMQ(...)` 能力。
- 在线历史消息与通知消息处理流程中，新增 `MsgToJavaMQ` 调用。
- Kafka 配置结构体新增 Java Topic/Group 字段。
- MQ Builder 增加 Java Topic 对应 Group 映射。

---

### 3. 配置与部署改动

**配置文件（已修改）**
- `config/discovery.yml`
- `config/kafka.yml`
- `config/minio.yml`
- `config/mongodb.yml`
- `config/redis.yml`

**运行环境（已修改）**
- `Dockerfile`（`gomake` 版本更新至 `v0.0.15-alpha.11`）
- `docker-compose.yml`（本地编排内容大幅调整）
- `.gitignore`（新增本地目录/工具文件忽略）

---

### 4. 未提交新增文件

**已暂存新增（A）**
- `CLAUDE.md`

**未跟踪新增（??）**
- `scripts/docker_rebuild_run.sh`
- `scripts/docker_logs.sh`

---

### 5. 当前状态（基于 git）

- 工作区已修改文件：13 个
- 暂存新增文件：1 个
- 未跟踪新增文件：3 个

建议提交拆分：
1. `feat(msgtransfer): add Java MQ forwarding path and kafka config fields`
2. `chore(config): update local infra endpoints and credentials`
3. `chore(devops): add docker rebuild/log helper scripts`
4. `docs: add CLAUDE.md and commit logs`
