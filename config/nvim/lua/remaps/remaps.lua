-- ═══════════════════════════════════════════════════════════════════════════
--  HEARTH KEYMAPS
--
--  Leader: <Space>  (also <C-Space> for muscle memory)
--
--  Design rules, in priority order:
--
--    1. Nothing that has to be fast lives behind the leader. Window
--       navigation, buffer cycling, jumping and searching are leader-free.
--    2. Every leader section owns exactly one letter, so which-key can show the
--       whole map and you never have to remember it.
--    3. `desc` is mandatory. The cheatsheet (<leader>ch) and which-key both
--       read it, so this file *is* the documentation.
--    4. Nothing here shadows a buffer-local map. LSP sets <leader>rn/ca/oi/cl/
--       q/Q/ds/df/D/hr, git sets <leader>g*, webdev sets <leader>rd — all of
--       those keys are left free at global scope, and buffer-local wins anyway.
--
--    <leader> b  buffers        <leader> c  code / colour
--    <leader> d  diagnostics    <leader> f  find files & text
--    <leader> g  git            <leader> h  harpoon (working set)
--    <leader> l  live grep      <leader> p  project
--    <leader> s  session        <leader> t  terminal
--    <leader> u  UI toggles     <leader> v  view scripts
--    <leader> w  window         <leader> x  trouble
--    <leader> z  zoom
--
--  CHANGES vs the old map (full list also shown by <leader>ch):
--    • <leader>w  was "big diagnostic float" → is now the WINDOW section.
--      That float is <leader>wd (and <leader>dd).
--    • <leader>k  added (split below, pairs the old <leader>j split right).
--    • everything below is new.
--
--  Press <leader> and pause: which-key prints the map.
--  Press <leader>ch: the full static cheat sheet.
-- ═══════════════════════════════════════════════════════════════════════════

local map = vim.keymap.set

--- Normal-mode binding with a desc, so it shows up in which-key + cheatsheet.
local function cmd(lhs, rhs, desc)
	map("n", lhs, rhs, { desc = desc })
end

--- Telescope resolved at call time — the plugin is lazy, and requiring it in a
--- keymap's rhs means the plugin loads on first use instead of at startup.
local function telescope(fname, opts)
	local ok, tb = pcall(require, "telescope.builtin")
	if not ok then
		vim.notify("telescope not installed: " .. fname, vim.log.levels.ERROR)
		return
	end
	return tb[fname](opts)
end

--- Late-bound gitsigns call, so the maps exist in every buffer and only pull
--- the plugin in when actually pressed. Extra args are captured into a table
--- because a nested function cannot see an enclosing vararg.
local function gs(method, ...)
	local args = { ... }
	return function()
		local ok, g = pcall(require, "gitsigns")
		if not ok then
			vim.notify("gitsigns not loaded", vim.log.levels.WARN)
			return
		end
		local fn = g[method]
		if fn then
			fn(unpack(args))
		end
	end
end

local function blame(full)
	return function()
		local ok, g = pcall(require, "gitsigns")
		if ok and g.blame_line then
			g.blame_line({ full = full })
		end
	end
end

-- ═══════════════════════════════════════════════════════════════════════════
--  1. MOVEMENT — leader-free, because these are the hot keys
-- ═══════════════════════════════════════════════════════════════════════════

-- 1.1 Window navigation, no mouse required, works in every filetype.
cmd("<C-h>", "<C-w>h", "Window: go left")
cmd("<C-j>", "<C-w>j", "Window: go down")
cmd("<C-k>", "<C-w>k", "Window: go up")
cmd("<C-l>", "<C-w>l", "Window: go right")

-- 1.2 Buffer cycling. <C-h/j/k/l> belong to window navigation and stay there —
--     harpoon used to claim <C-j/k/l> for its 1-4 slots and <C-l> silently
--     stopped moving windows, which is the worst kind of keymap bug: it looks
--     fine until you have two splits open.
cmd("<C-p>", "<C-p>", "Buffer: previous")
cmd("<C-n>", "<C-n>", "Buffer: next")

-- 1.3 Buffer list jumps. Neovim orders buffers by number and offers no way to
--     reorder them, so jump to the ends rather than promise a reorder.
--     <A-h>/<A-l> were mapped to prev/next here and then *again* to first/last
--     six lines down; the second definition silently won, so "Buffer: previous"
--     showed up in the cheatsheet but never ran. One key, one meaning.
map("n", "<A-h>", function()
	local first = vim.fn.getbufinfo({ buflisted = 1 })[1]
	if first then
		vim.cmd.buffer(first.bufnr)
	end
end, { desc = "Buffer: first" })

map("n", "<A-l>", function()
	local list = vim.fn.getbufinfo({ buflisted = 1 })
	local last = list[#list]
	if last then
		vim.cmd.buffer(last.bufnr)
	end
end, { desc = "Buffer: last" })

-- 1.4 Tabs.
cmd("<S-h>", "<C-w>p", "Tab: previous")
cmd("<S-l>", "<C-w>n", "Tab: next")

-- 1.5 Centred scrolling — the difference between flying and drifting.
cmd("<C-d>", "<C-d>zz", "Scroll: down half page (centred)")
cmd("<C-u>", "<C-u>zz", "Scroll: up half page (centred)")
cmd("<C-f>", "<C-f>zz", "Scroll: down full page (centred)")
cmd("<C-b>", "<C-b>zz", "Scroll: up full page (centred)")
cmd("n", "nzzzv", "Search: next match (centred)")
cmd("N", "Nzzzv", "Search: previous match (centred)")
cmd("*", "*zzzv", "Search: next occurrence of word (centred)")
cmd("#", "#zzzv", "Search: previous occurrence of word (centred)")

-- 1.6 The most-wanted insert-mode binding on any terminal.
map("i", "jk", "<Esc>", { desc = "Insert: jk escapes to normal" })
map("i", "<C-c>", "<Esc>", { desc = "Insert: Ctrl-C escapes (terminal-friendly)" })

-- 1.7 Write without reaching for :w.
cmd("<C-s>", "<Cmd>write<CR>", "Write: buffer")

-- 1.8 <Esc> should do something rather than nothing.
cmd("<C-c>", "<Cmd>nohlsearch<Cmd>update<CR>", "Clear: search highlight")

-- 1.9 Line surgery. `J` already keeps the cursor column in Neovim, so there is
--     no `mzJ`z trickery to do here — only the visual-mode moves are new.
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move: selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move: selection up" })

-- 1.10 System clipboard.
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
cmd("<leader>Y", [["+Y]], "Yank line to system clipboard")

-- ═══════════════════════════════════════════════════════════════════════════
--  2. WINDOWS — <leader>w
--  (the old <leader>w "big diagnostic float" moved to <leader>wd)
-- ═══════════════════════════════════════════════════════════════════════════
local w = "<leader>w"
cmd(w .. "h", "<C-w>h", "Window: go left")
cmd(w .. "j", "<C-w>j", "Window: go down")
cmd(w .. "k", "<C-w>k", "Window: go up")
cmd(w .. "l", "<C-w>l", "Window: go right")
cmd(w .. "w", "<C-w>w", "Window: next")
cmd(w .. "W", "<C-w>W", "Window: previous")
cmd(w .. "q", "<C-w>q", "Window: close")
cmd(w .. "o", "<C-w>o", "Window: only (close the rest)")
cmd(w .. "a", "<C-w>o", "Window: close the rest")
cmd(w .. "s", "<C-w>s", "Window: split below")
cmd(w .. "S", "<C-w>S", "Window: split above")
cmd(w .. "v", "<C-w>v", "Window: split right")
cmd(w .. "V", "<C-w>V", "Window: split left")
cmd(w .. "=", "<C-w>=", "Window: equalize sizes")
cmd(w .. ">", "<C-w>>", "Window: widen")
cmd(w .. "<", "<C-w><", "Window: shrink")
cmd(w .. "+", "<C-w>+", "Window: height increase")
cmd(w .. "-", "<C-w>-", "Window: height decrease")
cmd(w .. "z", "<C-w>z", "Window: zoom toggle")
cmd(w .. "H", "<C-w>H", "Window: move to far left")
cmd(w .. "J", "<C-w>J", "Window: move to bottom")
cmd(w .. "K", "<C-w>K", "Window: move to top")
cmd(w .. "L", "<C-w>L", "Window: move to far right")
cmd(w .. "r", "<C-w>r", "Window: rotate with the one below")

-- 2.x The diagnostic float the old <leader>w used to show.
local function wide_diagnostics()
	vim.diagnostic.open_float({
		max_width = 120,
		max_height = 30,
		wrap = true,
		source = true,
		border = "rounded",
		style = "minimal",
	})
end
cmd("<leader>wd", wide_diagnostics, "Diagnostic: wide float with source")

-- ═══════════════════════════════════════════════════════════════════════════
--  3. EDITING — formatting is the key that gets work signed off, so it is one
--     press away and wired through conform.nvim.
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>cf", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, "Format: current buffer")

map("x", "<leader>cf", function()
	require("conform").format({
		async = true,
		lsp_format = "fallback",
		range = {
			vim.api.nvim_buf_get_mark(0, "<")[1],
			vim.api.nvim_buf_get_mark(0, ">")[1],
		},
	})
end, { desc = "Format: visual selection" })

-- 3.1 Comment toggle. Comment.nvim registers its own gc/gcc family when it
--     loads; this global binding is the always-there fallback so the key never
--     sits dead before startup finishes.
cmd("gc", function()
	if vim.fn.exists(":Comment") == 2 then
		vim.cmd("normal gcc")
	else
		vim.cmd("normal ^A")
	end
end, "Comment: toggle line")

-- 3.2 Paste over the selection instead of after it.
map("x", "p", '"_dP', { desc = "Visual: paste over selection" })

-- ═══════════════════════════════════════════════════════════════════════════
--  4. FIND  —  telescope.lua owns <leader>f*, <leader>l, <leader>p*, <leader>b.
--     These fill the gaps in that scheme.
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>fp", function()
	telescope("find_files", { cwd = vim.fn.getcwd() })
end, "Find: files in project")

cmd("<leader>fn", function()
	vim.ui.input({ prompt = "New file: " }, function(answer)
		if answer and answer ~= "" then
			vim.cmd("vsplit " .. vim.fn.fnameescape(answer))
		end
	end)
end, "New: file from path")

-- 4.x Oil: directory-level moves. Renaming a client's asset folder is a
--     five-second job instead of a cd/mv/cd/mv dance. Oil's own `<leader>so`
--     / `<leader>sy` are not bound by its spec, so bind the one that exists
--     rather than advertising two keys for the same command.
cmd("<leader>fe", "<Cmd>Oil<CR>", "Oil: file browser")

-- ═══════════════════════════════════════════════════════════════════════════
--  5. GIT — <leader>g   (telescope.lua owns gs / gc / gb)
--     Late-bound so these work in every buffer, LSP-attached or not.
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>gg", gs("diffthis"), "Git: diff this file")
cmd("<leader>gD", gs("diffthis_word"), "Git: diff word under cursor")
cmd("<leader>gh", gs("stage_hunk"), "Git: stage hunk")
cmd("<leader>gH", gs("undo_stage_hunk"), "Git: unstage hunk")
cmd("<leader>gp", gs("preview_hunk"), "Git: preview hunk")
cmd("<leader>gr", gs("reset_hunk"), "Git: reset hunk")
cmd("<leader>gR", gs("reset_buffer"), "Git: reset whole buffer")
cmd("<leader>gl", blame(false), "Git: blame line")
cmd("<leader>gL", blame(true), "Git: blame line (full)")
cmd("]c", "]]", "Git: next hunk")
cmd("[c", "[[", "Git: previous hunk")

-- ═══════════════════════════════════════════════════════════════════════════
--  6. CODE / COLOUR — <leader>c
-- ═══════════════════════════════════════════════════════════════════════════

-- 6.1 The day/night switch. Both chords are bound because <leader>ct was the
--     original and <leader>cT is what the docs, the header and the cheatsheet
--     all advertise — having only one of them meant half the references pointed
--     at a key that did nothing.
local function toggle_theme()
	require("hearth_variant").toggle()
end
cmd("<leader>cT", toggle_theme, "Theme: toggle hearth night / day")
cmd("<leader>ct", toggle_theme, "Theme: toggle hearth night / day")

-- 6.2 Clipboard helpers. Handoff matters when someone else has to open the file.
cmd("<leader>cp", function()
	local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
	vim.fn.setreg("+", path)
	vim.fn.setreg("*", path)
	vim.notify("Copied: " .. path)
end, "Copy: absolute path to clipboard")

cmd("<leader>ck", function()
	local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
	vim.fn.setreg("+", name)
	vim.fn.setreg("*", name)
	vim.notify("Copied: " .. name)
end, "Copy: path relative to cwd")

-- 6.3 Scratch buffer for a quick calculation without losing your place.
cmd("<leader>cs", "<Cmd>enew<CR>", "New: scratch buffer")

-- 6.4 Global mirrors of the buffer-local LSP maps, so they work before/without
--     a server attaching. Buffer-local still wins inside an LSP buffer.
cmd("<leader>cr", function()
	vim.lsp.buf.rename()
end, "LSP: rename symbol")
cmd("<leader>ci", function()
	vim.lsp.buf.code_action({
		context = { only = { "source.organizeImports" }, diagnostics = {} },
		apply = true,
	})
end, "LSP: organize imports")

-- 6.5 Restart the servers on this buffer — the answer to "clangd stopped
--     knowing about my own headers".
cmd("<leader>cL", function()
	vim.lsp.stop_client(vim.lsp.get_clients({ bufnr = 0 }))
	vim.defer_fn(function()
		vim.cmd.edit()
	end, 300)
end, "LSP: restart on this buffer")

-- ═══════════════════════════════════════════════════════════════════════════
--  7. DIAGNOSTICS — <leader>d   (buffer-local <leader>q/Q come from LSP)
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>dd", wide_diagnostics, "Diagnostic: wide float")
cmd("<leader>dq", function()
	telescope("diagnostics", { bufnr = 0 })
end, "Diagnostic: this buffer")
cmd("<leader>dQ", function()
	telescope("diagnostics")
end, "Diagnostic: whole workspace")
cmd("<leader>du", function()
	local disabled = vim.diagnostic.is_disabled()
	vim.diagnostic.toggle(disabled)
	vim.notify("diagnostics " .. (disabled and "on" or "off"))
end, "Diagnostic: toggle globally")

-- ═══════════════════════════════════════════════════════════════════════════
--  8. HARPOON — <leader>h   (<C-e> opens the quick menu, set in harpoon.lua)
--     nav_next/nav_prev live on `harpoon.ui`, not on `harpoon`: calling
--     require("harpoon").nav_next() hit nil and threw the moment you pressed it.
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>ha", function()
	require("harpoon.mark").add_file()
end, "Harpoon: add this file")

cmd("<leader>hn", function()
	require("harpoon.ui").nav_next()
end, "Harpoon: next file")

cmd("<leader>hp", function()
	require("harpoon.ui").nav_prev()
end, "Harpoon: previous file")

cmd("<leader>hm", function()
	require("harpoon.ui").toggle_quick_menu()
end, "Harpoon: quick menu")

-- Slots 1-4, on <leader>h1..4 so they never fight <C-j/k/l>.
for i = 1, 4 do
	cmd("<leader>h" .. i, function()
		require("harpoon.ui").nav_file(i)
	end, "Harpoon: go to slot " .. i)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  9. TERMINAL — <leader>t   (<leader>tt is toggleterm's own open_mapping)
-- ═══════════════════════════════════════════════════════════════════════════
local function term(desc, dir)
	cmd("<leader>t" .. desc, function()
		local ok, tt = pcall(require, "toggleterm")
		if ok then
			tt.terminal:toggle({ direction = dir })
		end
	end, "Terminal: toggle " .. desc)
end
term("s", "horizontal")
term("v", "vertical")
term("f", "float")

-- ═══════════════════════════════════════════════════════════════════════════
-- 10. UI TOGGLES — <leader>u
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>uc", function()
	vim.opt_local.cursorline = not vim.opt_local.cursorline
end, "UI: toggle cursorline")

cmd("<leader>ur", function()
	vim.opt_local.relativenumber = not vim.opt_local.relativenumber
	vim.opt_local.number = true
end, "UI: toggle relative numbers")

cmd("<leader>un", function()
	vim.opt_local.number = not vim.opt_local.number
	vim.opt_local.relativenumber = false
end, "UI: toggle absolute numbers")

cmd("<leader>uw", function()
	vim.opt_local.wrap = not vim.opt_local.wrap
end, "UI: toggle soft wrap")

cmd("<leader>ui", function()
	local ok, ibl = pcall(require, "ibl")
	if ok and ibl.scope and ibl.scope.enabled then
		ibl.scope.enabled:toggle()
	end
end, "UI: toggle indent guides")

cmd("<leader>uq", function()
	-- get() returns a list of strings, so join it before testing emptiness
	local cc = table.concat(vim.opt.colorcolumn:get(), ",")
	vim.opt.colorcolumn = (cc == "") and "100" or ""
end, "UI: toggle the 100-column rule")

-- ═══════════════════════════════════════════════════════════════════════════
-- 11. ZOOM — <leader>z
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>zz", "<C-w>z", "Zoom: this window fullscreen")

-- ═══════════════════════════════════════════════════════════════════════════
-- 12. VIEW SCRIPTS — <leader>v
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>vx", "<Cmd>Alpha<CR>", "Dashboard: open")
cmd("<leader>vk", "<Cmd>cheatsheet<CR>", "Help: vim cheatsheet")
cmd("<leader>vh", function()
	telescope("help_tags")
end, "Help: tags")
cmd("<leader>vp", function()
	telescope("keymaps")
end, "Help: every keymap")

-- ═══════════════════════════════════════════════════════════════════════════
-- 13. BACK-COMPAT — everything that used to work still works
-- ═══════════════════════════════════════════════════════════════════════════
cmd("<leader>j", "<C-w>v", "Split: right (legacy <leader>j)")
cmd("<leader>k", "<C-w>s", "Split: below (new, pairs <leader>j)")
cmd("<leader>pv", "<Cmd>Ex<CR>", "Files: netrw fallback (legacy <leader>pv)")
cmd("<leader>e", "oif err != nil {<CR>}<Esc>Oreturn err<Esc>", "Go: err wrap snippet (legacy <leader>e)")

-- ═══════════════════════════════════════════════════════════════════════════
-- 14. TERMINAL MODE ESCAPE
-- ═══════════════════════════════════════════════════════════════════════════
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Terminal: escape to normal" })
map("t", "<C-c>", "<Esc><Esc>", { desc = "Terminal: Ctrl-C then escape" })
map("t", "<C-\\>", [[<C-\><C-n>]], { desc = "Terminal: Ctrl-backslash forces normal" })

-- ═══════════════════════════════════════════════════════════════════════════
-- 15. CHEATSHEET
-- ═══════════════════════════════════════════════════════════════════════════
map("n", "<leader>ch", require("remaps.cheatsheet").open, { desc = "Cheatsheet: every keymap" })