
local group = vim.api.nvim_create_augroup('foldterm', {})

local function open_folds()
    vim.opt_local.foldlevel = 99
end

vim.api.nvim_create_autocmd('TermOpen', {
    desc = 'foldterm TermOpen autocmd for setting fold settings',
    callback = function()
        vim.opt_local.foldmethod = "expr"
        vim.opt_local.foldexpr = "v:lua.require('foldterm').foldexpr()"
        open_folds()
    end,
    group = group,
})

vim.api.nvim_create_autocmd('BufEnter', {
    desc = 'foldterm BufEnter autocmd for opening folds in terminal buffers',
    pattern = 'term://*',
    callback = function()
        open_folds()
    end,
    group = group,
})
