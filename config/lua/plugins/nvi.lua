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
