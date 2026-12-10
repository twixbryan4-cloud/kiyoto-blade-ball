-- KIYOTO | Blade Ball: assistente visual de timing e catálogo de espadas.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Storage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")
local previous = parent:FindFirstChild("KiyotoBladeBall")
if previous then previous:Destroy() end

local function make(class, props, container)
    local object = Instance.new(class)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = container
    return object
end
local gui = make("ScreenGui", {Name="KiyotoBladeBall",ResetOnSpawn=false,DisplayOrder=40},parent)
local panel = make("ScrollingFrame", {Size=UDim2.fromOffset(270,300),Position=UDim2.new(0,12,0.15,0),
    BackgroundColor3=Color3.fromRGB(26,23,32),BorderSizePixel=0,ScrollBarThickness=3,
    CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},gui)
make("UICorner",{CornerRadius=UDim.new(0,10)},panel)
make("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},panel)
make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},panel)
local order=0
local section="Geral"
local sections={}
local active="Combate"
local function row(title,callback)
    order=order+1
    local object=make(callback and "TextButton" or "TextLabel",{LayoutOrder=order,Text=title,TextWrapped=true,
        Size=UDim2.new(1,0,0,32),TextSize=14,Font=Enum.Font.GothamMedium,
        TextColor3=Color3.fromRGB(252,240,246),BackgroundColor3=callback and Color3.fromRGB(78,42,61) or Color3.fromRGB(38,33,44),
        BorderSizePixel=0},panel)
    make("UICorner",{CornerRadius=UDim.new(0,6)},object)
    if callback then object.Activated:Connect(function() callback(object) end) end
    sections[object]=section
    object.Visible=section=="Geral" or section==active
    return object
end
local enabled,window=false,180
local model,hand,offset
local swords,index={},1
local badge=make("TextButton",{Text="KIYOTO",Size=UDim2.fromOffset(76,30),Position=UDim2.new(0,12,0.15,-32),
    BackgroundColor3=Color3.fromRGB(136,40,67),TextColor3=Color3.new(1,1,1)},gui)
badge.Activated:Connect(function()panel.Visible=not panel.Visible end)
row("KIYOTO   /   BLADE BALL   ·   1.1")
local nav=row("Combate",function() end)
nav.BackgroundTransparency=1
nav.Text=""
for i,name in ipairs({"Combate","Cosméticos"}) do
    local tab=make("TextButton",{Text=name,Size=UDim2.new(.5,-2,1,0),Position=UDim2.fromScale((i-1)*.5,0),
        BackgroundColor3=Color3.fromRGB(79,41,60),TextColor3=Color3.new(1,1,1),BorderSizePixel=0},nav)
    tab.Activated:Connect(function()
        active=name
        for widget,group in pairs(sections) do widget.Visible=group=="Geral" or group==name end
        panel.CanvasPosition=Vector2.zero
    end)
end
section="Combate"
local status=row("Aviso de parry desligado")
row("Ativar aviso de parry",function(b)
    enabled=not enabled
    b.Text=enabled and "Desativar aviso de parry" or "Ativar aviso de parry"
    status.Text=enabled and "Aguardando bola" or "Aviso de parry desligado"
    status.BackgroundColor3=Color3.fromRGB(38,33,44)
end)
row("Antecedência: 180 ms",function(b)
    window=window>=300 and 100 or window+20
    b.Text="Antecedência: "..window.." ms"
end)
section="Cosméticos"
local info=row("Espadas / catálogo local")
local function clear()
    if model then model:Destroy(); model=nil end
end
local function selectItem(n)
    index=#swords>0 and ((n-1)%#swords+1) or 1
    info.Text=#swords>0 and (index.."/"..#swords.."  "..swords[index].Name) or "Nenhuma espada carregada"
end
row("Buscar espadas",function()
    swords={}
    local seen={}
    local function visit(node)
        if seen[node] then return end
        seen[node]=true
        if node:IsA("BasePart") or ((node:IsA("Model") or node:IsA("Tool")) and node:FindFirstChildWhichIsA("BasePart",true)) then
            table.insert(swords,node)
        else
            for _,child in ipairs(node:GetChildren()) do visit(child) end
        end
    end
    for _,item in ipairs(Storage:GetDescendants()) do
        local group=item.Name:lower():gsub("[%s_]","")
        if item:IsA("Folder") and (group=="swords" or group=="swordmodels" or group=="swordskins" or group=="weapons" or group=="blades") then
            for _,child in ipairs(item:GetChildren()) do visit(child) end
        end
    end
    table.sort(swords,function(a,b)return a.Name<b.Name end)
    selectItem(1)
end)
row("Anterior",function()selectItem(index-1)end)
row("Próxima",function()selectItem(index+1)end)
row("Experimentar na mão",function()
    local char=player.Character
    local palm=char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
    local src=swords[index]
    if not palm or not src or not src.Parent then info.Text="Busque uma espada com o personagem carregado";return end
    local copy=src:Clone()
    if not copy then info.Text="Prévia indisponível";return end
    local preview=Instance.new("Model")
    copy.Parent=preview
    for _,obj in ipairs(preview:GetDescendants()) do
        if obj:IsA("LuaSourceContainer") or obj:IsA("Sound") or obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then obj:Destroy()
        elseif obj:IsA("BasePart") then obj.Anchored=true;obj.CanTouch=false;obj.CanCollide=false;obj.CanQuery=false end
    end
    local grip=preview:FindFirstChild("Handle",true)
    if not grip or not grip:IsA("BasePart") then grip=preview:FindFirstChildWhichIsA("BasePart",true) end
    if not grip then preview:Destroy();return end
    local socket=grip:FindFirstChild("RightGripAttachment")
    clear()
    offset=(socket and socket:IsA("Attachment") and socket.CFrame:Inverse() or CFrame.new())*grip.CFrame:ToObjectSpace(preview:GetPivot())
    hand=palm;model=preview;preview:PivotTo(palm.CFrame*offset);preview.Parent=workspace
end)
row("Remover prévia",clear)
section="Geral"
row("Fechar painel",function()gui:Destroy()end)
local previousPositions=setmetatable({},{__mode="k"})
local frame=Run.RenderStepped:Connect(function(dt)
    if model then
        if hand:IsDescendantOf(workspace) then
            local socket=hand:FindFirstChild("RightGripAttachment")
            model:PivotTo((socket and socket:IsA("Attachment") and socket.WorldCFrame or hand.CFrame)*offset)
        else clear() end
    end
    if not enabled then return end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local folder=workspace:FindFirstChild("Balls")
    local earliest
    if root and folder then
        for _,entry in ipairs(folder:GetChildren()) do
            local ball=entry:IsA("BasePart") and entry or entry:IsA("Model") and (entry.PrimaryPart or entry:FindFirstChildWhichIsA("BasePart",true))
            local target=entry:GetAttribute("target") or entry:GetAttribute("Target") or (ball and ball:GetAttribute("target"))
            if ball and entry:GetAttribute("realBall")~=false and (target==player.Name or tonumber(target)==player.UserId) then
                local delta=root.Position-ball.Position
                local movement=ball.AssemblyLinearVelocity
                local now=os.clock()
                local sample=previousPositions[ball]
                if movement.Magnitude<1 and sample and now>sample.at and now-sample.at<0.15 then
                    movement=(ball.Position-sample.pos)/(now-sample.at)
                end
                previousPositions[ball]={pos=ball.Position,at=now}
                local velocity=movement-root.AssemblyLinearVelocity
                local speed=velocity.Magnitude
                if speed>1 then
                    local t=delta:Dot(velocity)/(speed*speed)
                    if t>=0 and (delta-velocity*t).Magnitude<=5+ball.Size.Magnitude*0.5 then
                        earliest=math.min(earliest or t,t)
                    end
                end
            end
        end
    end
    local signal=earliest and earliest<=window/1000
    local msg=signal and "DEFENDA AGORA" or earliest and "Bola vindo na sua direção" or (not folder and "Pasta Balls ausente neste mapa" or not root and "Aguardando personagem" or "Aguardando trajetória em sua direção")
    if status.Text~=msg then status.Text=msg;status.BackgroundColor3=signal and Color3.fromRGB(175,48,62) or Color3.fromRGB(38,33,44) end
end)
gui.Destroying:Connect(function() frame:Disconnect();clear() end)
