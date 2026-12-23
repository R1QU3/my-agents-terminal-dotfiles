-- Cheatsheet: janela flutuante com os atalhos que configuramos, pra relembrar.
-- Abre com :Cheatsheet ou <leader>?  (fecha com q ou Esc).
-- Pra lista completa e pesquisavel de TODOS os atalhos use :Keymaps.

local CHEAT = {
	"  ATALHOS DA SUA CONFIG                     (leader = espaco)",
	"",
	"  Claude Code",
	"    <leader>ac       abrir/fechar o Claude",
	"    <leader>af       focar o terminal do Claude",
	"    <leader>as       enviar selecao/linha pro Claude  (normal/visual)",
	"    <leader>ab       adicionar o buffer atual ao contexto",
	"    <leader>am       escolher modelo",
	"    <leader>aa / ad  aceitar / rejeitar o diff proposto",
	"    Ctrl+;           alternar foco  editor <-> Claude",
	"",
	"  Navegacao / arquivos  (estilo VS Code)",
	"    Ctrl+P           buscar arquivos",
	"    Ctrl+Shift+F     buscar no conteudo (grep)",
	"    Ctrl+Shift+P     paleta de comandos",
	"    Ctrl+B           abrir/fechar a arvore lateral (explorer)",
	"    Ctrl+Shift+E     explorer (focar/abrir)",
	"    Ctrl+Shift+G     arquivos modificados (source control)",
	"",
	"  Editar",
	"    Ctrl+Z           desfazer",
	"    Ctrl+Shift+Z     refazer",
	"    <leader>m        ligar/desligar o mouse",
	"",
	"  Janelas / splits / abas",
	"    ss / sv          split horizontal / vertical",
	"    sh sj sk sl      mover o foco entre as janelas",
	"    Ctrl+w h/j/k/l   idem, a partir do terminal do Claude",
	"    te               nova aba    |    Tab / Shift+Tab   trocar de aba",
	"",
	"  Da base (craftzdog)",
	"    sf               explorer flutuante (Oil)",
	"    ;f  ;r  ;;       arquivos / grep / repetir ultima busca",
	"    \\\\               lista de buffers",
	"    ;g  ;h           lazygit / git diff (hunks)",
	"",
	"  Comandos:  :Files  :Grep  :Tree  :Changes  :MouseToggle",
	"             :Keymaps (lista completa)   :Cheatsheet (esta tela)",
	"",
	"  (q ou Esc pra fechar)",
}

local function open()
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, CHEAT)
	vim.bo[buf].modifiable = false
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].filetype = "help"

	local width = 68
	local height = #CHEAT
	local cols, rows = vim.o.columns, vim.o.lines
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = math.min(height, rows - 4),
		col = math.max(0, math.floor((cols - width) / 2)),
		row = math.max(0, math.floor((rows - height) / 2)),
		style = "minimal",
		border = "rounded",
		title = " Cheatsheet ",
		title_pos = "center",
	})
	vim.wo[win].winhighlight = "FloatBorder:WinSepActive"

	local function close()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, true)
		end
	end
	vim.keymap.set("n", "q", close, { buffer = buf, nowait = true, silent = true })
	vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true, silent = true })
end

vim.api.nvim_create_user_command("Cheatsheet", open, { desc = "Mostrar os atalhos configurados" })
vim.keymap.set("n", "<leader>?", open, { desc = "Cheatsheet (atalhos)" })
