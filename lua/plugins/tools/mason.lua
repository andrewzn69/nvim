local TOOLS = {
  -- language servers
  'astro-language-server',
  'bash-language-server',
  'lua-language-server',
  'typescript-language-server',
  'css-lsp',
  'html-lsp',
  'json-lsp',
  'eslint-lsp',
  'dockerfile-language-server',
  'elixir-ls',
  'gopls',
  'pyright',
  'helm-ls',
  'hyprls',
  'intelephense',
  'jinja-lsp',
  'prisma-language-server',
  'rust-analyzer',
  'tailwindcss-language-server',
  'terraform-ls',
  'texlab',
  'tinymist',
  'vue-language-server',
  'yaml-language-server',
  'marksman',
  'clangd',

  -- formatters
  'black',
  'biome',
  'clang-format',
  'isort',
  'prettier',
  'prettierd',
  'php-cs-fixer',
  'shellharden',
  'shfmt',
  'stylelint',
  'stylua',
  'yamlfmt',

  -- treesitter
  'tree-sitter-cli',

  -- linters and tools
  'shellcheck',
  'markdownlint',
  'tflint',
  'yamllint',
  'bibtex-tidy',
  'jq',
  'nixfmt',
}

local function missing_tools()
  local registry = require('mason-registry')
  return vim.tbl_filter(function(name)
    local pkg = registry.get_package(name)
    return not pkg:is_installed() and not pkg:is_installing()
  end, TOOLS)
end

local function install_missing()
  local registry = require('mason-registry')
  for _, name in ipairs(missing_tools()) do
    registry.get_package(name):install()
  end
end

return {
  'mason-org/mason.nvim',
  desc = 'package manager for language tools',
  lazy = vim.env.SKIP_MASON_INSTALL ~= nil,
  config = function()
    require('mason').setup()
    if vim.env.SKIP_MASON_INSTALL then
      return
    end
    -- without ui MasonInstall blocks, so headless runs quit only after installs finish
    if #vim.api.nvim_list_uis() == 0 then
      require('mason-registry').refresh()
      local missing = missing_tools()
      if #missing > 0 then
        vim.cmd('MasonInstall ' .. table.concat(missing, ' '))
      end
      return
    end
    require('mason-registry').refresh(install_missing)
  end,
}
