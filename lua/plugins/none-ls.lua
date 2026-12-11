-- AstroNvim 5.2.6 pins none-ls to 78646072 (2025-04-22), which reads
-- vim.lsp.protocol._request_name_to_capability; that internal table was removed in
-- Neovim 0.12, so every file open errors in null-ls/client.lua. Upstream fixed it in 0b281893.
return {
  "nvimtools/none-ls.nvim",
  commit = "0b281893e36fe147077b49f022bf9cd78af3ad12",
}
