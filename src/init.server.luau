--!strict

--[[

VISUALITY. TEAM HYDROGEN 2026.

NOTE TO CODE READERS:

hi :3, so basically the code here was done in a few hours is not the best. please do not judge it too harshly, dms about why did i do X unoptimised thing won't be appreciated either, i simply do not care. it works. 
please don't just reupload my work under a different name, it's not cool. if you're gonna modify it then you can remove the team hydrogen branding just keep my credit in settings pls :>

thank you and enjoy

]]

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local Fusion = require(script.Packages.Fusion)
local Future = require(script.Packages.Future)
local PluginEssentials = require(script.Packages.PluginEssentials)
local WidgetComponentMaker = require(PluginEssentials.PluginComponents.Widget)
local ToolbarComponentMaker = require(PluginEssentials.PluginComponents.Toolbar)
local ToolbarButtonComponent = require(PluginEssentials.PluginComponents.ToolbarButton)
local LabelModule = require(PluginEssentials.StudioComponents.Label)
local ButtonModule = require(PluginEssentials.StudioComponents.Button)
local MainButtonModule = require(PluginEssentials.StudioComponents.MainButton)
local ProgressBarModule = require(PluginEssentials.StudioComponents.ProgressBar)
local CheckboxModule = require(PluginEssentials.StudioComponents.Checkbox)
local getMotionState = require(PluginEssentials.StudioComponents.Util.getMotionState)
local themeProvider = require(PluginEssentials.StudioComponents.Util.themeProvider)
local VerticalCollapsibleSection = require(PluginEssentials.StudioComponents.VerticalCollapsibleSection)

if RunService:IsRunning() then
	return
end

local GlobalScope = Fusion.scoped(Fusion) :: Fusion.Scope<typeof(Fusion)>
local themeProviderComponent = themeProvider(GlobalScope)
local getMotionStateComponent = getMotionState(GlobalScope)
local Checkbox = CheckboxModule(GlobalScope)
local Label = LabelModule(GlobalScope)
local Button = ButtonModule(GlobalScope)
local MainButton = MainButtonModule(GlobalScope)
local WidgetComponent = WidgetComponentMaker(GlobalScope)
local ToolbarComponent = ToolbarComponentMaker(GlobalScope)
local ToolbarButton = ToolbarButtonComponent(GlobalScope)
local ProgressBar = ProgressBarModule(GlobalScope)
local verticalCollapsibleSectionComponent = VerticalCollapsibleSection(GlobalScope)

local OnEvent = Fusion.OnEvent
local OnChange = Fusion.OnChange

local Toolbar = ToolbarComponent({
	Name = "Visuality by Team Hydrogen",
})

local ConfigOpen = GlobalScope:Value(false)

local VisiblityButton = GlobalScope:Value(nil) :: any
local ConfigButton = GlobalScope:Value(nil) :: any

-- so i may or may not have horrible naming practices and use camelCase and PascalCase depending on my mood. they have no different meanings. just im a goober

local function testPropertyAssignable_unsafe(instance: Instance, property: string) -- this may or may not have been ripped out of fusion
	(instance :: any)[property] = (instance :: any)[property]
end

local function testPropertyAssignable(instance: Instance, property: string) -- this is my own tho
	return pcall(testPropertyAssignable_unsafe, instance, property)
end

local function isAffectedByVisuality(instance: Instance)
	return instance:GetAttribute("VisualityToggle") ~= nil
end

local function toggleInstanceVisiblity(instance: Instance & BasePart & Frame & ScreenGui)
	if testPropertyAssignable(instance, "Transparency") then
		if not isAffectedByVisuality(instance) then
			instance:SetAttribute("VisualityToggle", false)
		end

		if not instance:GetAttribute("VisualityToggle") then
			instance:SetAttribute("OriginalTransparency", instance.Transparency)
		end

		instance.Transparency = instance:GetAttribute("VisualityToggle")
				and instance:GetAttribute("OriginalTransparency") :: number
			or 1
		instance:SetAttribute("VisualityToggle", (not instance:GetAttribute("VisualityToggle")))

		return
	end

	if testPropertyAssignable(instance, "Visible") then
		if not isAffectedByVisuality(instance) then
			instance:SetAttribute("VisualityToggle", instance.Visible)
		end

		instance.Visible = not instance:GetAttribute("VisualityToggle") :: boolean
		instance:SetAttribute("VisualityToggle", (not instance:GetAttribute("VisualityToggle")))

		return
	end

	if testPropertyAssignable(instance, "Enabled") then
		if not isAffectedByVisuality(instance) then
			instance:SetAttribute("VisualityToggle", instance.Enabled)
		end

		instance.Enabled = not instance:GetAttribute("VisualityToggle") :: boolean
		instance:SetAttribute("VisualityToggle", (not instance:GetAttribute("VisualityToggle")))

		return
	end
end

local function ConfirmationPopup()
	return Future.new(function()
		local Confirmation
		local Confirmed = nil
		Confirmation = WidgetComponent({
			Name = "Visuality by Team Hydrogen",
			InitialDockTo = Enum.InitialDockState.Float,
			InitialEnabled = false,
			ForceInitialEnabled = false,
			FloatingSize = Vector2.new(400, 140),
			MinimumSize = Vector2.new(400, 140),
			Id = HttpService:GenerateGUID(false),
			Enabled = true,

			[Fusion.Children] = {
				Label({
					Text = "This will hide the element for other Team Create members. Are you sure you want to proceed? Once confirmed, this message will not appear again. You can toggle confirmation to happen each time this button is pressed in settings.",
					TextSize = 14,
					TextWrapped = true,
					Size = UDim2.fromScale(0.9, 0.75),
					Position = UDim2.fromScale(0.5, 0.4),
					AnchorPoint = Vector2.new(0.5, 0.5),
					TextColorStyle = Enum.StudioStyleGuideColor.SubText,
				}),

				Button({
					Text = "Confirm",
					Size = UDim2.fromOffset(60, 20),
					Position = UDim2.new(1, -40, 1, -20),
					AnchorPoint = Vector2.new(0.5, 0.5),
					[OnEvent("MouseButton1Click")] = function()
						Confirmation:Destroy()
						Confirmed = true
					end,
				}),

				Button({
					Text = "Deny",
					Size = UDim2.fromOffset(60, 20),
					Position = UDim2.new(1, -110, 1, -20),
					AnchorPoint = Vector2.new(0.5, 0.5),

					[OnEvent("MouseButton1Click")] = function()
						Confirmation:Destroy()
						Confirmed = false
					end,
				}),
			},
		})

		repeat
			task.wait()
		until Confirmed ~= nil

		plugin:SetSetting("HasUsedBefore", true)

		return Confirmed
	end)
end

local function ClearPopup()
	return Future.new(function()
		local Confirmation
		local Confirmed = nil
		Confirmation = WidgetComponent({
			Name = "Visuality by Team Hydrogen",
			InitialDockTo = Enum.InitialDockState.Float,
			InitialEnabled = false,
			ForceInitialEnabled = false,
			FloatingSize = Vector2.new(400, 140),
			MinimumSize = Vector2.new(400, 140),
			Id = HttpService:GenerateGUID(false),
			Enabled = true,

			[Fusion.Children] = {
				Label({
					Text = "This will clear ALL Visuality data as if the plugin was new. Are you sure you want to continue? (IRREVERSIBLE!)",
					TextSize = 14,
					TextWrapped = true,
					Size = UDim2.fromScale(0.9, 0.75),
					Position = UDim2.fromScale(0.5, 0.4),
					AnchorPoint = Vector2.new(0.5, 0.5),
					TextColorStyle = Enum.StudioStyleGuideColor.SubText,
				}),

				Button({
					Text = "Confirm",
					Size = UDim2.fromOffset(60, 20),
					Position = UDim2.new(1, -40, 1, -20),
					AnchorPoint = Vector2.new(0.5, 0.5),
					[OnEvent("MouseButton1Click")] = function()
						Confirmation:Destroy()
						Confirmed = true
					end,
				}),

				Button({
					Text = "Deny",
					Size = UDim2.fromOffset(60, 20),
					Position = UDim2.new(1, -110, 1, -20),
					AnchorPoint = Vector2.new(0.5, 0.5),

					[OnEvent("MouseButton1Click")] = function()
						Confirmation:Destroy()
						Confirmed = false
					end,
				}),
			},
		})

		repeat
			task.wait()
		until Confirmed ~= nil

		return Confirmed
	end)
end

local function ToggleVisiblity()
	if not plugin:GetSetting("HasUsedBefore") or plugin:GetSetting("AlwaysConfirm") then -- Makes sure the user knows what is happening when they click
		local Confirmed = ConfirmationPopup():Await()

		if not Confirmed then
			warn("VISUALITY: Confirmation has been denied, nothing changed.")
			return
		end

		plugin:SetSetting("HasUsedBefore", true)
		warn(
			"VISUALITY: Confirmation has been successful! Parts have been updated. You may configure the confirmation to always question you in settings."
		)
	end

	local CurrentSelection = Selection:Get()

	for _, SelectedInstance in CurrentSelection do
		toggleInstanceVisiblity(SelectedInstance)

		for _, Descendant in SelectedInstance:GetDescendants() do
			toggleInstanceVisiblity(Descendant)
		end
	end
end

local function OpenConfig()
	ConfigOpen:set(not Fusion.peek(ConfigOpen))
	Fusion.peek(VisiblityButton).Enabled = false
	Fusion.peek(VisiblityButton).Enabled = true
end

VisiblityButton:set(ToolbarButton({
	Toolbar = Toolbar,

	ClickableWhenViewportHidden = false,

	Name = "Visuality",
	ToolTip = "Toggle Visiblity Of Selected Parts and Models",
	Image = "rbxassetid://125740179031248",

	[OnEvent("Click")] = ToggleVisiblity,
}))

ConfigButton:set(ToolbarButton({
	Toolbar = Toolbar,

	ClickableWhenViewportHidden = true,

	Name = "Settings",
	ToolTip = "Configure Visuality",
	Image = "rbxassetid://94258972227906",

	[OnEvent("Click")] = OpenConfig,
}))

--// Settings widget

local ClearSelectedVisible = GlobalScope:Value(false)
local ClearAllVisible = GlobalScope:Value(false)

local ClearSelectedValue = GlobalScope:Value(0)
local ClearAllValue = GlobalScope:Value(0)

local AlwaysConfirmCheck = GlobalScope:Value(plugin:GetSetting("AlwaysConfirm"))

WidgetComponent({
	Name = "Visuality by Team Hydrogen",
	InitialDockTo = Enum.InitialDockState.Float,
	InitialEnabled = false,
	ForceInitialEnabled = false,
	FloatingSize = Vector2.new(350, 300),
	MinimumSize = Vector2.new(350, 300),
	Id = HttpService:GenerateGUID(false),
	Enabled = ConfigOpen,

	[Fusion.Children] = {
		GlobalScope:New("Frame")({
			Name = "Menu",
			ClipsDescendants = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = getMotionStateComponent(
				themeProviderComponent:GetColor(
					Enum.StudioStyleGuideColor.InputFieldBackground,
					Enum.StudioStyleGuideModifier.Default
				),
				"Spring",
				40
			),
			LayoutOrder = 1,
			BackgroundTransparency = 1,

			[Fusion.Children] = {
				verticalCollapsibleSectionComponent({
					[Fusion.Children] = {
						Checkbox({
							Text = "Always Ask For Confirmation",
							Alignment = Enum.HorizontalAlignment.Center,
							Value = AlwaysConfirmCheck,

							OnChange = function(newValue)
								plugin:SetSetting("AlwaysConfirm", newValue)
								AlwaysConfirmCheck:set(newValue)
							end,
						}),
					},

					Text = "Settings",
					LayoutOrder = 2,
				}),

				verticalCollapsibleSectionComponent({
					[Fusion.Children] = {
						MainButton({
							Text = "Clear Visuality Settings on Selected Parts",

							BackgroundColorStyle = Enum.StudioStyleGuideColor.MainButton,
							BorderColorStyle = Enum.StudioStyleGuideColor.Border,

							TextSize = 16,
							TextColor3 = Color3.fromRGB(255, 255, 255),
							Enabled = true,
							Size = UDim2.new(1, 0, 0, 40),
							LayoutOrder = 1,
							TextWrapped = true,

							Activated = function()
								ClearSelectedVisible:set(true)

								local maxItems = 0
								local currentItems = 0

								for _, instance in Selection:Get() do
									maxItems += 1

									for _ in instance:GetDescendants() do
										maxItems += 1
									end
								end

								for _, instance in Selection:Get() do
									instance:SetAttribute("VisualityToggle", nil)
									instance:SetAttribute("OriginalTransparency", nil)

									currentItems += 1
									ClearSelectedValue:set(currentItems / maxItems)

									for _, descendant in instance:GetDescendants() do
										currentItems += 1
										ClearSelectedValue:set(currentItems / maxItems)

										descendant:SetAttribute("VisualityToggle", nil)
										descendant:SetAttribute("OriginalTransparency", nil)
									end
								end

								ClearSelectedVisible:set(false)
							end,
						}),

						ProgressBar({
							Visible = ClearSelectedVisible,
							Progress = ClearSelectedValue,
							MaximumProgress = 1,
						}),

						MainButton({
							Text = "Clear ALL Visuality Data",

							BackgroundColorStyle = Enum.StudioStyleGuideColor.MainButton,
							BorderColorStyle = Enum.StudioStyleGuideColor.Border,

							TextSize = 16,
							TextColor3 = Color3.fromRGB(255, 255, 255),
							Enabled = true,
							Size = UDim2.new(1, 0, 0, 40),
							LayoutOrder = 1,
							TextWrapped = true,

							Activated = function()
								if ClearPopup():Await() == false then
									return
								end

								ClearAllVisible:set(true)

								local itemsToClear = {}

								for _, instance in game:GetDescendants() do
									if isAffectedByVisuality(instance) then
										table.insert(itemsToClear, instance)
									end
								end

								for index, instance in itemsToClear do
									instance:SetAttribute("VisualityToggle", nil)
									instance:SetAttribute("OriginalTransparency", nil)

									ClearSelectedValue:set(index / #itemsToClear)
								end

								AlwaysConfirmCheck:set(false)
								plugin:SetSetting("AlwaysConfirm", nil)
								plugin:SetSetting("HasUsedBefore", nil)

								ClearAllVisible:set(false)

								warn("VISUALITY: All data has been cleared from the plugin.")
							end,
						}),

						ProgressBar({
							Visible = ClearAllVisible,
							Progress = ClearAllValue,
							MaximumProgress = 1,
						}),
					},

					Text = "Danger",
					LayoutOrder = 3,
				}),

				GlobalScope:New("UIListLayout")({
					Padding = UDim.new(0, 15),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				GlobalScope:New("UIPadding")({
					Name = "UIPadding",
					PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 20),
					PaddingRight = UDim.new(0, 20),
					PaddingTop = UDim.new(0, 10),
				}),
			},
		}),

		Label({
			Text = "Team Hydrogen 2026. Programmed by iSophes.",
			Position = UDim2.new(0.5, 0, 1, -20),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(0.9, 0, 0, 40),
			ZIndex = 10,
			LayoutOrder = 1,
		}),
	},

	[OnChange("Enabled")] = function(isEnabled)
		ConfigOpen:set(isEnabled)
	end :: any,
})
