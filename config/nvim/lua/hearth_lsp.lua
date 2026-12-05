-- Hearth × LSP semantic tokens.
--
-- Neovim paints every semantic token as three stacked extmarks:
--   @lsp.type.<type>.<filetype>                    priority +0
--   @lsp.mod.<modifier>.<filetype>                 priority +1
--   @lsp.typemod.<type>.<modifier>.<filetype>      priority +2
-- at semantic_tokens priority (125), i.e. above treesitter (100). Nothing maps
-- those names to colours out of the box, so a token we don't style carries no
-- colour of its own and the treesitter capture underneath shows through. That
-- is why imports, `self`, parameters and deprecations were all flat: the token
-- vocabulary had nothing to land on.
--
-- The engine resolves the group name when it sets the extmark, so simply
-- defining the group afterwards is too late for that token. We therefore
-- re-apply the token ourselves with `semantic_tokens.highlight_token` at +3,
-- which sits above all three stacked marks and lets a modifier's attribute win
-- over its type's colour.
--
-- Targets are highlight groups, not hexes, so these always track the palette.

local M = {}

-- semantic token type -> hearth group
local TYPE_MAP = {
	-- functions
	["function"] = "@function",
	["method"] = "@function",
	["member"] = "@variable.member",
	-- classes / types
	["class"] = "@type",
	["className"] = "@type",
	["interface"] = "@type",
	["struct"] = "@type",
	["enum"] = "@type",
	["enumMember"] = "@constant",
	["type"] = "@type",
	["typeAlias"] = "@type.definition",
	["typeParameter"] = "@type",
	-- namespacing (this is what colours `import os` in python)
	["namespace"] = "@module",
	["module"] = "@module",
	["package"] = "@module",
	-- values
	["variable"] = "@variable",
	["parameter"] = "@variable.parameter",
	["variableParameter"] = "@variable.parameter",
	["variableGlobal"] = "@variable.global",
	["variableBuiltin"] = "@variable.builtin",
	["variableClass"] = "@variable.member",
	["variableStatic"] = "@constant",
	["constant"] = "@constant",
	["property"] = "@property",
	["field"] = "@property",
	["self"] = "@variable.builtin",
	["this"] = "@variable.builtin",
	["macro"] = "@macro",
	["label"] = "@label",
	["decorator"] = "@attribute",
	["angle"] = "@punctuation.bracket",
	["bracket"] = "@punctuation.bracket",
	["delimiter"] = "@punctuation.delimiter",
	-- literals
	["string"] = "@string",
	["stringEscape"] = "@string.escape",
	["regexp"] = "@string.regexp",
	["embedded"] = "@string",
	["number"] = "@number",
	["decimal"] = "@number",
	["numberFloat"] = "@number",
	["boolean"] = "@boolean",
	["null"] = "@constant",
	["unit"] = "@number",
	["tag"] = "@tag",
	-- syntax-ish
	["keyword"] = "@keyword",
	["controlKeyword"] = "@keyword",
	["modifier"] = "@keyword",
	["operator"] = "@operator",
	["typeOperator"] = "@operator",
	["comment"] = "@comment",
	["commentDoc"] = "@comment",
	["text"] = "@text",
	-- dimmed rather than red: a half-written file is full of these and
	-- painting them in the error hue is the loudest thing a theme can do
	["unresolvedReference"] = "@comment",
}

-- unknown server-specific types (rust-analyzer, gopls and ocamllsp all send
-- their own) degrade to plain body text rather than staying unstyled
local TYPE_FALLBACK = "@variable"

-- modifiers worth showing, most specific first. Anything not listed stays a
-- no-op on purpose, so the full LSP modifier list doesn't turn into noise.
local MOD_ATTRS = {
	["deprecated"] = { strikethrough = true },
	["defaultLibrary"] = { italic = true },
	["readonly"] = { italic = true },
	["documentation"] = { italic = true },
	["abstract"] = { italic = true },
}

local done = {}

local function set_hl(group, hl)
	if done[group] then
		return
	end
	done[group] = true
	pcall(vim.api.nvim_set_hl, 0, group, hl)
end

local function link(group, target)
	set_hl(group, { link = target })
end

local function attrs(group, a)
	set_hl(group, a)
end

--- Reset the cache. Called on colorscheme load and on ColorScheme, because
--- `:colorscheme` wipes every highlight group out from under us.
function M.apply()
	done = {}
end

--- Style one token and re-apply it. Cheap after the first token of a kind:
--- the `done` table makes the group lookups O(1).
---@param bufnr integer
---@param token table|nil as delivered in `ev.data.token`
---@param client_id integer|nil
function M.token(bufnr, token, client_id)
	if not token or not token.type then
		return
	end
	local ft = vim.bo[bufnr].filetype
	if ft == "" then
		return
	end

	local type_group = "@lsp.type." .. token.type .. "." .. ft
	link(type_group, TYPE_MAP[token.type] or TYPE_FALLBACK)

	-- a styled modifier rides on top of the type's colour instead of replacing it
	local top = type_group
	for mod in pairs(token.modifiers or {}) do
		local a = MOD_ATTRS[mod]
		if a then
			attrs("@lsp.mod." .. mod .. "." .. ft, a)
			local typemod = "@lsp.typemod." .. token.type .. "." .. mod .. "." .. ft
			attrs(typemod, a)
			top = typemod
		end
		-- unstyled modifiers are deliberately left undefined: an undefined
		-- group is a no-op, whereas linking them to Normal would repaint the
		-- token and throw away the type colour underneath
	end

	if client_id and vim.lsp.semantic_tokens and vim.lsp.semantic_tokens.highlight_token then
		pcall(vim.lsp.semantic_tokens.highlight_token, token, bufnr, client_id, top, {
			priority = vim.hl.priorities.semantic_tokens + 3,
		})
	end
end

--- Ask every attached server for fresh tokens. `:colorscheme` wipes our groups,
--- and the extmarks nvim already placed hold ids that no longer resolve, so the
--- colours only come back once the server re-sends them.
local function refresh()
	vim.schedule(function()
		local st = vim.lsp.semantic_tokens
		if not (st and st.enable) then
			return
		end
		for _, client in ipairs(vim.lsp.get_clients()) do
			for _, bufnr in ipairs(client.attached_buffers or {}) do
				local filter = { bufnr = bufnr, client_id = client.id }
				pcall(st.enable, false, filter)
				pcall(st.enable, true, filter)
			end
		end
	end)
end

function M.setup()
	M.apply()

	local group = vim.api.nvim_create_augroup("hearth-semantic-tokens", { clear = true })

	vim.api.nvim_create_autocmd("LspTokenUpdate", {
		group = group,
		desc = "Map semantic tokens onto the hearth palette",
		callback = function(args)
			M.token(args.buf, args.data and args.data.token, args.data and args.data.client_id)
		end,
	})

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		desc = "Re-apply semantic token colours after a colorscheme change",
		callback = function()
			M.apply()
			refresh()
		end,
	})
end

return M
