# MapleMonoBZ

[Maple Mono](https://github.com/subframe7536/maple-font) v7 的个人定制构建。一套配置产出四套字体：宽度（NR / SL）× 提示（hinted / unhinted）。仓库只存放配置与 CI workflow，字体在 GitHub Actions 构建并发布到 [Releases](https://github.com/boze46/MapleMonoBZ/releases)。

## 产出

下载表格与 Release notes 中的同款，此处使用 `latest/download` 固定直链方便手动下载。Nix / Home Manager 请见下方 [Nix / Home Manager 安装](#nix--home-manager-安装)（通过 `flake.nix` + `sources.json` 固定具体 Release tag 与 hash，避免 `latest/download` 漂移导致 hash mismatch）。

只发布 NF-CN 静态 TTF（Nerd 图标 + 中文）。主链接为 hinted（≤1080p），括号内为 unhinted（≥2K）。

| 宽度 | TTF（NF-CN） |
| :--- | :---: |
| NR（550/1100） | [📦 下载](https://github.com/boze46/MapleMonoBZ/releases/latest/download/MapleMonoBzNLNR-NF-CN.zip) ([📦 unhinted](https://github.com/boze46/MapleMonoBZ/releases/latest/download/MapleMonoBzNLNR-NF-CN-unhinted.zip)) |
| SL（500/1000） | [📦 下载](https://github.com/boze46/MapleMonoBZ/releases/latest/download/MapleMonoBzNLSL-NF-CN.zip) ([📦 unhinted](https://github.com/boze46/MapleMonoBZ/releases/latest/download/MapleMonoBzNLSL-NF-CN-unhinted.zip)) |

## Nix / Home Manager 安装

本仓库提供 `flake.nix` 与 `sources.json`，CI 每次发布 Release 后会自动回写固定 tag 与 SRI hash。

### 1. 在 Home Manager `flake.nix` 中添加 input

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    maple-mono-bz.url = "github:boze46/MapleMonoBZ";
  };
}
```

### 2. 在 `home.nix` 中安装字体

同宽度只装一套（hinted / unhinted 族名相同），可选包：`nr`（默认）、`nr-unhinted`、`sl`、`sl-unhinted`。

```nix
{ pkgs, inputs, ... }:
{
  # 非 NixOS（如 CachyOS / Arch）必须开启，否则系统应用扫描不到 HM 字体
  fonts.fontconfig.enable = true;

  home.packages = [
    inputs.maple-mono-bz.packages.${pkgs.system}.nr # 或 nr-unhinted / sl / sl-unhinted
  ];
}
```

也提供 `overlays.default`，启用后可通过 `pkgs.maple-mono-bz.nr`（及 `nr-unhinted` / `sl` / `sl-unhinted`）引用。

### 3. 更新与验证

```bash
# 上游发版后更新 flake.lock
nix flake update maple-mono-bz
home-manager switch

# 验证字体已被 fontconfig 识别
fc-list : family style file | grep -i "Maple Mono"
```

## 基础信息

- 字体族名：`Maple Mono Bz NL NR` / `Maple Mono Bz NL SL`（上游会对 `BZ` 转 Title Case 为 `Bz`，并在关闭连字时追加 `NL`；NF、CN 变体与主字体同名，同宽度只装一套）
- 上游：subframe7536/maple-font v7 线，当前 v7.9（commit `5ee93150fbafe59dc805c2f64ad879fd14c3ce78`），workflow 可指定 ref
- 连字关闭（`enable_ligature: false`）；未使用 `--normal` 预设
- 原始 playground 导出记录见 [font.md](./font.md)，构建实际读取 [config.json](./config.json)

## Flavor 内容

相对上游默认配置的关键改动：

- `enable_ligature: false` — 关闭连字
- `nerd_font.mono: false` — Nerd Font 图标不强制单宽
- `cn.use_hinted: true` — hinted 构建中英文统一走 hinting；workflow 的 unhinted 构建把 `use_hinted` 与 `cn.use_hinted` 一起关掉
- `cn.narrow: false` — 保持中英 2:1 与等宽字体标志（开启会破坏 2:1 与等宽识别，slim 下还是上游 v7.9 的 no-op 分支）
- `width` 由 CI 按 matrix 注入 `narrow`（550/1100）或 `slim`（500/1000，Sarasa 同款字距）
- 冻结启用（`feature_freeze` 置 `enable`）：`cv01 cv02 cv03 cv07 cv10 cv33 cv34 cv35 cv36 cv40 cv43 cv61 cv62 cv64 cv96 cv97 cv98 ss01 ss02 ss04 ss05 ss06 ss07 ss08 zero`

<details>
<summary>完整 config.json</summary>

```json
{
  "$schema": "./source/schema.json",
  "family_name": "Maple Mono BZ",
  "use_hinted": true,
  "pool_size": 4,
  "enable_ligature": false,
  "ttfautohint_param": {},
  "github_mirror": "github.com",
  "infinite_arrow": null,
  "remove_tag_liga": false,
  "weight_mapping": {
    "thin": 100,
    "extralight": 200,
    "light": 300,
    "regular": 400,
    "medium": 500,
    "semibold": 600,
    "bold": 700,
    "extrabold": 800
  },
  "line_height": 1,
  "width": "narrow",
  "feature_freeze": {
    "cv01": "enable",
    "cv02": "enable",
    "cv03": "enable",
    "cv04": "ignore",
    "cv05": "ignore",
    "cv06": "ignore",
    "cv07": "enable",
    "cv08": "ignore",
    "cv09": "ignore",
    "cv10": "enable",
    "cv11": "ignore",
    "cv31": "ignore",
    "cv32": "ignore",
    "cv33": "enable",
    "cv34": "enable",
    "cv35": "enable",
    "cv36": "enable",
    "cv37": "ignore",
    "cv38": "ignore",
    "cv39": "ignore",
    "cv40": "enable",
    "cv41": "ignore",
    "cv42": "ignore",
    "cv43": "enable",
    "cv44": "ignore",
    "cv61": "enable",
    "cv62": "enable",
    "cv63": "ignore",
    "cv64": "enable",
    "cv65": "ignore",
    "cv66": "ignore",
    "cv96": "enable",
    "cv97": "enable",
    "cv98": "enable",
    "cv99": "ignore",
    "ss01": "enable",
    "ss02": "enable",
    "ss03": "ignore",
    "ss04": "enable",
    "ss05": "enable",
    "ss06": "enable",
    "ss07": "enable",
    "ss08": "enable",
    "ss09": "ignore",
    "ss10": "ignore",
    "ss11": "ignore",
    "zero": "enable"
  },
  "nerd_font": {
    "enable": true,
    "version": "3.4.0",
    "mono": false,
    "propo": false,
    "use_font_patcher": false,
    "glyphs": [
      "--complete"
    ],
    "extra_args": []
  },
  "cn": {
    "enable": true,
    "with_nerd_font": true,
    "fix_meta_table": true,
    "clean_cache": false,
    "narrow": false,
    "use_hinted": true,
    "use_static_base_font": true,
    "scale_factor": 1.0
  }
}
```

</details>

## 项目原理

- 仓库不含字体源码与产物，只有 `config.json` 和 [.github/workflows/build.yml](./.github/workflows/build.yml)。
- Actions 手动触发后：checkout 上游 → 跑 `scripts/patch-family-names.py` 打命名补丁 → 用本仓库 `config.json` 覆盖上游的 → matrix 并行构建 `narrow` / `slim` 两个宽度；每个宽度先全量构建 hinted 版（1080p），再把 `use_hinted` / `cn.use_hinted` 切为 `false`，用 `--archive --cache` 复用基字、只重打 NF-CN 的 `-unhinted` 变体（2K）。只归档 NF-CN 静态 TTF；纯拉丁 TTF / TTF-AutoHint / NF / Variable / OTF / WOFF2 只作为中间产物，不发布。
- 改配置：编辑 `config.json`（playground 导出后需同步；注意 v8 线导出为 `cjk` 结构，与 v7 不兼容）→ 提交 → 重跑 workflow；上游升级同理，改 `upstream_ref`。
- 本地构建：clone 上游 v7 分支，先跑 `python scripts/patch-family-names.py <上游目录>` 打命名补丁，覆盖 `config.json`，再 `pip install -r requirements.txt && python build.py --archive`。

## 上游鸣谢 / License

- [Maple Mono](https://github.com/subframe7536/maple-font)（@subframe7536）— 字体本体与构建脚本
- [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) — 图标字形
- [Source Han Sans](https://github.com/adobe-fonts/source-han-sans) 系 — CN 版中文字形（经 Maple Mono CN 基字）
- 派生字体与上游同样以 OFL-1.1 发布，见 [OFL.txt](https://github.com/subframe7536/maple-font/blob/v7/OFL.txt)
