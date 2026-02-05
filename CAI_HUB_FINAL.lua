--// CAI HUB UI - VERSÃO FINAL CORRIGIDA
--// Fundo preto, bordas laranja/vermelho, interface compacta

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

pcall(function() CoreGui.CAI_HUB:Destroy() end)

-- =============================================================
-- [ VARIÁVEIS GLOBAIS ]
-- =============================================================
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera
getgenv().CAI_VALUE = 50  -- Valor padrão

-- =============================================================
-- [ FUNÇÃO AUTO INTERACT ]
-- =============================================================
local AutoInteractModule = {
    Enabled = false,
    Connections = {},
    InteractRange = 15,
    CurrentPrompt = nil,
    LastInteraction = 0,
    InteractionCooldown = 0.5,
    
    FindNearestPrompt = function(self)
        if not self.Enabled then return nil end
        
        local character = LocalPlayer.Character
        if not character then return nil end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        
        local nearestPrompt = nil
        local nearestDistance = math.huge
        
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and obj.Enabled then
                local promptParent = obj.Parent
                if promptParent and promptParent:IsA("BasePart") then
                    local distance = (hrp.Position - promptParent.Position).Magnitude
                    if distance <= self.InteractRange and distance < nearestDistance then
                        nearestPrompt = obj
                        nearestDistance = distance
                    end
                end
            end
            
            if obj:IsA("ClickDetector") then
                local clickParent = obj.Parent
                if clickParent and clickParent:IsA("BasePart") then
                    local distance = (hrp.Position - clickParent.Position).Magnitude
                    if distance <= self.InteractRange and distance < nearestDistance then
                        nearestPrompt = obj
                        nearestDistance = distance
                    end
                end
            end
        end
        
        return nearestPrompt, nearestDistance
    end,
    
    InteractWithPrompt = function(self, prompt)
        if not prompt or not self.Enabled then return end
        
        local currentTime = tick()
        if currentTime - self.LastInteraction < self.InteractionCooldown then
            return
        end
        
        self.LastInteraction = currentTime
        
        pcall(function()
            if prompt:IsA("ProximityPrompt") then
                if prompt.HoldDuration > 0 then
                    prompt:InputHoldBegin()
                    task.wait(prompt.HoldDuration)
                    prompt:InputHoldEnd()
                else
                    prompt:InputHoldBegin()
                    task.wait(0.1)
                    prompt:InputHoldEnd()
                end
            elseif prompt:IsA("ClickDetector") then
                fireclickdetector(prompt)
            end
            print("[Auto Interact] ✅ Interagiu com:", prompt.Name)
        end)
    end,
    
    UpdateInteractions = function(self)
        if not self.Enabled then return end
        
        pcall(function()
            local prompt, distance = self:FindNearestPrompt()
            if prompt then
                if self.CurrentPrompt ~= prompt then
                    self.CurrentPrompt = prompt
                    print("[Auto Interact] 🎯 Novo alvo:", prompt.Name)
                end
                
                if distance <= self.InteractRange then
                    self:InteractWithPrompt(prompt)
                end
            else
                self.CurrentPrompt = nil
            end
        end)
    end,
    
    EnableAutoInteract = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[Auto Interact] 🤖 Ativado!")
        
        self.Connections.MainLoop = RunService.Heartbeat:Connect(function()
            if self.Enabled then
                self:UpdateInteractions()
            end
        end)
    end,
    
    DisableAutoInteract = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        
        for _, connection in pairs(self.Connections) do
            if connection then pcall(function() connection:Disconnect() end) end
        end
        self.Connections = {}
        print("[Auto Interact] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO SPEED BOOST ]
-- =============================================================
local SpeedBoostModule = {
    Enabled = false,
    Connections = {},
    OriginalWalkSpeed = 16,
    
    EnableSpeedBoost = function(self)
        if self.Enabled then return end
        self.Enabled = true
        
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                self.OriginalWalkSpeed = humanoid.WalkSpeed
            end
        end
        
        print("[Speed Boost] 🚀 Ativado!")
        
        self.Connections.SpeedLoop = RunService.Heartbeat:Connect(function()
            if not self.Enabled then return end
            
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChild("Humanoid")
                    if hum then
                        hum.WalkSpeed = getgenv().CAI_VALUE or 50
                    end
                end
            end)
        end)
    end,
    
    DisableSpeedBoost = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                if hum then hum.WalkSpeed = self.OriginalWalkSpeed end
            end
        end)
        
        for _, connection in pairs(self.Connections) do
            if connection then pcall(function() connection:Disconnect() end) end
        end
        self.Connections = {}
        print("[Speed Boost] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO INFINITE JUMP ]
-- =============================================================
local InfiniteJumpModule = {
    Enabled = false,
    Connection = nil,
    
    EnableInfiniteJump = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[Infinite Jump] 🦘 Ativado!")
        
        self.Connection = UserInputService.JumpRequest:Connect(function()
            if not self.Enabled then return end
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChild("Humanoid")
                    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end
            end)
        end)
    end,
    
    DisableInfiniteJump = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        if self.Connection then pcall(function() self.Connection:Disconnect() end) end
        self.Connection = nil
        print("[Infinite Jump] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO FLY ]
-- =============================================================
local FlyModule = {
    Enabled = false,
    Flying = false,
    BodyVelocity = nil,
    BodyGyro = nil,
    Connections = {},
    
    EnableFly = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[Fly] 🕊️ Ativado!")
        
        local function startFlying()
            pcall(function()
                local char = LocalPlayer.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                
                if self.BodyVelocity then self.BodyVelocity:Destroy() end
                if self.BodyGyro then self.BodyGyro:Destroy() end
                
                self.BodyVelocity = Instance.new("BodyVelocity", hrp)
                self.BodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                self.BodyVelocity.Velocity = Vector3.new(0, 0, 0)
                
                self.BodyGyro = Instance.new("BodyGyro", hrp)
                self.BodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                self.BodyGyro.P = 9e4
                
                self.Flying = true
            end)
        end
        
        startFlying()
        
        self.Connections.RenderStep = RunService.RenderStepped:Connect(function()
            if not self.Enabled or not self.Flying then return end
            
            pcall(function()
                local char = LocalPlayer.Character
                if not char then return end
                local hum = char:FindFirstChild("Humanoid")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hum or not hrp then return end
                if not self.BodyVelocity or not self.BodyGyro then startFlying() return end
                
                local speed = getgenv().CAI_VALUE or 50
                local velocity = Vector3.new(0, 0, 0)
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    velocity = velocity + (CurrentCamera.CFrame.LookVector * speed)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    velocity = velocity - (CurrentCamera.CFrame.LookVector * speed)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    velocity = velocity - (CurrentCamera.CFrame.RightVector * speed)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    velocity = velocity + (CurrentCamera.CFrame.RightVector * speed)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    velocity = velocity + Vector3.new(0, speed, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    velocity = velocity - Vector3.new(0, speed, 0)
                end
                
                self.BodyVelocity.Velocity = velocity
                self.BodyGyro.CFrame = CurrentCamera.CFrame
            end)
        end)
    end,
    
    DisableFly = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        self.Flying = false
        
        pcall(function()
            if self.BodyVelocity then self.BodyVelocity:Destroy() end
            if self.BodyGyro then self.BodyGyro:Destroy() end
        end)
        
        for _, connection in pairs(self.Connections) do
            if connection then pcall(function() connection:Disconnect() end) end
        end
        self.Connections = {}
        print("[Fly] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO NO CLIP ]
-- =============================================================
local NoClipModule = {
    Enabled = false,
    Connection = nil,
    
    EnableNoClip = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[No Clip] 👻 Ativado!")
        
        self.Connection = RunService.Stepped:Connect(function()
            if not self.Enabled then return end
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    for _, part in pairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        end)
    end,
    
    DisableNoClip = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
        end)
        
        if self.Connection then pcall(function() self.Connection:Disconnect() end) end
        self.Connection = nil
        print("[No Clip] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO GOD MODE ]
-- =============================================================
local GodModeModule = {
    Enabled = false,
    Connection = nil,
    OriginalHealth = 100,
    
    EnableGodMode = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[God Mode] 🛡️ Ativado!")
        
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                if hum then
                    self.OriginalHealth = hum.MaxHealth
                    hum.MaxHealth = math.huge
                    hum.Health = math.huge
                end
            end
        end)
        
        self.Connection = RunService.Heartbeat:Connect(function()
            if not self.Enabled then return end
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChild("Humanoid")
                    if hum and hum.Health < hum.MaxHealth then
                        hum.Health = hum.MaxHealth
                    end
                end
            end)
        end)
    end,
    
    DisableGodMode = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                if hum then
                    hum.MaxHealth = self.OriginalHealth
                    hum.Health = self.OriginalHealth
                end
            end
        end)
        
        if self.Connection then pcall(function() self.Connection:Disconnect() end) end
        self.Connection = nil
        print("[God Mode] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO ÁUREA ESP ]
-- =============================================================
local AureaESP = {
    Enabled = false,
    Highlights = {},
    
    EnableAurea = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[Áurea ESP] 🌟 Ativado!")
        
        local function addHighlight(player)
            pcall(function()
                if player == LocalPlayer then return end
                local char = player.Character
                if not char then return end
                
                if self.Highlights[player] then self.Highlights[player]:Destroy() end
                
                local highlight = Instance.new("Highlight")
                highlight.Parent = char
                highlight.FillColor = Color3.fromRGB(255, 140, 0)
                highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                highlight.FillTransparency = 0.5
                highlight.OutlineTransparency = 0
                highlight.Adornee = char
                
                self.Highlights[player] = highlight
            end)
        end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then addHighlight(player) end
        end
    end,
    
    DisableAurea = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        
        for _, highlight in pairs(self.Highlights) do
            pcall(function() highlight:Destroy() end)
        end
        self.Highlights = {}
        print("[Áurea ESP] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO FULL BRIGHT ]
-- =============================================================
local FullBrightModule = {
    Enabled = false,
    OriginalSettings = {},
    
    EnableFullBright = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[Full Bright] 💡 Ativado!")
        
        pcall(function()
            self.OriginalSettings = {
                Ambient = Lighting.Ambient,
                Brightness = Lighting.Brightness,
                FogEnd = Lighting.FogEnd
            }
            
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.Brightness = 2
            Lighting.FogEnd = 100000
        end)
    end,
    
    DisableFullBright = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        
        pcall(function()
            for setting, value in pairs(self.OriginalSettings) do
                Lighting[setting] = value
            end
        end)
        
        self.OriginalSettings = {}
        print("[Full Bright] ❌ Desativado")
    end
}

-- =============================================================
-- [ SCRIPTS - MAPEAMENTO ]
-- =============================================================
local Scripts = {
    ["Speed Boost"] = {
        On = function() SpeedBoostModule:EnableSpeedBoost() end,
        Off = function() SpeedBoostModule:DisableSpeedBoost() end
    },
    ["Infinite Jump"] = {
        On = function() InfiniteJumpModule:EnableInfiniteJump() end,
        Off = function() InfiniteJumpModule:DisableInfiniteJump() end
    },
    ["Fly"] = {
        On = function() FlyModule:EnableFly() end,
        Off = function() FlyModule:DisableFly() end
    },
    ["No Clip"] = {
        On = function() NoClipModule:EnableNoClip() end,
        Off = function() NoClipModule:DisableNoClip() end
    },
    ["God Mode"] = {
        On = function() GodModeModule:EnableGodMode() end,
        Off = function() GodModeModule:DisableGodMode() end
    },
    ["Áurea ESP"] = {
        On = function() AureaESP:EnableAurea() end,
        Off = function() AureaESP:DisableAurea() end
    },
    ["Full Bright"] = {
        On = function() FullBrightModule:EnableFullBright() end,
        Off = function() FullBrightModule:DisableFullBright() end
    },
    ["Auto Interact"] = {
        On = function() AutoInteractModule:EnableAutoInteract() end,
        Off = function() AutoInteractModule:DisableAutoInteract() end
    }
}

-- =============================================================
-- [ INTERFACE GUI ]
-- =============================================================
local gui = Instance.new("ScreenGui", CoreGui)
gui.Name = "CAI_HUB"
gui.ResetOnSpawn = false

local ThemeColor = Color3.fromRGB(255, 140, 0)

-- JANELA PRINCIPAL
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 240, 0, 210)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
main.BorderSizePixel = 0
main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

-- BORDA GRADIENTE
local borderFrame = Instance.new("Frame", main)
borderFrame.Size = UDim2.new(1, 4, 1, 4)
borderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
borderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
borderFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
borderFrame.ZIndex = 0
Instance.new("UICorner", borderFrame).CornerRadius = UDim.new(0, 12)

local borderGradient = Instance.new("UIGradient", borderFrame)
borderGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, ThemeColor),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(1, ThemeColor)
}
borderGradient.Rotation = 0

main.ZIndex = 1

-- CABEÇALHO
local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 35)
header.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
header.BorderSizePixel = 0
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local headerFix = Instance.new("Frame", header)
headerFix.Size = UDim2.new(1, 0, 0, 18)
headerFix.Position = UDim2.new(0, 0, 1, -18)
headerFix.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
headerFix.BorderSizePixel = 0

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "CAI HUB"
title.Font = Enum.Font.GothamBlack
title.TextSize = 14
title.TextColor3 = ThemeColor
title.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0, 25, 0, 25)
closeBtn.Position = UDim2.new(1, -30, 0.5, 0)
closeBtn.AnchorPoint = Vector2.new(0, 0.5)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)

-- DRAGGING
local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- SCROLL FRAME
local content = Instance.new("ScrollingFrame", main)
content.Size = UDim2.new(1, -20, 1, -50)
content.Position = UDim2.new(0, 10, 0, 40)
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.ScrollBarThickness = 2
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarImageColor3 = ThemeColor

local contentLayout = Instance.new("UIListLayout", content)
contentLayout.Padding = UDim.new(0, 5)
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.new(0, 0, 0, contentLayout.AbsoluteContentSize.Y + 10)
end)

-- BOTÃO FLUTUANTE
local floatButton = Instance.new("TextButton", gui)
floatButton.Size = UDim2.new(0, 55, 0, 55)
floatButton.Position = UDim2.new(0, 20, 0.5, -27.5)
floatButton.BackgroundTransparency = 1
floatButton.Text = "⚒️"
floatButton.Font = Enum.Font.GothamBlack
floatButton.TextSize = 38
floatButton.TextColor3 = Color3.fromRGB(255, 255, 255)
floatButton.ZIndex = 1000

local f_dragging, f_dragStart, f_startPos, movedFloat = false, nil, nil, false
floatButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        f_dragging = true
        f_dragStart = input.Position
        f_startPos = floatButton.Position
        movedFloat = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if f_dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - f_dragStart
        if delta.Magnitude > 5 then movedFloat = true end
        floatButton.Position = UDim2.new(f_startPos.X.Scale, f_startPos.X.Offset + delta.X, f_startPos.Y.Scale, f_startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        f_dragging = false
    end
end)

-- WIDGETS
local function CreateSlider(parent, placeholder)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 34)
    card.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local sStroke = Instance.new("UIStroke", card)
    sStroke.Color = ThemeColor
    sStroke.Thickness = 1.5

    local box = Instance.new("TextBox", card)
    box.Size = UDim2.new(1, -20, 1, 0)
    box.Position = UDim2.new(0, 10, 0, 0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = tostring(getgenv().CAI_VALUE or 50)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then
            num = math.clamp(num, 16, 2000)
            getgenv().CAI_VALUE = num
            box.Text = tostring(num)
        else
            box.Text = tostring(getgenv().CAI_VALUE or 50)
        end
    end)
end

local function CreateToggle(parent, text)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 32)
    card.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local tStroke = Instance.new("UIStroke", card)
    tStroke.Color = ThemeColor
    tStroke.Thickness = 1.5
    
    local label = Instance.new("TextLabel", card)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.Size = UDim2.new(1, -60, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextXAlignment = Enum.TextXAlignment.Left

    local switch = Instance.new("Frame", card)
    switch.Size = UDim2.new(0, 30, 0, 14)
    switch.Position = UDim2.new(1, -40, 0.5, 0)
    switch.AnchorPoint = Vector2.new(0, 0.5)
    switch.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", switch)
    knob.Size = UDim2.new(0, 10, 0, 10)
    knob.Position = UDim2.new(0, 2, 0.5, 0)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = false
    local sP, sT
    card.InputBegan:Connect(function(i) 
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then 
            sP, sT = i.Position, tick() 
        end 
    end)
    
    card.InputEnded:Connect(function(i)
        if sP and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            if (i.Position - sP).Magnitude < 10 and (tick() - sT) < 0.3 then
                state = not state
                TweenService:Create(switch, TweenInfo.new(0.2), {BackgroundColor3 = state and ThemeColor or Color3.fromRGB(35, 35, 35)}):Play()
                TweenService:Create(tStroke, TweenInfo.new(0.2), {Color = state and Color3.fromRGB(255, 0, 0) or ThemeColor}):Play()
                knob:TweenPosition(state and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), "Out", "Quad", 0.15, true)
                if Scripts[text] then 
                    if state then Scripts[text].On() else Scripts[text].Off() end 
                end
            end
            sP = nil
        end
    end)
end

-- MONTAGEM
CreateSlider(content, "Valor Speed/Jump (16-2000)")

local toggleOrder = {
    "Speed Boost",
    "Infinite Jump", 
    "Fly",
    "No Clip",
    "God Mode",
    "Áurea ESP",
    "Full Bright",
    "Auto Interact"
}

for _, toggleName in ipairs(toggleOrder) do
    if Scripts[toggleName] then
        CreateToggle(content, toggleName)
    end
end

-- ABRIR/FECHAR
local isOpen = false
local originalSize = main.Size

floatButton.MouseButton1Click:Connect(function()
    if movedFloat then return end
    
    isOpen = not isOpen
    if isOpen then
        main.Visible = true
        main.Size = UDim2.new(0, 0, 0, 0)
        TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = originalSize}):Play()
    else
        local tw = TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
        tw:Play()
        tw.Completed:Connect(function() if not isOpen then main.Visible = false end end)
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    isOpen = false
    local tw = TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
    tw:Play()
    tw.Completed:Connect(function() main.Visible = false end)
end)

-- ANIMAÇÃO DO GRADIENTE
task.spawn(function()
    local r = 0
    while task.wait(0.04) do
        r = (r + 1) % 360
        borderGradient.Rotation = r
    end
end)

print("=========================================")
print("[CAI HUB] ✅ CARREGADO COM SUCESSO!")
print("=========================================")
print("  🚀 Speed Boost")
print("  🦘 Infinite Jump")
print("  🕊️ Fly")
print("  👻 No Clip")
print("  🛡️ God Mode")
print("  🌟 Áurea ESP")
print("  💡 Full Bright")
print("  🤖 Auto Interact")
print("=========================================")
