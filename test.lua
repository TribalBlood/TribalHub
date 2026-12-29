local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Window = Fluent:CreateWindow({
    Title = "🎩 TribalHub",
    SubTitle = "by TribalBácsi 🎩",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.Z
})

local Tabs = {
    Main = Window:AddTab({ Title = "Universal", Icon = "" })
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

Window:SelectTab(1)

Window:SelectTab(1)
