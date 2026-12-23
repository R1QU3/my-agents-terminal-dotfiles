-- Atalhos no estilo VS Code + comandos ":" para buscar arquivos/conteudo.
-- Tudo aqui eh ADITIVO: os atalhos originais do craftzdog (;f, ;r, sf, \\)
-- continuam funcionando. Pra remover essa camada, apague este arquivo e o
-- require correspondente em plugins/init.lua.

local map = vim.keymap.set

-- Abre/fecha a arvore lateral (igual Ctrl+B do VS Code).
-- Prende o explorer na pasta onde o nvim foi aberto (cwd): nao sobe alem dela.
local function toggle_tree()
	local snacks = require("snacks")
	local open = snacks.picker.get({ source = "explorer" })
	if open and #open > 0 then
		open[1]:close()
		return
	end

	local root = vim.fs.normalize(vim.fn.getcwd())
	snacks.picker.explorer({
		cwd = root,
		actions = {
			-- Backspace (subir de pasta): nao deixa passar do root do projeto.
			explorer_up = function(picker)
				if vim.fs.normalize(picker:cwd()) == root then
					return
				end
				picker:set_cwd(vim.fs.dirname(picker:cwd()))
			end,
		},
	})
end

----------------------------------------------------------------------
-- Comandos ":" (precisam comecar com maiuscula)
----------------------------------------------------------------------

-- :Files [filtro]  -> picker de arquivos, com filtro inicial opcional
vim.api.nvim_create_user_command("Files", function(o)
	require("snacks").picker.files(o.args ~= "" and { pattern = o.args } or {})
end, { nargs = "*", desc = "Buscar arquivos por nome" })

-- :Grep <texto>  -> busca o texto no conteudo dos arquivos (ripgrep)
vim.api.nvim_create_user_command("Grep", function(o)
	require("snacks").picker.grep(o.args ~= "" and { search = o.args } or {})
end, { nargs = "*", desc = "Buscar conteudo nos arquivos" })

-- :Tree  -> abre/fecha a arvore lateral
vim.api.nvim_create_user_command("Tree", toggle_tree, { desc = "Abrir/fechar a arvore de arquivos" })

----------------------------------------------------------------------
-- Atalhos Ctrl+letra no estilo VS Code
-- (Ctrl+Shift+* dependem do protocolo kitty, que o Ghostty + nvim 0.12 tem)
----------------------------------------------------------------------

-- Ctrl+P  -> buscar arquivos
map("n", "<C-p>", function()
	require("snacks").picker.files()
end, { desc = "Buscar arquivos (Ctrl+P)" })

-- Ctrl+B  -> abrir/fechar arvore lateral
map("n", "<C-b>", toggle_tree, { desc = "Toggle arvore de arquivos (Ctrl+B)" })

-- Ctrl+Shift+F  -> buscar no conteudo (grep)
map("n", "<C-S-f>", function()
	require("snacks").picker.grep()
end, { desc = "Buscar no conteudo (Ctrl+Shift+F)" })

-- Ctrl+Shift+P  -> paleta de comandos
map("n", "<C-S-p>", function()
	require("snacks").picker.commands()
end, { desc = "Paleta de comandos (Ctrl+Shift+P)" })

-- Ctrl+Shift+E  -> focar/abrir a arvore lateral (igual VS Code)
map("n", "<C-S-e>", toggle_tree, { desc = "Explorer (Ctrl+Shift+E)" })

-- Ctrl+Shift+G  -> painel de alteracoes (source control): arquivos modificados
-- na arvore de trabalho (o que o agente/voce mexeu), com preview do diff.
local function toggle_changes()
	local snacks = require("snacks")
	local open = snacks.picker.get({ source = "git_status" })
	if open and #open > 0 then
		open[1]:close()
	else
		snacks.picker.git_status()
	end
end
vim.api.nvim_create_user_command("Changes", toggle_changes, { desc = "Arquivos modificados (git status)" })
map("n", "<C-S-g>", toggle_changes, { desc = "Alteracoes / source control (Ctrl+Shift+G)" })

-- :Keymaps  -> lista completa e pesquisavel de TODOS os atalhos (snacks)
vim.api.nvim_create_user_command("Keymaps", function()
	require("snacks").picker.keymaps()
end, { desc = "Listar todos os atalhos (pesquisavel)" })

-- Ctrl+Z  -> desfazer (undo). Substitui o "suspender o nvim".
map("n", "<C-z>", "u", { desc = "Desfazer (undo)" })
map("i", "<C-z>", "<C-o>u", { desc = "Desfazer (undo)" })
map("x", "<C-z>", "<Esc>u", { desc = "Desfazer (undo)" })

-- Ctrl+Shift+Z  -> refazer (redo)
map("n", "<C-S-z>", "<C-r>", { desc = "Refazer (redo)" })
map("i", "<C-S-z>", "<C-o><C-r>", { desc = "Refazer (redo)" })
map("x", "<C-S-z>", "<Esc><C-r>", { desc = "Refazer (redo)" })

----------------------------------------------------------------------
-- Mouse: os dois modos. Liga por padrao (clique/scroll disponiveis) e
-- da um toggle pra alternar com o modo keyboard-only quando quiser treinar.
-- (Sobrepoe o `mouse = ""` do craftzdog em config/options.lua.)
----------------------------------------------------------------------
vim.opt.mouse = "a"

local function toggle_mouse()
	if vim.o.mouse == "" then
		vim.o.mouse = "a"
		vim.notify("Mouse ON (clique e scroll)", vim.log.levels.INFO, { title = "Mouse" })
	else
		vim.o.mouse = ""
		vim.notify("Mouse OFF (keyboard-only)", vim.log.levels.INFO, { title = "Mouse" })
	end
end

vim.api.nvim_create_user_command("MouseToggle", toggle_mouse, { desc = "Alternar mouse on/off" })
map("n", "<leader>m", toggle_mouse, { desc = "Toggle mouse (on/off)" })
