--!strict
-- 21:35 08 June 2025
-- espionage

-- TinkServer.lua

--[[
    [28 October 2025 - 19:17:27]
    - Modified like Knit
]]

---- Variables ----
-- Services
local Services: {[string]: AnyService} = {}

-- HasStarted
local HasStarted = false

---- Functions ----
-- evaluate
local function evaluate(condition: boolean, errorMessage: string)
	if not condition then
		error(errorMessage, 2)
	end
end

-- DoesServiceExist
local function DoesServiceExist(serviceName: string): boolean
	local service = Services[serviceName] :: AnyService?
	return service ~= nil
end

---- Types ----
-- Service
export type Service<T> =  {
	__index: T,

	Name: string,
    TinkInit: (self: T) -> (),
    TinkStart: (self: T) -> (),
}

type AnyService = Service<any>

---- Initialize ----
-- TinkServer
local TinkServer = {}

--[=[
	Requires all the modules that are descendants of the given parent.
]=]
function TinkServer.LoadServicesDeep(parent: Instance)

	evaluate(not HasStarted, `Services cannot be added after calling "Knit.Start()"`)
	evaluate(typeof(parent) == "Instance", "Argument parent is nil or not an Instance.")
    --if not parent or typeof(parent) ~= "Instance" then warn("Argument parent is nil or not an Instance."); return end

    for _, service: Instance | ModuleScript in parent:GetDescendants() do

        if not service:IsA("ModuleScript") then continue end

		local serviceName = service.Name
		if DoesServiceExist(serviceName) then
			warn(`TinkServer: Service {serviceName} already exists! Skipping.`)
			continue
		end
		
		Services[serviceName] = require(service) :: AnyService

    end

end

--[=[
    Starts Tink. Should only be called once.
]=]
function TinkServer.Start(fallback: () -> ())

	for _serviceName, service: AnyService in Services do
        service:TinkInit()
    end

	for _serviceName, service: AnyService in Services do
		task.spawn(function()
			service:TinkStart()
		end)
    end

    fallback()

end

return TinkServer