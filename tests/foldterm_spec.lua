local describe = require("plenary.busted").describe
local it = require("plenary.busted").it
local before_each = require("plenary.busted").before_each
local after_each = require("plenary.busted").after_each

describe("foldterm", function()
    local buf
    local chan

    before_each(function()
        buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_set_current_buf(buf)
        chan = vim.fn.termopen({ "bash", "--noprofile", "--norc" }, {
            on_exit = function() end,
        })
        assert(vim.wait(1000, function()
            local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
            for _, line in ipairs(lines) do
                if line ~= "" then return true end
            end
            return false
        end))
    end)

    after_each(function()
        if chan then
            pcall(vim.fn.jobstop, chan)
        end
        if buf and vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
        end
        chan = nil
        buf = nil
    end)

    it("sets foldexpr in :terminal", function()
        assert.is.equal(vim.bo[buf].buftype, "terminal")
        assert.is.not_equal(vim.api.nvim_get_option_value("foldexpr", { scope = "local" }), "0")
    end)

    it("folds on default PS1 prompt", function()
        vim.api.nvim_chan_send(chan, "printf '\\n\\n\\n'\n")

        assert(vim.wait(1000, function()
            local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
            return #lines >= 5 and lines[5] ~= ""
        end))

        assert.is.equal(0, vim.fn.foldlevel(1))
        assert.is.equal(1, vim.fn.foldlevel(2))
        assert.is.equal(1, vim.fn.foldlevel(4))
        assert.is.equal(0, vim.fn.foldlevel(5))
    end)
end)
