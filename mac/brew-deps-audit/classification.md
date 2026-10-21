# 判定口径与处置流程

改这套脚本、或结果和 `brew` 自己说的不一致时，先读这一份。

## 为什么要两份图

Homebrew 里没有一个字段能直接回答"这个包是我要的还是别人要的"，必须拼两套事实：

| 图 | 数据来源 | 回答的问题 | `brew` 自己的用法 |
| --- | --- | --- | --- |
| 安装记录图 | 每个 keg 的 `INSTALL_RECEIPT.json` 里 `runtime_dependencies` | 装机那一刻真正链接了什么 | `brew autoremove`、`brew uses --installed` |
| 当前元数据图 | `brew info --json=v2` 里 formula 的 `dependencies` | 今天重装会需要什么 | `brew outdated`、`brew deps` |

两份图会不一致，而且**不一致本身比任何一份都有信息量**：某个包装进来时依赖过 A，现在上游已经改成依赖 B，那 A 就成了升级残留。

`runtime_dependencies` 是**传递闭包**，所以建图时只取 `declared_directly: true` 的条目当边，否则每条边都会变成全连接，直径算出来没有意义。

## 四个类别

| 类别 | 判定 | 含义 |
| --- | --- | --- |
| A1 | `installed_on_request=true` 且安装记录图里无人依赖 | 真正的顶层工具，删掉不影响任何别的包 |
| A2 | `installed_on_request=true` 且有人依赖 | 既是你的工具，又是别人的底座 |
| B1 | `installed_on_request=false` 且安装记录图里有人依赖 | 活底座 |
| B2 | 两份图里无人依赖，且没有 cask 声明它 | 历史残留 |

`installed_on_request` 是 `brew leaves` 的底层字段，也是唯一"用户意图"的原始信号。但它只记录**当年**的意图，所以 A2 里混着一批"其实是为了编译或绕 keg-only 才装的"纯库——识别方法是看 `opt/<name>/bin` 是否为空，见 `build.py` 不直接判定，只看 `run/categories.tsv` 的反向依赖列。

## cask 的依赖不在 formula 图里

这是最容易误判的地方：`brew info --json=v2 --installed` 只返回 formula，**cask 对 formula 的依赖（`depends_on formula:`）不会出现在任何 formula 的 `dependencies` 里**。所以 `run/brew_casks.json` 必须一起抓，否则会把被 cask 钉住的包算成残留。

因此 cask 也作为节点进图（类别 `C`）：

- 边只有 cask → 它声明且**已装**的 formula。声明了但没装的 formula 不建边，否则会凭空多出节点。
- 默认只画"有边"的 cask；`build.py --all-casks` 才把没声明 formula 依赖的 cask 也画进来。
- 分类上，`B2` 要求"没有 formula 依赖它"**且**"没有 cask 声明它"。只被 cask 需要的 formula 归 `B1`，报告的"仅被 cask 需要的 formula"一节单独列出，避免它藏在一百多个底座里看不见。

实测案例：`python@3.13` 在两份 formula 图里都无人依赖，看着像残留，实际是 cask `gcloud-cli` 声明的依赖，而且 cask 的最新版仍然声明它——这种情况升 cask 也放不掉，只能记录为"被 cask 钉住"。

## 处置流程

B2 不能直接 `brew uninstall`，因为消费者的 keg 里还留着指向它的路径。顺序必须是"先重链消费者，再回收"：

```bash
# 1. 找到谁还在真引用它（grep 整棵 Cellar，别只看元数据）
grep -RIl "opt/python@3.12/" /opt/homebrew/Cellar

# 2. 重装消费者，让它的 keg 指向新的 python/库版本
brew reinstall <消费者...>

# 3. 这时 autoremove 才看得见这些孤儿
brew autoremove -n      # 先看计划
brew autoremove

# 4. 被重装过的 brew services 要重启，否则跑的还是已删除的旧 inode
brew services restart <服务>
```

三个坑：

- **`brew outdated` 报空不代表不用重装。** 上游只改了依赖、没 bump revision 时，这些包会永远停在旧 python 上，`brew upgrade` 一辈子不会动它们，只有 `brew reinstall` 会重链。
- **删旧版 python 的 keg 之前要看实际引用文件**：`s3cmd` 的 `libexec/bin/python` 是符号链接，`git-filter-repo` 的 shebang 直接写死路径，两处都不在 `dependencies` 里体现为"能不能删"。
- **重装过的服务必须重启。** 重装会把旧二进制从磁盘删掉，但已启动的进程还持有旧 inode；`lsof -p <pid>` 能看到它跑的是 `Cellar/<pkg>/<旧版本>/` 里的文件。

## 别名归一

`brew list` 里会出现 `huggingface-cli`、`rustup-init` 这类旧名，它们其实是 `hf`、`rustup` 的 `oldnames`/`aliases`。历史 keg 的 `runtime_dependencies` 记的是旧名，不归一会凭空多出一批不存在的节点。`build.py` 里用 aliases ∪ oldnames 做映射。

不归一还会让**总数对不上**：Cellar 里留着 `huggingface-cli -> hf`、`rustup-init -> rustup` 这种符号链接，`brew list --formula` 会把它们当两个包数（实测 275），而 `brew info` 只认新名（273）。差的就是这些链接，`snapshot.sh` 会把它们点出来。

## 不要用 atime 判断"还在不在用"

本机 APFS 上 `atime == mtime`（访问时间不更新），拿不到"最后一次使用时间"。想精简 A1 那批顶层工具，只能人工过一遍，脚本不提供这个判断。
