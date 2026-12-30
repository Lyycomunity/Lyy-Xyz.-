--====================================================
-- LYY HUB V10.9 | ESP PLAYER + ESP PRO
-- BY LOTUSSPORT5 | @feel_bad89
-- LocalScript: StarterPlayer > StarterPlayerScripts
-- FOR YOUR OWN ROBLOX STUDIO EXPERIENCE
--====================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- CONFIG
local LYY_KEY = "UNLOCK"
local BYPASS_KEY = "UNLOCK BYPASSLYY"
local ADMIN_KEY = "@#$_&-+() /"
local ADMIN_USER = "lotussport5"

local C = {
    bg = Color3.fromRGB(12,10,8),
    panel = Color3.fromRGB(25,19,13),
    panel2 = Color3.fromRGB(42,29,17),
    orange = Color3.fromRGB(255,125,0),
    orangeLight = Color3.fromRGB(255,165,55),
    white = Color3.fromRGB(190,178,160),
    muted = Color3.fromRGB(135,120,105),
    green = Color3.fromRGB(50,220,100),
    red = Color3.fromRGB(240,55,55),
}

local soundEnabled = true
local savedPositions = {}
local character, humanoid, root, controls
local currentPage = "HOME"
local minimized = false
local bypassUnlocked = false
local adminUnlocked = false
local language = "ID"

local speedEnabled, infiniteJump = false, false
local speedMultiplier, baseSpeed = 1, 16
local flying, flySpeed = false, 50
local flyConnection, flyVelocity, flyAttachment, flyOrientation
local noclipEnabled, noclipParts = false, {}
local floatEnabled, floatPlatform, floatConnection = false, nil, nil
local rainbowEnabled=false
local originalCharacterColors={}
local rainbowClock=0
local antiSlapEnabled=false
local antiSlapLastPosition=nil
local espPalette={C.green,C.red,Color3.fromRGB(55,135,255)}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 9)}, obj)
end

local function outline(obj, color, thickness)
    return make("UIStroke", {
        Color = color or C.orange,
        Thickness = thickness or 1,
        Transparency = 0.3
    }, obj)
end

local function tween(obj, duration, props)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

local function label(parent, value, size, pos, color, font)
    return make("TextLabel", {
        Size = size,
        Position = pos,
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = color or C.white,
        Font = font or Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

local function button(parent, value, size, pos, color)
    local b = make("TextButton", {
        Size = size,
        Position = pos,
        BackgroundColor3 = color or C.panel2,
        BorderSizePixel = 0,
        Text = value,
        TextColor3 = C.white,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = true
    }, parent)
    corner(b, 8)
    return b
end

local function card(parent, height)
    local f = make("Frame", {
        Size = UDim2.new(1,-4,0,height),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0
    }, parent)
    corner(f, 9)
    return f
end

local old = playerGui:FindFirstChild("LYY_HUB_V107")
if old then old:Destroy() end

local gui = make("ScreenGui", {
    Name = "LYY_HUB_V107",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100
}, playerGui)

local uiScale = make("UIScale", {Scale = 1}, gui)

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local scale = math.min(2, (viewport.X-20)/335, (viewport.Y-20)/455)
    uiScale.Scale = math.max(scale, 0.55)
end

updateScale()
local cameraConnection
local function connectCamera()
    if cameraConnection then cameraConnection:Disconnect() end
    local camera = workspace.CurrentCamera
    if camera then
        cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    end
    updateScale()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(connectCamera)
connectCamera()

local function playSound(id, volume, speed)
    if not soundEnabled then return end
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://"..tostring(id)
    s.Volume = volume or 0.3
    s.PlaybackSpeed = speed or 1
    s.Parent = SoundService
    local ok = pcall(function() s:Play() end)
    if not ok then s:Destroy() return end
    s.Ended:Connect(function() s:Destroy() end)
    task.delay(5, function() if s.Parent then s:Destroy() end end)
end

local function clickSound() playSound(6895079853,0.25,1) end
local function victorySound() playSound(6026984224,0.5,1) end

local notificationHolder = make("Frame", {
    Name = "AchievementNotifications",
    Size = UDim2.fromOffset(270,300),
    Position = UDim2.new(1,-280,1,-15),
    AnchorPoint = Vector2.new(0,1),
    BackgroundTransparency = 1
}, gui)

make("UIListLayout", {
    Padding = UDim.new(0,7),
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom
}, notificationHolder)

local notificationOrder = 0
local function notify(head, message, success)
    notificationOrder += 1
    local n = make("Frame", {
        Size = UDim2.fromOffset(250,62),
        BackgroundColor3 = Color3.fromRGB(35,24,13),
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        LayoutOrder = notificationOrder
    }, notificationHolder)
    corner(n,9)
    outline(n, success == false and C.red or C.orange,1)
    local icon = label(n, success == false and "✕" or "🏆",
        UDim2.fromOffset(32,42),UDim2.fromOffset(8,10),
        success == false and C.red or C.orangeLight,Enum.Font.GothamBlack)
    icon.TextSize = 19
    icon.TextXAlignment = Enum.TextXAlignment.Center
    local title = label(n,head,UDim2.new(1,-50,0,23),UDim2.fromOffset(44,7),
        success == false and C.red or C.orangeLight,Enum.Font.GothamBlack)
    title.TextSize = 10
    local detail = label(n,message,UDim2.new(1,-50,0,24),UDim2.fromOffset(44,30),C.white)
    detail.TextSize = 9
    detail.TextWrapped = true
    n.Position = UDim2.fromOffset(270,0)
    n.BackgroundTransparency = 1
    tween(n,0.25,{Position=UDim2.fromOffset(0,0),BackgroundTransparency=0.5})
    task.delay(2.8,function()
        if n.Parent then
            tween(n,0.2,{Position=UDim2.fromOffset(270,0),BackgroundTransparency=1})
            task.wait(0.22)
            if n.Parent then n:Destroy() end
        end
    end)
end

local function bindCharacter(c)
    character = c
    humanoid = c:WaitForChild("Humanoid")
    root = c:WaitForChild("HumanoidRootPart")
    baseSpeed = humanoid.WalkSpeed
    local ok,module = pcall(function()
        return require(player.PlayerScripts:WaitForChild("PlayerModule"))
    end)
    if ok and module then controls = module:GetControls() end
end
bindCharacter(player.Character or player.CharacterAdded:Wait())

-- INTRO
local intro = make("Frame", {
    Size = UDim2.fromScale(1,1),
    BackgroundColor3 = Color3.new(0,0,0),
    BorderSizePixel = 0,
    ZIndex = 500
},gui)

local introText = make("TextLabel", {
    Size = UDim2.new(0.9,0,0,60),
    Position = UDim2.fromScale(0.5,0.5),
    AnchorPoint = Vector2.new(0.5,0.5),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = C.white,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    TextWrapped = true,
    ZIndex = 501
},intro)

local function typeLine(value)
    introText.Text = ""
    for i = 1,#value do
        introText.Text = string.sub(value,1,i)
        playSound(12221967,0.25,1)
        task.wait(0.055)
    end
    task.wait(0.7)
end

-- LOADING
local loadingFrame = make("Frame", {
    Size = UDim2.fromOffset(265,210),
    Position = UDim2.new(0.5,-132,0.5,-105),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 300
},gui)
corner(loadingFrame,14)
outline(loadingFrame,C.orange,1)

local loadingTitle = label(loadingFrame,"Lyy loaded wait....",
    UDim2.new(1,0,0,28),UDim2.fromOffset(0,35),C.white,Enum.Font.GothamBlack)
loadingTitle.TextXAlignment = Enum.TextXAlignment.Center
loadingTitle.ZIndex = 301

local spinner = make("Frame", {
    Size = UDim2.fromOffset(54,54),
    Position = UDim2.new(0.5,-27,0,88),
    BackgroundTransparency = 1,
    ZIndex = 301
},loadingFrame)

local spinnerDots = {}
for i=1,8 do
    local angle = math.rad((i-1)*45)
    local dot = make("Frame", {
        Size = UDim2.fromOffset(8,8),
        Position = UDim2.new(0.5+math.cos(angle)*0.38,-4,0.5+math.sin(angle)*0.38,-4),
        BackgroundColor3 = C.orange,
        BackgroundTransparency = (i-1)*0.1,
        BorderSizePixel = 0,
        ZIndex = 302
    },spinner)
    corner(dot,10)
    table.insert(spinnerDots,dot)
end

local function showLoading(seconds)
    loadingFrame.Visible = true
    local started = os.clock()
    while os.clock()-started < (seconds or 2) do
        for i,dot in ipairs(spinnerDots) do
            dot.BackgroundTransparency = ((i-1+math.floor(os.clock()*8))%8)*0.1
        end
        task.wait(0.06)
    end
    loadingFrame.Visible = false
end

local function confetti()
    local symbols = {"✦","✧","◆","★","●"}
    for i=1,65 do
        local p = make("TextLabel", {
            Size = UDim2.fromOffset(16,16),
            Position = UDim2.new(math.random(),0,-0.05,0),
            BackgroundTransparency = 1,
            Text = symbols[math.random(1,#symbols)],
            TextColor3 = Color3.fromHSV(math.random(),0.8,1),
            Font = Enum.Font.GothamBlack,
            TextSize = math.random(12,21),
            ZIndex = 250
        },gui)
        tween(p,1.8,{Position=UDim2.new(math.random(),0,1.1,0),Rotation=math.random(-240,240)})
        task.delay(1.9,function() if p.Parent then p:Destroy() end end)
    end
end

local function celebration()
    victorySound()
    confetti()
end

local function keyFailed(frame,statusLabel)
    if statusLabel then
        statusLabel.Text = "KEY INVALID 🔴"
        statusLabel.TextColor3 = C.red
    end
    local original = frame.Position
    task.spawn(function()
        for i=1,4 do
            tween(frame,0.045,{Position=original+UDim2.fromOffset(7,0)})
            task.wait(0.05)
            tween(frame,0.045,{Position=original-UDim2.fromOffset(7,0)})
            task.wait(0.05)
        end
        tween(frame,0.08,{Position=original})
    end)
    notify("KEY INVALID 🔴","The key is incorrect",false)
end

-- LOGO
local logoLabels = {}
local function makeLogo(parent,size,pos)
    local holder = make("Frame",{
        Size=size,Position=pos,BackgroundColor3=Color3.fromRGB(3,3,6),BorderSizePixel=0
    },parent)
    corner(holder,10)
    outline(holder,C.orange,1)
    local logo = label(holder,"Lyy",UDim2.fromScale(1,1),UDim2.fromScale(0,0),C.orange,Enum.Font.GothamBlack)
    logo.TextSize = math.max(15,math.floor(size.Y.Offset*0.48))
    logo.TextXAlignment = Enum.TextXAlignment.Center
    table.insert(logoLabels,logo)
    return holder
end

-- ACCESS WINDOW
local access = make("Frame",{
    Size=UDim2.fromOffset(265,210),
    Position=UDim2.new(0.5,-132,0.5,-105),
    BackgroundColor3=C.panel,
    BorderSizePixel=0,
    Visible=false
},gui)
corner(access,14)
outline(access,C.orange,1)
makeLogo(access,UDim2.fromOffset(75,65),UDim2.new(0.5,-37,0,9))

local accessTitle = label(access,"LYY",UDim2.new(1,0,0,22),UDim2.fromOffset(0,78),C.orange,Enum.Font.GothamBlack)
accessTitle.TextXAlignment=Enum.TextXAlignment.Center
local accessSub = label(access,"ENTER YOUR ACCESS KEY",UDim2.new(1,0,0,18),UDim2.fromOffset(0,101),C.muted,Enum.Font.GothamBold)
accessSub.TextXAlignment=Enum.TextXAlignment.Center

local accessBox = make("TextBox",{
    Size=UDim2.new(1,-24,0,31),Position=UDim2.fromOffset(12,125),
    BackgroundColor3=C.bg,Text="",PlaceholderText="LYY access key...",
    TextColor3=C.white,PlaceholderColor3=C.muted,Font=Enum.Font.Gotham,
    TextSize=10,ClearTextOnFocus=false
},access)
corner(accessBox,7)
local accessButton = button(access,"UNLOCK",UDim2.new(1,-24,0,30),UDim2.fromOffset(12,166),C.orange)

-- MAIN WINDOW
local main = make("Frame",{
    Size=UDim2.fromOffset(335,455),
    Position=UDim2.new(0.5,-167,0.5,-227),
    BackgroundColor3=C.bg,
    BorderSizePixel=0,
    Visible=false,
    ClipsDescendants=true
},gui)
corner(main,15)
outline(main,C.orange,1)

local header = make("Frame",{Size=UDim2.new(1,0,0,53),BackgroundColor3=C.panel,BorderSizePixel=0},main)
corner(header,14)
makeLogo(header,UDim2.fromOffset(42,39),UDim2.fromOffset(7,6))
label(header,"LYY",UDim2.new(1,-100,0,22),UDim2.fromOffset(56,5),C.white,Enum.Font.GothamBlack)
label(header,"@feel_bad89",UDim2.new(1,-100,0,15),UDim2.fromOffset(56,28),C.orange,Enum.Font.GothamBold)

local pinButton = button(header,"📌",UDim2.fromOffset(30,29),UDim2.new(1,-74,0,11),C.orange)
local minimizeButton = button(header,"—",UDim2.fromOffset(30,29),UDim2.new(1,-38,0,11),C.orange)

local sidebar = make("Frame",{
    Size=UDim2.new(0,88,1,-68),Position=UDim2.fromOffset(7,59),
    BackgroundColor3=C.panel,BorderSizePixel=0
},main)
corner(sidebar,10)
label(sidebar,"MENU",UDim2.new(1,-12,0,20),UDim2.fromOffset(8,5),C.muted,Enum.Font.GothamBold)

local content = make("Frame",{
    Size=UDim2.new(1,-108,1,-68),Position=UDim2.fromOffset(101,59),
    BackgroundTransparency=1
},main)

local footer = label(main,"BY LOTUSSPORT5",UDim2.new(1,-12,0,15),UDim2.new(0,6,1,-18),C.orange,Enum.Font.GothamBold)
footer.TextXAlignment=Enum.TextXAlignment.Center

-- Functional minimize/restore control. Keeps the original expanded layout intact.
local expandedSize=UDim2.fromOffset(335,455)
local expandedPosition=main.Position
local function setMinimized(state)
    minimized=state
    if minimized then
        expandedPosition=main.Position
        sidebar.Visible=false
        content.Visible=false
        footer.Visible=false
        minimizeButton.Text="□"
        tween(main,0.18,{Size=UDim2.fromOffset(190,53)})
    else
        sidebar.Visible=true
        content.Visible=true
        footer.Visible=true
        minimizeButton.Text="—"
        tween(main,0.18,{Size=expandedSize})
        main.Position=expandedPosition
    end
end
minimizeButton.MouseButton1Click:Connect(function()
    clickSound()
    setMinimized(not minimized)
end)

-- PAGE SYSTEM
local pageNames={"HOME","EXECUTE","BYPASS","ADMIN","UPDATES"}
local pageIcons={"⌂","⚡","◇","⚙","📢"}
local pages,navButtons={},{}
for _,name in ipairs(pageNames) do
    local p=make("ScrollingFrame",{
        Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,
        BorderSizePixel=0,
        ScrollBarThickness=3,
        ScrollBarImageColor3=C.orange,
        CanvasSize=UDim2.new(),
        Visible=false,
        Active=true,
        ScrollingEnabled=true,
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        Active=true,
        ScrollingDirection=Enum.ScrollingDirection.Y,
        ElasticBehavior=Enum.ElasticBehavior.WhenScrollable
    },content)
    make("UIPadding",{
        PaddingTop=UDim.new(0,3),PaddingLeft=UDim.new(0,3),
        PaddingRight=UDim.new(0,5),PaddingBottom=UDim.new(0,8)
    },p)
    local layout=make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},p)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        p.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+12)
    end)
    pages[name]=p
end

local function pageTitle(parent,value)
    local t=label(parent,value,UDim2.new(1,-4,0,23),UDim2.fromOffset(2,0),C.orange,Enum.Font.GothamBlack)
    t.LayoutOrder=1
    return t
end

local function sectionButton(parent,value,callback)
    local b=button(parent,value,UDim2.new(1,-4,0,34),UDim2.new(),C.panel2)
    b.LayoutOrder=100
    outline(b,C.orange,1)
    b.MouseButton1Click:Connect(function() clickSound(); callback() end)
    return b
end

local function toggle(parent,value,callback)
    local row=card(parent,36)
    row.LayoutOrder=100
    local rowStroke=outline(row,C.red,1)
    label(row,value,UDim2.new(1,-70,1,0),UDim2.fromOffset(9,0),C.white,Enum.Font.GothamSemibold)
    local state=false
    local b=button(row,"OFF",UDim2.fromOffset(47,23),UDim2.new(1,-55,0.5,-11),C.panel2)
    local buttonStroke=outline(b,C.red,1)
    b.MouseButton1Click:Connect(function()
        local requested=not state
        local ok,result=pcall(function() return callback(requested) end)
        if not ok or result==false then
            notify("FEATURE FAILED",tostring(result or "Could not change feature"),false)
            return
        end
        state=requested
        b.Text=state and "ON" or "OFF"
        local color=state and C.green or C.red
        rowStroke.Color=color
        buttonStroke.Color=color
        tween(b,0.15,{BackgroundColor3=state and C.orange or C.panel2})
        notify(state and "FEATURE ENABLED" or "FEATURE DISABLED",value,true)
        clickSound()
    end)
    return row
end

local function showPage(name)
    currentPage=name
    for n,p in pairs(pages) do p.Visible=(n==name) end
    for n,b in pairs(navButtons) do
        tween(b,0.12,{BackgroundColor3=n==name and C.orange or C.panel2})
    end
end

for i,name in ipairs(pageNames) do
    local b=button(sidebar,pageIcons[i].."  "..name,
        UDim2.new(1,-10,0,34),UDim2.fromOffset(5,29+(i-1)*39),C.panel2)
    b.TextSize=8
    outline(b,C.orange,1)
    navButtons[name]=b
    b.MouseButton1Click:Connect(function() clickSound(); showPage(name) end)
end
showPage("HOME")

-- HOME DASHBOARD
local homeTitle=pageTitle(pages.HOME,"HOME DASHBOARD")
local profile=card(pages.HOME,85)
profile.LayoutOrder=2
outline(profile,C.orange,1)

local avatar=make("ImageLabel",{
    Size=UDim2.fromOffset(62,62),Position=UDim2.fromOffset(9,10),
    BackgroundColor3=C.panel2,BorderSizePixel=0
},profile)
corner(avatar,100)
outline(avatar,C.orange,1)

task.spawn(function()
    local ok,img=pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)
    end)
    if ok then avatar.Image=img end
end)

label(profile,player.DisplayName,UDim2.new(1,-82,0,22),UDim2.fromOffset(80,12),C.white,Enum.Font.GothamBold)
label(profile,"@"..player.Name,UDim2.new(1,-82,0,18),UDim2.fromOffset(80,35),C.orange,Enum.Font.GothamSemibold)
label(profile,"ROBLOX PLAYER",UDim2.new(1,-82,0,15),UDim2.fromOffset(80,57),C.muted,Enum.Font.GothamBold)

-- COMPACT HOME ACTIONS: server hop left, language right.
local homeActions=card(pages.HOME,42)
homeActions.LayoutOrder=3
outline(homeActions,C.orange,1)
local serverHopButton=button(homeActions,"↻  SERVER HOP",UDim2.new(0.62,-12,0,26),UDim2.new(0,7,0.5,-13),C.panel2)
serverHopButton.TextSize=9
local languageButton=button(homeActions,"ID / EN",UDim2.new(0.38,-10,0,26),UDim2.new(0.62,2,0.5,-13),C.orange)
languageButton.TextSize=9
local function setLanguage(lang)
    language=lang
    languageButton.Text=lang
    homeTitle.Text=lang=="ID" and "DASHBOARD UTAMA" or "HOME DASHBOARD"
    footer.Text=lang=="ID" and "OLEH LOTUSSPORT5" or "BY LOTUSSPORT5"
    notify(lang=="ID" and "BAHASA DIUBAH" or "LANGUAGE CHANGED",
        lang=="ID" and "Bahasa Indonesia" or "English",true)
end
languageButton.MouseButton1Click:Connect(function()
    clickSound()
    setLanguage(language=="ID" and "EN" or "ID")
end)
serverHopButton.MouseButton1Click:Connect(function()
    clickSound()
    notify("SERVER HOP","Returning to this experience",true)
    task.wait(0.3)
    TeleportService:Teleport(game.PlaceId,player)
end)

local statRow=make("Frame",{Size=UDim2.new(1,-4,0,77),BackgroundTransparency=1},pages.HOME)
statRow.LayoutOrder=4

local function makeStat(x,emoji,name)
    local f=make("Frame",{
        Size=UDim2.new(1/3,-4,1,0),Position=UDim2.new(x,0,0,0),
        BackgroundColor3=C.panel,BorderSizePixel=0
    },statRow)
    corner(f,9)
    outline(f,C.orange,1)
    local icon=label(f,emoji,UDim2.new(1,0,0,25),UDim2.fromOffset(0,3),C.orange,Enum.Font.GothamBold)
    icon.TextXAlignment=Enum.TextXAlignment.Center
    icon.TextSize=17
    local value=label(f,"--",UDim2.new(1,-4,0,20),UDim2.fromOffset(2,29),C.white,Enum.Font.GothamBold)
    value.TextXAlignment=Enum.TextXAlignment.Center
    value.TextSize=11
    local caption=label(f,name,UDim2.new(1,-4,0,15),UDim2.fromOffset(2,55),C.muted,Enum.Font.GothamBold)
    caption.TextXAlignment=Enum.TextXAlignment.Center
    caption.TextSize=8
    return value
end

local pingValue=makeStat(0,"📶","PING")
local fpsValue=makeStat(1/3,"🎮","FPS")
local timeValue=makeStat(2/3,"⏱️","PLAY TIME")
local sessionStart= os.clock()
local frameCount,fps,fpsClock=0,0,os.clock()

RunService.RenderStepped:Connect(function()
    frameCount+=1
    if os.clock()-fpsClock>=1 then
        fps=frameCount
        frameCount=0
        fpsClock=os.clock()
    end
end)

task.spawn(function()
    while gui.Parent do
        local ping="--"
        pcall(function()
            ping=tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()))
        end)
        local elapsed=math.floor(os.clock()-sessionStart)
        pingValue.Text=ping.." ms"
        fpsValue.Text=tostring(fps)
        timeValue.Text=string.format("%02d:%02d",math.floor(elapsed/60),elapsed%60)
        task.wait(1)
    end
end)

local playerCard=card(pages.HOME,40)
playerCard.LayoutOrder=5
outline(playerCard,C.orange,1)
local playerCount=label(playerCard,"♟ PLAYERS: "..#Players:GetPlayers(),
    UDim2.new(1,-12,1,0),UDim2.fromOffset(9,0),C.orange,Enum.Font.GothamBold)
local function updatePlayerCount()
    playerCount.Text="♟ PLAYERS: "..#Players:GetPlayers()
end
Players.PlayerAdded:Connect(updatePlayerCount)
Players.PlayerRemoving:Connect(function() task.defer(updatePlayerCount) end)

local soundCard=card(pages.HOME,42)
soundCard.LayoutOrder=6
outline(soundCard,C.orange,1)
label(soundCard,"♫  UI SOUND",UDim2.new(1,-70,1,0),UDim2.fromOffset(9,0),C.white,Enum.Font.GothamBold)
local soundButton=button(soundCard,"ON",UDim2.fromOffset(47,23),UDim2.new(1,-55,0.5,-11),C.orange)
outline(soundButton,C.orange,1)
soundButton.MouseButton1Click:Connect(function()
    soundEnabled=not soundEnabled
    soundButton.Text=soundEnabled and "ON" or "OFF"
    soundButton.BackgroundColor3=soundEnabled and C.orange or C.panel2
    if soundEnabled then clickSound() end
end)

local announcement=card(pages.HOME,58)
announcement.LayoutOrder=7
outline(announcement,C.orange,1)
label(announcement,"📢 NEW ANNOUNCEMENT",UDim2.new(1,-12,0,20),UDim2.fromOffset(9,3),C.orange,Enum.Font.GothamBold)
label(announcement,"Welcome to LYY HUB V10.0!",UDim2.new(1,-12,0,22),UDim2.fromOffset(9,26),C.white)

-- HOME BUTTON OUTLINES: preserve the original V10.1 layout.
for _,obj in ipairs(pages.HOME:GetDescendants()) do
    if obj:IsA("TextButton") and not obj:FindFirstChildOfClass("UIStroke") then
        outline(obj,C.orange,1)
    end
end

-- EXECUTE / MOVEMENT
pageTitle(pages.EXECUTE,"EXECUTE")
toggle(pages.EXECUTE,"⚡ Speed Boost",function(on)
    speedEnabled=on
    if humanoid then humanoid.WalkSpeed=on and baseSpeed*speedMultiplier or baseSpeed end
    return true
end)

local speedCard=card(pages.EXECUTE,58)
speedCard.LayoutOrder=101
outline(speedCard,C.orange,1)
local speedLabel=label(speedCard,"SPEED: 1x",UDim2.new(1,-12,0,18),UDim2.fromOffset(9,2),C.orange,Enum.Font.GothamBold)
local track=make("Frame",{
    Size=UDim2.new(1,-20,0,8),Position=UDim2.fromOffset(10,37),
    BackgroundColor3=C.panel2,BorderSizePixel=0
},speedCard)
corner(track,5)
local fill=make("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=C.orange,BorderSizePixel=0},track)
corner(fill,5)
local speedDragging=false
local function updateSpeed(x)
    local pct=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
    speedMultiplier=math.clamp(math.floor(1+pct*49+0.5),1,50)
    pct=(speedMultiplier-1)/49
    fill.Size=UDim2.new(pct,0,1,0)
    speedLabel.Text="SPEED: "..speedMultiplier.."x"
    if speedEnabled and humanoid then humanoid.WalkSpeed=baseSpeed*speedMultiplier end
end
track.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        speedDragging=true
        updateSpeed(i.Position.X)
    end
end)
UIS.InputChanged:Connect(function(i)
    if speedDragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        updateSpeed(i.Position.X)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then speedDragging=false end
end)

toggle(pages.EXECUTE,"⬆ Infinite Jump",function(on)
    infiniteJump=on
    return true
end)
UIS.JumpRequest:Connect(function()
    if infiniteJump and humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-- FLY
local function stopFly()
    flying=false
    if flyConnection then flyConnection:Disconnect(); flyConnection=nil end
    if flyVelocity then flyVelocity:Destroy(); flyVelocity=nil end
    if flyOrientation then flyOrientation:Destroy(); flyOrientation=nil end
    if flyAttachment then flyAttachment:Destroy(); flyAttachment=nil end
    if humanoid then
        humanoid.AutoRotate=true
        humanoid.PlatformStand=false
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

local function startFly()
    if not root or not humanoid then return false end
    stopFly()
    flying=true
    humanoid.AutoRotate=false
    humanoid.PlatformStand=true
    flyAttachment=Instance.new("Attachment")
    flyAttachment.Name="LYY_FlyAttachment"
    flyAttachment.Parent=root
    flyVelocity=Instance.new("LinearVelocity")
    flyVelocity.Name="LYY_FlyVelocity"
    flyVelocity.Attachment0=flyAttachment
    flyVelocity.RelativeTo=Enum.ActuatorRelativeTo.World
    flyVelocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector
    flyVelocity.ForceLimitsEnabled=true
    flyVelocity.MaxForce=math.max(root.AssemblyMass*10000,50000)
    flyVelocity.VectorVelocity=Vector3.zero
    flyVelocity.Parent=root
    flyOrientation=Instance.new("AlignOrientation")
    flyOrientation.Name="LYY_FlyOrientation"
    flyOrientation.Attachment0=flyAttachment
    flyOrientation.Mode=Enum.OrientationAlignmentMode.OneAttachment
    flyOrientation.MaxTorque=math.max(root.AssemblyMass*10000,50000)
    flyOrientation.Responsiveness=20
    flyOrientation.Parent=root
    flyConnection=RunService.RenderStepped:Connect(function()
        if not flying or not root or not root.Parent then stopFly(); return end
        local camera=workspace.CurrentCamera
        if not camera then return end
        local move=Vector3.zero
        if controls then
            local ok,value=pcall(function() return controls:GetMoveVector() end)
            if ok and value then move=value end
        end
        if not UIS.TouchEnabled then
            move=Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then move+=Vector3.new(0,0,-1) end
            if UIS:IsKeyDown(Enum.KeyCode.S) then move+=Vector3.new(0,0,1) end
            if UIS:IsKeyDown(Enum.KeyCode.A) then move+=Vector3.new(-1,0,0) end
            if UIS:IsKeyDown(Enum.KeyCode.D) then move+=Vector3.new(1,0,0) end
        end
        if move.Magnitude>1 then move=move.Unit end
        local direction=camera.CFrame.RightVector*move.X+camera.CFrame.LookVector*(-move.Z)
        if direction.Magnitude>1 then direction=direction.Unit end
        flyOrientation.CFrame=CFrame.lookAt(Vector3.zero,camera.CFrame.LookVector)
        flyVelocity.VectorVelocity=direction*flySpeed
    end)
    return true
end

toggle(pages.EXECUTE,"🚀 Fly",function(on)
    if on then
        local ok=startFly()
        if ok then notify("FLY ENABLED 🟢","Flight activated",true) end
        return ok
    else
        stopFly()
        return true
    end
end)

local flySpeedCard=card(pages.EXECUTE,58)
flySpeedCard.LayoutOrder=103
outline(flySpeedCard,C.orange,1)
local flySpeedLabel=label(flySpeedCard,"🚀 FLY SPEED: 50",UDim2.new(1,-12,0,18),UDim2.fromOffset(9,2),C.orange,Enum.Font.GothamBold)
local flyTrack=make("Frame",{
    Size=UDim2.new(1,-20,0,8),Position=UDim2.fromOffset(10,37),
    BackgroundColor3=C.panel2,BorderSizePixel=0
},flySpeedCard)
corner(flyTrack,5)
local flyFill=make("Frame",{Size=UDim2.new(49/99,0,1,0),BackgroundColor3=C.orange,BorderSizePixel=0},flyTrack)
corner(flyFill,5)
local flyDragging=false
local function updateFlySpeed(x)
    local pct=math.clamp((x-flyTrack.AbsolutePosition.X)/flyTrack.AbsoluteSize.X,0,1)
    flySpeed=math.clamp(math.floor(1+pct*99+0.5),1,100)
    flyFill.Size=UDim2.new((flySpeed-1)/99,0,1,0)
    flySpeedLabel.Text="🚀 FLY SPEED: "..flySpeed
end
flyTrack.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        flyDragging=true
        updateFlySpeed(i.Position.X)
    end
end)
UIS.InputChanged:Connect(function(i)
    if flyDragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        updateFlySpeed(i.Position.X)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then flyDragging=false end
end)

-- BYPASS MODULE
pageTitle(pages.BYPASS,"BYPASS MODULE")
local bypassCard=card(pages.BYPASS,125)
bypassCard.LayoutOrder=2
outline(bypassCard,C.orange,1)
label(bypassCard,"BYPASS ACCESS",UDim2.new(1,-14,0,20),UDim2.fromOffset(9,5),C.orange,Enum.Font.GothamBold)
local bypassStatus=label(bypassCard,"Enter your bypass key",UDim2.new(1,-14,0,18),UDim2.fromOffset(9,29),C.muted)
local bypassBox=make("TextBox",{
    Size=UDim2.new(1,-18,0,29),Position=UDim2.fromOffset(9,54),
    BackgroundColor3=C.bg,Text="",PlaceholderText="BYPASS KEY...",
    TextColor3=C.white,PlaceholderColor3=C.muted,Font=Enum.Font.Gotham,
    TextSize=10,ClearTextOnFocus=false
},bypassCard)
corner(bypassBox,6)
outline(bypassBox,C.orange,1)
local bypassUnlock=button(bypassCard,"UNLOCK BYPASS",UDim2.new(1,-18,0,27),UDim2.fromOffset(9,90),C.orange)
outline(bypassUnlock,C.orange,1)

local bypassTools=make("Frame",{
    Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
    BackgroundTransparency=1,Visible=false
},pages.BYPASS)
bypassTools.LayoutOrder=3
make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},bypassTools)
local teleTitle=label(bypassTools,"📍 TELEPORT / SAVE POSITION",UDim2.new(1,-4,0,20),UDim2.new(),C.orange,Enum.Font.GothamBold)
teleTitle.LayoutOrder=1

for i=1,5 do
    local slot=i
    local row=card(bypassTools,38)
    row.LayoutOrder=slot+1
    outline(row,C.orange,1)
    label(row,"SLOT "..slot,UDim2.fromOffset(55,38),UDim2.fromOffset(8,0),C.white,Enum.Font.GothamBold)
    local save=button(row,"💾",UDim2.fromOffset(38,24),UDim2.new(1,-137,0.5,-12),C.panel2)
    local tp=button(row,"📍",UDim2.fromOffset(38,24),UDim2.new(1,-94,0.5,-12),C.panel2)
    local del=button(row,"🗑",UDim2.fromOffset(38,24),UDim2.new(1,-51,0.5,-12),C.panel2)
    outline(save,C.orange,1); outline(tp,C.orange,1); outline(del,C.orange,1)
    save.MouseButton1Click:Connect(function()
        clickSound()
        if not root then notify("SAVE FAILED","Character not ready",false); return end
        savedPositions[slot]=root.CFrame
        notify("POSITION SAVED","Slot "..slot,true)
    end)
    tp.MouseButton1Click:Connect(function()
        clickSound()
        if not root or not savedPositions[slot] then notify("TELEPORT FAILED","Empty slot",false); return end
        root.CFrame=savedPositions[slot]+Vector3.new(0,3,0)
        root.AssemblyLinearVelocity=Vector3.zero
        notify("TELEPORTED","Slot "..slot,true)
    end)
    del.MouseButton1Click:Connect(function()
        clickSound()
        savedPositions[slot]=nil
        notify("POSITION DELETED","Slot "..slot,true)
    end)
end

bypassUnlock.MouseButton1Click:Connect(function()
    clickSound()
    if bypassUnlocked then return end
    if bypassBox.Text:match("^%s*(.-)%s*$")==BYPASS_KEY then
        bypassUnlocked=true
        bypassCard.Visible=false
        bypassTools.Visible=true
        bypassBox.Text=""
        celebration()
        notify("BYPASS UNLOCKED","Position tools ready",true)
    else
        bypassBox.Text=""
        keyFailed(bypassCard,bypassStatus)
    end
end)

-- NOCLIP
local function setNoclip(state)
    if not character then return false end
    if state then
        noclipParts={}
        for _,part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                noclipParts[part]=part.CanCollide
                part.CanCollide=false
            end
        end
        noclipEnabled=true
    else
        for part,original in pairs(noclipParts) do
            if part and part.Parent then part.CanCollide=original end
        end
        noclipParts={}
        noclipEnabled=false
    end
    return true
end

RunService.Stepped:Connect(function()
    if noclipEnabled and character then
        for _,part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                if noclipParts[part]==nil then noclipParts[part]=true end
                part.CanCollide=false
            end
        end
    end
end)
toggle(bypassTools,"👻 Noclip",function(on) return setNoclip(on) end)

-- FLOAT PLATFORM
local function stopFloat()
    floatEnabled=false
    if floatConnection then floatConnection:Disconnect(); floatConnection=nil end
    if floatPlatform then floatPlatform:Destroy(); floatPlatform=nil end
end

local function startFloat()
    if not character or not root or not root.Parent then return false end
    stopFloat()
    floatEnabled=true
    floatPlatform=Instance.new("Part")
    floatPlatform.Name="LYY_FloatPlatform"
    floatPlatform.Size=Vector3.new(7,0.5,7)
    floatPlatform.Anchored=true
    floatPlatform.CanCollide=true
    floatPlatform.Transparency=1
    floatPlatform.Parent=workspace
    local platformY=root.Position.Y-3.25
    floatPlatform.CFrame=CFrame.new(root.Position.X,platformY,root.Position.Z)
    floatConnection=RunService.Heartbeat:Connect(function()
        if not floatEnabled or not root or not root.Parent then stopFloat(); return end
        floatPlatform.CFrame=CFrame.new(root.Position.X,platformY,root.Position.Z)
    end)
    return true
end
toggle(bypassTools,"Float",function(on)
    if on then return startFloat() else stopFloat(); return true end
end)

-- ESP PLAYER (BYPASS): outline-only player highlight.
local setESP -- forward declaration: toggle callback must reference the local function
local espPlayerToggle=toggle(bypassTools,"ESP PLAYER",function(on)
    return setESP(on)
end)
espPlayerToggle.LayoutOrder=20

-- PLAYER ESP PRO: colors the complete avatar; no hitbox, box, label or tracer.
local espEnabled=false
local espObjects={}

local function clearESP(otherPlayer)
    local highlight=espObjects[otherPlayer]
    if highlight then highlight:Destroy() end
    espObjects[otherPlayer]=nil
end

local function createESP(otherPlayer)
    if otherPlayer==player or not espEnabled then return end
    clearESP(otherPlayer)
    local char=otherPlayer.Character
    if not char then return end
    local highlight=Instance.new("Highlight")
    highlight.Name="LYY_ESP_PRO_PLAYER_COLOR"
    highlight.Adornee=char
    local pickedColor=espPalette[math.random(1,#espPalette)]
    highlight.FillColor=pickedColor
    highlight.OutlineColor=pickedColor
    highlight.FillTransparency=1
    highlight.OutlineTransparency=0
    highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent=char
    espObjects[otherPlayer]=highlight
end

local function refreshESP()
    for _,otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer~=player then
            if espEnabled then createESP(otherPlayer) else clearESP(otherPlayer) end
        end
    end
end

setESP=function(state)
    espEnabled=state
    if state then refreshESP() else
        for otherPlayer in pairs(espObjects) do clearESP(otherPlayer) end
    end
    return true
end

local function connectESPPlayer(otherPlayer)
    if otherPlayer==player then return end
    otherPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        if espEnabled then createESP(otherPlayer) end
    end)
    if otherPlayer.Character and espEnabled then createESP(otherPlayer) end
end
Players.PlayerAdded:Connect(connectESPPlayer)
Players.PlayerRemoving:Connect(clearESP)

-- ADMIN PANEL
pageTitle(pages.ADMIN,"ADMIN PANEL")
local adminAuth=card(pages.ADMIN,112)
adminAuth.LayoutOrder=2
outline(adminAuth,C.orange,1)
label(adminAuth,"ADMIN AUTHENTICATION",UDim2.new(1,-12,0,20),UDim2.fromOffset(9,4),C.orange,Enum.Font.GothamBold)
local adminStatus=label(adminAuth,"Enter administrator key",UDim2.new(1,-12,0,16),UDim2.fromOffset(9,21),C.muted)
local adminBox=make("TextBox",{
    Size=UDim2.new(1,-18,0,29),Position=UDim2.fromOffset(9,42),
    BackgroundColor3=C.bg,Text="",PlaceholderText="ADMIN KEY...",
    TextColor3=C.white,PlaceholderColor3=C.muted,Font=Enum.Font.Gotham,
    TextSize=10,ClearTextOnFocus=false
},adminAuth)
corner(adminBox,6)
outline(adminBox,C.orange,1)
local adminUnlock=button(adminAuth,"UNLOCK ADMIN",UDim2.new(1,-18,0,27),UDim2.fromOffset(9,78),C.orange)
outline(adminUnlock,C.orange,1)

local adminPanel=make("Frame",{
    Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
    BackgroundTransparency=1,Visible=false
},pages.ADMIN)
make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},adminPanel)

local keyCard=card(adminPanel,104)
keyCard.LayoutOrder=1
outline(keyCard,C.orange,1)
label(keyCard,"🔑  ACCESS KEYS",UDim2.new(1,-12,0,20),UDim2.fromOffset(9,3),C.orange,Enum.Font.GothamBold)

local keyRows={{"LYY KEY",LYY_KEY},{"ADMIN KEY",ADMIN_KEY},{"BYPASS KEY",BYPASS_KEY}}
for i,v in ipairs(keyRows) do
    local y=24+(i-1)*25
    label(keyCard,v[1],UDim2.fromOffset(83,21),UDim2.fromOffset(9,y),C.muted,Enum.Font.GothamBold)
    local value=label(keyCard,v[2],UDim2.new(1,-100,0,21),UDim2.fromOffset(94,y),C.white)
    value.TextSize=9
end

-- ADMIN ESP PRO: rope to local character + outline only (no username or studs).
local adminTrackEnabled=false
local adminTrackObjects={}
local function clearAdminTrack(target)
    local data=adminTrackObjects[target]
    if not data then return end
    for _,obj in ipairs(data) do
        if obj and obj.Parent then obj:Destroy() end
    end
    adminTrackObjects[target]=nil
end

local function createAdminTrack(target)
    if target==player or not adminTrackEnabled or not root or not root.Parent then return end
    clearAdminTrack(target)
    local targetChar=target.Character
    local targetRoot=targetChar and targetChar:FindFirstChild("HumanoidRootPart")
    if not targetChar or not targetRoot then return end

    local pickedColor=espPalette[math.random(1,#espPalette)]
    local highlight=Instance.new("Highlight")
    highlight.Name="LYY_Admin_ESP_Outline"
    highlight.Adornee=targetChar
    highlight.FillTransparency=1
    highlight.OutlineColor=pickedColor
    highlight.OutlineTransparency=0
    highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent=targetChar

    local from=Instance.new("Attachment")
    from.Name="LYY_AdminTrack_Target"
    from.Parent=targetRoot
    local to=Instance.new("Attachment")
    to.Name="LYY_AdminTrack_Local"
    to.Parent=root
    local beam=Instance.new("Beam")
    beam.Name="LYY_AdminTrack_Line"
    beam.Attachment0=from
    beam.Attachment1=to
    beam.FaceCamera=true
    beam.Width0=0.055
    beam.Width1=0.055
    beam.Color=ColorSequence.new(pickedColor)
    beam.Transparency=NumberSequence.new(0.12)
    beam.Parent=targetRoot
    adminTrackObjects[target]={from,to,beam,highlight}
end

local function setAdminTrack(state)
    adminTrackEnabled=state
    if state then
        for _,target in ipairs(Players:GetPlayers()) do
            if target~=player then createAdminTrack(target) end
        end
    else
        for target in pairs(adminTrackObjects) do clearAdminTrack(target) end
    end
    return true
end

local adminTrackToggle=toggle(adminPanel,"🧭 ESP PRO • ROPE + OUTLINE",function(on)
    return setAdminTrack(on)
end)
adminTrackToggle.LayoutOrder=2

Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function()
        task.wait(0.6)
        if adminTrackEnabled then createAdminTrack(target) end
    end)
    if adminTrackEnabled then task.defer(createAdminTrack,target) end
end)
Players.PlayerRemoving:Connect(clearAdminTrack)

local rainbowToggle=toggle(adminPanel,"🌈 RAINBOW PLAYER",function(on)
    rainbowEnabled=on
    if not character then return false end
    if on then
        originalCharacterColors={}
        for _,part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then originalCharacterColors[part]=part.Color end
        end
    else
        for part,color in pairs(originalCharacterColors) do
            if part and part.Parent then part.Color=color end
        end
        originalCharacterColors={}
    end
    return true
end)
rainbowToggle.LayoutOrder=3

local antiSlapToggle=toggle(adminPanel,"🛡 ANTI SLAP",function(on)
    antiSlapEnabled=on
    antiSlapLastPosition=nil
    return true
end)
antiSlapToggle.LayoutOrder=4

-- Local safety layer for this own-experience LocalScript: cancels abrupt horizontal fling impulses.
-- For reliable game-wide anti-slap, validate and cancel knockback in a ServerScript as well.
RunService.Heartbeat:Connect(function()
    if not antiSlapEnabled or not root or not root.Parent then return end
    local velocity=root.AssemblyLinearVelocity
    local horizontal=Vector3.new(velocity.X,0,velocity.Z)
    if horizontal.Magnitude>42 then
        root.AssemblyLinearVelocity=Vector3.new(0,velocity.Y,0)
    end
end)

RunService.Heartbeat:Connect(function(dt)
    if not rainbowEnabled or not character then return end
    rainbowClock=(rainbowClock+dt*0.22)%1
    local color=Color3.fromHSV(rainbowClock,0.95,1)
    for _,part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then part.Color=color end
    end
end)

local function adminAnimation()
    local box=make("Frame",{
        Size=UDim2.fromOffset(240,90),
        Position=UDim2.new(0.5,-120,0.5,-45),
        BackgroundColor3=C.panel,BorderSizePixel=0,ZIndex=240
    },gui)
    corner(box,12)
    outline(box,C.orange,1)
    local status=label(box,"LOADING ADMIN",UDim2.new(1,-16,0,25),UDim2.fromOffset(8,7),C.orange,Enum.Font.GothamBlack)
    status.TextXAlignment=Enum.TextXAlignment.Center
    status.ZIndex=241
    task.wait(1.5)
    status.Text="ADMIN UNLOCKED"
    status.TextColor3=C.orangeLight
    celebration()
    task.wait(1)
    local welcome=label(box,"Welcome to Lyy",UDim2.new(1,-12,0,25),UDim2.fromOffset(6,38),C.white,Enum.Font.GothamBold)
    welcome.TextXAlignment=Enum.TextXAlignment.Center
    welcome.ZIndex=242
    task.wait(1)
    tween(box,0.25,{BackgroundTransparency=1})
    task.wait(0.3)
    box:Destroy()
end

adminUnlock.MouseButton1Click:Connect(function()
    clickSound()
    if player.Name:lower()~=ADMIN_USER then keyFailed(adminAuth,adminStatus); return end
    if adminBox.Text:match("^%s*(.-)%s*$")~=ADMIN_KEY then
        adminBox.Text=""
        keyFailed(adminAuth,adminStatus)
        return
    end
    if adminUnlocked then return end
    adminUnlocked=true
    adminAuth.Visible=false
    adminPanel.Visible=true
    task.spawn(adminAnimation)
end)

-- ACCESS UNLOCK (preserved from V10.1)
accessButton.MouseButton1Click:Connect(function()
    clickSound()
    if accessBox.Text:match("^%s*(.-)%s*$")==LYY_KEY then
        access.Visible=false
        task.spawn(function()
            showLoading(2.5)
            main.Visible=true
            celebration()
            notify("KEY VALID 🟢","Welcome to LYY HUB",true)
        end)
    else
        accessBox.Text=""
        keyFailed(access,accessSub)
    end
end)

-- PINNED MOVEMENT MINI PANEL
local pinnedPanel=make("Frame",{
    Name="LYY_PINNED_MOVEMENT",Size=UDim2.fromOffset(142,184),
    Position=UDim2.new(1,-150,0.5,-90),BackgroundColor3=C.panel,
    BorderSizePixel=0,Visible=false,ZIndex=150
},gui)
corner(pinnedPanel,11)
outline(pinnedPanel,C.orange,1.4)
local pinnedTitle=label(pinnedPanel,"📌 MOVEMENT",UDim2.new(1,-12,0,24),UDim2.fromOffset(7,4),C.orange,Enum.Font.GothamBlack)
pinnedTitle.ZIndex=151
local pinnedButtons={}
local function pinnedAction(text,y,callback)
    local b=button(pinnedPanel,text,UDim2.new(1,-14,0,27),UDim2.fromOffset(7,y),C.panel2)
    b.ZIndex=151
    b.TextSize=9
    outline(b,C.orange,1)
    b.MouseButton1Click:Connect(function()
        clickSound()
        local ok,result=pcall(callback)
        if not ok or result==false then notify("MOVEMENT FAILED",tostring(result or "Unavailable"),false) end
    end)
    table.insert(pinnedButtons,b)
    return b
end
pinnedAction("FLY  •  ON / OFF",31,function()
    if flying then stopFly() else if not startFly() then return false end end
    return true
end)
pinnedAction("SPEED  •  ON / OFF",62,function()
    speedEnabled=not speedEnabled
    if humanoid then humanoid.WalkSpeed=speedEnabled and baseSpeed*speedMultiplier or baseSpeed end
    return true
end)
pinnedAction("FLOAT  •  ON / OFF",93,function()
    if floatEnabled then stopFloat() else if not startFloat() then return false end end
    return true
end)
pinnedAction("NOCLIP  •  ON / OFF",124,function()
    return setNoclip(not noclipEnabled)
end)
pinButton.MouseButton1Click:Connect(function()
    clickSound()
    pinnedPanel.Visible=not pinnedPanel.Visible
end)

-- UPDATES: current and previous version history
pageTitle(pages.UPDATES,"LAST UPDATES")
local updateEntries={
    {"V10.9 • CURRENT","Fixed ESP PLAYER toggle; ADMIN ESP PRO now shows only a rope and player outline, without username or studs."},
    {"V10.5","Restored original V10.1 UI, random ESP colors and Rainbow Player."},
    {"V10.4","Language selector and RGB ESP color cycling."},
    {"V10.3","Restored intro typing, loading spinner, confetti, notifications and admin animation."},
    {"V10.2","ESP Pro cleanup, avatar outline and rope-to-local-player system."},
    {"V10.1","Original orange UI, sidebar navigation, access screen and animation effects."},
    {"V10.0","Expanded hub layout, responsive scaling and feature controls."},
    {"V9.8","Orange Edition interface and previous hub modules."},
}
for i,entry in ipairs(updateEntries) do
    local f=card(pages.UPDATES,(i==1) and 70 or 58)
    f.LayoutOrder=i+1
    outline(f,C.orange,1)
    label(f,entry[1],UDim2.new(1,-16,0,19),UDim2.fromOffset(9,3),C.orange,Enum.Font.GothamBlack)
    local body=label(f,entry[2],UDim2.new(1,-16,1,-25),UDim2.fromOffset(9,23),C.white)
    body.TextWrapped=true
    body.TextYAlignment=Enum.TextYAlignment.Top
end

-- RESPAWN CLEANUP
player.CharacterAdded:Connect(function(c)
    stopFly()
    stopFloat()

    if noclipEnabled then
        for part,original in pairs(noclipParts) do
            if part and part.Parent then part.CanCollide=original end
        end
        noclipParts={}
        noclipEnabled=false
    end

    bindCharacter(c)
    if adminTrackEnabled then
        for target in pairs(adminTrackObjects) do clearAdminTrack(target) end
        task.wait(0.5)
        for _,target in ipairs(Players:GetPlayers()) do
            if target~=player then createAdminTrack(target) end
        end
    end
    if rainbowEnabled then
        originalCharacterColors={}
        task.wait(0.2)
    end

    if speedEnabled and humanoid then humanoid.WalkSpeed=baseSpeed*speedMultiplier end
    if infiniteJump then notify("INFINITE JUMP","Ready after respawn",true) end

    if espEnabled then
        task.wait(0.5)
        refreshESP()
    end
end)

-- STARTUP
task.spawn(function()
    typeLine("welcome")
    typeLine("script by azam ganteng")
    typeLine("thank you for using this script")
    tween(intro,0.6,{BackgroundTransparency=1})
    tween(introText,0.4,{TextTransparency=1})
    task.wait(0.7)
    intro:Destroy()
    access.Visible=true
end)

-- FINAL BUTTON OUTLINE PASS: every button, including dynamically created controls.
for _,obj in ipairs(gui:GetDescendants()) do
    if obj:IsA("TextButton") and not obj:FindFirstChildOfClass("UIStroke") then
        outline(obj,C.orange,1)
    end
end

print("LYY HUB V10.9 ESP PLAYER + ESP PRO LOADED")
