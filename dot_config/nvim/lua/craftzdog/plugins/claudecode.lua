-- Claude Code integration (coder/claudecode.nvim)
-- Sobe um servidor WebSocket local; o CLI do Claude conecta via lockfile em
-- ~/.claude/ide/ usando o mesmo protocolo da extensao oficial do VS Code.
require("claudecode").setup({
	-- Abre o Claude dentro do nvim (painel), via snacks, que voce ja tem.
	terminal = {
		provider = "snacks",
		split_side = "right",
		split_width_percentage = 0.35,
	},
})

local keymap = vim.keymap

-- <leader>a* : cluster do Claude Code (AI)
keymap.set("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Claude: toggle" })
keymap.set("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Claude: focar terminal" })
keymap.set("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Claude: adicionar buffer ao contexto" })
keymap.set("n", "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", { desc = "Claude: escolher modelo" })
keymap.set({ "n", "v" }, "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Claude: enviar selecao/linha" })

-- Diffs propostos pelo Claude: aceitar / rejeitar
keymap.set("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Claude: aceitar diff" })
keymap.set("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Claude: rejeitar diff" })

-- Navegacao de janela a partir do terminal: Ctrl-w sai do modo terminal e
-- vira o prefixo de janela do nvim, entao Ctrl-w h/j/k/l pula pro editor sem
-- precisar de Ctrl-\ Ctrl-n antes.
keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], { desc = "Prefixo de janela a partir do terminal" })

-- Ctrl+; alterna o foco entre editor e Claude (uma tecla, nos dois sentidos).
-- No editor: pula pro Claude e ja entra digitando.
keymap.set("n", "<C-;>", function()
	vim.cmd("wincmd p")
	if vim.bo.buftype == "terminal" then
		vim.cmd("startinsert")
	end
end, { desc = "Alternar foco editor <-> Claude" })
-- No terminal do Claude: sai do modo terminal e volta pro editor (normal mode).
keymap.set("t", "<C-;>", [[<C-\><C-n><C-w>p]], { desc = "Alternar foco editor <-> Claude" })
