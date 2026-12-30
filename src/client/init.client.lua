--!strict
-- // espionage
-- // 30 December 2026 - 10:30:31

-- // init.client.lua - ClientScript

--[[

]]

---- Variables ----
-- Services
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Tink
const Packages = ReplicatedStorage:WaitForChild("Packages")
const Tink = require(Packages:WaitForChild("Tink"))

-- ControllersFolder
const ControllersFold = script:WaitForChild("Controllers")

---- Intialize ----
-- Tink
Tink.LoadControllersDeep(ControllersFold)
Tink.Start(function()
	print("Client Intialized!")
end)