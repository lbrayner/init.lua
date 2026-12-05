local concat = table.concat
local fs_stat = vim.uv.fs_stat
local joinpath = vim.fs.joinpath
local normalize = vim.fs.normalize
local source = vim.cmd.source

-- Set up rocks.nvim

local rocks_config = vim.g.rocks_nvim or { -- g:rocks_nvim may have been set in bundle.lua
  rocks_path = normalize("~/.local/share/nvim/rocks"),
}

vim.g.rocks_nvim = rocks_config

local luarocks_path = {
  joinpath(rocks_config.rocks_path, "share", "lua", "5.1", "?.lua"),
  joinpath(rocks_config.rocks_path, "share", "lua", "5.1", "?", "init.lua"),
}

package.path = concat({ package.path, ";", concat(luarocks_path, ";") })

local luarocks_cpath = {
  joinpath(rocks_config.rocks_path, "lib", "lua", "5.1", "?.so"),
  joinpath(rocks_config.rocks_path, "lib64", "lua", "5.1", "?.so"),
}

package.cpath = concat({ package.cpath, ";", concat(luarocks_cpath, ";") })

local rocks_rtp = {
  rocks_config.rocks_path,
  "lib",
  "luarocks",
  "rocks-5.1",
  "rocks.nvim",
  "*"
}

vim.opt.runtimepath:append(joinpath(unpack(rocks_rtp)))

-- Variables

-- remapping leader to comma
vim.g.mapleader = ","
-- See $VIMRUNTIME/ftplugin/markdown.vim
vim.g.markdown_recommended_style = 0

if vim.env.TERM == "wezterm" then
  local osc52 = require("vim.ui.clipboard.osc52")
  local cache = { {}, "v" }

  local function wrap(reg)
    local copy = osc52.copy(reg)
    return function(lines, regtype)
      cache = { lines, regtype or "v" }
      copy(lines, regtype)
    end
  end

  local function paste()
    return cache
  end

  vim.g.clipboard = {
    name = "OSC 52 (WezTerm)",
    copy = { ["+"] = wrap("+"), ["*"] = wrap("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end

-- Modules

require("lbrayner.autocmds")
require("lbrayner.clipboard")
require("lbrayner.clojure")
require("lbrayner.coerce")
require("lbrayner.diagnostic")
require("lbrayner.diff")
require("lbrayner.highlight")
require("lbrayner.lsp")
require("lbrayner.mappings")
require("lbrayner.marks")
require("lbrayner.options")
require("lbrayner.ripgrep")
require("lbrayner.statusline")
require("lbrayner.tab")
require("lbrayner.tabline")
require("lbrayner.terminal")
require("lbrayner.user_commands")
require("lbrayner.vim_plugins")
require("lbrayner.wipe")

-- Source init files

local vim_dir = vim.fn.expand("<sfile>:p:h")

local files = {
  joinpath(vim_dir, "local.lua"),
}

vim.iter(files):filter(
  function(f)
    return fs_stat(f)
  end
):each(
  function(f)
    source(f)
  end
)

-- Configure Neovim Lua plugins

require("lbrayner.setup")
