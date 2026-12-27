# Potion for Zed

[Potion](https://github.com/potion-language/potion) support for the [Zed](https://zed.dev) editor: syntax highlighting,
formatting, live compiler errors and warnings, completion, go-to-definition, references and rename.

| Directory | What it is |
|---|---|
| `potion/` | The language and its [grammar](https://github.com/potion-language/tree-sitter-potion). It has no Rust code and installs right away. |
| `potion-lsp/` | Starts the language server, `potion-lsp`. It is written in Rust and compiled to WebAssembly, so it needs rustup. |
| `sync.sh` | Copies the grammar's queries into `potion/` and points the extension at the grammar's last commit. |

What the server and the formatter do is described [next to their code](https://github.com/potion-language/potion/blob/main/editors/README.md).

## Installation

### 1. Install the tools

In a clone of [potion](https://github.com/potion-language/potion):

```bash
cargo install --path editors/potion-fmt --root ~/.local
```

```bash
cargo install --path editors/potion-lsp --root ~/.local
```

`~/.local/bin` must be on your `PATH`. The Zed extension also looks for `~/.local/bin/potion-lsp` directly when the binary is not on Zed's `PATH`.

### 2. Highlighting

In Zed, open Extensions (`cmd-shift-x`), choose **Install Dev Extension** and select the `potion` folder.

`.potion` files are now highlighted. Indentation, bracket matching, the outline (`cmd-shift-o`) and line comments (`cmd-/`) work too.

### 3. Language server

Zed compiles extensions that contain Rust to the `wasm32-wasip2` target, which needs rustup. Homebrew's `rust` package does not include that target.

```bash
brew install rustup
```

```bash
export PATH="$(brew --prefix rustup)/bin:$PATH"   # also add this line to ~/.zshrc
```

```bash
rustup default stable && rustup target add wasm32-wasip2
```

Restart Zed, then choose **Install Dev Extension** again and select `potion-lsp`.

### 4. Formatting

With the language server installed, **Format** (`cmd-shift-i`) and format on save use `potion-fmt` through the server. To format on save, add this to Zed's settings (`cmd-,`):

```json
"languages": {
  "Potion": {
    "format_on_save": "on"
  }
}
```

Without the language server, run `potion-fmt` as an external formatter instead:

```json
"languages": {
  "Potion": {
    "formatter": { "external": { "command": "potion-fmt", "arguments": [] } },
    "format_on_save": "on"
  }
}
```

## Highlighting and editing

- Highlighting for the whole language: modules, `pure` and `export`, `namespace` and `use`, `extern` and `extern elixir` modules with `as` aliases, `unchecked`, Elixir names ending in `?` or `!`, casts such as `(int) x`, atoms, strings with escapes, lists, tuples and maps, spreads, union types, generics (`function first<T>(...)`, `type Pair<T> = ...`, `Result<int, string>`) and `type` declarations, `match` with guards, `?`, `let ... else`, all patterns, and the built-in types.
- Indentation, bracket matching, auto-closing brackets and quotes.
- An outline of modules and functions, with signatures.
- Text objects for functions and comments, for Vim mode.

- `potion.lock` is coloured as TOML, with the grammar of Zed's TOML extension.

## After changing the grammar

Zed fetches the commit named by `rev` in `potion/extension.toml` from GitHub, so a change reaches
it only after a push. With the grammar cloned next to this repository:

```bash
cd ../tree-sitter-potion
npx tree-sitter generate && npx tree-sitter test
git add . && git commit -m "Describe the change" && git push
../zed-potion/sync.sh
```

Commit what `sync.sh` changed here, then click **Rebuild** on Potion in Zed's Extensions.

## Troubleshooting

- **Logs:** run `zed: open log` from the command palette, or read `~/Library/Logs/Zed/Zed.log`.
- **"Failed to install dev extension: compiling Rust extension":** rustup or the `wasm32-wasip2` target is missing (see step 3). Restart Zed after installing it, so Zed sees the new `PATH`.
- **No diagnostics or completion:** check that `potion-lsp` is on your `PATH` or in `~/.local/bin`, then run `editor: restart language server`.
- **Highlighting does not match the newest syntax:** push the grammar, run `sync.sh`, then click **Rebuild** on the Potion extension.
- **Zed cannot fetch the grammar:** `rev` must be a commit that is on GitHub. Push the grammar and run `sync.sh` again.
- **New syntax is reported as an error:** the installed `potion-lsp` is older than the compiler. Reinstall it with `--force`.
