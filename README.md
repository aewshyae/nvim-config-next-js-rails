# Neovim 軽量エディタ構成

## 目的

vim ベースの軽量なエディタ環境を、Neovim 本体と最小限のプラグイン構成で実現する。

シンタックスハイライト、ファイルツリー、ファジー検索、横断 grep、LSP によるコードジャンプと補完、
Ruby on Rails 支援を備えつつ、プラグイン数を絞ることで軽快な起動と動作を保つ。

導入プラグインは以下の 7 つのみとする(nvim-web-devicons は nvim-tree の依存として同梱)。

| 機能 | プラグイン |
|---|---|
| プラグイン管理 | lazy.nvim |
| シンタックスハイライト | nvim-treesitter(main ブランチ) |
| フォルダツリー | nvim-tree.lua |
| ファイル検索、横断 grep | fzf-lua |
| LSP 設定 | nvim-lspconfig |
| 補完 | blink.cmp |
| Rails 支援 | vim-rails |

LSP サーバ本体(vtsls、ruby-lsp)は Mason を使わず、OS のパッケージマネージャや npm、gem で
別途インストールする。

## 前提条件

以下のツールが事前にインストールされていること。

| ツール | 用途 | 確認コマンド |
|---|---|---|
| Neovim 0.11 以上 | 本体。`vim.lsp.config` と `vim.lsp.enable` を使う | `nvim --version` |
| git | プラグイン取得 | `git --version` |
| C コンパイラ(cc、gcc、clang のいずれか) | tree-sitter パーサのビルド | `cc --version` |
| tree-sitter-cli | tree-sitter パーサのビルド(npm 版は不可) | `tree-sitter --version`。未導入なら `brew install tree-sitter-cli` |
| ripgrep | 横断検索 | `rg --version` |
| fd | ファイル検索 | `fd --version` |
| fzf | fuzzy 選択 | `fzf --version` |
| Node.js 18 以上 | vtsls の実行 | `node --version` |
| vtsls | TypeScript/JavaScript の LSP | `npm i -g @vtsls/language-server typescript` |
| ruby-lsp | Ruby の LSP | `gem install ruby-lsp`。rbenv や mise で管理している Ruby に対して実行する |
| Nerd Font | ツリーのアイコン表示。任意 | 未導入でも動作する |

macOS ではクリップボード連携(`"+`)に追加設定は要らない。Linux では `xclip` か
`wl-clipboard` が必要になる。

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

プラグインを最新化するときは、Neovim 内で次を実行する。

```
:Lazy sync
```

### キーマップ

リーダーキーは `Space` に割り当ててある。

| キー | 動作 |
|---|---|
| `<Esc>`(ノーマルモード) | 検索ハイライトを解除する |
| `<C-h/j/k/l>` | ウィンドウ間を移動する |
| `<leader>ff` | ファイルを検索する(fzf-lua) |
| `<leader>fg` | 横断 grep を実行する(live grep) |
| `<leader>fb` | バッファ一覧を開く |
| `<leader>fr` | 直前のピッカーを再開する |
| `<leader>fd` | ワークスペースの診断一覧を開く |
| `<leader>/` | カレントバッファ内を grep する |
| `<leader>e` | ファイルツリーを開閉する |
| `<leader>E` | 現在のファイルをツリーで表示する |
| `gd` | LSP の definition へジャンプする |
| `<leader>cf` | LSP でフォーマットする |
| `grn`、`grr`、`gra`、`gri`、`K`、`[d`、`]d` | Neovim 標準の LSP キーマップ(rename、references、code action、implementation、hover、診断移動) |

### Rails プロジェクトでの利用

ruby-lsp が Rails アプリを検出すると、ruby-lsp-rails が自動で組み込まれる。
このとき `.ruby-lsp/` ディレクトリに Composed Bundle が生成される。
うまく認識されない場合は、プロジェクトの Gemfile の `:development` グループに
`gem "ruby-lsp-rails"` を明示的に追加する。

vim-rails により、次のような操作が可能になる。

- `:A`(現在のファイルに対応するテストやスペックへ移動する)
- `:Econtroller <name>`(コントローラを開く)
- `has_many` などの関連定義上での `gd`(ruby-lsp-rails 経由で関連先モデルへジャンプする)

### トラブルシューティング

`:checkhealth` で warning や error の有無を確認できる。本構成が使う機能(treesitter、lsp、
clipboard など)に関するエラーがなければ問題ない。

ruby-lsp が起動直後に落ちる場合、原因の多くは Neovim の設定ではなく Ruby 本体側にある。
ruby-lsp を Neovim の外で直接実行して同じ症状が再現するか確認し、再現するなら Ruby の
バージョンを疑う(rbenv や mise で別バージョンに切り替えて試す)。

起動が遅いと感じたときは、次のコマンドでボトルネックを特定できる。

```sh
nvim --startuptime /tmp/st.log +q
```

該当するプラグインの遅延ロード設定(`event`、`cmd`、`keys`、`ft`)を見直す。
