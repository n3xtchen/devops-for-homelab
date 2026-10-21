#!/usr/bin/env python3
"""把 run/ 里的 brew 快照渲染成依赖盘点。

    ./snapshot.sh                # 先抓快照（只读）
    ./build.py                   # 再渲染，产出全部落在 run/

产出：
    run/report.md        分类文字报告（A1/A2/B1/B2 + 处置建议）
    run/categories.tsv   逐包明细，便于自己透视
    run/graph.html       离线自包含交互式依赖图（浏览器直接打开）

判定口径（两份图，见同目录 classification.md）：
    安装记录图  每个 keg 的 tab 里 runtime_dependencies（declared_directly=true 视作直连边）
                装机时真正链接了什么，brew autoremove 用的就是这套
    当前元数据图 formula 现在的 dependencies
                今天重装会需要什么；cask → formula 依赖不在这张图里
"""

from __future__ import annotations

import argparse
import csv
import datetime
import json
import math
import os
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))

CAT_LABEL = {
    "A1": "顶层工具（主动装 · 无人依赖）",
    "A2": "主动装 · 同时是别人的底座",
    "B1": "纯底座（依赖身份 · 仍被需要）",
    "B2": "无人需要（历史残留）",
}

CAT_ADVICE = {
    "A1": "删了不影响任何别的包，只取决于你还用不用",
    "A2": "被别的包依赖，动之前先看反向依赖",
    "B1": "别动",
    "B2": "回收前先重链消费者，见 classification.md",
}


def load(run_dir: str) -> tuple[dict, dict]:
    info_p = os.path.join(run_dir, "brew_info.json")
    if not os.path.exists(info_p):
        sys.exit(
            f"build: 缺 {info_p}\n"
            f"       先跑 {os.path.join(HERE, 'snapshot.sh')}"
        )
    info = json.load(open(info_p))
    cask_p = os.path.join(run_dir, "brew_casks.json")
    casks = json.load(open(cask_p)) if os.path.exists(cask_p) else {"casks": []}
    return info, casks


def build_model(info: dict, casks: dict, all_casks: bool = False) -> dict:
    F = {x["name"]: x for x in info["formulae"]}
    inst = set(F)

    # formula 改名/别名要归一，否则历史 keg 会指到一个不存在的名字
    alias = {}
    for n, x in F.items():
        for a in x.get("aliases", []):
            alias[a] = n
        for a in x.get("oldnames", []):
            alias[a] = n

    def norm(n: str) -> str:
        n = n.split("/")[-1]
        return alias.get(n, n)

    A = defaultdict(set)  # 安装记录图
    B = defaultdict(set)  # 当前元数据图
    for n, x in F.items():
        for r in x["installed"][0].get("runtime_dependencies") or []:
            if r.get("declared_directly"):
                t = norm(r["full_name"])
                if t in inst and t != n:
                    A[n].add(t)
        for t in x.get("dependencies") or []:
            t = norm(t)
            if t in inst and t != n:
                B[n].add(t)

    def rev(g):
        r = defaultdict(set)
        for n, ds in g.items():
            for t in ds:
                r[t].add(n)
        return r

    rA, rB = rev(A), rev(B)

    def closure(g, n):
        seen, st = set(), list(g[n])
        while st:
            m = st.pop()
            if m in seen:
                continue
            seen.add(m)
            st.extend(g[m])
        return seen

    cdeps = defaultdict(list)  # formula → 依赖它的 cask
    cask_deps = {}  # cask token → 它声明且已装的 formula 依赖
    for c in casks.get("casks", []):
        deps = sorted(
            {t for t in (norm(f) for f in (c.get("depends_on") or {}).get("formula") or []) if t in inst}
        )
        if not deps and not all_casks:
            continue
        cask_deps[c["token"]] = deps
        for f in deps:
            cdeps[f].append(c["token"])

    onreq = {n for n in inst if F[n]["installed"][0]["installed_on_request"]}

    def category(n: str) -> str:
        if n in onreq:
            return "A1" if not rA[n] else "A2"
        # 依赖身份：安装记录、当前元数据和 cask 声明都已经没人要 → 残留
        needed = rA[n] or rB[n] or cdeps[n]
        return "B1" if needed else "B2"

    rows = []
    for n in sorted(inst):
        rdep = len(rA[n])
        rows.append(
            {
                "formula": n,
                "category": category(n),
                "on_request": n in onreq,
                "direct_dependents": rdep,
                "transitive_dependents": len(closure(rA, n)),
                "transitive_deps": len(closure(A, n)),
                "direct_deps": len(A[n]),
                "cask_dependents": ",".join(cdeps.get(n, [])),
                "desc": (F[n].get("desc") or "").strip(),
                # 节点半径：被依赖越多越大，封顶避免几个巨型枢纽吃掉画布
                "r": round(3.5 + min(11.0, math.sqrt(rdep) * 2.8), 2),
            }
        )

    return {
        "rows": rows,
        "links": sorted({(n, t) for n in inst for t in A[n]}),
        "cask_deps": cask_deps,
        "A": A,
        "rA": rA,
    }


def write_tsv(run_dir: str, rows: list[dict]) -> str:
    p = os.path.join(run_dir, "categories.tsv")
    cols = [
        "formula",
        "category",
        "on_request",
        "direct_dependents",
        "transitive_dependents",
        "transitive_deps",
        "direct_deps",
        "cask_dependents",
        "desc",
    ]
    with open(p, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=cols, delimiter="\t", extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)
    return p


def write_report(run_dir: str, rows: list[dict], n_links: int, n_casks: int = 0) -> str:
    by = defaultdict(list)
    for r in rows:
        by[r["category"]].append(r)
    A1, A2, B1, B2 = by["A1"], by["A2"], by["B1"], by["B2"]

    o = []
    w = o.append
    w("# Homebrew 依赖盘点")
    w("")
    w(f"共 **{len(rows)}** 个 formula · {n_links} 条 formula 间依赖边"
      f"{f' · {n_casks} 个 cask 节点' if n_casks else ''} · "
      f"生成于 {datetime.datetime.now():%Y-%m-%d %H:%M}")
    w("")
    w("交互式依赖图：`run/graph.html`（自包含，浏览器直接打开）。逐包明细：`run/categories.tsv`。")
    w("")
    w("## 分类总表")
    w("")
    w("| 类别 | 数量 | 处置 |")
    w("| --- | ---: | --- |")
    for k in ("A1", "A2", "B1", "B2"):
        w(f"| {k} {CAT_LABEL[k]} | {len(by[k])} | {CAT_ADVICE[k]} |")
    w("")
    w("## B2 真·无人需要（formula 与 cask 都不需要）")
    w("")
    if B2:
        w("| 包 | 说明 |")
        w("| --- | --- |")
        for r in B2:
            w(f"| {r['formula']} | {r['desc']} |")
    else:
        w("没有。")
    w("")
    w("## 仅被 cask 需要的 formula")
    w("")
    w("没有任何 formula 依赖它，但有 cask 声明了它，所以不能算残留。")
    w("")
    only_cask = [r for r in rows if r["cask_dependents"] and r["direct_dependents"] == 0]
    if only_cask:
        w("| formula | 依赖它的 cask |")
        w("| --- | --- |")
        for r in only_cask:
            w(f"| {r['formula']} | {r['cask_dependents'].replace(',', '、')} |")
    else:
        w("没有。")
    w("")
    w("## A2 主动装但也是底座（按直接被依赖数）")
    w("")
    w("| 包 | 直接被依赖 | 传递被依赖 | 说明 |")
    w("| --- | ---: | ---: | --- |")
    for r in sorted(A2, key=lambda x: -x["direct_dependents"]):
        w(f"| {r['formula']} | {r['direct_dependents']} | {r['transitive_dependents']} | {r['desc']} |")
    w("")
    w("## B1 纯底座（按直接被依赖数，前 40）")
    w("")
    w("| 包 | 直接被依赖 | 传递被依赖 |")
    w("| --- | ---: | ---: |")
    for r in sorted(B1, key=lambda x: -x["direct_dependents"])[:40]:
        w(f"| {r['formula']} | {r['direct_dependents']} | {r['transitive_dependents']} |")
    w("")
    w("## A1 顶层工具全表")
    w("")
    w(", ".join(sorted(r["formula"] for r in A1)))
    w("")

    p = os.path.join(run_dir, "report.md")
    open(p, "w").write("\n".join(o) + "\n")
    return p


def write_graph(
    run_dir: str, rows: list[dict], links: list[tuple[str, str]], cask_deps: dict[str, list[str]]
) -> str:
    tpl_p = os.path.join(HERE, "graph.html.tpl")
    tpl = open(tpl_p).read()
    stamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M")
    nodes = [
        {
            "id": r["formula"],
            "cat": r["category"],
            "onreq": r["on_request"],
            "rdep": r["direct_dependents"],
            "tdep": r["transitive_dependents"],
            "dep": r["direct_deps"],
            "casks": [c for c in r["cask_dependents"].split(",") if c],
            "desc": r["desc"],
            "r": r["r"],
        }
        for r in rows
    ]
    # cask 也是节点：没有它们，被 cask 钉住的 formula 会看起来没任何人需要
    cask_links = []
    for token, deps in sorted(cask_deps.items()):
        nodes.append(
            {
                "id": token,
                "cat": "C",
                "onreq": False,
                "rdep": len(deps),
                "tdep": 0,
                "dep": len(deps),
                "casks": [],
                "desc": f"cask · 依赖 {len(deps)} 个已装 formula" if deps else "cask · 未声明 formula 依赖",
                "r": round(4.0 + min(7.0, 1.8 * len(deps)), 2),
            }
        )
        cask_links += [(token, f) for f in deps]

    data = {
        "generated": stamp,
        "nodes": nodes,
        "links": links + cask_links,
        "stats": {
            "formula": len(rows),
            "links": len(links),
            "cask": len(cask_deps),
            "cask_links": len(cask_links),
        },
    }
    sub = f"{len(rows)} 个 formula · {len(links)} 条依赖边"
    if cask_deps:
        sub += f" · {len(cask_deps)} 个 cask（{len(cask_links)} 条）"
    sub += f" · 生成于 {stamp}"
    html = (
        tpl.replace("__DATA__", json.dumps(data, ensure_ascii=False, separators=(",", ":")))
        .replace("__SUBTITLE__", sub)
        .replace("__GENERATED_AT__", stamp)
    )
    p = os.path.join(run_dir, "graph.html")
    open(p, "w").write(html)
    return p


def main() -> int:
    ap = argparse.ArgumentParser(description="渲染 Homebrew 依赖盘点")
    ap.add_argument(
        "--run-dir",
        default=os.path.join(HERE, "run"),
        help="快照与产物的目录（默认本目录下的 run/）",
    )
    ap.add_argument(
        "--all-casks",
        action="store_true",
        help="把没有声明 formula 依赖的 cask 也画进图（默认只画有边的）",
    )
    args = ap.parse_args()
    run_dir = os.path.abspath(args.run_dir)
    os.makedirs(run_dir, exist_ok=True)

    info, casks = load(run_dir)
    model = build_model(info, casks, all_casks=args.all_casks)
    rows, links, cask_deps = model["rows"], model["links"], model["cask_deps"]

    tsv = write_tsv(run_dir, rows)
    md = write_report(run_dir, rows, len(links), len(cask_deps))
    html = write_graph(run_dir, rows, links, cask_deps)

    counts = defaultdict(int)
    for r in rows:
        counts[r["category"]] += 1
    n_cask_links = sum(len(v) for v in cask_deps.values())
    print(
        f"build: {len(rows)} 个 formula，{len(links)} 条 formula 边"
        f"，{len(cask_deps)} 个 cask 节点 / {n_cask_links} 条 cask 依赖"
    )
    for k in ("A1", "A2", "B1", "B2"):
        print(f"  {k} {CAT_LABEL[k]}: {counts[k]}")
    for p in (html, md, tsv):
        print(f"  → {p}")
    b2 = [r["formula"] for r in rows if r["category"] == "B2"]
    if b2:
        print(f"  B2 待处理: {', '.join(b2)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
