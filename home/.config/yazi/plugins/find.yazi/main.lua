--- @since 26.8.15

return {
	entry = function(_, job)
		local script = os.getenv("HOME") .. "/.config/yazi/find.sh"
		local args = { script }
		for i = 1, #job.args do
			args[#args + 1] = job.args[i]
		end

		local permit = ui.hide()
		local child, err = Command("sh")
			:arg(args)
			:stdin(Command.INHERIT)
			:stdout(Command.PIPED)
			:stderr(Command.INHERIT)
			:spawn()

		if not child then
			permit:drop()
			return ya.notify { title = "find", content = tostring(err), timeout = 3, level = "error" }
		end

		local output = child:wait_with_output()
		permit:drop()

		if not output or not output.status.success then
			return
		end

		local target = output.stdout:gsub("[\r\n]+$", "")
		if target ~= "" then
			ya.emit("reveal", { target })
		end
	end,
}
