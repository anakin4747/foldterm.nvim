
local group = vim.api.nvim_create_augroup('foldterm', {})

vim.api.nvim_create_autocmd('TermOpen', {
    desc = 'foldterm TermOpen autocmd for setting fold settings',
    callback = function()
        vim.o.foldexpr = "custom expr"
    end,
    group = group
})
