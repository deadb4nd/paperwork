-- ────────────────────────────────────────────────────────────────────────
--  CHEATSHEET — <leader>ch
--
--  A floating, searchable, syntax-highlighted listing of every keymap that
--  carries a `desc`. Nothing is hardcoded: anything added later with
--  `desc = "..."` shows up here automatically.
--
--  Layout is derived, not maintained by hand: leader maps are bucketed by the
--  character after the leader, in a fixed order, and non-leader maps get their
--  own section. So the cheat sheet can never drift from the real map.
--
--  It also flags *shadowed* entries — a global map whose same key is set
--  buffer-locally (which is what every LSP attach does). Those are the ones
--  that silently stop doing what the cheat sheet claims, so they are the ones
--  worth seeing.
--
--    /        search (highlights matches; <Esc> clears)
--    q  <Esc> close
--    ?        toggle this help footer
-- ────────────────────────────────────────────────────────────────────────

local M = {}

local MODES = {
	{ key = "n", label = "NORMAL" },
	{ key = "v", label = "VISUAL" },
	{ key = "i", label = "INSERT" },
	{ key = "t", label = "TERMINAL" },
}

-- Order the leader sections the way remaps.lua organises them. Anything not
-- listed falls to the end, alphabetically, so a new section is never lost.
local SECTION_ORDER = {
	"",  -- <leader> on its own
	"a", -- file tree
	"b", -- buffers
	"c", -- code / colour
	"d", -- diagnostics
	"f", -- find files & text
	"g", -- git
	"h", -- harpoon (working set)
	"l", -- live grep
	"p", -- project
	"s", -- session
	"t", -- terminal
	"u", -- UI toggles
	"v", -- view scripts
	"w", -- window
	"x", -- trouble
	"y", -- clipboard
	"z", -- zoom
	"/", -- fuzzy find in buffer
	"?", -- history
	"e", -- go-to / snippets
	"j", -- legacy split right
	"k", -- legacy split below
}

local SECTION_TITLES = {
[""] = "LEADER ON ITS OWN",
	a = "FILE TREE",
	b = "BUFFERS",
	c = "CODE / COLOUR",
	d = "DIAGNOSTICS",
	f = "FIND  (files · buffers · symbols · help)",
	g = "GIT",
	h = "HARPOON",
	l = "LIVE GREP",
	p = "PROJECT",
	s = "SESSION",
	t = "TERMINAL",
	u = "UI TOGGLES",
	v = "VIEW SCRIPTS",
	w = "WINDOW",
	x = "TROUBLE",
	y = "CLIPBOARD",
	z = "ZOOM",
	["/"] = "FUZZY FIND (this buffer)",
	["?"] = "HISTORY",
	e = "GO TO / SNIPPETS",
	j = "SPLIT (legacy <leader>j)",
	k = "SPLIT (legacy <leader>k)",
}

local SECTION_NOTES = {
	w = "the old <leader>w diagnostic float is now <leader>wd / <leader>dd",
	c = "<leader>cT flips hearth between night and day",
	g = "late-bound: pulls gitsigns in only when pressed",
	h = "quick menu is <C-e>; the 4 slots are <leader>h1..4",
}

--- Render a raw lhs the way you'd actually type it.
--- `nvim_get_keymap` returns the leader as a *literal space* (" pc"), not as
--- "<Space>" — so the old <Space> pattern never matched, `leader_char` below
--- returned nil for every leader map, and the whole leader tree was dumped
--- into the "NO LEADER" bucket at the bottom. Handle the raw byte first.
local function fmt_lhs(lhs)
	-- a leading literal space is the leader; anywhere else it is a real space
	lhs = lhs:gsub("^%s", "<Space>")
	lhs = lhs:gsub("<Space>", "SPC")
	lhs = lhs:gsub("<[Ss]pace>", "SPC")
	lhs = lhs:gsub("<[Ll]eader>", "SPC")
	lhs = lhs:gsub("<C%-%?>", "C-?")
	lhs = lhs:gsub("<C%-([%w]+)>", "C-%1")
	lhs = lhs:gsub("<[Mm]>", "A-")
	lhs = lhs:gsub("<[Ss]>", "S-")
	return lhs
end

--- "SPC gt" -> "gt"; "SPC" -> ""
local function leader_char(lhs)
	if not lhs:match("^SPC") then
		return nil
	end
	local rest = lhs:sub(4)
	if rest == "" then
		return ""
	end
	-- take one *key*, so "SPC gq" -> "g", and "SPC <C-x>" -> a control key
	local first = rest:match("^(.)")
	return first or ""
end

local function collect(bufmaps, globals)
	local out = {}
	for _, m in ipairs(globals) do
		local desc = m.desc or (m.callback and "custom action" or nil)
		if desc and desc ~= "" then
			out[#out + 1] = { lhs = fmt_lhs(m.lhs), desc = desc, buffer = false }
		end
	end
	for _, m in ipairs(bufmaps) do
		local desc = m.desc or (m.callback and "custom action" or nil)
		if desc and desc ~= "" then
			out[#out + 1] = { lhs = fmt_lhs(m.lhs), desc = desc, buffer = true }
		end
	end
	return out
end

--- A buffer-local map with the same lhs as a global one hides the global one.
--- LSP does this to <leader>ca / rn / oi / cl / q / Q / ds / df / D / hr.
local function mark_shadowed(entries)
	local buf_lhs = {}
	for _, e in ipairs(entries) do
		if e.buffer then
			buf_lhs[e.lhs] = true
		end
	end
	for _, e in ipairs(entries) do
		if not e.buffer and buf_lhs[e.lhs] then
			e.shadowed = true
		end
	end
end

local function section_rank(char)
	for i, c in ipairs(SECTION_ORDER) do
		if c == char then
			return i
		end
	end
	return #SECTION_ORDER + 1
end

M.open = function()
	local width = math.min(104, vim.o.columns - 6)
	local body = width - 6
	local key_col = math.min(38, math.max(28, math.floor(body * 0.42)))

	local lines, hl = {}, {}
	local line = 0

	local function emit(text, group)
		line = line + 1
		lines[#lines + 1] = text
		if group then
			hl[#hl + 1] = { group = group, line = line - 1, col = 0, len = #text }
		end
	end

	-- ── collect ────────────────────────────────────────────────────────
	local by_mode = {}
	local shadow_count = 0
	for _, mode in ipairs(MODES) do
		local globals = vim.api.nvim_get_keymap(mode.key)
		local bufs = vim.api.nvim_buf_get_keymap(0, mode.key)
		local entries = collect(bufs, globals)
		mark_shadowed(entries)
		for _, e in ipairs(entries) do
			if e.shadowed then
				shadow_count = shadow_count + 1
			end
		end
		by_mode[mode.key] = { entries = entries, label = mode.label }
	end

	emit("  HEARTH — press <Space> and pause for a live map", "Title")
	emit("  " .. string.rep("─", math.max(0, body - 2)), "NonText")

	-- ── render, one block per mode ─────────────────────────────────────
	local total = 0
	for _, mode in ipairs(MODES) do
		local group = by_mode[mode.key]
		if #group.entries > 0 then
			emit("")
			emit("  " .. mode.label .. "  " .. string.rep("─", math.max(0, body - 4 - #mode.label)), "Title")

			-- partition into leader sections vs everything else
			local sections, loose = {}, {}
			for _, e in ipairs(group.entries) do
				local c = leader_char(e.lhs)
				if c == nil then
					loose[#loose + 1] = e
				else
					local name = c == "" and "" or c
					sections[name] = sections[name] or {}
					table.insert(sections[name], e)
				end
			end

			local keys = vim.tbl_keys(sections)
			table.sort(keys, function(a, b)
				local ra, rb = section_rank(a), section_rank(b)
				if ra ~= rb then
					return ra < rb
				end
				return a < b
			end)

			local function row(e)
				local prefix = e.buffer and "   " or "  "
				local shown = prefix .. e.lhs
				local pad = math.max(1, key_col - #shown)
				local d = e.desc
				local room = body - key_col
				if #d > room then
					d = d:sub(1, math.max(1, room - 1)) .. "…"
				end
				emit(" " .. shown .. string.rep(" ", pad) .. d)

				local kline = line - 1
				hl[#hl + 1] = { group = e.shadowed and "Comment" or "Function", line = kline, col = 1, len = #shown }
				if e.buffer then
					hl[#hl + 1] = { group = "Special", line = kline, col = 1, len = 1 }
				end
				if e.shadowed then
					hl[#hl + 1] = {
						group = "Comment",
						line = kline,
						col = 1 + key_col,
						len = math.max(0, #d),
					}
				end
			end

			-- leader sections, each with its title and note
			for _, name in ipairs(keys) do
				local title = name == "" and SECTION_TITLES[""] or (SECTION_TITLES[name] or name)
				local note = SECTION_NOTES[name]
				local head = "  " .. title
				if note then
					head = head .. "  — " .. note
				end
				if #head > body then
					head = head:sub(1, body)
				end
				emit(head, "Directory")
				for _, e in ipairs(sections[name]) do
					table.sort(sections[name], function(a, b)
						return a.lhs < b.lhs
					end)
					row(e)
					total = total + 1
				end
			end

			-- leader-free maps last: these are the hot keys
			if #loose > 0 then
				emit("  NO LEADER — the hot keys", "Directory")
				table.sort(loose, function(a, b)
					return a.lhs < b.lhs
				end)
				for _, e in ipairs(loose) do
					row(e)
					total = total + 1
				end
			end
		end
	end

	emit("")
	local footer_first
	emit(string.format("  %d maps listed", total), "MoreMsg")
	emit(string.format(
		"  %d hidden by a buffer-local map of the same key (LSP wins in an LSP buffer)",
		shadow_count
	), shadow_count > 0 and "WarningMsg" or "Comment")
	footer_first = line - 1
	emit("  / search · n next · q or <Esc> close · ? hides this · <leader>ch reopens", "Comment")
	emit("")
	-- leader sections, in SECTION_ORDER (tbl_keys is unordered, which made the
	-- footer line shuffle every time the cheatsheet was opened)
	local listed = vim.tbl_filter(function(k)
		return k ~= ""
	end, vim.tbl_keys(SECTION_TITLES))
	table.sort(listed, function(x, y)
		return section_rank(x) < section_rank(y)
	end)
	emit("  leader sections: " .. table.concat(listed, "  "), "Comment")

	-- ── build the window ───────────────────────────────────────────────
	local height = math.min(#lines, vim.o.lines - 6)
	local buf = vim.api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].swapfile = false
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

	for _, h in ipairs(hl) do
		pcall(vim.api.nvim_buf_add_highlight, buf, -1, h.group, h.line, h.col, h.len)
	end

	vim.bo[buf].modifiable = false

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		width = width,
		height = height,
		style = "minimal",
		border = "rounded",
		title = "  HEARTH KEYS  ",
		title_pos = "center",
	})
	if not win then
		vim.api.nvim_buf_delete(buf, { force = true })
		return
	end

	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].cursorline = true
	vim.wo[win].wrap = false
	vim.wo[win].spell = false
	vim.wo[win].list = false

	local bopts = { buffer = buf, nowait = true, silent = true }
	vim.keymap.set("n", "q", "<cmd>close<CR>", bopts)
	vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", bopts)
	vim.keymap.set("n", "/", "<cmd>setlocal incsearch<CR>/", bopts)

	-- `?` folds the trailing summary away so the map list gets the whole window
	vim.wo[win].foldmethod = "manual"
	vim.wo[win].foldenable = false
	vim.wo[win].foldcolumn = "0"
	vim.wo[win].foldtext = "   (+" .. (#lines - footer_first) .. " lines: totals and help)"
	vim.api.nvim_win_call(win, function()
		vim.cmd(string.format("%d,%dfold", footer_first, #lines))
	end)

	vim.keymap.set("n", "?", function()
		vim.wo[win].foldenable = not vim.wo[win].foldenable
	end, vim.tbl_extend("force", bopts, { desc = "toggle the cheatsheet summary" }))

	vim.api.nvim_win_set_cursor(win, { 1, 0 })
end

return M