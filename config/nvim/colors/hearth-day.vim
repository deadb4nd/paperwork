" Hearth — high-contrast light variant. Same hue map, inverted.
" Palette + reasoning in ../lua/hearth.lua. Switch with <leader>cT
highlight clear
set background=light
lua require('hearth').apply('day')
lua require('hearth_lsp').setup()