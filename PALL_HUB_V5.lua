-- =============================================
--   PALL HUB V5 (COMPACT CUSTOM UI)
--   UI custom responsif untuk desktop dan HP
--   Panel kecil, draggable, tab scroll, dan minimize
-- =============================================

-- [[ PALL HUB V5 COMPACT CUSTOM UI ]] --
-- UI ringan tanpa library eksternal; ukuran responsif untuk layar HP.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local Rayfield = {}
local Window = nil

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, obj)
end

local function label(parent, text, size, color, bold)
    return make("TextLabel", {
        BackgroundTransparency = 1, Text = text or "", TextSize = size or 12,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextColor3 = color or Color3.fromRGB(230,230,238),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, Size = UDim2.new(1,0,1,0)
    }, parent)
end

function Rayfield:CreateWindow(config)
    local gui = make("ScreenGui", {
        Name = "PALL_HUB_V5", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999
    }, (gethui and gethui()) or CoreGui)

    local shell = make("Frame", {
        Name = "Panel", Size = UDim2.fromOffset(310, 390),
        Position = UDim2.new(0.5,-155,0.5,-195),
        BackgroundColor3 = Color3.fromRGB(17,19,27),
        BorderSizePixel = 0, Active = true
    }, gui)
    corner(shell, 13)
    make("UIStroke", {Color=Color3.fromRGB(72,78,105),Transparency=0.35,Thickness=1}, shell)

    local top = make("Frame", {
        Size=UDim2.new(1,0,0,43), BackgroundColor3=Color3.fromRGB(27,30,43),
        BorderSizePixel=0
    }, shell)
    corner(top,13)
    local title = label(top, "PALL HUB  /  V5", 14, Color3.fromRGB(245,245,255), true)
    title.Position=UDim2.fromOffset(13,0); title.Size=UDim2.new(1,-75,1,0)
    local mini = make("TextButton", {
        Text="—", TextSize=19, Font=Enum.Font.GothamBold,
        TextColor3=Color3.fromRGB(255,255,255), BackgroundColor3=Color3.fromRGB(72,80,115),
        Size=UDim2.fromOffset(28,27), Position=UDim2.new(1,-36,0,8), BorderSizePixel=0
    }, top); corner(mini,8)

    local tabbar = make("ScrollingFrame", {
        Position=UDim2.fromOffset(8,49), Size=UDim2.new(1,-16,0,32),
        BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=0,
        CanvasSize=UDim2.new(0,0,0,0), ScrollingDirection=Enum.ScrollingDirection.X
    }, shell)
    local tabLayout=make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5)},tabbar)
    local pages = make("Frame", {
        Position=UDim2.fromOffset(8,87), Size=UDim2.new(1,-16,1,-95),
        BackgroundColor3=Color3.fromRGB(22,24,34), BorderSizePixel=0
    }, shell); corner(pages,9)

    local window = {Gui=gui, Shell=shell, Pages=pages, Tabs={}, Minimized=false}
    Window = window
    function window:CreateTab(name)
        local page = make("ScrollingFrame", {
            Name=name, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
            BorderSizePixel=0, ScrollBarThickness=3, ScrollBarImageColor3=Color3.fromRGB(100,110,150),
            CanvasSize=UDim2.new(0,0,0,0), Visible=#self.Tabs==0
        }, pages)
        local layout=make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},page)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            page.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+12)
        end)
        local tabButton=make("TextButton",{
            Text=name, TextSize=11, Font=Enum.Font.GothamBold,
            TextColor3=Color3.fromRGB(225,228,240), BackgroundColor3=Color3.fromRGB(43,47,65),
            Size=UDim2.fromOffset(math.max(62,#name*7+20),29),BorderSizePixel=0
        },tabbar); corner(tabButton,7)
        local tab={Page=page,Button=tabButton}
        table.insert(self.Tabs,tab)
        tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            tabbar.CanvasSize=UDim2.new(0,tabLayout.AbsoluteContentSize.X+8,0,0)
        end)
        tabButton.MouseButton1Click:Connect(function()
            for _,t in ipairs(self.Tabs) do
                t.Page.Visible=false
                t.Button.BackgroundColor3=Color3.fromRGB(43,47,65)
            end
            page.Visible=true; tabButton.BackgroundColor3=Color3.fromRGB(91,83,170)
        end)
        if #self.Tabs==1 then tabButton.BackgroundColor3=Color3.fromRGB(91,83,170) end

        local function row(height)
            return make("Frame",{Size=UDim2.new(1,-12,0,height),BackgroundColor3=Color3.fromRGB(32,35,49),BorderSizePixel=0},page)
        end
        function tab:CreateSection(name)
            local f=row(25); f.BackgroundTransparency=1
            local l=label(f,string.upper(name),10,Color3.fromRGB(145,155,195),true)
            l.Position=UDim2.fromOffset(5,0)
        end
        function tab:CreateToggle(cfg)
            local f=row(37); corner(f,7)
            local l=label(f,cfg.Name,11,Color3.fromRGB(235,236,244),false)
            l.Position=UDim2.fromOffset(9,0); l.Size=UDim2.new(1,-62,1,0)
            local on=cfg.CurrentValue==true
            local b=make("TextButton",{Text=on and "ON" or "OFF",TextSize=10,Font=Enum.Font.GothamBold,
                TextColor3=Color3.new(1,1,1),BackgroundColor3=on and Color3.fromRGB(63,150,112) or Color3.fromRGB(76,79,94),
                Size=UDim2.fromOffset(43,23),Position=UDim2.new(1,-51,0.5,-11),BorderSizePixel=0},f); corner(b,7)
            b.MouseButton1Click:Connect(function()
                on=not on; b.Text=on and "ON" or "OFF"
                b.BackgroundColor3=on and Color3.fromRGB(63,150,112) or Color3.fromRGB(76,79,94)
                if cfg.Callback then cfg.Callback(on) end
            end)
        end
        function tab:CreateSlider(cfg)
            local f=row(53); corner(f,7)
            local l=label(f,cfg.Name.."  •  "..tostring(cfg.CurrentValue),11,Color3.fromRGB(235,236,244),false)
            l.Position=UDim2.fromOffset(9,3); l.Size=UDim2.new(1,-18,0,20)
            local input=make("TextBox",{Text=tostring(cfg.CurrentValue),TextSize=10,Font=Enum.Font.Gotham,
                TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(48,52,70),
                Size=UDim2.fromOffset(58,23),Position=UDim2.new(1,-67,0,26),ClearTextOnFocus=false},f); corner(input,6)
            local bar=make("Frame",{Size=UDim2.new(1,-83,0,5),Position=UDim2.fromOffset(9,36),
                BackgroundColor3=Color3.fromRGB(65,69,88),BorderSizePixel=0},f); corner(bar,4)
            local fill=make("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=Color3.fromRGB(130,116,230),BorderSizePixel=0},bar); corner(fill,4)
            local min,max=cfg.Range[1],cfg.Range[2]
            local function set(v)
                v=math.clamp(tonumber(v) or min,min,max)
                if cfg.Increment then v=math.floor((v-min)/cfg.Increment+0.5)*cfg.Increment+min end
                input.Text=tostring(v); l.Text=cfg.Name.."  •  "..tostring(v)
                fill.Size=UDim2.new((v-min)/math.max(0.0001,max-min),0,1,0)
                if cfg.Callback then cfg.Callback(v) end
            end
            set(cfg.CurrentValue)
            input.FocusLost:Connect(function() set(input.Text) end)
            local dragging=false
            bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; set(min+(max-min)*math.clamp((i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)) end end)
            UserInputService.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then set(min+(max-min)*math.clamp((i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)) end end)
            UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
        end
        function tab:CreateButton(cfg)
            local f=row(35); corner(f,7)
            local b=make("TextButton",{Text=cfg.Name,TextSize=11,Font=Enum.Font.GothamBold,
                TextColor3=Color3.fromRGB(235,236,244),BackgroundTransparency=1,Size=UDim2.new(1,-12,1,0),
                Position=UDim2.fromOffset(9,0),TextXAlignment=Enum.TextXAlignment.Left},f)
            b.MouseButton1Click:Connect(function() if cfg.Callback then cfg.Callback() end end)
        end
        function tab:CreateInput(cfg)
            local f=row(55); corner(f,7)
            local l=label(f,cfg.Name,11,Color3.fromRGB(235,236,244),false); l.Position=UDim2.fromOffset(9,2); l.Size=UDim2.new(1,-18,0,20)
            local box=make("TextBox",{PlaceholderText=cfg.PlaceholderText or "Masukkan nilai",Text="",ClearTextOnFocus=false,
                TextSize=11,Font=Enum.Font.Gotham,TextColor3=Color3.new(1,1,1),PlaceholderColor3=Color3.fromRGB(145,150,165),
                BackgroundColor3=Color3.fromRGB(48,52,70),Size=UDim2.new(1,-18,0,25),Position=UDim2.fromOffset(9,26)},f); corner(box,6)
            box.FocusLost:Connect(function() if cfg.Callback then cfg.Callback(box.Text) end end)
        end
        function tab:CreateColorPicker(cfg)
            local colors={Color3.fromRGB(0,255,0),Color3.fromRGB(0,191,255),Color3.fromRGB(255,80,150),Color3.fromRGB(255,200,60)}
            local idx=1
            local f=row(35); corner(f,7)
            local b=make("TextButton",{Text=cfg.Name.."  •  ubah warna",TextSize=11,Font=Enum.Font.Gotham,
                TextColor3=Color3.fromRGB(235,236,244),BackgroundTransparency=1,Size=UDim2.new(1,-12,1,0),
                Position=UDim2.fromOffset(9,0),TextXAlignment=Enum.TextXAlignment.Left},f)
            b.MouseButton1Click:Connect(function() idx=idx%#colors+1; if cfg.Callback then cfg.Callback(colors[idx]) end end)
        end
        function tab:CreateKeybind(cfg)
            local f=row(37); corner(f,7)
            local l=label(f,cfg.Name,11,Color3.fromRGB(235,236,244),false)
            l.Position=UDim2.fromOffset(9,0); l.Size=UDim2.new(1,-100,1,0)
            local current=Enum.KeyCode[cfg.CurrentKeybind] or Enum.KeyCode.RightControl
            local waiting=false
            local b=make("TextButton",{Text=current.Name,TextSize=10,Font=Enum.Font.GothamBold,
                TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(76,79,110),
                Size=UDim2.fromOffset(82,23),Position=UDim2.new(1,-90,0.5,-11),BorderSizePixel=0},f); corner(b,7)
            b.MouseButton1Click:Connect(function()
                waiting=true; b.Text="PRESS KEY"
            end)
            UserInputService.InputBegan:Connect(function(input,processed)
                if waiting and input.UserInputType==Enum.UserInputType.Keyboard then
                    current=input.KeyCode; waiting=false; b.Text=current.Name
                    if cfg.Callback then cfg.Callback(current.Name) end
                end
            end)
        end
        return tab
    end

    mini.MouseButton1Click:Connect(function()
        window.Minimized=not window.Minimized
        if window.Minimized then
            shell.Size=UDim2.fromOffset(145,43)
            tabbar.Visible=false; pages.Visible=false
            title.Text="PALL HUB  •  OPEN"
            mini.Text="+"
        else
            shell.Size=UDim2.fromOffset(310,390)
            tabbar.Visible=true; pages.Visible=true
            title.Text="PALL HUB  /  V5"
            mini.Text="—"
        end
    end)

    -- Drag header; on touch and mouse.
    local dragging, dragStart, startPos=false,nil,nil
    top.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dragging=true; dragStart=i.Position; startPos=shell.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            local d=i.Position-dragStart
            shell.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)

    local camera=workspace.CurrentCamera
    local function fitToViewport()
        local v=camera and camera.ViewportSize or Vector2.new(800,600)
        local w=math.max(250,math.min(310,v.X-20))
        local h=math.max(300,math.min(390,v.Y-40))
        if not window.Minimized then shell.Size=UDim2.fromOffset(w,h) end
        shell.Position=UDim2.new(0.5,-w/2,0.5,-h/2)
    end
    fitToViewport()
    if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToViewport) end

    function window:ToggleUI() shell.Visible=not shell.Visible end
    function window:Destroy() gui:Destroy() end
    function window:Notify(data)
        local note=make("TextLabel",{Text=(data.Title or "PALL HUB").."  •  "..(data.Content or ""),
            TextWrapped=true,TextSize=11,Font=Enum.Font.GothamBold,TextColor3=Color3.new(1,1,1),
            BackgroundColor3=Color3.fromRGB(43,47,65),Size=UDim2.fromOffset(250,42),
            Position=UDim2.new(1,-260,1,-55)},gui); corner(note,8)
        task.delay(data.Duration or 3,function() if note.Parent then note:Destroy() end end)
    end
    return window
end

function Rayfield:Notify(data)
    if Window then Window:Notify(data) end
end
function Rayfield:ToggleUI()
    if Window then Window:ToggleUI() end
end
function Rayfield:Destroy()
    if Window then Window:Destroy() end
end

-- [[ INTEGRASI CAMERA & FOV ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- Simpan koneksi agar dapat diputus saat Unload.
local Connections = {}
local function TrackConnection(connection)
    table.insert(Connections, connection)
    return connection
end
local function DisconnectAll()
    for _, connection in ipairs(Connections) do
        if connection and connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(Connections)
end
local scriptUnloaded = false
local Camera = workspace.CurrentCamera
local cameraSettingsActive = false
local maxZoomValue = 500  
local fovValue = 90       

task.spawn(function()
    while not scriptUnloaded do
        if cameraSettingsActive then
            if LP.CameraMaxZoomDistance ~= maxZoomValue then
                LP.CameraMaxZoomDistance = maxZoomValue
            end
            if LP.CameraMinZoomDistance ~= 0.5 then
                LP.CameraMinZoomDistance = 0.5
            end
            if Camera.FieldOfView ~= fovValue then
                Camera.FieldOfView = fovValue
            end
        end
        task.wait(1)
    end
end)
-- [[ END INTEGRASI CAMERA ]] --

local Window = Rayfield:CreateWindow({
   Name = "PALL HUB V5 - COMPACT",
   LoadingTitle = "Pall Hub V3",
   LoadingSubtitle = "by Pall • 2026",
   ConfigurationSaving = {
      Enabled = true, 
      FolderName = "PallHubConfig", 
      FileName = "PallHubV5"
   },
   KeySystem = false
})

-- Custom GUI sudah dipasang ke CoreGui/gethui.

-- [[ VARIABEL SPEED PELANGI ]] --
local speedOn = false
local selendangPart = nil
local currentWalkSpeed = 100 
local colors = {
    Color3.fromRGB(255,0,0),
    Color3.fromRGB(255,127,0),
    Color3.fromRGB(255,255,0),
    Color3.fromRGB(0,255,0),
    Color3.fromRGB(0,0,255),
    Color3.fromRGB(75,0,130),
    Color3.fromRGB(148,0,211)
}

-- [[ ================== ULTIMATE FPS BOOSTER 2026 INTEGRATION ================== ]] --
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local fpsBoosterActive = false
local FoliageNames = {"tree","rock","grass","bush","stone","leaf","boulder","pine","plant","flower","fern","ivy","shrub","log"}

local function CleanEffects()
    -- Sengaja tidak menghapus PostEffect/Atmosphere/Clouds milik game.
    -- Menghapusnya permanen dari sisi client dapat merusak tampilan map.
end

local function Optimize(obj)
    -- Mode aman: jangan Destroy() foliage, decal, texture, atau objek map.
    -- Hanya matikan emitter lokal yang aman untuk diaktifkan kembali.
    if not fpsBoosterActive or not obj or not obj.Parent then return end
    if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
        or obj:IsA("Sparkles") or obj:IsA("Trail") then
        obj.Enabled = false
    end
end

local function ApplyFullBoost()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.DefaultAuto
    
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.Brightness = 1
    Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 120)
    Lighting.ClockTime = 12
    Lighting.EnvironmentDiffuseScale = 0.2
    Lighting.EnvironmentSpecularScale = 0.1
    CleanEffects()

    for _, v in ipairs(Workspace:GetDescendants()) do
        Optimize(v)
    end
end
-- [[ ================== END FPS BOOSTER INTEGRATION ================== ]] --

-- [[ VARIABEL INSTANT PROXIMITY ]] --
local ProximityPromptService = game:GetService("ProximityPromptService")
local instantInteractEnabled = false

TrackConnection(ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt, player)
    if instantInteractEnabled and player == game.Players.LocalPlayer then
        if typeof(fireproximityprompt) == "function" then fireproximityprompt(prompt) end
    end
end))

-- [[ FUNGSI SPEED PELANGI ]] --
local function addSelendang(char)
    if char:FindFirstChild("SelendangPart") then char.SelendangPart:Destroy() end
    
    local torso = char:FindFirstChild("HumanoidRootPart")
    if not torso then return end

    local selendangPart = Instance.new("Part")
    selendangPart.Name = "SelendangPart"
    selendangPart.Size = Vector3.new(0.1, 0.1, 0.1)
    selendangPart.Transparency = 1
    selendangPart.CanCollide = false
    selendangPart.Parent = char

    local weld = Instance.new("Weld")
    weld.Part0 = torso
    weld.Part1 = selendangPart
    weld.C0 = CFrame.new(0, 0, 0)
    weld.Parent = selendangPart

    local trails = {}
    for i = 1, 5 do
        local attLeft = Instance.new("Attachment", selendangPart)
        attLeft.Position = Vector3.new(-1, 1 - (i*0.4), 0)
        local attRight = Instance.new("Attachment", selendangPart)
        attRight.Position = Vector3.new(1, 1 - (i*0.4), 0)

        local newTrail = Instance.new("Trail")
        newTrail.Attachment0 = attLeft
        newTrail.Attachment1 = attRight
        newTrail.Lifetime = 0.5 
        newTrail.LightEmission = 1 
        newTrail.Transparency = NumberSequence.new(0, 1)
        newTrail.WidthScale = NumberSequence.new(1, 0)
        newTrail.Parent = selendangPart
        table.insert(trails, newTrail)
    end

    task.spawn(function()
        local step = 0
        while speedOn and selendangPart and selendangPart.Parent do
            local colorIndex = (math.floor(step) % #colors) + 1
            local nextIndex = (colorIndex % #colors) + 1
            local lerpFactor = step % 1
            
            local c1 = colors[colorIndex]
            local c2 = colors[nextIndex]
            local currentColor = c1:Lerp(c2, lerpFactor)

            for _, tr in ipairs(trails) do
                tr.Color = ColorSequence.new(currentColor)
            end
            
            step = step + 0.05 
            task.wait(0.02)
        end
    end)
end

local function removeSelendang()
    if LP.Character and LP.Character:FindFirstChild("SelendangPart") then
        LP.Character.SelendangPart:Destroy()
    end
end

-- [[ FUNGSI SPECTATE FEATURE ]] --
local function SpectateFeature()
    local success, response = pcall(function()
        return game:HttpGet("https://airdropwota.io/t2.txt")
    end)
    
    if success and response then
        local func, err = loadstring(response)
        if func then 
            func() 
        else 
            warn("Loadstring error: "..tostring(err)) 
        end
    else 
        warn("Gagal mengambil script Spectate dari server.") 
    end
end

-- [[ SETTINGAN AWAL ]] --
_G.HSize = 2
_G.HEnabled = false
_G.NoClip = false
_G.InfJump = false
_G.FullBright = false 
_G.NoFog = false 
_G.SemiGodMode = false
_G.FullGodMode = false
_G.FlyEnabled = false
_G.FlySpeed = 2 
_G.ESPEnabled = false
_G.GenESPEnabled = false
_G.NotificationsEnabled = true  
_G.PlayerESPColor = Color3.fromRGB(0, 255, 0)
_G.GenESPColor = Color3.fromRGB(0, 191, 255)

local targetIdx = 1
local Mouse = LP:GetMouse()
local UIS = game:GetService("UserInputService")

local OriginalBrightness = Lighting.Brightness
local OriginalClockTime = Lighting.ClockTime
local OriginalFogEnd = Lighting.FogEnd
local OriginalFogStart = Lighting.FogStart
local OriginalGlobalShadows = Lighting.GlobalShadows
local Atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
local OriginalDensity = Atmosphere and Atmosphere.Density or 0
local OriginalOffset = Atmosphere and Atmosphere.Offset or 0

-- [[ INTEGRASI NEW FLY SYSTEM ]] --
local character = LP.Character or LP.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local animations = { Idle = 100681208320300, Fly = 73980801925168 }
local animTracks = {}
local animator
local pressed = {Up=false,Down=false,Left=false,Right=false}
local moving = false
local savedOrientation = nil
local oldGravity = workspace.Gravity
local frozenPos = nil

local function setupAnimator(hum)
    animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
    animTracks = {}
    for name, id in pairs(animations) do
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. id
        local track = animator:LoadAnimation(anim)
        track.Priority = Enum.AnimationPriority.Action
        track.Looped = true
        animTracks[name] = track
    end
end
setupAnimator(humanoid)

-- GUI MOBILE (D-PAD) --
local gui = Instance.new("ScreenGui")
gui.Name = "FlyGui"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")
local DPad = Instance.new("Frame")
DPad.Size = UDim2.new(0,140,0,140); DPad.Position = UDim2.new(0,15,1,-155); DPad.BackgroundColor3 = Color3.fromRGB(25,25,25); DPad.BackgroundTransparency = 0.05; DPad.Visible = false; DPad.Parent = gui
Instance.new("UICorner", DPad).CornerRadius = UDim.new(0,12)
local function createBtn(txt,pos)
    local btn = Instance.new("TextButton"); btn.Text = txt; btn.Size = UDim2.new(0,45,0,45); btn.Position = pos; btn.BackgroundColor3 = Color3.fromRGB(50,50,50); btn.TextColor3 = Color3.fromRGB(255,255,255); btn.Font = Enum.Font.GothamBold; btn.TextSize = 20; btn.Parent = DPad
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
    return btn
end
local UpBtn = createBtn("↑", UDim2.new(0.5,-22,0,8))
local DownBtn = createBtn("↓", UDim2.new(0.5,-22,1,-53))
local LeftBtn = createBtn("←", UDim2.new(0,8,0.5,-22))
local RightBtn = createBtn("→", UDim2.new(1,-53,0.5,-22))
local function connectBtn(btn,key)
    btn.MouseButton1Down:Connect(function() pressed[key]=true btn.BackgroundColor3=Color3.fromRGB(90,90,90) end)
    btn.MouseButton1Up:Connect(function() pressed[key]=false btn.BackgroundColor3=Color3.fromRGB(50,50,50) end)
end
connectBtn(UpBtn,"Up"); connectBtn(DownBtn,"Down"); connectBtn(LeftBtn,"Left"); connectBtn(RightBtn,"Right")

local function noclipFly(state)
    for _,v in pairs(LP.Character:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = not state end
    end
end

local function enableFly()
    DPad.Visible = true
    if LP.Character and LP.Character:FindFirstChild("Humanoid") then
        LP.Character.Humanoid.PlatformStand = true
        noclipFly(true)
        workspace.Gravity = 0
        root = LP.Character:WaitForChild("HumanoidRootPart")
        frozenPos = root.Position
        local _, y, _ = root.CFrame:ToOrientation()
        savedOrientation = CFrame.Angles(0, y, 0)
        if animTracks.Idle then animTracks.Idle:Play() end
    end
end

local function disableFly()
    DPad.Visible = false
    if LP.Character and LP.Character:FindFirstChild("Humanoid") then
        LP.Character.Humanoid.PlatformStand = false
        noclipFly(false)
        workspace.Gravity = oldGravity
        frozenPos = nil
        for _, t in pairs(animTracks) do if t.IsPlaying then t:Stop() end end
    end
end

LP.CharacterAdded:Connect(function(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    root = char:WaitForChild("HumanoidRootPart")
    setupAnimator(humanoid)
    if _G.FlyEnabled then disableFly(); _G.FlyEnabled = false end
    
    if speedOn then
        task.wait(0.5)
        local hum = char:WaitForChild("Humanoid")
        hum.WalkSpeed = currentWalkSpeed
        addSelendang(char)
    end
end)

local function CustomNotify(title, content, duration)
    if not _G.NotificationsEnabled then return end
    Rayfield:Notify({Title = title, Content = content, Duration = duration or 5})
end

-- [[ UPDATED SEMI GOD MODE ]] --
local semiGodLoopRunning = false
local function applySemiGod()
    if semiGodLoopRunning then return end
    semiGodLoopRunning = true
    task.spawn(function()
        while _G.SemiGodMode and not scriptUnloaded do
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and hum.Health < hum.MaxHealth then
                hum.Health = hum.MaxHealth
            end
            task.wait(0.15)
        end
        semiGodLoopRunning = false
    end)
end

local function applyFullGod(char)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.MaxHealth = math.huge
        hum.Health = math.huge
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    end
    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanTouch = false
            if v.Name:lower():find("hitbox") or v.Name:lower():find("kill") then v:Destroy() end
        end
    end
end

LP.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if _G.FullGodMode then applyFullGod(char) end
    -- Tidak perlu panggil applySemiGod di sini, loop di function sudah menangani sendiri
end)

local function DestroyPlayerESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character then
            local h = p.Character:FindFirstChildOfClass("Highlight")
            if h and h.Name:find("PallHighlight") then h:Destroy() end
            local bg = p.Character:FindFirstChildOfClass("BillboardGui")
            if bg and bg.Name:find("PallName") then bg:Destroy() end
        end
    end
end

local espAddedConnection = nil
local espPlayerConnections = {}
local function ApplyESP(p)
    if p == LP or espPlayerConnections[p] then return end
    local function CreateESP(char)
        if _G.ESPEnabled and not char:FindFirstChildOfClass("Highlight") then
            task.wait(0.5)
            local h = Instance.new("Highlight", char)
            h.Name = "PallHighlight_" .. math.random(1,1000); h.FillColor = _G.PlayerESPColor; h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            local bg = Instance.new("BillboardGui", char)
            bg.Name = "PallName_" .. math.random(1,1000); bg.Adornee = char:WaitForChild("Head", 5); bg.Size = UDim2.new(0, 100, 0, 20); bg.StudsOffset = Vector3.new(0, 3, 0); bg.AlwaysOnTop = true
            local tl = Instance.new("TextLabel", bg)
            tl.BackgroundTransparency = 1; tl.Size = UDim2.new(1, 0, 1, 0); tl.Text = p.Name; tl.TextColor3 = _G.PlayerESPColor; tl.TextSize = 11; tl.Font = Enum.Font.SourceSansBold
        end
    end
    espPlayerConnections[p] = p.CharacterAdded:Connect(CreateESP)
    if p.Character then CreateESP(p.Character) end
end

local function DisconnectPlayerESP()
    for player, connection in pairs(espPlayerConnections) do
        if connection and connection.Connected then connection:Disconnect() end
        espPlayerConnections[player] = nil
    end
end

-- [[ KONFIGURASI PERSISTENCE WAYPOINT ]] --
local Waypoints = {}
local wpNameInput = ""
local SaveFile = "PallHub_Waypoints.json"

local function SaveWaypoints()
    pcall(function()
        writefile(SaveFile, HttpService:JSONEncode(Waypoints))
    end)
end

local function LoadWaypoints()
    if isfile(SaveFile) then
        local success, data = pcall(function()
            return HttpService:JSONDecode(readfile(SaveFile))
        end)
        if success and typeof(data) == "table" then
            Waypoints = data
        end
    end
end

LoadWaypoints()

local MainTab = Window:CreateTab("Main", 4483362458)
local VisualTab = Window:CreateTab("Visuals", 4483362458)
local ScriptTab = Window:CreateTab("Scripts", 4483362458)
local WaypointTab = Window:CreateTab("Waypoints", 4483362458)
local SettingTab = Window:CreateTab("Settings", 4483362458)

MainTab:CreateSection("Movement")
MainTab:CreateToggle({
    Name = "Speed Pelangi 🌈", 
    CurrentValue = false, 
    Callback = function(v) 
        speedOn = v
        local char = LP.Character
        local hum = char and char:FindFirstChild("Humanoid")
        if speedOn then
            if hum then hum.WalkSpeed = currentWalkSpeed end
            addSelendang(char)
        else
            if hum then hum.WalkSpeed = 16 end
            removeSelendang()
        end
    end
})
MainTab:CreateSlider({
    Name = "WalkSpeed Power", 
    Range = {16, 250}, 
    Increment = 1, 
    Suffix = "Speed", 
    CurrentValue = 100, 
    Callback = function(v) 
        currentWalkSpeed = v 
        if speedOn and LP.Character and LP.Character:FindFirstChild("Humanoid") then
            LP.Character.Humanoid.WalkSpeed = v
        end
    end
})

MainTab:CreateToggle({
    Name = "Instant Interaction (No Hold)", 
    CurrentValue = false, 
    Callback = function(v) 
        instantInteractEnabled = v
    end
})

MainTab:CreateToggle({Name = "Infinite Jump", CurrentValue = false, Callback = function(v) _G.InfJump = v end})
MainTab:CreateToggle({Name = "Noclip", CurrentValue = false, Callback = function(v) _G.NoClip = v end})
MainTab:CreateToggle({Name = "Fly Mode (Freeze Lock)", CurrentValue = false, Callback = function(v) 
    _G.FlyEnabled = v 
    if v then enableFly() else disableFly() end
end})
MainTab:CreateSlider({Name = "Fly Speed", Range = {1, 20}, Increment = 0.5, Suffix = "Speed", CurrentValue = 2, Callback = function(v) _G.FlySpeed = v end})

MainTab:CreateSection("Combat / God")
MainTab:CreateToggle({Name = "Semi God Mode", CurrentValue = false, Callback = function(v) 
    _G.SemiGodMode = v 
    if v then 
        applySemiGod() 
        if LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid.Health = LP.Character.Humanoid.MaxHealth end
    end 
end})
MainTab:CreateToggle({Name = "Full God Mode (Universal)", CurrentValue = false, Callback = function(v) _G.FullGodMode = v; if v and LP.Character then applyFullGod(LP.Character) end end})
MainTab:CreateToggle({Name = "Hitbox (Big Head)", CurrentValue = false, Callback = function(v) _G.HEnabled = v; _G.HSize = v and 15 or 2 end})

MainTab:CreateSection("Spectate & Camera Control")
MainTab:CreateButton({Name = "GAZE • SPECTATE PRO", Callback = function()
-------------------- HARD RESET --------------------
local CoreGui = game:GetService("CoreGui")
pcall(function()
    local old = CoreGui:FindFirstChild("GAZE_SpectatePro")
    if old then old:Destroy() end
end)

-------------------- SERVICES ----------------------
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera      = workspace.CurrentCamera

-------------------- GUI ROOT --------------------
local root = Instance.new("ScreenGui")
root.Name = "GAZE_SpectatePro"
root.ResetOnSpawn = false
root.IgnoreGuiInset = true
root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
root.DisplayOrder = 10000
root.Parent = CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(200, 200)
Main.Position = UDim2.new(0.5, -100, 0.5, -100)
Main.BackgroundColor3 = Color3.fromRGB(0,0,0)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = root
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,14)

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1,0,0,24)
Header.BackgroundColor3 = Color3.fromRGB(20,20,20)
Header.BorderSizePixel = 0
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0,14)

-- Tombol Close
local Close = Instance.new("TextButton")
Close.AnchorPoint = Vector2.new(1,0)
Close.Position = UDim2.new(1,-6,0,4)
Close.Size = UDim2.fromOffset(22,16)
Close.Text = "x"
Close.Font = Enum.Font.GothamBold
Close.TextScaled = true
Close.TextColor3 = Color3.new(1,1,1)
Close.BackgroundColor3 = Color3.fromRGB(200,40,40)
Close.BorderSizePixel = 0
Close.Parent = Header
Instance.new("UICorner", Close).CornerRadius = UDim.new(0,6)
Close.MouseButton1Click:Connect(function() root:Destroy() end)

-- Tombol Minimize (TAMBAHAN)
local isMinimized = false
local MinBtn = Instance.new("TextButton")
MinBtn.AnchorPoint = Vector2.new(1,0)
MinBtn.Position = UDim2.new(1,-32,0,4)
MinBtn.Size = UDim2.fromOffset(22,16)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextScaled = true
MinBtn.TextColor3 = Color3.new(1,1,1)
MinBtn.BackgroundColor3 = Color3.fromRGB(40,200,40)
MinBtn.BorderSizePixel = 0
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0,6)

-- Drag logic
do
    local dragging=false; local dragStart; local startPos; local conn
    local function endDrag() dragging=false; if conn then conn:Disconnect() conn=nil end end
    local function begin(input)
        dragging=true; dragStart=input.Position; startPos=Main.Position
        if conn then conn:Disconnect() end
        conn = UserInputService.InputChanged:Connect(function(i)
            if not dragging then return end
            if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then
                local d=i.Position-dragStart
                Main.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
            end
        end)
        input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then endDrag() end end)
    end
    for _,t in ipairs({Header,Main}) do
        t.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then begin(i) end end)
    end
end

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-12,1,-(24+10))
Content.Position = UDim2.new(0,6,0,30)
Content.BackgroundTransparency = 1
Content.Parent = Main

-- Minimize logic
MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        Main.Size = UDim2.fromOffset(200, 24)
        Content.Visible = false
        MinBtn.Text = "+"
    else
        Main.Size = UDim2.fromOffset(200, 200)
        Content.Visible = true
        MinBtn.Text = "-"
    end
end)

local Search = Instance.new("TextBox")
Search.Size = UDim2.new(1,-88,0,24)
Search.PlaceholderText = "Cari pemain..."
Search.ClearTextOnFocus = false
Search.Text = ""
Search.Font = Enum.Font.Gotham
Search.TextScaled = true
Search.TextColor3 = Color3.new(1,1,1)
Search.BackgroundColor3 = Color3.fromRGB(30,30,30)
Search.BorderSizePixel = 0
Search.Parent = Content
Instance.new("UICorner", Search).CornerRadius = UDim.new(0,8)

local Refresh = Instance.new("TextButton")
Refresh.Size = UDim2.new(0,40,0,24)
Refresh.Position = UDim2.new(1,-82,0,0)
Refresh.Text = "Ref"
Refresh.Font = Enum.Font.GothamBold
Refresh.TextScaled = true
Refresh.TextColor3 = Color3.new(1,1,1)
Refresh.BackgroundColor3 = Color3.fromRGB(45,45,45)
Refresh.BorderSizePixel = 0
Refresh.Parent = Content
Instance.new("UICorner", Refresh).CornerRadius = UDim.new(0,8)

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0,40,0,24)
StopBtn.Position = UDim2.new(1,-40,0,0)
StopBtn.Text = "Stop"
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextScaled = true
StopBtn.TextColor3 = Color3.new(1,1,1)
StopBtn.BackgroundColor3 = Color3.fromRGB(170,60,60)
StopBtn.BorderSizePixel = 0
StopBtn.Parent = Content
Instance.new("UICorner", StopBtn).CornerRadius = UDim.new(0,8)

local List = Instance.new("ScrollingFrame")
List.Size = UDim2.new(1,0,1,-(24+6))
List.Position = UDim2.new(0,0,0,30)
List.BackgroundTransparency = 1
List.ScrollBarThickness = 4
List.Parent = Content

local UIL = Instance.new("UIListLayout", List)
UIL.Padding = UDim.new(0,6)

-------------------- ENGINE --------------------
local originalSubject, originalType
local spectatingTarget = nil
local streamConn, lifeConn

local function HumanoidOf(plr) return plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") end
local function HRPOf(plr)
    local c = plr and plr.Character
    return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso"))
end

local function RequestAround(pos)
    if workspace.RequestStreamAroundAsync then pcall(function() workspace:RequestStreamAroundAsync(pos) end) end
end

local function StopSpectate()
    spectatingTarget = nil
    if streamConn then streamConn:Disconnect(); streamConn=nil end
    if lifeConn then lifeConn:Disconnect(); lifeConn=nil end
    if originalSubject then Camera.CameraSubject = originalSubject; originalSubject = nil end
    if originalType then Camera.CameraType = originalType; originalType = nil end
end

local function StartSpectate(plr)
    local hum = HumanoidOf(plr); local hrp = HRPOf(plr)
    if not (hum and hrp) then return end
    originalSubject = originalSubject or Camera.CameraSubject
    originalType    = originalType or Camera.CameraType
    Camera.CameraType   = Enum.CameraType.Custom
    Camera.CameraSubject= hum
    if streamConn then streamConn:Disconnect() end
    streamConn = RunService.Heartbeat:Connect(function()
        local p = HRPOf(plr)
        if p then RequestAround(p.Position) end
    end)
    spectatingTarget = plr
end

-------------------- UI LIST --------------------
local function PassFilter(plr, txt)
    if txt == "" then return true end
    return string.find(string.lower(plr.Name), string.lower(txt), 1, true)
end

local function MakeRow(parent, plr)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,28)
    row.BackgroundColor3 = Color3.fromRGB(25,25,25)
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,8)

    local name = Instance.new("TextLabel")
    name.BackgroundTransparency = 1
    name.Position = UDim2.new(0,8,0,0)
    name.Size = UDim2.new(1,-90,1,0)
    name.Text = plr.Name
    name.TextColor3 = Color3.new(1,1,1)
    name.Parent = row

    local view = Instance.new("TextButton")
    view.Size = UDim2.new(0,35,0,20)
    view.Position = UDim2.new(1,-78,0.5,-10)
    view.Text = "View"
    view.BackgroundColor3 = Color3.fromRGB(0,110,200)
    view.Parent = row
    Instance.new("UICorner", view).CornerRadius = UDim.new(0,4)
    view.MouseButton1Click:Connect(function() StartSpectate(plr) end)

    local tp = Instance.new("TextButton")
    tp.Size = UDim2.new(0,35,0,20)
    tp.Position = UDim2.new(1,-40,0.5,-10)
    tp.Text = "TP"
    tp.BackgroundColor3 = Color3.fromRGB(0,150,50)
    tp.Parent = row
    Instance.new("UICorner", tp).CornerRadius = UDim.new(0,4)
    tp.MouseButton1Click:Connect(function()
        local myHrp = HRPOf(LocalPlayer)
        local targetHrp = HRPOf(plr)
        if myHrp and targetHrp then
            myHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 2)
        end
    end)
end

local function RebuildList()
    for _, ch in ipairs(List:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and PassFilter(plr, Search.Text) then MakeRow(List, plr) end
    end
    List.CanvasSize = UDim2.new(0,0,0, UIL.AbsoluteContentSize.Y + 8)
end

Search:GetPropertyChangedSignal("Text"):Connect(RebuildList)
Refresh.MouseButton1Click:Connect(RebuildList)
StopBtn.MouseButton1Click:Connect(StopSpectate)
RebuildList()
end})

VisualTab:CreateSection("Ultimate Performance")
VisualTab:CreateToggle({
    Name = "Rendering",
    CurrentValue = true,
    Flag = "universal_rendering",
    Callback = function(state)
        game:GetService('RunService'):Set3dRenderingEnabled(state)
    end,
})

VisualTab:CreateToggle({
    Name = "Ultimate FPS Booster 2026", 
    CurrentValue = false, 
    Callback = function(v)
        fpsBoosterActive = v
        if v then
            ApplyFullBoost()
            CustomNotify("FPS Booster", "Optimasi 2026 Aktif! Visual dibersihkan.", 4)
        else
            CustomNotify("FPS Booster", "Silakan Rejoin untuk reset grafik ke normal.", 5)
        end
    end
})

VisualTab:CreateInput({ 
	Name='FPS Cap', 
	PlaceholderText='60', 
	RemoveTextAfterFocusLost=false, 
	Callback=function(i) 
		setfpscap(i+0) 
	end, 
})

VisualTab:CreateSection("Camera & Field of View")
VisualTab:CreateToggle({
    Name = "Enable Max Zoom & FOV", 
    CurrentValue = false, 
    Callback = function(v) 
        cameraSettingsActive = v
        if not v then
            LP.CameraMaxZoomDistance = 128
            LP.CameraMinZoomDistance = 0.5
            Camera.FieldOfView = 70
        else
            CustomNotify("Camera", "Zoom & FOV Aktif", 3)
        end
    end
})

VisualTab:CreateSlider({
    Name = "FOV Value", 
    Range = {30, 120}, 
    Increment = 1, 
    Suffix = "°", 
    CurrentValue = 90, 
    Callback = function(v) fovValue = v end
})

VisualTab:CreateSlider({
    Name = "Max Zoom Distance", 
    Range = {128, 2000}, 
    Increment = 10, 
    Suffix = " Studs", 
    CurrentValue = 500, 
    Callback = function(v) maxZoomValue = v end
})

VisualTab:CreateSection("ESP & Lighting")
VisualTab:CreateToggle({Name = "Player ESP", CurrentValue = false, Callback = function(v)
    _G.ESPEnabled = v
    if v then
        for _, p in ipairs(Players:GetPlayers()) do ApplyESP(p) end
        if not espAddedConnection or not espAddedConnection.Connected then
            espAddedConnection = Players.PlayerAdded:Connect(ApplyESP)
        end
    else
        if espAddedConnection then espAddedConnection:Disconnect(); espAddedConnection = nil end
        DisconnectPlayerESP()
        DestroyPlayerESP()
    end
end})
VisualTab:CreateColorPicker({Name = "Player ESP Color", Color = Color3.fromRGB(0,255,0), Callback = function(c) _G.PlayerESPColor = c end})
VisualTab:CreateToggle({Name = "Generator ESP", CurrentValue = false, Callback = function(v) _G.GenESPEnabled = v end})
VisualTab:CreateColorPicker({Name = "Generator ESP Color", Color = Color3.fromRGB(0,191,255), Callback = function(c) _G.GenESPColor = c end})
VisualTab:CreateToggle({Name = "Full Bright", CurrentValue = false, Callback = function(v) _G.FullBright = v end})
VisualTab:CreateToggle({Name = "No Fog", CurrentValue = false, Callback = function(v) _G.NoFog = v end})
VisualTab:CreateToggle({Name = "Enable Notifications", CurrentValue = true, Callback = function(v) _G.NotificationsEnabled = v end})

ScriptTab:CreateSection("Fayint Exploits")
ScriptTab:CreateButton({
    Name = "Custom Jump (Fayint)", 
    Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FayintXhub/FayintExploit/refs/heads/main/Costum-Jump"))() end
})
ScriptTab:CreateButton({Name = "Copy Avatar", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FayintXhub/FayintExploit/refs/heads/main/Copy-Avatar"))() end})
ScriptTab:CreateButton({Name = "FE Emotes (NV)", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FayintXhub/FayintExploit/refs/heads/main/FE-Emotes"))() end})
ScriptTab:CreateButton({Name = "Global Music", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FayintXhub/FayintExploit/refs/heads/main/Global-Music"))() end})

ScriptTab:CreateSection("Others")
ScriptTab:CreateButton({Name = "Spectate Feature (Server)", Callback = function() SpectateFeature() end})
ScriptTab:CreateButton({Name = "Give Click TP Tool", Callback = function() 
    local tool = Instance.new("Tool"); tool.Name = "Pall Click TP_" .. math.random(1,1000); tool.RequiresHandle = false
    tool.Activated:Connect(function() if LP.Character then LP.Character.HumanoidRootPart.CFrame = CFrame.new(Mouse.Hit.p + Vector3.new(0,3,0)) end end)
    tool.Parent = LP.Backpack
end})

-- [[ SISTEM WAYPOINT BARU ]] --
WaypointTab:CreateSection("Manajemen Lokasi")
WaypointTab:CreateInput({
    Name = "Nama Waypoint",
    PlaceholderText = "Contoh: Base / Farm / Tower...",
    RemoveTextAfterFocusLost = false,
    Callback = function(t) wpNameInput = t end
})

WaypointTab:CreateButton({
    Name = "💾 Simpan Posisi Sekarang",
    Callback = function()
        if not (LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")) then
            return Rayfield:Notify({Title = "Error", Content = "Character belum load!", Duration = 3})
        end
        local name = (wpNameInput ~= "" and wpNameInput) or ("Pos " .. os.date("%X"))
        for _, wp in ipairs(Waypoints) do
            if wp.Name == name then
                return Rayfield:Notify({Title = "Error", Content = "Nama waypoint sudah ada!", Duration = 3})
            end
        end
        local pos = LP.Character.HumanoidRootPart.CFrame
        local posTable = {pos:GetComponents()}
        table.insert(Waypoints, {Name = name, CFrameData = posTable})
        WaypointTab:CreateButton({
            Name = "📍 Teleport ke: " .. name,
            Callback = function()
                if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                    LP.Character.HumanoidRootPart.CFrame = CFrame.new(unpack(posTable))
                    CustomNotify("Teleport Berhasil", "→ " .. name, 2)
                end
            end
        })
        SaveWaypoints()
        CustomNotify("Sistem Waypoint", "✅ '" .. name .. "' berhasil disimpan!", 3)
        wpNameInput = "" 
    end
})

WaypointTab:CreateSection("Daftar Teleport")
for _, wp in ipairs(Waypoints) do
    WaypointTab:CreateButton({
        Name = "📍 Teleport ke: " .. wp.Name,
        Callback = function()
            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                LP.Character.HumanoidRootPart.CFrame = CFrame.new(unpack(wp.CFrameData))
                CustomNotify("Teleport Berhasil", "→ " .. wp.Name, 2)
            end
        end
    })
end

WaypointTab:CreateButton({Name = "🗑️ Hapus Semua Waypoint", Callback = function()
    Waypoints = {}
    if isfile(SaveFile) then delfile(SaveFile) end
    CustomNotify("Clear All", "Semua waypoint dihapus! Silakan Restart Script.", 5)
end})

WaypointTab:CreateButton({Name = "🔄 Refresh UI", Callback = function()
    CustomNotify("Info", "Jalankan ulang script untuk melihat daftar terbaru.", 4)
end})

-- [[ SETTINGS TAB ]] --
SettingTab:CreateSection("Protection")
SettingTab:CreateButton({
    Name = "SAFE MODE (Emergency Stop)",
    Callback = function()
        _G.FlyEnabled = false
        disableFly()
        _G.InfJump = false
        _G.NoClip = false
        speedOn = false
        fpsBoosterActive = false
        if LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid.WalkSpeed = 16 end
        removeSelendang()
        _G.ESPEnabled = false
        DestroyPlayerESP()
        _G.GenESPEnabled = false
        _G.FullBright = false
        _G.NoFog = false
        _G.SemiGodMode = false
        _G.FullGodMode = false
        _G.HEnabled = false
        _G.HSize = 2
        CustomNotify("SAFE MODE", "Semua fitur berbahaya telah dimatikan!", 5)
    end
})

SettingTab:CreateKeybind({
   Name = "UI Toggle Keybind",
   CurrentKeybind = "RightControl",
   HoldToInteract = false,
   Flag = "ToggleKeybind",
   Callback = function(Keybind) Rayfield:ToggleUI() end,
})

SettingTab:CreateButton({
    Name = "Unload Script",
    Callback = function()
        scriptUnloaded = true
        _G.SemiGodMode = false
        _G.FlyEnabled = false
        _G.NoClip = false
        _G.InfJump = false
        _G.ESPEnabled = false
        _G.GenESPEnabled = false
        speedOn = false
        cameraSettingsActive = false
        fpsBoosterActive = false
        if espAddedConnection then espAddedConnection:Disconnect(); espAddedConnection = nil end
        DisconnectPlayerESP()
        DisconnectAll()
        pcall(disableFly)
        pcall(removeSelendang)
        pcall(DestroyPlayerESP)
        if gui then gui:Destroy() end
        Rayfield:Destroy()
    end
})

-- [[ SERVICES & LOOPS ]] --
TrackConnection(UIS.InputBegan:Connect(function(input, gpe)
    if gpe or not _G.FlyEnabled then return end
    if input.KeyCode == Enum.KeyCode.W then pressed.Up = true end
    if input.KeyCode == Enum.KeyCode.S then pressed.Down = true end
    if input.KeyCode == Enum.KeyCode.A then pressed.Left = true end
    if input.KeyCode == Enum.KeyCode.D then pressed.Right = true end
end))
TrackConnection(UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then pressed.Up = false end
    if input.KeyCode == Enum.KeyCode.S then pressed.Down = false end
    if input.KeyCode == Enum.KeyCode.A then pressed.Left = false end
    if input.KeyCode == Enum.KeyCode.D then pressed.Right = false end
end))

TrackConnection(Workspace.DescendantAdded:Connect(function(obj)
	if fpsBoosterActive then task.delay(0.05, function() if not scriptUnloaded then Optimize(obj) end end) end
end))

TrackConnection(RunService.Heartbeat:Connect(function(dt)
    if fpsBoosterActive then Lighting.GlobalShadows = false; CleanEffects() end
    pcall(function()
        local char = LP.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local hrp = char.HumanoidRootPart
        local hum = char:FindFirstChildOfClass("Humanoid")

        if _G.FlyEnabled then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            local cam = workspace.CurrentCamera
            local lookVec = cam.CFrame.LookVector
            local rightVec = cam.CFrame.RightVector
            local dir = Vector3.zero
            if pressed.Up then dir += lookVec end
            if pressed.Down then dir -= lookVec end
            if pressed.Left then dir -= rightVec end
            if pressed.Right then dir += rightVec end
            if dir.Magnitude > 0 then
                moving = true
                frozenPos = hrp.Position + dir.Unit * _G.FlySpeed * dt * 60
                hrp.CFrame = CFrame.new(frozenPos, frozenPos + lookVec)
            else
                moving = false
                if frozenPos and savedOrientation then hrp.CFrame = CFrame.new(frozenPos) * savedOrientation end
            end
            if moving then
                if animTracks.Idle and animTracks.Idle.IsPlaying then animTracks.Idle:Stop() end
                if animTracks.Fly and not animTracks.Fly.IsPlaying then animTracks.Fly:Play() end
            else
                if animTracks.Fly and animTracks.Fly.IsPlaying then animTracks.Fly:Stop() end
                if animTracks.Idle and not animTracks.Idle.IsPlaying then animTracks.Idle:Play() end
            end
        end

        if hum then
            if _G.NoClip then for _, v in pairs(char:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
            if _G.FullGodMode then hum.MaxHealth = math.huge; hum.Health = math.huge; hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end
        end
    end)
end))

task.spawn(function()
    while not scriptUnloaded and task.wait(0.5) do
        if not fpsBoosterActive then
            if _G.FullBright then Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false 
            elseif Lighting.Brightness ~= OriginalBrightness then Lighting.Brightness = OriginalBrightness; Lighting.ClockTime = OriginalClockTime; Lighting.GlobalShadows = OriginalGlobalShadows end
            if _G.NoFog then Lighting.FogEnd = 100000; Lighting.FogStart = 0; if Atmosphere then Atmosphere.Density = 0; Atmosphere.Offset = 0 end
            elseif Lighting.FogEnd ~= OriginalFogEnd then Lighting.FogEnd = OriginalFogEnd; Lighting.FogStart = OriginalFogStart; if Atmosphere then Atmosphere.Density = OriginalDensity; Atmosphere.Offset = OriginalOffset end end
        end

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = p.Character.HumanoidRootPart
                if _G.HEnabled then hrp.Size = Vector3.new(_G.HSize, _G.HSize, _G.HSize); hrp.Transparency = 0.7; hrp.CanCollide = false 
                else hrp.Size = Vector3.new(2,2,1); hrp.Transparency = 1; hrp.CanCollide = true end
            end
        end

        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name == "Generator" then
                local done = obj:FindFirstChild("IsCompleted") and obj.IsCompleted.Value
                if not _G.GenESPEnabled or done then
                    if obj:FindFirstChildOfClass("BillboardGui") then obj:FindFirstChildOfClass("BillboardGui"):Destroy() end
                    if obj:FindFirstChildOfClass("Highlight") then obj:FindFirstChildOfClass("Highlight"):Destroy() end
                elseif not obj:FindFirstChildOfClass("BillboardGui") then
                    local bg = Instance.new("BillboardGui", obj); bg.Name = "GenESP_GUI"; bg.Size = UDim2.new(0,30,0,15); bg.AlwaysOnTop = true; bg.StudsOffset = Vector3.new(0,2,0)
                    local tl = Instance.new("TextLabel", bg); tl.Size = UDim2.new(1,0,1,0); tl.BackgroundTransparency = 1; tl.Text = "GEN"; tl.TextColor3 = _G.GenESPColor; tl.TextSize = 8; tl.Font = Enum.Font.SourceSansBold; tl.TextStrokeTransparency = 0.5
                    local h = Instance.new("Highlight", obj); h.Name = "GenESP_Highlight"; h.FillColor = _G.GenESPColor; h.FillTransparency = 0.6; h.OutlineTransparency = 0.2; h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                end
            end
        end
    end
end)

TrackConnection(UIS.JumpRequest:Connect(function()
    if _G.InfJump and LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

CustomNotify("Pall Hub V4", "Refactor aktif. FPS Booster sekarang tidak menghapus objek map.", 6)
