-- ═══════════════════════════════════════════════════════════════════════════
--  Theme variant state — which side of the day/night pair we are on.
--
--  Resolution order (first hit wins):
--    1. $HEARTH_THEME            day | night   (set it once in ~/.zshrc to pin
--                                                 a variant for a whole session)
--    2. the state file           written by <leader>cT, survives restarts
--    3. "night"                  the default
--
--  There is deliberately no time-of-day auto-switch: an editor that flips
--  colours at 19:00 while you are mid-sentence in a diff is worse than one
--  that waits for you to ask. Toggle when *you* decide.
-- ═══════════════════════════════════════════════════════════════════════════
local M = {}

local VALID = { night = true, day = true }
local state_file = vim.fn.stdpath("state") .. "/hearth-variant"

function M.read()
	if VALID[vim.env.HEARTH_THEME] then
		return vim.env.HEARTH_THEME
	end
	local f = io.open(state_file, "r")
	if f then
		local v = f:read("l")
		f:close()
		if VALID[v] then
			return v
		end
	end
	return "night"
end

function M.write(variant)
	vim.fn.mkdir(vim.fn.stdpath("state"), "p")
	local f = io.open(state_file, "w")
	if f then
		f:write(variant)
		f:close()
	end
end

--- Switch to a specific variant. Goes through `:colorscheme` on purpose so the
--- ColorScheme autocmd fires and the semantic-token engine re-requests tokens
--- instead of leaving stale extmarks pointing at wiped highlight ids.
function M.set(variant)
	if not VALID[variant] then
		vim.notify("hearth: unknown variant " .. vim.inspect(variant), vim.log.levels.ERROR)
		return M.read()
	end
	M.write(variant)
	vim.cmd.colorscheme(variant == "day" and "hearth-day" or "hearth")
	vim.notify("hearth → " .. variant, vim.log.levels.INFO, { title = "theme" })
	return variant
end

--- Flip to the other variant.
function M.toggle()
	return M.set(M.read() == "day" and "night" or "day")
end

return M