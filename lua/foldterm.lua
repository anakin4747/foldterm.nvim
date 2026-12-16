local M = {}

local function is_prompt(line)
    local in_double_quote = false
    local in_single_quote = false

    for i = 1, #line do
        local char = line:sub(i, i)

        if char == '"' and not in_single_quote then
            in_double_quote = not in_double_quote
        elseif char == "'" and not in_double_quote then
            in_single_quote = not in_single_quote
        elseif not in_double_quote and not in_single_quote then
            if (char == "$" or char == "%" or char == "#") and line:sub(i + 1, i + 1) == " " then
                if i == 1 and char == "#" then
                    local rest = line:sub(i + 2)
                    if rest:match("^%s*$") then
                        return true
                    end
                    if rest:match("^@") then
                        return false
                    end
                end
                return true
            end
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
