local ScriptEditorService = game:GetService("ScriptEditorService")

local function trim(s: string)
	return assert(string.match(s, "^%s*(.-)[%s,;]*$"))
end

type Record = {
	alias: string,
	config: ModuleScript,
	path: string,
}

export type Targets = { [Instance]: string }

local function extract(source: string): { [string]: string }
	local body = string.match(source, "aliases%s*=%s*{(.-)}")
		or string.match(source, '%["aliases"%]%s*=%s*{(.-)}')
		or string.match(source, "%['aliases'%]%s*=%s*{(.-)}")
	if not body then
		return {}
	end

	local aliases = {}
	for _, line in string.split(trim(body), "\n") do
		local lhs, rhs = unpack(string.split(line, "="))
		if not lhs or not rhs then
			continue
		end
		lhs = trim(lhs)
		rhs = trim(rhs)

		local name
		if string.sub(lhs, 1, 1) == "[" then
			name = string.sub(lhs, 3, -3)
		else
			name = string.match(lhs, "^[_%a][_%w]*$")
		end
		if not name then
			continue
		end

		local pathOpen = string.sub(rhs, 1, 1)
		if pathOpen ~= '"' and pathOpen ~= "'" then
			continue
		end

		local path = string.match(rhs, `%b{pathOpen}{pathOpen}`)
		if not path then
			continue
		end

		aliases[name] = string.sub(path, 2, -2)
	end

	return aliases
end

local function resolve(record: Record): Instance?
	local inst: Instance?
	local remaining: string

	local path = record.path
	local gameRemaining = string.match(path, "^@game/(.*)$")
	if gameRemaining then
		inst = game
		remaining = gameRemaining
	elseif string.sub(path, 1, 2) == "./" or string.sub(path, 1, 3) == "../" then
		inst = record.config.Parent
		remaining = path
	else
		return nil
	end

	for _, item in string.split(remaining, "/") do
		if inst == nil then
			return nil
		elseif item == ".." then
			inst = inst.Parent
		elseif item ~= "." and item ~= "" then
			inst = inst:FindFirstChild(item)
		end
	end

	return inst
end

--[[
aliases are case-insensitive
when more than one config defines the same alias, the closest to the requiring module is used
]]
local function get(root: LuaSourceContainer): Targets
	local modules: { ModuleScript } = {}

	local current = root.Parent
	while current ~= nil and current ~= game do
		local child = current:FindFirstChild(".config")
		if child and child:IsA("ModuleScript") then
			table.insert(modules, child)
		end
		current = current.Parent
	end

	local aliases: { [string]: Record } = {}
	for _, module in modules do
		local source = ScriptEditorService:GetEditorSource(module)
		for alias, path in extract(source) do
			local key = string.lower(alias)
			if not aliases[key] then
				aliases[key] = {
					alias = alias,
					path = path,
					config = module,
				}
			end
		end
	end

	local targets = {}
	for _, record in aliases do
		local target = resolve(record)
		if target then
			local alias = record.alias
			local existing = targets[target]
			if not existing or #alias < #existing or (#alias == #existing and alias < existing) then
				targets[target] = alias
			end
		end
	end

	return targets
end

return {
	get = get,
}
