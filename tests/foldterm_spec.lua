local describe = require("plenary.busted").describe
local it = require("plenary.busted").it

local function wait_for_lines(buf, predicate, timeout)
    local ok = vim.wait(timeout or 1000, function()
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        return predicate(lines)
    end)
    assert(ok, "timeout waiting for terminal output")
    return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
end

local function last_nonempty(lines)
    for i = #lines, 1, -1 do
        if lines[i] ~= "" then
            return lines[i], i
        end
    end
    return nil, 0
end

local function start_term_with_ps1(ps1)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(buf)

    local chan = vim.fn.termopen({ "bash", "--noprofile", "--norc" }, {
        env = { PROMPT_COMMAND = "" },
        on_exit = function() end,
    })

    wait_for_lines(buf, function(lines)
        return last_nonempty(lines) ~= nil
    end)

    vim.api.nvim_chan_send(chan, "export PS1='" .. ps1 .. "'\n")

    wait_for_lines(buf, function(lines)
        local line = last_nonempty(lines)
        return line == ps1
    end)

    return buf, chan
end

local function assert_folds_around_prompt(buf, chan, ps1)
    local before = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local _, prompt_lnum = last_nonempty(before)

    vim.api.nvim_chan_send(chan, "printf '\\n\\n\\n'\n")

    wait_for_lines(buf, function(lines)
        local line, idx = last_nonempty(lines)
        return idx > prompt_lnum and line == ps1
    end)

    local after = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local _, new_prompt_lnum = last_nonempty(after)

    assert.is.equal(0, vim.fn.foldlevel(prompt_lnum))
    assert.is.equal(1, vim.fn.foldlevel(prompt_lnum + 1))
    assert.is.equal(1, vim.fn.foldlevel(new_prompt_lnum - 1))
    assert.is.equal(0, vim.fn.foldlevel(new_prompt_lnum))
end

local function make_foldable_term()
    local buf, chan = start_term_with_ps1("$ ")
    local before = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local _, prompt_lnum = last_nonempty(before)

    vim.api.nvim_chan_send(chan, "printf '\\n\\n\\n'\n")

    wait_for_lines(buf, function(lines)
        local line, idx = last_nonempty(lines)
        return idx > prompt_lnum and line == "$ "
    end)

    local folded_lnum = prompt_lnum + 1
    assert.is.equal(1, vim.fn.foldlevel(folded_lnum))
    return buf, chan, folded_lnum
end

describe("foldterm", function()
    it("sets foldexpr in :terminal", function()
        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_set_current_buf(buf)
        local chan = vim.fn.termopen({ "bash", "--noprofile", "--norc" }, {
            env = { PROMPT_COMMAND = "" },
            on_exit = function() end,
        })

        wait_for_lines(buf, function(lines)
            return last_nonempty(lines) ~= nil
        end)

        assert.is.equal(vim.bo[buf].buftype, "terminal")
        assert.is.not_equal(vim.api.nvim_get_option_value("foldexpr", { scope = "local" }), "0")

        pcall(vim.fn.jobstop, chan)
        if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
        end
    end)

    it("opens folds on TermOpen", function()
        local buf, chan, folded_lnum = make_foldable_term()
        local ok, err = pcall(function()
            vim.cmd("normal! zM")
            assert.are_not.equal(-1, vim.fn.foldclosed(folded_lnum))

            vim.api.nvim_exec_autocmds("TermOpen", { buffer = buf })

            assert.are.equal(-1, vim.fn.foldclosed(folded_lnum))
        end)

        pcall(vim.fn.jobstop, chan)
        if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
        end

        assert(ok, err)
    end)

    it("opens folds on BufEnter for terminal buffers", function()
        local buf, chan, folded_lnum = make_foldable_term()
        local other = vim.api.nvim_create_buf(false, true)
        local ok, err = pcall(function()
            vim.cmd("normal! zM")
            assert.are_not.equal(-1, vim.fn.foldclosed(folded_lnum))

            vim.api.nvim_set_current_buf(other)
            vim.api.nvim_set_current_buf(buf)

            assert.are.equal(-1, vim.fn.foldclosed(folded_lnum))
        end)

        pcall(vim.fn.jobstop, chan)
        if vim.api.nvim_buf_is_valid(other) then
            vim.api.nvim_buf_delete(other, { force = true })
        end
        if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
        end

        assert(ok, err)
    end)

    local prompts = {
        { name = "default bash prompt", ps1 = "$ " },
        { name = "root prompt", ps1 = "# " },
        { name = "docker prompt", ps1 = "root@b0c1d2e3f4a5:/# " },
        { name = "podman prompt", ps1 = "root@f1e2d3c4b5a6:/workdir# " },
        { name = "bash user@host prompt", ps1 = "user@host:~$ " },
        { name = "sh prompt", ps1 = "sh-5.2$ " },
        { name = "busybox sh root prompt", ps1 = "sh-5.1# " },
        { name = "zsh prompt", ps1 = "host% " },
        { name = "zsh root prompt", ps1 = "host# " },
        { name = "zsh-grml prompt", ps1 = "user@host% " },
        { name = "my typical prompt 1", ps1 = "main 14:31 $ " },
        { name = "my typical prompt 2", ps1 = "master 12:21 $ " },
        { name = "my typical prompt 3", ps1 = "11:39 $ " },
    }

    for _, case in ipairs(prompts) do
        it(("folds on %s (%q)"):format(case.name, case.ps1), function()
            local buf, chan = start_term_with_ps1(case.ps1)
            local ok, err = pcall(assert_folds_around_prompt, buf, chan, case.ps1)

            pcall(vim.fn.jobstop, chan)
            if vim.api.nvim_buf_is_valid(buf) then
                vim.api.nvim_buf_delete(buf, { force = true })
            end

            assert(ok, err)
        end)
    end

    describe("does not treat quoted/output lines as prompts", function()
        local foldterm = require("foldterm")

        local cases = {
            "@./scripts/cqfd init > /dev/null",
            'SUCCESS foldterm folds on default bash prompt ("$ ")',
            'SUCCESS foldterm folds on root prompt ("# ")',
            'SUCCESS foldterm folds on docker prompt ("root@b0c1d2e3f4a5:/# ")',
            'SUCCESS foldterm folds on podman prompt ("root@f1e2d3c4b5a6:/workdir# ")',
            'SUCCESS foldterm folds on bash user@host prompt ("user@host:~$ ")',
            'SUCCESS foldterm folds on sh prompt ("sh-5.2$ ")',
            'SUCCESS foldterm folds on busybox sh root prompt ("sh-5.1# ")',
            'SUCCESS foldterm folds on zsh prompt ("host% ")',
            'SUCCESS foldterm folds on zsh root prompt ("host# ")',
            'SUCCESS foldterm folds on zsh-grml prompt ("user@host% ")',
            'SUCCESS foldterm folds on my typical prompt 1 ("main 14:31 $ ")',
            'SUCCESS foldterm folds on my typical prompt 2 ("master 12:21 $ ")',
            'SUCCESS foldterm folds on my typical prompt 3 ("11:39 $ ")',
        }

        for _, line in ipairs(cases) do
            it(("does not match %q"):format(line), function()
                local buf = vim.api.nvim_create_buf(false, true)
                vim.api.nvim_set_current_buf(buf)
                vim.api.nvim_buf_set_lines(buf, 0, -1, false, { line })
                vim.v.lnum = 1

                assert.are.equal(1, foldterm.foldexpr())

                vim.api.nvim_buf_delete(buf, { force = true })
            end)
        end
    end)
end)
