local ns = vim.api.nvim_create_namespace("sql_writes")

local WRITES = {}
for word in ([[
	INSERT UPDATE DELETE MERGE TRUNCATE INTO
	CREATE ALTER DROP GRANT REVOKE DENY
	EXEC EXECUTE BULK BACKUP RESTORE DBCC KILL SHUTDOWN
	WRITETEXT UPDATETEXT RECONFIGURE
	ENABLE DISABLE OPENQUERY OPENROWSET
]]):gmatch("%S+") do
	WRITES[word] = true
end

-- T-SQL block comments nest.
local function block_comment_end(text, pos)
	local depth = 1
	while depth > 0 do
		pos = text:find("[*/]", pos)
		if not pos then return #text end
		local pair = text:sub(pos, pos + 1)
		if pair == "/*" then
			depth, pos = depth + 1, pos + 2
		elseif pair == "*/" then
			depth, pos = depth - 1, pos + 2
		else
			pos = pos + 1
		end
	end
	return pos - 1
end

-- "]]" is an escaped "]" inside a bracketed name.
local function bracket_end(text, pos)
	local stop = text:find("]", pos, true)
	while stop and text:sub(stop + 1, stop + 1) == "]" do
		stop = text:find("]", stop + 2, true)
	end
	return stop or #text
end

local function closes_with(close)
	return function(text, pos)
		return select(2, text:find(close, pos, true)) or #text
	end
end

-- Each finds the last position of the span, given the position after its opener.
local SPAN_ENDS = {
	["--"] = closes_with("\n"),
	["/*"] = block_comment_end,
	["'"] = closes_with("'"),
	['"'] = closes_with('"'),
	["["] = bracket_end,
}

-- Blank out comments, strings and quoted identifiers, preserving positions.
local function mask(text)
	local out, pos = {}, 1
	while true do
		local start = text:find("[-/'\"%[]", pos)
		if not start then break end
		local open = text:sub(start, start + 1)
		if not SPAN_ENDS[open] then open = text:sub(start, start) end
		local span_end = SPAN_ENDS[open] -- nil for a lone "-" or "/"
		local stop = span_end and span_end(text, start + #open) or start
		out[#out + 1] = text:sub(pos, start - 1)
		out[#out + 1] = text:sub(start, stop):gsub("[^\n]", " ")
		pos = stop + 1
	end
	out[#out + 1] = text:sub(pos)
	return table.concat(out)
end

local function check(buf)
	local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
	local found = {}
	for i, line in ipairs(vim.split(mask(text), "\n")) do
		for col, word in line:gmatch("()([%w_@#$]+)") do
			if WRITES[word:upper()] then
				found[#found + 1] = {
					lnum = i - 1,
					col = col - 1,
					end_col = col - 1 + #word,
					severity = vim.diagnostic.severity.WARN,
					source = "sql-writes",
					message = "Not read-only: " .. word:upper(),
				}
			end
		end
	end
	vim.diagnostic.set(ns, buf, found)
end

local group = vim.api.nvim_create_augroup("sql_writes", { clear = true })
vim.api.nvim_create_autocmd({ "FileType", "TextChanged", "InsertLeave" }, {
	group = group,
	callback = function(ev)
		if vim.bo[ev.buf].filetype == "sql" then check(ev.buf) end
	end,
})
-- Diagnostics outlive :bdelete, so "]d" would reopen closed files.
vim.api.nvim_create_autocmd("BufUnload", {
	group = group,
	callback = function(ev) vim.diagnostic.reset(ns, ev.buf) end,
})
