--!strict
-- // ava
-- // 30 December 2026 - 11:55:53

-- // SKill.lua - ServerComponent

--[[

]]

---- Variables ----
-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- TinkServices
local Services = ServerScriptService.server.Services
local ComponentService = require(Services.ComponentService)

-- Trove
local Packages = ReplicatedStorage.Packages
local Trove = require(Packages.Trove)

---- Types ----
-- Component
type SKill = {

	Part: Part,
	--val: string | number | boolean,

	new: (part: Part) -> SKill,
	--fn: (self: SKill) -> (),

} & ComponentService.Component<SKill>

---- Initialize ----
-- Component
local SKill = {} :: SKill
SKill.__index = SKill
SKill.Tag = "Kill"

function SKill.new(part: Part)
	local self = {} :: SKill; setmetatable(self, SKill)
	self._trove = Trove.new()

	self.Part = part

	return self
end

function SKill:Init()

	self.Part.BrickColor = BrickColor.Red()

	self._trove:Add(self.Part.Touched:Connect(function(part: BasePart)
		local humanoid = part.Parent and part.Parent:FindFirstChildWhichIsA("Humanoid")
		if not humanoid then return end

		humanoid.Health = 0
		print("yo")

		self.Part.BrickColor = BrickColor.DarkGray()
		task.delay(2, function()
			self.Part.BrickColor = BrickColor.Red()
		end)
	end))

end

function SKill:Checks()
	return ComponentService:CheckComponent(self, {
		Part = "Part",
		--prop = "type",
	})
end

function SKill:Destroy(fromComp: boolean?)

	if fromComp then
		self._trove:Destroy()
	else
		ComponentService:RemoveComponent(self.Part, self.Tag)
	end

end

return SKill