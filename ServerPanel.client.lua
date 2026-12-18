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
make("UIStroke", card, {Color=ruby, Thickness=1.5})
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

item(card,"TextLabel","KIYOTO  /  Servers",18,10,230,40,19).Font = Enum.Font.GothamBold
local minimize = item(card,"TextButton","−",271,8,43,42,24,surface)
local close = item(card,"TextButton","×",322,8,43,42,24,surface)
local open = item(screen,"TextButton","KIYOTO",10,72,93,44,14,ruby)
open.Visible = false
item(card,"TextLabel","SALA ATUAL",18,58,160,34,13).TextColor3 = rgb(255,126,150)
local selectId = item(card,"TextButton","Selecionar ID",216,54,148,40,14,surface)
local current = item(card,"TextBox",id,18,100,346,44,14,surface)
current.PlaceholderText = "ID indisponível"
current.FocusLost:Connect(function() current.Text = id end)
item(card,"TextLabel","DESTINO",18,153,346,24,13).TextColor3 = rgb(255,126,150)
local target = item(card,"TextBox","",18,182,346,46,14,surface)
target.PlaceholderText = "Cole o JobId completo aqui"
local join = item(card,"TextButton","Teleportar",18,240,346,48,17,ruby)
local info = item(card,"TextLabel","Use uma sala pública deste mesmo lugar.",18,294,346,48,14)
info.TextColor3 = rgb(209,200,212)
local busy = false
local function finish(message)
    busy = false
    join.Text = "Teleportar"
    info.Text = message
end
if remote then
    remote.OnClientEvent:Connect(finish)
else
    info.Text = "Instale o Script em ServerScriptService."
end
if remote and id == "" then info.Text = "Disponível em salas públicas fora do Studio." end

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
    info.Text = "Use Copiar no celular ou Ctrl+C no computador."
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
