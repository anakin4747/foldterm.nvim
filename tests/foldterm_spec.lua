local describe = require("plenary.busted").describe
local it = require("plenary.busted").it

describe("foldterm", function()
    it("sets foldexpr in :terminal", function()
        vim.cmd(':terminal')
        assert.is.equal(vim.o.buftype, "terminal")
        assert.is.not_equal(vim.o.foldexpr, "0")
    end)
end)
