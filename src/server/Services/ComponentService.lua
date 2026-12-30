--!strict
-- // 19
-- // 27 August 2023

-- // ComponentService.lua

--[[

]]

---- Variables ----
-- Services
local CollectionSer = game:GetService("CollectionService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- STink
local SPackages = ServerStorage.SPackages
local STink = require(SPackages.STink)

-- SBlink
local SBlink = require(SPackages.SBlink).Component

local PlayerComponentsLoadedE = SBlink.PlayerComponentsLoadedE
local TagsF = SBlink.TagsF

-- Trove
local Packages = ReplicatedStorage.Packages
local Trove = require(Packages.Trove)

-- Components
local ServerScript = ServerScriptService.server
local ComponentsFold = ServerScript.Components

local Components: {[string]: AnyComponent} = {}
local componentsHandle: {[Instance]: ComponentHandle } = {}

-- STopics
local STopics = ServerStorage.STopics
local SPlayerComponentsLoadedT = require(STopics.SPlayerComponentsLoadedT)

---- Types ----
-- Component
export type Component<T> = {
	__index: T,
	_trove: typeof(Trove.new()),

	Tag: string,

	new: (any: any) -> T,

	Init: (self: T) -> (),
	Checks: (self: T) -> boolean,
	Destroy: (self: T, fromComp: boolean?) -> (),
}

type AnyComponent = Component<any>
type ComponentHandle = { [string]: AnyComponent }

-- Service
type ComponentService = {

	InitializeTags: (self: ComponentService) -> (),

	AddComponent: (self: ComponentService, instance: Instance, tag: string) -> (),
	CheckComponent: (self: ComponentService, component: AnyComponent, schema: {[string]: string}) -> boolean,
	RemoveComponent: (self: ComponentService, instance: Instance, tag: string) -> (),

	GetComponentTagFromInstance: (self: ComponentService, instance: Instance, tag: string?) -> string | unknown,
	FindComponent: (self: ComponentService, tag: string) -> AnyComponent?,
	GetTotalTagsFromComponentHandle: (self: ComponentService, componentHandle: ComponentHandle) -> number,

	GetTaggedWithId: (self: ComponentService, tag: string, id: string) -> {Instance},
	GetTaggedWithCondition: (self: ComponentService, tag: string, condition: (Instance) -> boolean) -> {Instance},
	GetTagged: (self: ComponentService, tag: string) -> {Instance},

} & STink.Service<ComponentService>


---- Initialize ----
-- Service
local ComponentService = {} :: ComponentService
ComponentService.__index = ComponentService
ComponentService.Name = script.Name

function ComponentService:TinkInit()

	for _, componentModule: ModuleScript in ComponentsFold:GetDescendants() do
		if not componentModule:IsA("ModuleScript") then continue end
		Components[componentModule.Name:sub(2)] = require(componentModule) :: AnyComponent
	end

	PlayerComponentsLoadedE.On(function(player: Player)
		SPlayerComponentsLoadedT:Fire(player)
		print(player, "PlayerComponentsLoadedE")
	end)

	self:InitializeTags()

end

function ComponentService:TinkStart() end

function ComponentService:InitializeTags()

	local tags = CollectionSer:GetAllTags()
	TagsF.On(function(_player: Player)
		return tags
	end)

	for _, tag in tags do

		CollectionSer:GetInstanceAddedSignal(tag):Connect(function(instance)
			self:AddComponent(instance, tag)
		end)

		CollectionSer:GetInstanceRemovedSignal(tag):Connect(function(instance)
			self:RemoveComponent(instance, tag)
		end)

		for _, instance in CollectionSer:GetTagged(tag) do
			self:AddComponent(instance, tag)
		end

	end

end

function ComponentService:AddComponent(instance: Instance, tag: string)

	if instance.Name == "-" then return end
	if not instance:IsDescendantOf(workspace) and not instance:IsA("Tool") then return end

	tag = self:GetComponentTagFromInstance(instance, tag) :: string

	local component = self:FindComponent(tag)
	if not component then return end

	local newComp = component.new(instance) :: AnyComponent
	task.spawn(function(): ()

		local valid = newComp:Checks()
		if valid then -- If it's valid or not
			newComp:Init()
		else
			self:RemoveComponent(instance, tag)
		end

	end)

	componentsHandle[instance] = componentsHandle[instance] or {} -- Sets its instance Components

	if componentsHandle[instance][tag] == nil then -- Checks if its already exist or not
		componentsHandle[instance][tag] = newComp
	end

end

function ComponentService:CheckComponent(component: AnyComponent, schema: {[string]: string}): boolean
	local missing = {}
	local invalid = {}

	for property, expectedType in schema do
		local value = component[property] 
		local tValue = typeof(value)

		if value == nil then
			missing[#missing+1] = property
		elseif tValue ~= expectedType then
			if tValue == "Instance" and value:IsA(expectedType) then continue end

			local actualType = (tValue == "Instance" and value.ClassName) or tValue
			invalid[#invalid+1] = `{property}~={expectedType} instead {actualType}`
		end
	end

	if #missing > 0 or #invalid > 0 then
		warn(component, `\n{component.Tag} \n-missing: {table.concat(missing, ", ")};\n-invalid: {table.concat(invalid, ", ")}`)
		return false
	end

	return true
end

function ComponentService:RemoveComponent(instance: Instance, tag: string)

	tag = self:GetComponentTagFromInstance(instance, tag) :: string

	local component = self:FindComponent(tag)
	local componentHandle = componentsHandle[instance]

	if not component or
		not componentHandle or
		not componentHandle[tag]
	then return end

	componentHandle[tag]:Destroy(true)
	componentHandle[tag] = nil

	local totalTags = self:GetTotalTagsFromComponentHandle(componentHandle)
	if totalTags < 1 then
		componentsHandle[instance] = nil
	end

end

function ComponentService:GetComponentTagFromInstance(instance: Instance, tag: string?): string | unknown
	return if (tag == "Tool" or tag == "Gui") then (instance:GetAttribute("ComponentTag") or instance.Name) else tag
end

function ComponentService:FindComponent(tag: string): AnyComponent?
	return Components[tag]
end

function ComponentService:GetTotalTagsFromComponentHandle(componentHandle: ComponentHandle)
	local totalTags = 0
	for _tag, _component in componentHandle do totalTags += 1 end
	return totalTags
end

-- Used outside - Outer

function ComponentService:GetTaggedWithId(tag: string, id: string): {Instance}

	return self:GetTaggedWithCondition(tag, function(instance: Instance)
		return instance:GetAttribute("Id") == id
	end)

end

function ComponentService:GetTaggedWithCondition(tag: string, condition: (Instance) -> boolean): {Instance}

	local res = {}

	for _, v in CollectionSer:GetTagged(tag) do
		if not condition(v) then continue end
		table.insert(res, v)
	end

	for _, v in CollectionSer:GetTagged("Gui") do
		if v:GetAttribute("ComponentTag") ~= tag or not condition(v) then continue end
		table.insert(res, v)
	end

	return res

end

function ComponentService:GetTagged(tag: string): {Instance}

	local res = {}

	for _, v in CollectionSer:GetTagged(tag) do
		table.insert(res, v)
	end

	for _, v in CollectionSer:GetTagged("Gui") do
		if v:GetAttribute("ComponentTag") == tag then
			table.insert(res, v)
		end
	end

	return res

end

return ComponentService