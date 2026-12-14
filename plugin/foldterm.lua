
local group = vim.api.nvim_create_augroup('foldterm', {})

vim.api.nvim_create_autocmd('TermOpen', {
    desc = 'foldterm TermOpen autocmd for setting fold settings',
    callback = function()
        vim.opt_local.foldmethod = "expr"
        vim.opt_local.foldexpr = "v:lua.require('foldterm').foldexpr()"
    end,
    group = group
})
