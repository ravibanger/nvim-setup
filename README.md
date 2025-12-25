# Neovim 0.11 – Python & C/C++ Development + Debugging Setup

This repository contains a **minimal, working Neovim configuration** for:

- Python development with LSP + debugging
- C / C++ development with LSP, build, and debugging
- Automatic Debug UI (DAP UI)
- Highlighted current debugger execution line

⚠️ **This configuration works ONLY with Neovim 0.11 or newer**  
(It uses `vim.lsp.config`, which is not available in Neovim ≤ 0.10)

---

## Requirements

- Linux (tested on Ubuntu)
- Neovim **0.11+**
- Git
- Python 3
- gcc / g++

---

## Installing Neovim 0.11

### Recommended: Official AppImage

```bash
wget https://github.com/neovim/neovim/releases/download/v0.11.0/nvim.appimage
chmod +x nvim.appimage
sudo mv nvim.appimage /usr/local/bin/nvim
```

Verify installation:
```bash
nvim --version
```

---

## PATH Setup

If Neovim is installed in a custom location, add the following to  
`~/.bashrc` or `~/.bash_profile`:

```bash
export PATH="$HOME/bin:$PATH"
```

Reload the shell:
```bash
source ~/.bashrc
```
For MacOS Arm Silicon you can use the following command:

```
curl -LO https://github.com/neovim/neovim/releases/download/nightly/nvim-macos-arm64.tar.gz
tar xzf nvim-macos-arm64.tar.gz
./nvim-macos-arm64/bin/nvim
```
If it fails to start nvim run:
```
xattr -c ./nvim-macos-arm64/bin/nvim
```

Once nvim has started run the following command inside nvim
```
:MasonInstall pyright clangd debugpy codelldb
```

---

## Plugin Manager

This setup uses **lazy.nvim**, which is bootstrapped automatically.

Included components:
- LSP: `nvim-lspconfig`
- Completion: `nvim-cmp`
- Debugging: `nvim-dap`, `nvim-dap-ui`
- Tool installer: `mason.nvim`
- Theme: `tokyonight`

---

## Mason Tools (Install Once)

Inside Neovim, run:

```vim
:MasonInstall pyright clangd debugpy codelldb
```

Tools installed:
- **pyright** – Python language server
- **clangd** – C/C++ language server
- **debugpy** – Python debugger
- **codelldb** – C/C++ debugger

---

## Python Debugging Example

### Example file: `test.py`

```python
x = 10
y = 20
print(x + y)
```

### Steps

1. Open the file:
   ```bash
   nvim test.py
   ```
2. Set a breakpoint: `,b`
3. Start debugging: `F5`
4. Step through code: `F10`, `F11`
5. Evaluate variable under cursor: `,de`

The Debug UI opens automatically.

---

## C / C++ Debugging Example

### Example file: `main.cpp`

```cpp
#include <iostream>

int main() {
    int a = 5, b = 7;
    std::cout << a + b << std::endl;
}
```

### Steps

1. Open the file:
   ```bash
   nvim main.cpp
   ```
2. Compile:
   - Press `F9`
   - Generates `main.out`
3. Set a breakpoint: `,b`
4. Start debugging: `F5`

The debugger automatically launches `./main.out`.

---

## Keybindings

Leader key: `,`

### Debugging

| Action | Key |
|------|-----|
| Toggle breakpoint | `,b` |
| Continue | `F5` |
| Step over | `F10` |
| Step into | `F11` |
| Step out | `F12` |
| Compile File | `F9` |
| Toggle DAP UI | `,du` |
| Evaluate expression | `,de` |

### C / C++

| Action | Key |
|------|-----|
| Compile current file | `F9` |

---

## Debug UI Behavior

- Opens automatically when debugging starts
- Closes automatically when debugging ends
- Current execution line is highlighted
- Execution marker shown in the sign column

---

## Notes

- C/C++ files are compiled with `-g -O0`
- Executable name format: `<filename>.out`
- Designed to be minimal, stable, and reproducible
- **Requires Neovim 0.11+**

---

## License

MIT
