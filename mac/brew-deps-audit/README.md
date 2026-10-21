# Homebrew 依赖盘点

把本机的 formula 分成四类——**主动装的顶层工具 / 工具兼底座 / 纯底座 / 历史残留**，并产出一张离线可交互的依赖图。用于决定"哪些包能删""某个包为什么还在"这类问题。

判定口径（两份图为什么必须分开看）、cask 依赖盲区、以及回收 B2 时的坑，都在 [classification.md](classification.md)。

## 用法

两条命令，只读，不装不删：

```bash
./snapshot.sh     # brew → run/brew_info.json + brew_casks.json + installed.txt
./build.py        # run/* → run/report.md + run/categories.tsv + run/graph.html
```

产物全部落在 `run/`（已 gitignore），脚本本身进版本库。`snapshot.sh --run-dir DIR` / `build.py --run-dir DIR` 可以把产物挪到别处；`build.py --all-casks` 会把没有声明 formula 依赖的 cask 也画进图（默认只画有边的，否则一堆孤立紫点）；`build.py` 缺快照时会直接提示先跑 `snapshot.sh`，不会拿空数据硬渲染。

`snapshot.sh` 抓快照时设了 `HOMEBREW_NO_AUTO_UPDATE=1`，要的是**本机现状**而不是上游最新元数据；抓完先校验结构再覆盖，避免半截 JSON 顶掉上一次的好快照。

## 四个类别

| 类别 | 判定 | 含义 |
| --- | --- | --- |
| A1 | 主动装 · 无人依赖 | 真正的顶层工具，删了不影响别的包 |
| A2 | 主动装 · 有人依赖 | 既是工具又是底座，其中一部分其实是为编译而装的纯库 |
| B1 | 依赖身份 · 有人依赖 | 活底座，别动 |
| B2 | formula 和 cask 都无人依赖 | 历史残留，可回收 |
| C | cask 本身 | 作为节点画进图，边指向它声明且已装的 formula |

关键区分是**两份图**：安装记录图（keg 里 `runtime_dependencies`）说装机那一刻真正链接了什么，`brew autoremove` 认的是它；当前元数据图（`dependencies`）说今天重装会需要什么。两者之差就是升级残留。

还有**第三份事实**：cask 对 formula 的依赖（`depends_on formula:`）。它不出现在任何 formula 的 `dependencies` 里，只靠前两份图判断会把"被 cask 钉住"的包误判成残留。所以 cask 也是图里的节点，`B2` 的判定必须在"没有 formula 依赖它"之外，再加一条"也没有 cask 声明它"。本机实测：`python@3.13` 无任何 formula 依赖，但 cask `gcloud-cli` 声明了它，因此它属于 `B1` 而不是 `B2`，报告的"仅被 cask 需要的 formula"一节会单独列出来。

## 回收 B2 的顺序

不要直接 `brew uninstall`，消费者的 keg 里还留着指向它的路径。**先重链消费者，再回收**：

1. `grep -RIl "opt/<pkg>/" "$(brew --cellar)"` 找出真实引用它的文件。
2. `brew reinstall <消费者...>` 让它们指向新版本。
3. `brew autoremove -n` 看计划，再 `brew autoremove`。
4. 被重装的 `brew services` 要 `brew services restart`，否则跑的还是已删除的旧 inode。

`brew outdated` 报空并不代表不用重装：上游只改依赖、不 bump revision 时，这些包永远停在旧 python 上，只有 `brew reinstall` 会重链。

## 依赖图

`run/graph.html` 是自包含单文件（无 CDN、无外部请求），Canvas 手写力导向布局，浏览器直接打开：

- 点节点看它的直接依赖 / 直接被依赖 / 上下游总影响面；画布上蓝线表示"它需要谁"、黄线表示"谁需要它"
- 紫色节点是 cask，边指向它声明且已装的 formula；点它同样能看上下游
- 悬停：不用点选就显示它**和它直接邻居**的名字，其余标签收起
- 选中：**全部名称一起亮出来**，上游蓝字、下游琥珀字，无关节点压暗且不标名字
- 两种模式下标签都沿"远离焦点节点"的方向排布，密集区也不容易糊成一团
- 「表格视图」按 A1/A2/B1/B2/C 分节列出全部节点，点表头改排序（默认按直接被依赖数降序），点任意行回到图里选中并居中；搜索框在表格里同样过滤
- 双击节点只留它和全部上下游，滚轮缩放，节点可拖动摆位
- 搜索框回车定位，图例可开关类别，`只看顶层` 只留 A1+A2 及其直接依赖
- `标签` 在 自动 / 全部 / 关闭 之间切换

节点半径 = 直接被依赖数，所以 `openssl@4`、`gettext`、`libpng` 这些引力中心一眼可见。布局会先预热几百步再入场，打开即稳定形态。改布局或配色改 `graph.html.tpl` 里的占位符 `__DATA__` / `__SUBTITLE__` / `__GENERATED_AT__` 由 `build.py` 替换。

## 已知限制

- 判断不了"某个顶层工具最近还用不用"：APFS 上 `atime == mtime`，访问时间不更新。A1 那批只能人工过。
- cask 只画它对 formula 的声明依赖，cask 之间的依赖（`depends_on cask:`）暂不画。想看 cask 清单用 `brew list --cask`。
- 36 个已装 cask 里只有 1 个声明了 formula 依赖，所以默认图里只有 1 个紫色节点；要全画用 `--all-casks`。
- `brew list` 的条目数会比 `brew info` 多，差的是 Cellar 里遗留的旧名符号链接（如 `huggingface-cli -> hf`）。以 `snapshot.sh` 报的数字为准。
