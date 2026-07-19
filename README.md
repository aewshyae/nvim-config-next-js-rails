# Neovim 軽量エディタ構成

## 目的

vim ベースの軽量なエディタ環境を、Neovim 本体 + 最小限のプラグイン構成で実現する。
シンタックスハイライト、ファイルツリー、ファジー検索・横断 grep、LSP によるコードジャンプ・補完、
Ruby on Rails 支援を備えつつ、プラグイン数を極力絞ることで軽快な起動・動作を保つ。

導入プラグインは以下の 7 つのみ(nvim-web-devicons は nvim-tree の依存として同梱)。

| 機能 | プラグイン |
|---|---|
| プラグイン管理 | lazy.nvim |
| シンタックスハイライト | nvim-treesitter(main ブランチ) |
| フォルダツリー | nvim-tree.lua |
| ファイル検索 / 横断 grep | fzf-lua |
| LSP 設定 | nvim-lspconfig |
| 補完 | blink.cmp |
| Rails 支援 | vim-rails |

LSP サーバ本体(vtsls, ruby-lsp)は Mason を使わず、OS のパッケージマネージャや npm/gem で
別途インストールする。

## 前提条件

以下のツールが事前にインストールされていること。

| ツール | 用途 | 確認コマンド |
|---|---|---|
| Neovim 0.11 以上 | 本体(`vim.lsp.config`/`vim.lsp.enable` を使用) | `nvim --version` |
| git | プラグイン取得 | `git --version` |
| C コンパイラ(cc/gcc/clang) | tree-sitter パーサのビルド | `cc --version` |
| tree-sitter-cli | tree-sitter パーサのビルド(npm 版不可) | `tree-sitter --version` / `brew install tree-sitter-cli` |
| ripgrep | 横断検索 | `rg --version` |
| fd | ファイル検索 | `fd --version` |
| fzf | fuzzy 選択 | `fzf --version` |
| Node.js 18+ | vtsls 実行 | `node --version` |
| vtsls | TS/JS LSP | `npm i -g @vtsls/language-server typescript` |
| ruby-lsp | Ruby LSP | `gem install ruby-lsp`(rbenv/mise 等で管理している Ruby に対して実行) |
| Nerd Font(任意) | ツリーのアイコン表示 | 未導入でも動作する |

macOS の場合、クリップボード連携(`"+`)は追加設定不要。Linux では `xclip` または
`wl-clipboard` が必要。

## 使い方

### ディレクトリ構成

```
~/.config/nvim/
├── init.lua                  -- leader設定 → config/* 読込 → lazy.nvim bootstrap
├── lazy-lock.json            -- lazy.nvim が生成するロックファイル(Git管理)
└── lua/
    ├── config/
    │   ├── options.lua       -- エディタオプション(netrw無効化含む)
    │   ├── keymaps.lua       -- プラグイン非依存のキーマップ
    │   └── autocmds.lua      -- 汎用autocmd(ヤンクハイライト等)
    └── plugins/               -- lazy.nvim のプラグイン定義(1ファイル1プラグイン)
        ├── treesitter.lua
        ├── finder.lua
        ├── tree.lua
        ├── lsp.lua
        ├── completion.lua
        └── rails.lua
```

### 起動

初回起動時に lazy.nvim が自動的にブートストラップされ、`lazy-lock.json` に記録された
バージョンのプラグインがインストールされる。

```sh
nvim
```

プラグインを最新化する場合:

```
:Lazy sync
```

### キーマップ

リーダーキーは `Space`。

| キー | 動作 |
|---|---|
| `<Esc>` (ノーマル) | 検索ハイライト解除 |
| `<C-h/j/k/l>` | ウィンドウ間移動 |
| `<leader>ff` | ファイル検索(fzf-lua) |
| `<leader>fg` | 横断 grep(live grep) |
| `<leader>fb` | バッファ一覧 |
| `<leader>fr` | 直前のピッカーを再開 |
| `<leader>fd` | ワークスペース診断一覧 |
| `<leader>/` | カレントバッファ内 grep |
| `<leader>e` | ファイルツリー開閉 |
| `<leader>E` | 現在ファイルをツリーで表示 |
| `gd` | LSP definition へジャンプ |
| `<leader>cf` | LSP フォーマット |
| `grn` / `grr` / `gra` / `gri` / `K` / `[d` / `]d` | Neovim 標準の LSP キーマップ(rename / references / code action / implementation / hover / 診断移動) |

### Rails プロジェクトでの利用

`ruby-lsp` が Rails アプリを検出すると `ruby-lsp-rails` が自動で組み込まれる
(`.ruby-lsp/` ディレクトリに Composed Bundle が生成される)。うまく認識されない場合は、
プロジェクトの Gemfile の `:development` グループに `gem "ruby-lsp-rails"` を明示的に追加する。

vim-rails により、以下のような操作が可能になる。

- `:A` — 現在のファイルに対応するテスト/スペックへ移動
- `:Econtroller <name>` — コントローラを開く
- `has_many` などの関連定義上で `gd` — 関連先モデルへジャンプ(ruby-lsp-rails 経由)

### トラブルシューティング

- **`:checkhealth`** で warning/error の有無を確認できる。本構成が使う機能(treesitter, lsp,
  clipboard 等)に関するエラーがなければ問題ない。
- **ruby-lsp が起動直後に落ちる場合**、多くは Neovim 設定ではなく Ruby 本体側の問題。
  `ruby-lsp` を Neovim の外で直接実行して再現するか確認し、再現する場合は Ruby のバージョンを
  疑う(rbenv/mise で別バージョンに切り替えてみる)。
- **起動が遅い場合**、`nvim --startuptime /tmp/st.log +q` でボトルネックを特定し、該当プラグインの
  遅延ロード設定(`event`/`cmd`/`keys`/`ft`)を見直す。
