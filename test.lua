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

local SaveManager = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/Addons/InterfaceManager.lua"))()

Tabs.Settings = Window:AddTab({ Title = "Config", Icon = "settings" })

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)

-- Ne mentse a Fluent témát a configba, azt az InterfaceManager kezeli
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})

-- Külön mappa a TribalHub-nak az executor workspace-ében
InterfaceManager:SetFolder("TribalHub")
SaveManager:SetFolder("TribalHub/configs")

InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

-- Ha létezik autoload config, automatikusan betölti
SaveManager:LoadAutoloadConfig()

-- A test.lua VÉGÉRE (az összes Slider/Toggle után, a Window:SelectTab(1) elé):
if SaveManager and SaveManager.LoadAutoloadConfig then
    pcall(function()
        SaveManager:LoadAutoloadConfig()
    end)
end

Window:SelectTab(1)
