------------------------------------------------------------
-- BASIC SETTINGS
------------------------------------------------------------
vim.g.mapleader = ","
vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true

------------------------------------------------------------
-- BOOTSTRAP lazy.nvim
------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

------------------------------------------------------------
-- PLUGINS
------------------------------------------------------------
require("lazy").setup({

  -- LSP + completion
  { "neovim/nvim-lspconfig" },
  { "williamboman/mason.nvim" },
  { "williamboman/mason-lspconfig.nvim", dependencies =  { "williamboman/mason.nvim" },},

  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },

  -- DAP
  { "nvim-neotest/nvim-nio" },
  { "mfussenegger/nvim-dap" },
  { "nvim-neotest/nvim-nio" },

  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
  },
  { "folke/tokyonight.nvim" },
})
vim.cmd("colorscheme tokyonight")

------------------------------------------------------------
-- MASON
------------------------------------------------------------
require("mason").setup()

--require("mason-lspconfig").setup({
--  ensure_installed = { "pyright" },
--})

require("mason-lspconfig").setup({
  ensure_installed = { "pyright", "clangd" },
})


---- Below does not work with NVIM 0.10 or lesser. Needs only 0.11
--require("mason-lspconfig").setup_handlers({
--  function(server)
--    lspconfig[server].setup({})
--  end,
--
--  -- Optional clangd custom config
--  ["clangd"] = function()
--    lspconfig.clangd.setup({
--      cmd = { "clangd", "--background-index", "--clang-tidy" },
--      filetypes = { "c", "cpp", "objc", "objcpp" },
--    })
--  end,
--})
------------------------------------------------------------
-- PYTHON LSP (CODE COMPLETION)
------------------------------------------------------------
--local lspconfig = require("lspconfig")
--local capabilities = require("cmp_nvim_lsp").default_capabilities()

--lspconfig.pyright.setup({
--  capabilities = capabilities,
--})
vim.lsp.config("pyright", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

vim.lsp.config("clangd", {
    cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
  },
  filetypes = { "c", "cpp", "objc", "objcpp" },
})
------------------------------------------------------------
-- NVIM-CMP
------------------------------------------------------------
local cmp = require("cmp")

cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
  }),
  sources = {
    { name = "nvim_lsp" },
  },
})

------------------------------------------------------------
-- DAP (PYTHON)
------------------------------------------------------------
local dap = require("dap")
local dapui = require("dapui")

-- IMPORTANT: setup dapui BEFORE using it
dapui.setup()

-- Use Mason-installed debugpy (THIS FIXES YOUR ERROR)
dap.adapters.python = {
  type = "executable",
  command = vim.fn.stdpath("data")
    .. "/mason/packages/debugpy/venv/bin/python",
  args = { "-m", "debugpy.adapter" },
}

dap.configurations.python = {
  {
    type = "python",
    request = "launch",
    name = "Launch file",
    program = "${file}",
    pythonPath = function()
      return vim.fn.exepath("python")
    end,
  },
}

-- Debugging C/C++ (DAP with codelldb) --
dap.adapters.codelldb = {
  type = "server",
  port = "${port}",
  executable = {
    command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
    args = { "--port", "${port}" },
  },
}

dap.configurations.cpp = {
  {
    name = "Launch <file>.out",
    type = "codelldb",
    request = "launch",
    program = function()
      local file = vim.fn.expand("%:t:r") -- current file name without extension
      return vim.fn.getcwd() .. "/" .. file .. ".out"
      --return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
      --return vim.fn.getcwd() .. "/test"
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
  },
}

dap.configurations.c = dap.configurations.cpp

------------------------------------------------------------
-- AUTO OPEN / CLOSE DAP UI  (WITH MANUAL TOGGLE)
------------------------------------------------------------
dap.listeners.after.event_initialized["dapui"] = function()
  dapui.open()
end

dap.listeners.before.event_terminated["dapui"] = function()
  dapui.close()
end

dap.listeners.before.event_exited["dapui"] = function()
  dapui.close()
end

vim.keymap.set("n", "<Leader>du", function()
  dapui.toggle({})
end, { desc = "DAP UI toggle" })
vim.keymap.set({ "n", "v" }, "<Leader>de", function()
  dapui.eval()
end, { desc = "DAP eval expression" })
------------------------------------------------------------
-- KEYMAPS
------------------------------------------------------------
vim.keymap.set("n", "<F5>", dap.continue)
vim.keymap.set("n", "<F10>", dap.step_over)
vim.keymap.set("n", "<F11>", dap.step_into)
vim.keymap.set("n", "<F12>", dap.step_out)
vim.keymap.set("n", "<Leader>b", dap.toggle_breakpoint)

vim.fn.sign_define(
  "DapBreakpoint",
  { text = "B", texthl = "DiagnosticError", linehl = "", numhl = "" }
)



--------- Function to compile a file ----------
local compile_buf = nil
local compile_win = nil

local function open_compile_window()
  if compile_buf and vim.api.nvim_buf_is_valid(compile_buf) then
    if not (compile_win and vim.api.nvim_win_is_valid(compile_win)) then
      vim.cmd("botright split")
      compile_win = vim.api.nvim_get_current_win()
      vim.api.nvim_win_set_buf(compile_win, compile_buf)
    end
  else
    vim.cmd("botright split")
    compile_win = vim.api.nvim_get_current_win()
    compile_buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(compile_win, compile_buf)
    vim.bo[compile_buf].bufhidden = "wipe"
    vim.bo[compile_buf].filetype = "log"
  end

  vim.api.nvim_win_set_height(compile_win, 12)
end

local function compile_c_cpp()
  local file = vim.fn.expand("%:p")
  local filetype = vim.bo.filetype
  local basename = vim.fn.expand("%:p:r")
  local output = basename .. ".out"

  if filetype ~= "c" and filetype ~= "cpp" then
    vim.notify("Not a C/C++ file", vim.log.levels.WARN)
    return
  end

  local compiler = (filetype == "c") and "gcc" or "g++"

  local cmd = string.format(
    "%s -g -O0 %s -o %s 2>&1",
    compiler,
    vim.fn.shellescape(file),
    vim.fn.shellescape(output)
  )

  vim.cmd("write")
  open_compile_window()

  vim.api.nvim_buf_set_lines(compile_buf, 0, -1, false, {
    "Compiling:",
    cmd,
    string.rep("─", 60),
  })

  local result = vim.fn.systemlist(cmd)

  vim.api.nvim_buf_set_lines(
    compile_buf,
    3,
    -1,
    false,
    (#result > 0) and result or { "✔ Build successful → " .. output }
  )

  vim.api.nvim_win_set_cursor(compile_win, { 1, 0 })
end


vim.keymap.set("n", "<F9>", compile_c_cpp, {
  desc = "Compile current C/C++ file",
})
------------------------------------------------------
------------------------------------------------------------
-- Highlight current DAP execution line
------------------------------------------------------------
-- Background highlight for the stopped line
vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#9a2a2a" })

-- Sign shown in the gutter + line highlight
vim.fn.sign_define("DapStopped", {
  text = "▶",
  texthl = "DiagnosticInfo",
  linehl = "DapStoppedLine",
  numhl = "",
})
