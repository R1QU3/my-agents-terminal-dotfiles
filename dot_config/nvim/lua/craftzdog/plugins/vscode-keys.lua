-- Atalhos no estilo VS Code + comandos ":" para buscar arquivos/conteudo.
-- Tudo aqui eh ADITIVO: os atalhos originais do craftzdog (;f, ;r, sf, \\)
-- continuam funcionando. Pra remover essa camada, apague este arquivo e o
-- require correspondente em plugins/init.lua.

local map = vim.keymap.set

-- Abre/fecha a arvore lateral (igual Ctrl+B do VS Code).
local function toggle_tree()
	local snacks = require("snacks")
	local open = snacks.picker.get({ source = "explorer" })
	if open and #open > 0 then
		open[1]:close()
	else
		snacks.picker.explorer()
	end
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

-- Ctrl+Z  -> desfazer (undo). Substitui o "suspender o nvim".
map("n", "<C-z>", "u", { desc = "Desfazer (undo)" })
map("i", "<C-z>", "<C-o>u", { desc = "Desfazer (undo)" })
map("x", "<C-z>", "<Esc>u", { desc = "Desfazer (undo)" })

-- Ctrl+Shift+Z  -> refazer (redo)
map("n", "<C-S-z>", "<C-r>", { desc = "Refazer (redo)" })
map("i", "<C-S-z>", "<C-o><C-r>", { desc = "Refazer (redo)" })
map("x", "<C-S-z>", "<Esc><C-r>", { desc = "Refazer (redo)" })
