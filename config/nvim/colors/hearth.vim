" Hearth — high-contrast dark variant. Palette + reasoning in ../lua/hearth.lua
highlight clear
set background=dark
lua require('hearth').apply('night')
lua require('hearth_lsp').setup()