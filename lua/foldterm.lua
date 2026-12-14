local M = {}

local prompt_patterns = {
    "^[^%s]*[%$#%%] ",
}

local function is_prompt(line)
    for _, pattern in ipairs(prompt_patterns) do
        if line:match(pattern) then
            return true
        end
    end
    return false
end

function M.foldexpr()
    local line = vim.fn.getline(vim.v.lnum)
    if is_prompt(line) then
        return 0
    end
    return 1
end

return M
