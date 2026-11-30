# nvi

LazyVim in a Podman container, for machines where you can't install an editor.
`nvi Engine/scripts` opens that directory; saved edits land directly in your files.

## 1. Build (on a machine with internet)

```bash
./build.sh
```

Choose the image name and tag (default `localhost/moabdelazem/neovim-inacontainer` and `latest`). Put
`podman build` options after them:

```bash
./build.sh -n localhost/myvim -t v1 --no-cache
```

If you change them, use the same `name:tag` everywhere `localhost/moabdelazem/neovim-inacontainer:latest`
appears below, including the alias.

Don't run `podman rmi -a`, `podman system prune` or `podman system reset`
during the build.

## 2. Copy to the datacenter machine

Skip this step if you build on the machine where you'll use it. Both machines
need the same CPU architecture. Replace `user@server`:

```bash
podman save localhost/moabdelazem/neovim-inacontainer:latest | gzip > nvi-image.tar.gz
scp nvi-image.tar.gz user@server:
rm nvi-image.tar.gz
```

Then on the server:

```bash
podman load -i ~/nvi-image.tar.gz
rm ~/nvi-image.tar.gz
```

## 3. Create the plugin directory (once per machine)

```bash
mkdir -p /data/playground/moabdelazem/nvim-data
```

The first start fills it with LazyVim and the plugins.

## 4. Add the alias to ~/.bashrc

```bash
alias nvi='podman run --rm -it --pull=never --security-opt label=disable --detach-keys="" -e TERM -e COLORTERM -e SSH_TTY -e SSH_CONNECTION -v "/data/playground/moabdelazem/nvim-data:/nvi" -v "$PWD:/work" -w /work localhost/moabdelazem/neovim-inacontainer:latest nvim'
```

Keep the single quotes: they make `$PWD` mean the directory you are in when you
run `nvi`. Then run `source ~/.bashrc`.

## 5. Use it

```bash
nvi .                   # current directory
nvi Engine/scripts      # a directory
nvi Engine/scripts/a.sh # a file (created when you save, if new)
```

Save and quit with `:wqa`.

- The current directory is mounted with write access. Use paths **inside** it:
  `nvi ../other` and `nvi /etc/hosts` won't find your files.
- Run it from the repo root so git features work.
- Plain `nvi` shows the dashboard.

## Included

- LazyVim defaults, with the startup update check turned off
- Bash: `bash-language-server`, `shellcheck`, `shfmt`
- YAML: `yaml-language-server`
- Ansible: `ansible-language-server`, `ansible-lint`, collections `ansible.posix` and `community.general`
- Python: `pyright`, `ruff`
- Lua: `lua-language-server`, `stylua`
- Treesitter parsers, `ripgrep`, `fd`, `lazygit`

LazyVim formats on save. Toggle it with `<leader>uf` (leader is Space).

Icons need a Nerd Font in the terminal on your own computer.

## Customize

Settings are read from the playground, not the image:

| What | Where |
|---|---|
| ASCII art, Bash tools | `/data/playground/moabdelazem/nvim-data/config/nvim/lua/plugins/nvi.lua` |
| Your own plugins | new files in `/data/playground/moabdelazem/nvim-data/config/nvim/lua/plugins/` |

Adding plugins or LSP servers needs internet access. Without it, add plugins in
`config/lua/plugins/` and Mason tools in `bake.lua`, then rebuild.

## Update

Rebuild with `./build.sh --no-cache` (a plain build reuses cached plugins),
copy and load the new image, move the old playground aside, then
repeat step 3:

```bash
mv /data/playground/moabdelazem/nvim-data /data/playground/moabdelazem/nvim-data.old
```

Copy back any settings you want to keep, then delete `nvim-data.old`.

## Troubleshooting

- **Image not found:** check `podman images`, and that you loaded it as the same user.
- **`Permission denied` on save:** your user needs write access to the file.
  For group access, add `--group-add keep-groups` to the alias; it needs `crun`
  (`podman info --format '{{.Host.OCIRuntime.Name}}'`).
- **Broken plugins or config:** reset as described in [Update](#update).
