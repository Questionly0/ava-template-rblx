--!strict
-- // 19
-- // 27 August 2023

-- // ComponentController.lua

--[[

]]

---- Variables ----
-- Services
local CollectionSer = game:GetService("CollectionService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
-- local StarterPlayer = game:GetService("StarterPlayer")

-- Player
local Player = Players.LocalPlayer
local PlayerGui = Player.PlayerGui
local PlayerScripts = Player.PlayerScripts

-- Tink
local Packages = ReplicatedStorage:WaitForChild("Packages")
local Tink = require(Packages:WaitForChild("Tink"))

-- Blink
local Blink = require(Packages:WaitForChild("Blink")).Component

local PlayerComponentsLoadedE = Blink.PlayerComponentsLoadedE
local TagsF = Blink.TagsF

-- Trove
local Trove = require(Packages.Trove)

-- Components
-- local StarterClientScript = StarterPlayer:WaitForChild("StarterPlayerScripts"):WaitForChild("client")
-- local StarterComponentsFold = StarterClientScript:WaitForChild("Components")

local PlayerClientScript = PlayerScripts:WaitForChild("client")
local PlayerComponentsFold = PlayerClientScript:WaitForChild("Components")

local Components: {[string]: AnyComponent} = {}
local componentsHandle: {[Instance]: ComponentHandle} = {}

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

-- Controller
type ComponentController = {
	
	InitializeTags: (self: ComponentController) -> (),

	AddComponent: (self: ComponentController, instance: Instance, tag: string) -> (),
	CheckComponent: (self: ComponentController, component: AnyComponent, schema: {[string]: string}) -> boolean,
	RemoveComponent: (self: ComponentController, instance: Instance, tag: string) -> (),

	GetComponentTagFromInstance: (self: ComponentController, instance: Instance, tag: string?) -> string | unknown,
	FindComponent: (self: ComponentController, tag: string) -> AnyComponent?,
	GetTotalTagsFromComponentHandle: (self: ComponentController, componentHandle: ComponentHandle) -> number,

	GetTaggedWithId: (self: ComponentController, tag: string, id: string) -> {Instance},
	GetTaggedWithCondition: (self: ComponentController, tag: string, condition: (Instance) -> boolean) -> {Instance},
	GetTagged: (self: ComponentController, tag: string) -> {Instance},

} & Tink.Controller<ComponentController>

---- Initialize ----
-- Controller
local ComponentController = {} :: ComponentController
ComponentController.__index = ComponentController
ComponentController.Name = script.Name

function ComponentController:TinkInit()

	for _, componentModule: ModuleScript in PlayerComponentsFold:GetDescendants() do
		if not componentModule:IsA("ModuleScript") then continue end
		Components[componentModule.Name] = require(componentModule) :: AnyComponent
	end

	-- StarterComponentsFold:Destroy()
	-- PlayerComponentsFold:Destroy()

	if not game.isLoaded then game.Loaded:Wait() end

	self:InitializeTags()
	PlayerComponentsLoadedE.Fire()

end

function ComponentController:TinkStart() end

function ComponentController:InitializeTags()

	local _success, tags = TagsF.Invoke():Await()

	for _, tag in tags do

		CollectionSer:GetInstanceAddedSignal(tag):Connect(function(instance)
			self:AddComponent(instance, tag)
		end)

		CollectionSer:GetInstanceRemovedSignal(tag):Connect(function(instance)
			self:RemoveComponent(instance, tag)
		end)

		for _, instance: Instance in CollectionSer:GetTagged(tag) do
			self:AddComponent(instance, tag)
		end

	end

end

function ComponentController:AddComponent(instance: Instance, tag: string)

	if instance.Name == "-" then return end
	if not instance:IsDescendantOf(workspace) and not instance:IsDescendantOf(PlayerGui) and not instance:IsA("Tool") then return end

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

function ComponentController:CheckComponent(component: AnyComponent, schema: {[string]: string}): boolean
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

function ComponentController:RemoveComponent(instance: Instance, tag: string)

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

function ComponentController:GetComponentTagFromInstance(instance: Instance, tag: string?): string | unknown
	return if (tag == "Tool" or tag == "Gui") then (instance:GetAttribute("ComponentTag") or instance.Name) else tag
end

function ComponentController:FindComponent(tag: string): AnyComponent?
	return Components[tag]
end

function ComponentController:GetTotalTagsFromComponentHandle(componentHandle: ComponentHandle)
	local totalTags = 0
	for _tag, _component in componentHandle do totalTags += 1 end
	return totalTags
end

-- Used outside - Outer

function ComponentController:GetTaggedWithId(tag: string, id: string): {Instance}

	return self:GetTaggedWithCondition(tag, function(instance: Instance)
		return instance:GetAttribute("Id") == id
	end)

end

function ComponentController:GetTaggedWithCondition(tag: string, condition: (Instance) -> boolean): {Instance}

	local tagged = self:GetTagged(tag)

	local res = {}
	for _, v in tagged do
		if not condition(v) then continue end
		table.insert(res, v)
	end

	return res

end

function ComponentController:GetTagged(tag: string): {Instance}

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

return ComponentController