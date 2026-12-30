--!strict
-- // espionage
-- // 30 December 2026 - 10:31:28

-- // TestService.lua

--[[

]]

---- Variables ----
-- Services
const ServerStorage = game:GetService("ServerStorage")

-- STink
const SPackages = ServerStorage.SPackages
const STink = require(SPackages.STink)

---- Types ----
-- Service
type TestService = {

	--val: string | number | boolean,
	--fn: (self: TestService) -> (),

} & STink.Service<TestService>

---- Functions ----

---- Initialize ----
-- Service
local TestService = {} :: TestService
TestService.__index = TestService
TestService.Name = script.Name

function TestService:TinkInit()

	print("what is this tink server tink")

end

function TestService:TinkStart() end

return TestService