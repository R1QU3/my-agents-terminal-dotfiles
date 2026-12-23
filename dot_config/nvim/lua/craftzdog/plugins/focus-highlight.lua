-- Realce da janela em foco: a janela ativa fica "emoldurada" por um separador
-- colorido, enquanto as inativas usam o separador apagado do tema. Assim da pra
-- saber de bate pronto se voce esta no editor, no explorer ou no Claude.
-- Nao mexe no background, entao preserva a transparencia do Ghostty.
--
-- Detalhe: no nvim o separador vertical pertence a janela da esquerda. Pra que
-- o painel mais a direita (ex: Claude) tambem ganhe contorno, um separador
-- acende quando a propria janela dona OU a vizinha imediata esta em foco.

local ACTIVE_COLOR = "#268bd2" -- azul solarized, bem visivel

local function define_hl()
	vim.api.nvim_set_hl(0, "WinSepActive", { fg = ACTIVE_COLOR })
end
define_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = define_hl })

-- Troca so a entrada WinSeparator do winhighlight, preservando o resto.
local function set_sep(win, on)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end
	local parts = {}
	for item in tostring(vim.wo[win].winhighlight):gmatch("[^,]+") do
		if not item:match("^WinSeparator:") then
			parts[#parts + 1] = item
		end
	end
	if on then
		parts[#parts + 1] = "WinSeparator:WinSepActive"
	end
	vim.wo[win].winhighlight = table.concat(parts, ",")
end

local function overlaps(a0, a1, b0, b1)
	return a0 < b1 and b0 < a1
end

-- w esta imediatamente a esquerda de target (compartilham um separador vertical)?
local function is_left_of(w, target)
	local pw, pt = vim.api.nvim_win_get_position(w), vim.api.nvim_win_get_position(target)
	local ww, wh = vim.api.nvim_win_get_width(w), vim.api.nvim_win_get_height(w)
	local th = vim.api.nvim_win_get_height(target)
	return (pw[2] + ww + 1 == pt[2]) and overlaps(pw[1], pw[1] + wh, pt[1], pt[1] + th)
end

-- w esta imediatamente acima de target (compartilham um separador horizontal)?
local function is_above(w, target)
	local pw, pt = vim.api.nvim_win_get_position(w), vim.api.nvim_win_get_position(target)
	local wh, ww = vim.api.nvim_win_get_height(w), vim.api.nvim_win_get_width(w)
	local tw = vim.api.nvim_win_get_width(target)
	return (pw[1] + wh + 1 == pt[1]) and overlaps(pw[2], pw[2] + ww, pt[2], pt[2] + tw)
end

local function refresh()
	local cur = vim.api.nvim_get_current_win()
	for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local on = (w == cur) or is_left_of(w, cur) or is_above(w, cur)
		set_sep(w, on)
	end
end

local group = vim.api.nvim_create_augroup("FocusHighlight", { clear = true })
vim.api.nvim_create_autocmd({ "WinEnter", "WinResized", "VimResized" }, {
	group = group,
	callback = refresh,
})

refresh()
