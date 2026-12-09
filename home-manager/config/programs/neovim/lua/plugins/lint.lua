---@module 'lazy.types'
---@type LazyPluginSpec
return {
  'https://codeberg.org/mfussenegger/nvim-lint',
  init = function()
    local autocmd_opts = {
      desc = 'Invoke linters',
      group = vim.api.nvim_create_augroup('nvim-lint', { clear = true }),
      callback = function()
        require('lint').try_lint(nil, { ignore_errors = true })
      end,
    }
    vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost', 'InsertLeave' }, autocmd_opts)
    vim.api.nvim_create_autocmd(
      'OptionSet',
      vim.tbl_extend('force', autocmd_opts, { pattern = 'modified' })
    )
  end,
  opts = {
    editorconfig = { 'editorconfig-checker' },
    lua = { 'selene' },
    markdown = { 'markdownlint' },
    nix = { 'deadnix', 'statix' },
    yaml = { 'yamllint' },
    zsh = { 'zsh' },
  },
  config = function(_, opts)
    require('lint').linters_by_ft = opts
  end,
}
