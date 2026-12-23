---@module 'lazy.types'
---@type LazyPluginSpec
return {
  'folke/lazydev.nvim',
  ft = 'lua',
  opts = {
    library = {
      -- Load nvim-lspconfig's generated types for `lspconfig.settings.*` annotations.
      { path = 'nvim-lspconfig/lua/lspconfig/types/lsp', words = { 'lspconfig%.settings%.' } },
    },
  },
  specs = {
    'saghen/blink.cmp',
    optional = true,
    opts = {
      sources = {
        default = { 'lazydev' },
        providers = {
          lazydev = {
            name = 'LazyDev',
            module = 'lazydev.integrations.blink',
            score_offset = 100, -- show at a higher priority than lsp
          },
        },
      },
    },
  },
}
