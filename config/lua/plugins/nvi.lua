-- Ansible: recognize playbooks anywhere (e.g. at the repo root) by their
-- top-level "- hosts:" / "- import_playbook:" entries.
local function playbook(_, buf)
  local in_item = false
  for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 200, false)) do
    if line:find("^%- ") then in_item = true end
    local key = line:match("^%- ([%w_.]+):") or (in_item and line:match("^  ([%w_.]+):"))
    if key == "hosts" or (key and key:find("import_playbook$")) then return "yaml.ansible" end
  end
end
vim.filetype.add({ pattern = { [".*%.ya?ml"] = { playbook, { priority = 10 } } } })

return {
  -- Theme: gruvbox.
  { "ellisonleao/gruvbox.nvim", priority = 1000, opts = {} },
  { "LazyVim/LazyVim", opts = { colorscheme = "gruvbox" } },

  -- Dashboard ASCII art: change it here.
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = [[
███╗   ██╗██╗   ██╗██╗
████╗  ██║██║   ██║██║
██╔██╗ ██║██║   ██║██║
██║╚██╗██║╚██╗ ██╔╝██║
██║ ╚████║ ╚████╔╝ ██║
╚═╝  ╚═══╝  ╚═══╝  ╚═╝
 edit anywhere, install nothing]],
        },
      },
    },
  },

  -- Bash: LSP + shellcheck diagnostics (shfmt already comes with LazyVim).
  { "neovim/nvim-lspconfig", opts = { servers = { bashls = {} } } },
  -- Ansible: never try to download collections, servers may be offline.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ansiblels = {
          settings = { ansible = { validation = { lint = { arguments = "--offline" } } } },
        },
      },
    },
  },
  -- YAML: schemas are downloaded on demand; offline, hide the "can't load" error.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = {
          handlers = {
            ["textDocument/publishDiagnostics"] = function(err, result, ctx)
              if result and result.diagnostics then
                result.diagnostics = vim.tbl_filter(function(d)
                  return not d.message:find("^Unable to load schema")
                end, result.diagnostics)
              end
              return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
            end,
          },
        },
      },
    },
  },
  { "mason-org/mason.nvim", opts = { ensure_installed = { "shellcheck" } } },
}
