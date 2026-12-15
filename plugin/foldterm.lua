
local group = vim.api.nvim_create_augroup('foldterm', {})

vim.api.nvim_create_autocmd('TermOpen', {
    desc = 'foldterm TermOpen autocmd for setting fold settings',
    callback = function()
        vim.opt_local.foldmethod = "expr"
        vim.opt_local.foldexpr = "v:lua.require('foldterm').foldexpr()"
        vim.cmd('normal! zR')
    end,
    group = group,
})

vim.api.nvim_create_autocmd('TermEnter', {
    desc = 'foldterm TermEnter autocmd for opening folds',
    callback = function()
        vim.cmd('normal! zR')
    end,
    group = group,
})
