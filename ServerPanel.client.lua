-- LocalScript em StarterPlayer > StarterPlayerScripts.
-- No Android, use Copiar no menu de seleção do sistema.
local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
if gui:FindFirstChild("KiyotoServers") then return end
local remote = game:GetService("ReplicatedStorage"):WaitForChild("KiyotoServers", 15)
local id = remote and remote:GetAttribute("PublicJobId") or ""
local function make(class, parent, props)
    local obj = Instance.new(class)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local rgb = Color3.fromRGB
local ink, surface, ruby = rgb(17,16,22), rgb(40,36,46), rgb(196,24,62)
local screen = make("ScreenGui", gui, {Name="KiyotoServers", ResetOnSpawn=false, DisplayOrder=5})
local card = make("Frame", screen, {
    Size=UDim2.fromOffset(382,356), Position=UDim2.fromScale(.5,.5),
    AnchorPoint=Vector2.new(.5,.5), BackgroundColor3=ink, BorderSizePixel=0
})
make("UICorner", card, {CornerRadius=UDim.new(0,18)})
make("UIStroke", card, {Color=rgb(98,55,75), Thickness=1.2})
local scale = make("UIScale", card, {})
local function fit()
    local size = screen.AbsoluteSize
    scale.Scale = math.clamp(math.min((size.X-18)/382,(size.Y-12)/356),.25,1.2)
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()

local function item(parent, class, title, x,y,w,h, size, color)
    local obj = make(class, parent, {
        Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h),
        Text=title, TextSize=size, Font=Enum.Font.GothamMedium,
        TextColor3=rgb(255,247,249), BackgroundColor3=color or surface,
        BackgroundTransparency=color and 0 or 1, BorderSizePixel=0
    })
    if color then make("UICorner",obj,{CornerRadius=UDim.new(0,10)}) end
    if class == "TextBox" then
        obj.ClearTextOnFocus = false
        obj.Font = Enum.Font.Code
        obj.MultiLine = false
        obj.PlaceholderColor3 = rgb(185,177,191)
    elseif class == "TextLabel" then
        obj.TextXAlignment = Enum.TextXAlignment.Left
        obj.TextWrapped = true
    end
    return obj
end

local tween = game:GetService("TweenService")
local white, muted, rose = rgb(255,248,251), rgb(184,177,194), rgb(255,114,150)
local function gradient(obj, a,b,angle)
    make("UIGradient",obj,{Color=ColorSequence.new(a,b),Rotation=angle})
end
card.BackgroundColor3 = Color3.new(1,1,1)
gradient(card,rgb(46,23,37),rgb(15,16,23),64)
local function animate(obj, props)
    tween:Create(obj,TweenInfo.new(.22,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props):Play()
end
local badge = item(card,"TextLabel","K",18,16,42,42,24,ruby)
badge.TextXAlignment = Enum.TextXAlignment.Center
badge.Font = Enum.Font.GothamBlack
item(card,"TextLabel","KIYOTO",73,14,170,25,20).Font = Enum.Font.GothamBold
item(card,"TextLabel","S E R V E R S",74,39,170,18,11).TextColor3 = rose
local minimize = item(card,"TextButton","−",271,16,42,42,23,surface)
local close = item(card,"TextButton","×",322,16,42,42,24,surface)
local open = item(screen,"TextButton","KIYOTO",10,72,93,44,14,ruby)
open.Visible = false

local function block(parent,x,y,w,h,color)
    local f = make("Frame",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=color or ink,BackgroundTransparency=color and 0 or 1,BorderSizePixel=0})
    if color then make("UICorner",f,{CornerRadius=UDim.new(0,13)}) end
    return f
end
local tabs = block(card,18,76,346,50,rgb(13,13,19))
local active = block(tabs,4,4,169,42,rgb(68,33,50))
make("UIStroke",active,{Color=rgb(125,47,74),Thickness=1})
local home = item(tabs,"TextButton","Meu servidor",4,4,169,42,14)
local away = item(tabs,"TextButton","Teleportar",173,4,169,42,14)
local mine = block(card,18,142,346,204)
local other = block(card,18,142,346,204)
local function page(frame,title,placeholder,action,tip)
    item(frame,"TextLabel",title,2,0,340,22,12).TextColor3 = rose
    local box = item(frame,"TextBox","",0,30,346,52,14,rgb(12,13,19))
    box.PlaceholderText = placeholder
    local line = make("UIStroke",box,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
        Color=rgb(62,57,72),Thickness=1})
    box.Focused:Connect(function() animate(line,{Color=rose}) end)
    box.FocusLost:Connect(function() animate(line,{Color=rgb(62,57,72)}) end)
    local button = item(frame,"TextButton",action,0,96,346,48,16,Color3.new(1,1,1))
    button.Font = Enum.Font.GothamBold
    -- Aplique o gradiente ao fundo para preservar o texto branco.
    local base = block(frame,0,96,346,48,Color3.new(1,1,1))
    gradient(base,rgb(221,28,79),rgb(160,11,60),12)
    button.BackgroundTransparency = 1
    button.ZIndex = 2
    local press = make("UIScale",base,{})
    base.AnchorPoint = Vector2.new(.5,.5)
    base.Position = UDim2.fromOffset(173,120)
    button.MouseButton1Down:Connect(function() animate(press,{Scale=.965}) end)
    button.MouseButton1Up:Connect(function() animate(press,{Scale=1}) end)
    button.MouseLeave:Connect(function() animate(press,{Scale=1}) end)
    local info = item(frame,"TextLabel",tip,2,150,342,46,13)
    info.TextColor3 = muted
    info.TextXAlignment = Enum.TextXAlignment.Center
    return box, button, info
end
local current, selectId, hint = page(mine,"ID DO SERVIDOR","ID indisponível","Selecionar ID",
    "Selecione o ID e use Copiar no menu do celular ou Ctrl+C no computador.")
local target, join, info = page(other,"SERVIDOR DE DESTINO","Cole o JobId completo aqui","Teleportar",
    "Use o ID de uma sala pública deste mesmo lugar.")
current.Text = id
current:GetPropertyChangedSignal("Text"):Connect(function()
    if current.Text ~= id then current.Text = id end
end)
local function switch(destination)
    current:ReleaseFocus()
    target:ReleaseFocus()
    other.Visible, mine.Visible = destination, not destination
    home.TextColor3 = destination and muted or white
    away.TextColor3 = destination and white or muted
    animate(active,{Position=UDim2.fromOffset(destination and 173 or 4,4)})
    local pane = destination and other or mine
    pane.Position = UDim2.fromOffset(destination and 32 or 4,142)
    animate(pane,{Position=UDim2.fromOffset(18,142)})
end
home.Activated:Connect(function() switch(false) end)
away.Activated:Connect(function() switch(true) end)
switch(false)
local busy = false
local function finish(message)
    busy = false
    join.Text = "Teleportar"
    info.Text = message
end
if remote then
    local connection = remote.OnClientEvent:Connect(finish)
    screen.Destroying:Connect(function() connection:Disconnect() end)
else
    info.Text = "Instale o Script em ServerScriptService."
end
if remote and id == "" then info.Text = "Disponível em salas públicas fora do Studio." end

if id == "" then hint.Text = info.Text end
selectId.Activated:Connect(function()
    if id == "" then return end
    current.Text = id
    current:CaptureFocus()
    task.defer(function()
        if current:IsFocused() then
            current.CursorPosition = #id + 1
            current.SelectionStart = 1
        end
    end)
    hint.Text = "Use Copiar no celular ou Ctrl+C no computador."
end)

join.Activated:Connect(function()
    if busy or not remote or id == "" then return end
    local dest = target.Text:match("^%s*(.-)%s*$"):lower()
    if #dest ~= 36 then return finish("Cole o ID de 36 caracteres, incluindo os hífens.") end
    if dest == id:lower() then return finish("Você já está nessa sala.") end
    busy = true
    join.Text = "Conectando…"
    info.Text = "Aguardando o Roblox."
    remote:FireServer(dest)
end)
minimize.Activated:Connect(function()
    card.Visible, open.Visible = false, true
end)
open.Activated:Connect(function()
    card.Visible, open.Visible = true, false
end)
close.Activated:Connect(function() screen:Destroy() end)
