-- Regression: a higher-priority search highlight (fzf-lua's grep preview paints
-- its match with an hl_group extmark in its own namespace) must stay visible on a
-- commit-lens line. commit-lens used to paint the whole line with line_hl_group,
-- which Neovim draws over any hl_group background regardless of priority, so the
-- match on a marked line lost its colour. The tint must still show on the rest of
-- the line.
local H = dofile(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h") .. "/helpers.lua")

H.case("search-overlay", function()
	-- Cell attributes are read from the rendered grid, which needs a redraw first.
	-- Experimental API: skip cleanly if this nvim does not expose it.
	if not vim.api.nvim__inspect_cell then
		print("SKIP search-overlay (nvim__inspect_cell unavailable)")
		return
	end

	local core = H.setup({ sign_text = "│ " })
	local repo = H.new_repo()
	H.write(repo, "f.txt", "alpha\nneedle one\nbeta\n")
	H.commit(repo, "first")
	H.write(repo, "f.txt", "alpha\nneedle two CHANGED\nbeta\n")
	local c2 = H.commit(repo, "second")

	local buf = H.edit(repo, "f.txt")
	vim.cmd("CommitLens " .. c2)
	H.eq(H.await_marks(core, buf), { 2 }, "line 2 is marked")

	-- Stand-in for fzf-lua's preview match: a distinct bg, on "needle" (line 2).
	vim.api.nvim_set_hl(0, "CommitLensTestMatch", { fg = "#282c34", bg = "#d19a66" })
	local match_ns = vim.api.nvim_create_namespace("commit-lens.test.match")
	vim.api.nvim_buf_set_extmark(buf, match_ns, 1, 0, {
		end_row = 1,
		end_col = 6,
		hl_group = "CommitLensTestMatch",
	})

	-- Screen layout: sign column + number column come before the text, so locate
	-- the text by scanning for the match's first and last characters.
	local function cell_bg(col)
		vim.cmd("redraw!")
		local cell = vim.api.nvim__inspect_cell(1, 1, col)
		return cell[2].background
	end
	local match_bg = vim.api.nvim_get_hl(0, { name = "CommitLensTestMatch" }).bg
	local tint_bg = vim.api.nvim_get_hl(0, { name = "CommitLensLine" }).bg

	-- Find the screen column of "n" (start of "needle") and of "t" in "two"
	-- (unmatched text on the same marked line).
	local needle_col, two_col
	vim.cmd("redraw!")
	for col = 0, 40 do
		local ch = vim.api.nvim__inspect_cell(1, 1, col)[1]
		if ch == "n" and not needle_col then needle_col = col end
		if ch == "t" and needle_col and not two_col then two_col = col end
	end
	H.ok(needle_col ~= nil and two_col ~= nil, "found needle/two columns on the screen")

	H.eq(cell_bg(needle_col), match_bg, "search match keeps its own bg on a marked line")
	H.eq(cell_bg(two_col), tint_bg, "unmatched text on the marked line keeps the commit-lens tint")
end)
