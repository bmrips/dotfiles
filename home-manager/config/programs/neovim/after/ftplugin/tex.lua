local opt = vim.opt_local
local file = require 'file'
local tex = require 'filetype.tex'

opt.comments = ':%'
opt.iskeyword:remove '_'
opt.makeprg = file.makeOr "latexmk '%'"
opt.path = vim.fn.system [[
  kpsepath tex |
    sed 's/!!//g' |
    xargs -d: ls -1d 2>/dev/null |
    sed -E 's/^\.$//g;s#/{2,}(:|$)#/**\1#g' |
    tr '\n' ,
]]
opt.suffixesadd = { '.tex', '.sty', '.cls', '.ltx', '.dtx', '.lco' }
opt.textwidth = 100
opt.define:append [[
\v
\\DeclarePairedDelimiter(X(PP)=)=\s*\{=\s*
|\\(re)=new(operator|mathbb)\*=\s*\{=\s*
]]
opt.include = [[
\v\\(input|usepackage|documentclass|(RequirePackage|Load(Package|Class))(WithOptions)=)\s*\{
]]

vim.b.undo_ftplugin = vim.b.undo_ftplugin
  .. '| set comments< define< include< iskeyword< makeprg< path< suffixesadd< textwidth<'

local augroup = vim.api.nvim_create_augroup('tex', { clear = true })

---@diagnostic disable-next-line: undefined-field
local texlab_cmd = vim.lsp.config.texlab.cmd
texlab_cmd = texlab_cmd and texlab_cmd[1] or 'texlab'

local has_texlab = vim.fn.executable(texlab_cmd) == 1
local has_make = vim.fn.executable 'make' == 1

-- Compile documents on save
if tex.bufIsDocument(0) and not has_texlab and has_make then
  vim.api.nvim_create_autocmd('BufWritePost', {
    desc = 'Compile the document on save',
    group = augroup,
    buf = 0,
    callback = function()
      vim.api.nvim_exec_autocmds('QuickFixCmdPre', {
        pattern = vim.api.nvim_buf_get_name(0),
      })
      vim.cmd.make { bang = true }
    end,
  })
end

-- Write all TeX buffers before compiling
vim.api.nvim_create_autocmd('QuickFixCmdPre', {
  desc = 'Write all TeX buffers before compiling',
  group = augroup,
  buf = 0,
  callback = function(args)
    vim.cmd.bufdo 'if expand("%:e") =~# "tex|sty|cls|bib|pgf" | update | endif'
    vim.api.nvim_set_current_buf(args.buf)
  end,
})

-- stylua: ignore
require('nest').applyKeymaps {
  { buffer = true, {
    { '<LocalLeader>', {
      { '<C-e>',
        '<Cmd>LspTexlabChangeEnvironment<CR>',
        desc = 'Change environment',
        cond = has_texlab,
      },
      { 'v',
        '<Cmd>LspTexlabForward<CR>',
        desc = 'View generated PDF document',
        cond = has_texlab,
      },
    }},
    { '<C-e>',
      function()
        vim.ui.input({
          prompt = 'Environment: ',
          scope = 'cursor',
        }, tex.createEnvironment)
      end,
      desc = 'Create an environment',
      mode = 'i',
    },
  }},
}

vim.b.undo_ftplugin = vim.b.undo_ftplugin .. '| mapclear <buffer>'
