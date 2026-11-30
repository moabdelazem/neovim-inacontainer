-- Runs once during `podman build`. Any failure fails the build.
local ok, err = xpcall(function()
  require("lazy").load({ plugins = { "mason.nvim", "nvim-treesitter" } })

  local registry = require("mason-registry")
  local ready = false
  registry.refresh(function() ready = true end)
  assert(vim.wait(120000, function() return ready end, 100), "mason registry timeout")

  local tools = {
    "bash-language-server", "shellcheck", "shfmt",
    "lua-language-server", "stylua", "tree-sitter-cli",
    "yaml-language-server",
    "ansible-language-server", "ansible-lint",
    "pyright", "ruff",
  }
  for _, name in ipairs(tools) do
    local pkg = registry.get_package(name)
    if not pkg:is_installed() and not pkg:is_installing() then pkg:install() end
  end
  for _, name in ipairs(tools) do
    assert(vim.wait(600000, function()
      local p = registry.get_package(name)
      return p:is_installed() and not p:is_installing()
    end, 200), "failed to install " .. name)
    print("installed " .. name .. "\n")
  end

  local langs = LazyVim.opts("nvim-treesitter").ensure_installed
  require("nvim-treesitter").install(langs):wait(600000)
  local have = require("nvim-treesitter").get_installed("parsers")
  for _, l in ipairs(langs) do
    assert(vim.tbl_contains(have, l), "missing parser " .. l)
  end
  print("installed " .. #have .. " parsers\n")
end, debug.traceback)

if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd("cquit 1")
end
vim.cmd("qall!")
