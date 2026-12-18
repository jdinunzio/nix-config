--- @since 26.9.1

local formats = {
	zip = { executable = "zip", args = { "-q", "-r" }, extension = ".zip" },
	["tar.gz"] = { executable = "tar", args = { "-czf" }, extension = ".tar.gz" },
}

local selected_or_hovered = ya.sync(function()
	local urls = {}
	for _, file in pairs(cx.active.selected) do
		urls[#urls + 1] = file.url
	end
	if #urls == 0 and cx.active.current.hovered then
		urls[1] = cx.active.current.hovered.url
	end
	return urls
end)

local function notify(message, level)
	ya.notify({ title = "Compress folders", content = message, level = level, timeout = 8 })
end

local function run(executable, args, cwd)
	local output, err = Command("/usr/bin/env"):arg(executable):arg(args):cwd(cwd):output()
	if not output then
		return nil, tostring(err)
	elseif not output.status.success then
		local detail = (output.stderr .. "\n" .. output.stdout):match("^%s*(.-)%s*$")
		return nil, executable .. " failed (exit " .. tostring(output.status.code) .. "): " .. detail
	end
	return true
end

local function cleanup(temp, archive)
	local ok, err = fs.remove("file", archive)
	if not ok and err.code ~= 2 then
		notify("Could not remove " .. tostring(archive) .. ": " .. tostring(err), "error")
	end
	ok, err = fs.remove("dir", temp)
	if not ok then
		notify("Could not remove " .. tostring(temp) .. ": " .. tostring(err), "error")
	end
end

return {
	entry = function(_, job)
		local format_name = job.args[1] or "zip"
		local format = formats[format_name]
		if not format then
			return notify("Unsupported format: " .. format_name .. ". Choose zip or tar.gz.", "error")
		end

		local urls = selected_or_hovered()
		if #urls == 0 then
			return notify("Select a folder or place the cursor on one first.", "error")
		end
		table.sort(urls, function(a, b) return tostring(a) < tostring(b) end)

		local targets = {}
		for _, url in ipairs(urls) do
			if tostring(url):sub(1, 1) ~= "/" or not url.parent or not url.name then
				return notify("Only local folders are supported: " .. tostring(url), "error")
			end
			local cha, err = fs.cha(url)
			if not cha then
				return notify("Cannot inspect " .. tostring(url) .. ": " .. tostring(err), "error")
			elseif not cha.is_dir or cha.is_link then
				return notify("Selection contains a non-folder or symlink: " .. tostring(url), "error")
			end

			local target = url.parent:join(url.name .. format.extension)
			local existing, target_err = fs.cha(target)
			if existing then
				return notify("Archive already exists: " .. tostring(target), "error")
			elseif target_err.code ~= 2 then
				return notify("Cannot inspect " .. tostring(target) .. ": " .. tostring(target_err), "error")
			end
			targets[#targets + 1] = { source = url, archive = target }
		end

		local completed = 0
		for _, target in ipairs(targets) do
			local source = target.source
			local temp, err = fs.unique("dir", source.parent:join(".zip-folders"))
			if not temp then
				return notify("Cannot create temporary directory: " .. tostring(err), "error")
			end
			local archive = temp:join("archive" .. format.extension)
			local args = {}
			for _, arg in ipairs(format.args) do
				args[#args + 1] = arg
			end
			args[#args + 1] = tostring(archive)
			args[#args + 1] = "--"
			args[#args + 1] = "./" .. source.name

			local ok, command_err = run(format.executable, args, tostring(source.parent))
			if ok then
				-- Hard-link publication refuses an existing destination, even after preflight.
				ok, command_err = run("ln", {
					"-T", "--", tostring(archive), tostring(target.archive),
				}, tostring(source.parent))
			end
			cleanup(temp, archive)
			if not ok then
				return notify(
					string.format("%d/%d archives created. %s: %s", completed, #targets, source.name, command_err),
					"error"
				)
			end
			completed = completed + 1
		end
		notify(string.format("Created %d %s archive(s).", completed, format_name), "info")
	end,
}
