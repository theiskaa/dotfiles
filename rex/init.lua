-- Rex config, carried over from ghostty + tmux.

local terminal = "com.superlogical.terminal"

-- cmd+s saves in neovim: escape, :w, enter.
rex.action{
	name = "nvim_save",
	title = "Save in Neovim",
	run = function(ctx)
		rex.block.call(terminal, "write", { block_id = ctx.block_id, data = "\27:w\r" })
	end,
}

rex.bind("shift+cmd+,", "client.tab.rename")
rex.bind("cmd+k", "session.switch")
for i = 1, 9 do
	rex.bind("cmd+" .. i, "client.tab.goto", { index = i })
end
rex.bind("shift+cmd+[", "client.tab.previous")
rex.bind("shift+cmd+]", "client.tab.next")
-- shift+cmd+n stays Rex's new session.
rex.bind("cmd+n", "pane.split", { direction = "down" })
rex.bind("cmd+d", "pane.split", { direction = "right" })
rex.bind("cmd+s", "nvim_save")
rex.bind("cmd+t", "client.tab.new")
rex.bind("shift+cmd+t", "pane.move_to_new_tab")
rex.bind("cmd+w", "pane.close")
rex.bind("cmd+z", "pane.zoom")
-- BEGIN ATLAS REX PLUGIN
-- source: 1cd66f1b8f00f8424208bf2bd5962622d41853e23325537d7124f1994bb6730a
dofile("\047\085\115\101\114\115\047\116\104\101\105\115\107\097\097\047\046\099\111\110\102\105\103\047\114\101\120\047\112\108\117\103\105\110\115\047\097\116\108\097\115\047\105\110\105\116\046\108\117\097").setup({ bin = "\047\085\115\101\114\115\047\116\104\101\105\115\107\097\097\047\100\101\118\047\112\114\111\106\101\099\116\115\047\097\116\108\097\115\045\114\101\120\045\112\108\117\103\105\110\047\105\110\116\101\114\110\097\108\047\114\101\120\045\112\108\117\103\105\110\047\099\097\110\100\105\100\097\116\101\047\065\116\108\097\115\046\097\112\112\047\067\111\110\116\101\110\116\115\047\077\097\099\079\083\047\097\116\108\097\115" })
-- END ATLAS REX PLUGIN
