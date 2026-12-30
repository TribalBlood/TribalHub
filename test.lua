local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Window = Fluent:CreateWindow({
    Title = "🎩 TribalHub",
    SubTitle = "by TribalBácsi 🎩 - Github Version 12/30 4:53",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.Z
})

local Tabs = {
    Main = Window:AddTab({ Title = "Universal", Icon = "" }),
    Steal = Window:AddTab({ Title = "Steal TP", Icon = "" }),
    if game.PlaceId == 117487145954454 then
    Wake = Window:AddTab({ Title = "Dont Wake", Icon = "" })
    end
}

local Section = Tabs.Main:AddSection("Character")

-- BEÁLLÍTÁSOK ÉS VÁLTOZÓK
local walkSpeedValue = 16
local setSpeedActive = false
local cframeSpeedActive = false 
local cframeMultiplier = 2.0
local upwardSpeed = 50
local stepActive = false
local noclipActive = false
local infJumpActive = false
local promptBypassActive = false

-- KAPCSOLATOK (CONNECTIONS)
local renderConnection = nil
local heartbeatConnection = nil
local noclipConnection = nil
local jumpConnection = nil
local promptConnection = nil
local originalHoldDurations = setmetatable({}, {__mode = "k"})

-- 1. WALKSPEED SLIDER
Section:AddSlider("RollSpeedSlider", {
    Title = "Futás szorzó",
    Default = walkSpeedValue,
    Min = 16,
    Max = 100,
    Rounding = 2,
    Callback = function(Value)
        walkSpeedValue = Value
        if setSpeedActive and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = Value
        end
    end
})

-- 2. WALKSPEED TOGGLE
Section:AddToggle("turnonspeed", {
    Title = "Futás",
    Default = false,
    Callback = function(Value)
        setSpeedActive = Value 
        local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = setSpeedActive and walkSpeedValue or 16
        end
    end
})

-- 3. CFRAME SLIDER
Section:AddSlider("CFrameSlider", {
    Title = "CFrame Futás Szorzó",
    Default = cframeMultiplier,
    Min = 0,
    Max = 25,
    Rounding = 1,
    Callback = function(Value)
        cframeMultiplier = Value
    end
})

-- 5. CFRAME TOGGLE
Section:AddToggle("CFrameToggle", {
    Title = "CFrame Futás",
    Default = false,
    Callback = function(Value)
        cframeSpeedActive = Value
        
        if cframeSpeedActive then
            if not renderConnection then
                renderConnection = RunService.RenderStepped:Connect(function()
                    local character = player.Character
                    if not character then return end
                    local rootPart = character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character:FindFirstChild("Humanoid")
                    if not rootPart or not humanoid then return end
                    
                    if humanoid.MoveDirection.Magnitude > 0 then
                        rootPart.CFrame = rootPart.CFrame + (humanoid.MoveDirection * (cframeMultiplier / 10))
                    end
                end)
            end
        else
            if renderConnection then
                renderConnection:Disconnect()
                renderConnection = nil
            end
        end
    end
})

-- 6. STEPSIZE TOGGLE
Section:AddToggle("StepSizeToggle", {
    Title = "Mászás Falon",
    Default = false,
    Callback = function(Value)
        stepActive = Value
        
        if stepActive then
            if not heartbeatConnection then
                heartbeatConnection = RunService.Heartbeat:Connect(function()
                    if noclipActive or not stepActive then return end 
                    
                    local character = player.Character
                    if not character then return end
                    local rootPart = character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character:FindFirstChild("Humanoid")
                    if not rootPart or not humanoid then return end
                    
                    if humanoid.MoveDirection.Magnitude > 0 then
                        local raycastParams = RaycastParams.new()
                        raycastParams.FilterDescendantsInstances = {character}
                        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                        
                        local startPosLow = rootPart.Position - Vector3.new(0, 2.2, 0)
                        local startPosMid = rootPart.Position - Vector3.new(0, 1.1, 0)
                        local startPosHigh = rootPart.Position - Vector3.new(0, 0.2, 0)
                        local direction = humanoid.MoveDirection * 4
                        
                        local hitLow = workspace:Raycast(startPosLow, direction, raycastParams)
                        local hitMid = workspace:Raycast(startPosMid, direction, raycastParams)
                        local hitHigh = workspace:Raycast(startPosHigh, direction, raycastParams)
                        
                        if (hitLow and hitLow.Instance and hitLow.Instance.CanCollide) or 
                           (hitMid and hitMid.Instance and hitMid.Instance.CanCollide) or 
                           (hitHigh and hitHigh.Instance and hitHigh.Instance.CanCollide) then
                            rootPart.AssemblyLinearVelocity = Vector3.new(rootPart.AssemblyLinearVelocity.X, 35, rootPart.AssemblyLinearVelocity.Z)
                        end
                    end
                end)
            end
        else
            if heartbeatConnection then
                heartbeatConnection:Disconnect()
                heartbeatConnection = nil
            end
        end
    end
})

-- 7. NOCLIP TOGGLE
Section:AddToggle("NoclipToggle", {
    Title = "NoClip",
    Default = false,
    Callback = function(Value)
        noclipActive = Value
        
        if noclipActive then
            if not noclipConnection then
                noclipConnection = RunService.Stepped:Connect(function()
                    if not noclipActive then return end
                    local character = player.Character
                    if character then
                        for _, partName in ipairs({"HumanoidRootPart", "Head", "UpperTorso", "Torso", "LowerTorso", "LeftLeg", "RightLeg", "Left Leg", "Right Leg"}) do
                            local p = character:FindFirstChild(partName)
                            if p and p:IsA("BasePart") then
                                p.CanCollide = false
                            end
                        end
                    end
                end)
            end
        else
            if noclipConnection then
                noclipConnection:Disconnect()
                noclipConnection = nil
            end
            
            local character = player.Character
            if character then
                for _, partName in ipairs({"HumanoidRootPart", "Head", "UpperTorso", "Torso", "LowerTorso"}) do
                    local p = character:FindFirstChild(partName)
                    if p then p.CanCollide = true end
                end
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
            end
        end
    end
})

-- 8. INSTANT PROMPT TOGGLE
Section:AddToggle("InstantPromptToggle", {
    Title = "Azonnali Prompt",
    Default = false,
    Callback = function(Value)
        promptBypassActive = Value
        
        if promptBypassActive then
            if not promptConnection then
                promptConnection = ProximityPromptService.PromptShown:Connect(function(prompt)
                    if promptBypassActive then
                        if not originalHoldDurations[prompt] then
                            originalHoldDurations[prompt] = prompt.HoldDuration
                        end
                        prompt.HoldDuration = 0
                    end
                end)
            end
            
            local success, res = pcall(function() return ProximityPromptService:GetProximityPrompts() end)
            local prompts = (success and type(res) == "table") and res or workspace:GetDescendants()
            
            for _, prompt in ipairs(prompts) do
                if prompt:IsA("ProximityPrompt") then
                    if not originalHoldDurations[prompt] then 
                        originalHoldDurations[prompt] = prompt.HoldDuration 
                    end
                    prompt.HoldDuration = 0
                end
            end
        else
            if promptConnection then
                promptConnection:Disconnect()
                promptConnection = nil
            end
            
            for prompt, originalDuration in pairs(originalHoldDurations) do
                if prompt and prompt.Parent then
                    prompt.HoldDuration = originalDuration
                end
            end
            table.clear(originalHoldDurations)
        end
    end
})

-- 4. UPWARD SPEED SLIDER
Section:AddSlider("UppwardSpeedSlider", {
    Title = "Végtelen ugrás szorzó",
    Default = upwardSpeed,
    Min = 0,
    Max = 200,
    Rounding = 1,
    Callback = function(Value)
        upwardSpeed = Value
    end
})

-- 9. INFINITE JUMP TOGGLE
Section:AddToggle("InfiniteJump", {
    Title = "Végtelen ugrás",
    Default = false,
    Callback = function(Value)
        infJumpActive = Value
        
        if Value then
            jumpConnection = UserInputService.JumpRequest:Connect(function()
                if infJumpActive then
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
                    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
                    
                    if humanoid and rootPart then
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                        rootPart.AssemblyLinearVelocity = Vector3.new(
                            rootPart.AssemblyLinearVelocity.X, 
                            upwardSpeed, 
                            rootPart.AssemblyLinearVelocity.Z
                        )
                    end
                end
            end)
        else
            if jumpConnection then
                jumpConnection:Disconnect()
                jumpConnection = nil
            end
        end
    end
})

local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "TribalHub_config.json"

local canSaveLocal = (type(writefile) == "function") and (type(readfile) == "function") and (type(isfile) == "function")

local function setFluentOption(id, value)
    local opts = Fluent and Fluent.Options
    local item = opts and opts[id]
    if item and type(item.SetValue) == "function" then
        pcall(function()
            item:SetValue(value)
        end)
    end
end

local function collectConfig()
    return {
        RollSpeedSlider = walkSpeedValue,
        turnonspeed = setSpeedActive,
        CFrameSlider = cframeMultiplier,
        CFrameToggle = cframeSpeedActive,
        StepSizeToggle = stepActive,
        NoclipToggle = noclipActive,
        InstantPromptToggle = promptBypassActive,
        UppwardSpeedSlider = upwardSpeed,
        InfiniteJump = infJumpActive,
    }
end

local function applyConfig(data)
    if type(data) ~= "table" then return end

    if type(data.RollSpeedSlider) == "number" then
        walkSpeedValue = data.RollSpeedSlider
        setFluentOption("RollSpeedSlider", walkSpeedValue)
    end
    if type(data.CFrameSlider) == "number" then
        cframeMultiplier = data.CFrameSlider
        setFluentOption("CFrameSlider", cframeMultiplier)
    end
    if type(data.UppwardSpeedSlider) == "number" then
        upwardSpeed = data.UppwardSpeedSlider
        setFluentOption("UppwardSpeedSlider", upwardSpeed)
    end

    local toggles = {
        "turnonspeed",
        "CFrameToggle",
        "StepSizeToggle",
        "NoclipToggle",
        "InstantPromptToggle",
        "InfiniteJump",
    }
    for _, key in ipairs(toggles) do
        if type(data[key]) == "boolean" then
            setFluentOption(key, data[key])
        end
    end

    if setSpeedActive and player.Character then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = walkSpeedValue end
    end
end

local function saveLocalConfig()
    if not canSaveLocal then
        warn("[TribalHub] Az executor nem támogatja a writefile/readfile/isfile fájlkezelést.")
        return false
    end
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(collectConfig())
    end)
    if not ok then
        warn("[TribalHub] JSON encode hiba:", encoded)
        return false
    end
    local wrote, writeErr = pcall(function()
        writefile(CONFIG_FILE, encoded)
    end)
    if not wrote then
        warn("[TribalHub] Config mentési hiba:", writeErr)
        return false
    end
    print("[TribalHub] Config elmentve a gép workspace mappájába:", CONFIG_FILE)
    return true
end

local function loadLocalConfig(silent)
    if not canSaveLocal then
        if not silent then
            warn("[TribalHub] Az executor nem támogatja a fájlolvasást.")
        end
        return false
    end
    local exists, isFileRes = pcall(function()
        return isfile(CONFIG_FILE)
    end)
    if not exists or not isFileRes then
        if not silent then
            warn("[TribalHub] Nincs mentett config fájl:", CONFIG_FILE)
        end
        return false
    end
    local okRead, raw = pcall(function()
        return readfile(CONFIG_FILE)
    end)
    if not okRead or type(raw) ~= "string" then
        warn("[TribalHub] Config olvasási hiba:", raw)
        return false
    end
    local okDecode, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not okDecode or type(decoded) ~= "table" then
        warn("[TribalHub] JSON decode hiba:", decoded)
        return false
    end
    applyConfig(decoded)
    if not silent then
        print("[TribalHub] Config betöltve:", CONFIG_FILE)
    end
    return true
end

local ConfigTab = Tabs.Settings or Window:AddTab({ Title = "Config", Icon = "" })
local ConfigSection = ConfigTab:AddSection("Local Machine Config")

ConfigSection:AddButton({
    Title = "Save Config",
    Callback = function()
        saveLocalConfig()
    end
})

ConfigSection:AddButton({
    Title = "Load Config",
    Callback = function()
        loadLocalConfig(false)
    end
})

-- Automatikus betöltés a mentett gépről a UI elemek felépítése után
task.defer(function()
    task.wait(0.2)
    loadLocalConfig(true)
end)

local Telep = Tabs.Steal:AddSection("World Teleport")

local function teleportToWorldPos(pos: Vector3, lookAt: Vector3?)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end

    local safePos = pos + Vector3.new(0, 2, 0)
    local targetCf = lookAt and CFrame.lookAt(safePos, lookAt) or CFrame.new(safePos)

    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    if char.PrimaryPart then
        char:PivotTo(targetCf)
    else
        root.CFrame = targetCf
    end
    return true
end

local TeleportLocations = {
    { Title = "Safe Place", Pos = Vector3.new(-23.496551513671875, 0.0000013113021850585938, 35.510963439941406) },
    { Title = "Base 1",     Pos = Vector3.new(40.725, 3.46, 69) },
    { Title = "Base 2",     Pos = Vector3.new(-40.724998474121094, 3.4600000381469727, 101) },
    { Title = "Base 3",     Pos = Vector3.new(40.724998474121094, 3.4600000381469727, 143) },
    { Title = "Base 4",     Pos = Vector3.new(-40.724998474121094, 3.4600000381469727, 175) },
    { Title = "Base 5",     Pos = Vector3.new(40.724998474121094, 3.4600000381469727, 217) },
    { Title = "Base 6",     Pos = Vector3.new(-40.724998474121094, 3.4600000381469727, 249) },
    { Title = "Base 7",     Pos = Vector3.new(40.724998474121094, 128.28509521484375, 136.20001220703125) },
    { Title = "Base 8",     Pos = Vector3.new(-40.724998474121094, 128.28509521484375, 168.20001220703125) },
    { Title = "Base 9",     Pos = Vector3.new(40.724998474121094, 128.28509521484375, 210.20001220703125) },
    { Title = "Base 10",    Pos = Vector3.new(-40.724998474121094, 128.28509521484375, 242.20001220703125) },
    { Title = "Base 11",    Pos = Vector3.new(40.724998474121094, 128.28509521484375, 284.20001220703125) },
    { Title = "Base 12",    Pos = Vector3.new(-40.724998474121094, 128.28121948242188, 316.20001220703125) },
    { Title = "Base 13",    Pos = Vector3.new(40.724998474121094, 277.7320556640625, 136.20001220703125) },
    { Title = "Base 14",    Pos = Vector3.new(-40.724998474121094, 277.7320556640625, 168.20001220703125) },
    { Title = "Base 15",    Pos = Vector3.new(66.5, 289.1966552734375, 226.20001220703125) },
    { Title = "Base 16",    Pos = Vector3.new(-40.724998474121094, 277.7320556640625, 242.20001220703125) },
    { Title = "Base 17",    Pos = Vector3.new(40.724998474121094, 277.7320556640625, 284.20001220703125) },
    { Title = "Base 18",    Pos = Vector3.new(-40.724998474121094, 277.7281799316406, 316.20001220703125) },
    { Title = "Base 19",    Pos = Vector3.new(40.724998474121094, 482.7897644042969, 136.20001220703125) },
    { Title = "Base 20",    Pos = Vector3.new(-66.5, 494.1971130371094, 152.20001220703125) },
    { Title = "Base 21",    Pos = Vector3.new(40.724998474121094, 482.7897644042969, 210.20001220703125) },
    { Title = "Base 22",    Pos = Vector3.new(-40.724998474121094, 482.7897644042969, 242.20001220703125) },
    { Title = "Base 23",    Pos = Vector3.new(40.724998474121094, 482.7897644042969, 284.20001220703125) },
    { Title = "Base 24",    Pos = Vector3.new(-40.724998474121094, 482.785888671875, 316.20001220703125) },
    { Title = "Base 25",    Pos = Vector3.new(40.724998474121094, 681.7161254882812, 136.20001220703125) },
    { Title = "Base 26",    Pos = Vector3.new(-40.724998474121094, 681.7161254882812, 168.20001220703125) },
    { Title = "Base 27",    Pos = Vector3.new(40.724998474121094, 681.7161254882812, 210.20001220703125) },
    { Title = "Base 28",    Pos = Vector3.new(-40.724998474121094, 681.7161254882812, 242.20001220703125) },
    { Title = "Base 29",    Pos = Vector3.new(40.724998474121094, 681.7161254882812, 284.20001220703125) },
    { Title = "Base 30",    Pos = Vector3.new(-40.724998474121094, 681.7122802734375, 316.20001220703125) },
    { Title = "Base 31",    Pos = Vector3.new(67.93293762207031, 881.1901245117188, 300.0733947753906) },
    { Title = "Base 32",    Pos = Vector3.new(-40.724998474121094, 869.5912475585938, 316.20001220703125) },
}

local function buildTeleportGrid(tab, locations, columns)
    columns = columns or 3
    local created = {}

    for i, entry in ipairs(locations) do
        local btn = tab:AddButton({
            Title = entry.Title,
            Callback = function()
                if not teleportToWorldPos(entry.Pos) then
                    warn("[TribalHub] Teleport sikertelen:", entry.Title)
                end
            end
        })
        table.insert(created, btn)
    end

    task.defer(function()
        task.wait(0.05)
        local container
        local firstBtn = created[1]
        local candidate = firstBtn and (firstBtn.Root or firstBtn.Frame or firstBtn.Instance)

        if typeof(candidate) == "Instance" and candidate.Parent then
            container = candidate.Parent
        else
            for _, gui in ipairs({ game:GetService("CoreGui"), player:FindFirstChildOfClass("PlayerGui") }) do
                if gui then
                    for _, desc in ipairs(gui:GetDescendants()) do
                        if desc:IsA("ScrollingFrame") and desc:FindFirstChild("Base 1", true) then
                            container = desc
                            break
                        end
                    end
                end
                if container then break end
            end
        end

        if not container then return end

        -- Explicit LayoutOrder a Fluent által létrehozott elemeken
        local items = {}
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("GuiObject") and not child:IsA("UIGridLayout") and not child:IsA("UIListLayout") then
                table.insert(items, child)
            end
        end
        table.sort(items, function(a, b)
            return a.AbsolutePosition.Y == b.AbsolutePosition.Y and a.AbsolutePosition.X < b.AbsolutePosition.X
                or a.AbsolutePosition.Y < b.AbsolutePosition.Y
        end)
        for i, item in ipairs(items) do
            item.LayoutOrder = i
        end

        local oldList = container:FindFirstChildOfClass("UIListLayout")
        if oldList then oldList:Destroy() end

        local grid = container:FindFirstChildOfClass("UIGridLayout") or Instance.new("UIGridLayout")
        grid.CellSize = UDim2.new(1 / columns, -8, 0, 34)
        grid.CellPadding = UDim2.fromOffset(6, 6)
        grid.SortOrder = Enum.SortOrder.LayoutOrder
        grid.Parent = container

        if container:IsA("ScrollingFrame") then
            local rows = math.ceil(#locations / columns)
            container.CanvasSize = UDim2.new(0, 0, 0, rows * 42 + 16)
        end
    end)
end

buildTeleportGrid(Telep, TeleportLocations, 3)

if game.PlaceId == 117487145954454 then
local Wakey = Tabs.Wake:AddSection("World")

local espConn
local hlFolder
local bbFolder

local function clearESP()
	if espConn then espConn:Disconnect() espConn = nil end
	if hlFolder then hlFolder:Destroy() hlFolder = nil end
	if bbFolder then bbFolder:Destroy() bbFolder = nil end
end

local function getPos(inst)
	if not inst or not inst.Parent then return nil end
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") then return inst:GetPivot().Position end
	local p = inst:FindFirstChildWhichIsA("BasePart", true)
	return p and p.Position or nil
end

local function makeESP(inst, color)
	if not inst then return nil end
	local adornee = inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true) or inst) or inst

	local hl = Instance.new("Highlight")
	hl.Adornee = inst
	hl.FillColor = Color3.fromRGB(255, 230, 0)
	hl.FillTransparency = 0.65
	hl.OutlineColor = color
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = hlFolder

	local bb = Instance.new("BillboardGui")
	bb.Adornee = adornee
	bb.Size = UDim2.fromOffset(145, 30)
	bb.StudsOffset = Vector3.new(0, 3.5, 0)
	bb.AlwaysOnTop = true
	bb.Parent = bbFolder

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 0.3
	lbl.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	lbl.TextColor3 = color
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 14
	lbl.Text = inst.Name
	lbl.Parent = bb

	return { inst = inst, lbl = lbl }
end

local function toggleESP(state)
	clearESP()
	if not state then return end

	local parents = workspace:FindFirstChild("parents") or workspace:FindFirstChild("Parents")
	if not parents then
		warn("[ESP] Nincs parents mappa a workspace-ben")
		return
	end

	local guiParent = (pcall(function() return game:GetService("CoreGui"):GetChildren() end) and game:GetService("CoreGui"))
		or player:WaitForChild("PlayerGui")

	hlFolder = Instance.new("Folder")
	hlFolder.Name = "Tribal_HL"
	hlFolder.Parent = workspace

	bbFolder = Instance.new("Folder")
	bbFolder.Name = "Tribal_BB"
	bbFolder.Parent = guiParent

	local items = {}
	local dad = makeESP(parents:FindFirstChild("Dad"), Color3.fromRGB(0, 170, 255))
	local mom = makeESP(parents:FindFirstChild("Mom"), Color3.fromRGB(255, 105, 180))
	if dad then table.insert(items, dad) end
	if mom then table.insert(items, mom) end

	espConn = RunService.RenderStepped:Connect(function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		for _, item in ipairs(items) do
			local pos = getPos(item.inst)
			if pos then
				local d = (root.Position - pos).Magnitude * 0.28
				item.lbl.Text = string.format("%s | %.1f m", item.inst.Name, d)
			end
		end
	end)
end

Wakey:AddToggle("ParentESP", {
	Title = "Dad / Mom ESP",
	Default = false,
	Callback = toggleESP
})
end

Window:SelectTab(1)
