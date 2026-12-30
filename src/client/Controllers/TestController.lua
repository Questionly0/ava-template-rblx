--!strict
-- // espionage
-- // 30 December 2026 - 10:31:03

-- // TestController.lua

--[[

]]

---- Variables ----
-- Services
const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Tink
const Packages = ReplicatedStorage:WaitForChild("Packages")
const Tink = require(Packages:WaitForChild("Tink"))

---- Types ----
-- Controller
type TestController = {

	--val: string | number | boolean,
	--fn: (self: TestController) -> (),

} & Tink.Controller<TestController>

---- Functions ----

---- Initialize ----
-- Controller
local TestController = {} :: TestController
TestController.__index = TestController
TestController.Name = script.Name

function TestController:TinkInit()

	print("what is this tink tink tink sahur")

end

function TestController:TinkStart() end

return TestController