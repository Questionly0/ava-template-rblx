--!strict
-- 21:37 08 June 2025
-- espionage

-- TinkClient.lua

--[[
    [28 October 2025 - 19:17:27]
    - Modified like Knit
]]

---- Variables ----
-- Controllers
local Controllers: {[string]: AnyController} = {}

-- HasStarted
local HasStarted = false

---- Functions ----
-- evaluate
local function evaluate(condition: boolean, errorMessage: string)
	if not condition then
		error(errorMessage, 2)
	end
end

-- DoesControllerExist
local function DoesControllerExist(controllerName: string): boolean
	local controller = Controllers[controllerName] :: AnyController?
	return controller ~= nil
end

---- Types ----
-- Controller
export type Controller<T> =  {
	__index: T,

	Name: string,
    TinkInit: (self: T) -> (),
    TinkStart: (self: T) -> (),
}

type AnyController = Controller<any>

---- Initialize ----
-- TinkClient
local TinkClient = {}

--[=[
	Requires all the modules that are descendants of the given parent.
]=]
function TinkClient.LoadControllersDeep(parent: Instance)

	evaluate(not HasStarted, `Controllers cannot be added after calling "Knit.Start()"`)
	evaluate(typeof(parent) == "Instance", "Argument parent is nil or not an Instance.")
	--if not parent or typeof(parent) ~= "Instance" then warn("Argument parent is nil or not an Instance."); return end

    for _, controller: Instance | ModuleScript in parent:GetDescendants() do

        if not controller:IsA("ModuleScript") then continue end

		local controllerName = controller.Name
		if DoesControllerExist(controllerName) then
			warn(`TinkClient: Controller {controllerName} already exists! Skipping.`)
			continue
		end

        Controllers[controllerName] = require(controller) :: AnyController

    end

end

--[=[
    Starts Tink. Should only be called once.
]=]
function TinkClient.Start(fallback: () -> ())

	for _controllerName, controller: AnyController in Controllers do
        controller:TinkInit()
    end

	for _controllerName, controller: AnyController in Controllers do
        task.spawn(function()
			controller:TinkStart()
		end)
    end

    fallback()

end

return TinkClient