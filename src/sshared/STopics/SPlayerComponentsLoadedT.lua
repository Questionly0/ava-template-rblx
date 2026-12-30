--!strict
-- // avarjbeqf
-- // 20 April 2026 - 11:54:59

-- // SPlayerComponentsLoadedT.lua - ServerTopic

--[[

]]

---- Variables ----
-- Services
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Signal
const Packages = ReplicatedStorage.Packages
const Signal = require(Packages.Signal)

-- Topic
const Topic = Signal.new()

---- Initialize ----
-- Topic
const SPlayerComponentsLoadedT = {}

function SPlayerComponentsLoadedT:Connect(fn: (player: Player) -> ())
	return Topic:Connect(fn)
end

function SPlayerComponentsLoadedT:Fire(player: Player)
	Topic:Fire(player)
end

return SPlayerComponentsLoadedT