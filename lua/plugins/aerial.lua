-- aerial v2.7.0 (the newest v2 tag, which is what AstroNvim's `version = "^2.2"` pin resolves to)
-- calls TSNode:start()/end_() and errors on Neovim 0.12. The TSNode:range() rewrite only exists
-- on master, unreleased, so it must be pinned by commit.
return {
  "stevearc/aerial.nvim",
  version = false,
  commit = "28fe6e822ae344544c379d60fcb13c9519a1f08a",
}
