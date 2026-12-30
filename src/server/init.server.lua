--!strict
-- // espionage
-- // 30 December 2026 - 10:29:48

-- // init.server.lua - ServerScript

--[[

]]

---- Variables ----
-- Services
const ServerStorage = game:GetService("ServerStorage")

-- STink
const SPackages = ServerStorage.SPackages
const STink = require(SPackages.STink)

-- ServicesFolder
const ServicesFold = script.Services

---- Intialize ----
-- STink
STink.LoadServicesDeep(ServicesFold)
STink.Start(function()
	print("Server Intialized!")
end)