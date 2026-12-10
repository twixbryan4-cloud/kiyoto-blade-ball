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
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local ink,muted,accent=rgb(236,241,245),rgb(136,148,159),rgb(120,158,192)
local gui=make("ScreenGui",{Name="KiyotoBladeBall",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=40},parent)
local function box(host,x,y,w,h,color,alpha,radius)
    local f=make("Frame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BorderSizePixel=0,
        BackgroundColor3=color,BackgroundTransparency=alpha},host)
    if radius then make("UICorner",{CornerRadius=UDim.new(0,radius)},f) end
    return f
end
local function label(host,title,x,y,w,h,size,color,button)
    local t=make(button and "TextButton" or "TextLabel",{Text=title,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,BorderSizePixel=0,TextSize=size,
        Font=Enum.Font.GothamMedium,TextColor3=color or ink,TextXAlignment=Enum.TextXAlignment.Left},host)
    return t
end
local panel=box(gui,0,0,720,474,rgb(6,12,17),0.10,18)
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
local scale=make("UIScale",{},panel)
local function resize()
    local v=gui.AbsoluteSize
    scale.Scale=math.min(v.X/1600,v.Y/720)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
label(panel,"≋",20,9,36,40,33,accent)
label(panel,"Mist",61,8,110,40,24)
label(panel,"Bola de Lâmina",61,42,120,16,9,muted)
label(panel,player.DisplayName,53,425,130,24,11)
label(panel,"@"..player.Name,53,447,132,15,9,muted)
local portrait=make("ImageLabel",{Position=UDim2.fromOffset(16,430),Size=UDim2.fromOffset(31,31),BackgroundTransparency=1,
    Image="rbxthumb://type=AvatarHeadShot&id="..player.UserId.."&w=150&h=150"},panel)
make("UICorner",{CornerRadius=UDim.new(1,0)},portrait)
local heading=label(panel,"Combat",202,10,260,28,16)
local sub=label(panel,"Parry and spam",202,35,260,17,10,muted)
local search=make("TextBox",{Position=UDim2.fromOffset(506,13),Size=UDim2.fromOffset(142,24),PlaceholderText="Search all tabs",
    Text="",ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=10,TextColor3=ink,BackgroundColor3=rgb(25,34,42),BackgroundTransparency=.22,BorderSizePixel=0},panel)
make("UICorner",{CornerRadius=UDim.new(1,0)},search)
local badge=label(gui,"Mist",0,0,96,30,15,ink,true)
badge.Position=UDim2.fromScale(.5,.5)
badge.AnchorPoint=Vector2.new(.5,.5)
badge.TextXAlignment=Enum.TextXAlignment.Center
badge.BackgroundColor3=rgb(10,17,23)
badge.BackgroundTransparency=.08
make("UICorner",{CornerRadius=UDim.new(0,9)},badge)
badge.Visible=false
label(panel,"–",659,12,24,25,14,muted,true).Activated:Connect(function() panel.Visible=false;badge.Visible=true end)
badge.Activated:Connect(function() badge.Visible=false;panel.Visible=true end)
label(panel,"×",690,12,25,25,14,muted,true).Activated:Connect(function() gui:Destroy() end)
local pages,buttons,columns,cards={},{},{},{}
local names={"Combat","Detections","Automation","Cosmetics","World","Utility","Config"}
local descriptions={"Parry and spam","Ability Detections","Queue, rewards and AI play","Skins, trails and streaks","","",""}
local icons={"⚔","♢","▣","✧","◎","⚒","⚙"}
local function list(host,gap)
    make("UIListLayout",{Padding=UDim.new(0,gap),SortOrder=Enum.SortOrder.LayoutOrder},host)
end
local active=1
local function selectTab(i)
    active=i
    for j,page in ipairs(pages) do
        page.Visible=i==j
        buttons[j].BackgroundTransparency=i==j and .35 or 1
        buttons[j].TextColor3=i==j and ink or muted
    end
    heading.Text=names[i];sub.Text=descriptions[i]
end
for _,g in ipairs({{"⌂   Main",77},{"◉   Visuals",207},{"▣   System",304}}) do
    label(panel,g[1],21,g[2]-9,66,18,9,muted)
    box(panel,78,g[2],100,1,muted,.81)
end
for i,name in ipairs(names) do
    local y=({86,119,153,216,250,313,347})[i]
    local b=label(panel,"   "..icons[i].."    "..name,20,y,158,30,11,muted,true)
    b.BackgroundColor3=rgb(45,55,64)
    make("UICorner",{CornerRadius=UDim.new(0,7)},b)
    buttons[i]=b
    local page=make("ScrollingFrame",{Position=UDim2.fromOffset(192,60),Size=UDim2.fromOffset(514,398),
        BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},panel)
    pages[i]=page;columns[name]={}
    for col=1,2 do
        local stack=box(page,(col-1)*262,0,251,0,ink,1)
        stack.AutomaticSize=Enum.AutomaticSize.Y;list(stack,9);columns[name][col]=stack
    end
    b.Activated:Connect(function() search.Text="";selectTab(i) end)
end
local function card(tab,col,title)
    local host=columns[tab][col]
    local f=box(host,0,0,251,0,rgb(4,6,8),.12,11)
    f.LayoutOrder=#cards+1
    f.AutomaticSize=Enum.AutomaticSize.Y
    make("UIStroke",{Color=rgb(69,77,83),Transparency=.65,Thickness=1},f)
    make("UIPadding",{PaddingTop=UDim.new(0,5),PaddingBottom=UDim.new(0,7),PaddingLeft=UDim.new(0,11)},f)
    list(f,1)
    label(f,"☷   "..title,0,0,226,29,12)
    table.insert(cards,{frame=f,title=title,tab=tab})
    return f
end
local function controls(tab,col,title,spec)
    local f=card(tab,col,title)
    for i,entry in ipairs(spec) do
        local name,value=entry[1],entry[2]
        local r=label(f,name,0,0,228,type(value)=="number" and 42 or 29,10)
        r.LayoutOrder=i
        if type(value)=="boolean" then
            local track=box(r,192,5,36,20,value and accent or rgb(46,57,71),0,11)
            local knob=box(track,value and 18 or 3,3,14,14,ink,0,8)
            local hit=label(r,"",0,0,228,29,10,ink,true)
            hit.Activated:Connect(function()
                value=not value;knob.Position=UDim2.fromOffset(value and 18 or 3,3);track.BackgroundColor3=value and accent or rgb(46,57,71)
            end)
            if entry[3] then label(r,entry[3],151,0,40,29,9,muted) end
        elseif type(value)=="number" then
            local bar=box(r,0,34,228,5,rgb(26,30,36),0,3)
            box(bar,0,0,228*(entry[3] or value/100),5,accent,0,3)
            local n=label(r,tostring(value),170,0,58,18,9,muted);n.TextXAlignment=Enum.TextXAlignment.Right
        elseif value=="Cyan" or value=="Pink" or value=="Purple" then
            local colors={Cyan=rgb(72,195,255),Pink=rgb(244,57,142),Purple=rgb(128,83,247)}
            box(r,199,5,29,19,colors[value],0,5)
        elseif value then
            local pill=box(r,114,4,114,21,rgb(24,29,35),.04,10)
            label(pill,value,9,0,99,21,9,muted)
        else
            r.TextXAlignment=Enum.TextXAlignment.Center
            r.BackgroundTransparency=.08
            r.BackgroundColor3=rgb(24,29,35)
            make("UICorner",{CornerRadius=UDim.new(0,9)},r)
        end
    end
end
controls("Combat",1,"Parry",{{"Auto Parry",true,"None"},{"Triggerbot",false,"None"},{"Curve Type","Camera"},{"Cycle Curve Type","None"},{"Number Key Curves",false},{"Parry Method","Remote"},{"Parry Accuracy",50},{"Parry Range",0},{"Random Accuracy",false},{"Accuracy Range",100}})
controls("Combat",2,"Spam",{{"Auto Spam",true,"None"},{"Animation Fix",true},{"Spam Threshold",2,.33}})
controls("Combat",2,"Manual Spam",{{"Manual Spam",false},{"Manual Spam UI",false},{"Spam Key","E"}})
controls("Detections",1,"Ability",{{"Auto Ability",false},{"Cooldown Protection",false}})
controls("Detections",1,"Slash Of Fury",{{"Auto SOF",false},{"Parry Count",1},{"Timing","Legit"}})
controls("Detections",1,"Dribble",{{"Parry Dribble",false},{"Parry your Dribble",false}})
controls("Detections",1,"Phantom",{{"Anti Phantom",false}})
for _,s in ipairs({"Infinity","Forcefield","Singularity","Time Hole","Hellhook","Death Slash"}) do controls("Detections",2,s,{{s.." Detections",false}}) end
controls("Automation",1,"Misc",{{"Anti Afk",false},{"Auto Requeue Ranked",false},{"Rejoin Server"},{"Server Hop"}})
controls("Automation",1,"Matchmaking",{{"Preferred Mode","Any"},{"Ranked Queue","FFA"}})
controls("Automation",1,"Rewards",{{"Auto Claim Daily",false},{"Auto Claim Playtime",false}})
controls("Automation",2,"AI Play",{{"AI Play",false},{"Court Position","Outer Ring"},{"Temperament","Steady"},{"Movement Damping",50},{"Risk Level",45},{"Ball Standoff",61},{"Pace Multiplier",100},{"Strafe Bias",0},{"Hop Frequency",0}})
controls("Cosmetics",1,"Unlock All",{{"Unlock All",false},{"Preview Finisher"}})
controls("Cosmetics",1,"Custom Streak",{{"Custom Streak",false},{"Streak","0"}})
controls("Cosmetics",1,"Plushies",{{"Plushies",false},{"Plushies Type","Reimu"}})
controls("Cosmetics",1,"Player Trail",{{"Player Trail",false},{"Rainbow",false},{"Color","Purple"},{"Lifetime",.55,.15},{"Width",.9,.25}})
controls("Cosmetics",2,"Ball Cosmetic",{{"Ball Trail",false},{"Rainbow",false},{"Particles",false},{"Glow",true},{"Start Color","Cyan"},{"End Color","Pink"},{"Lifetime",.55,.15},{"Width",1.4,.28},{"Transparency",0},{"Trail Count",8,.48},{"Custom Texture","rbxassetid://"},{"Face Camera",true},{"Rainbow Speed",.4,.15},{"Quick Color","cyan"}})
local target
local function row(title,callback)
    local b=label(target,title,0,0,228,29,11,ink,callback~=nil)
    b.LayoutOrder=#target:GetChildren()
    if callback then b.Activated:Connect(function() callback(b) end) end
    return b
end
search:GetPropertyChangedSignal("Text"):Connect(function()
    local q=search.Text:lower()
    local first,hasActive
    for _,c in ipairs(cards) do
        local found=c.title:lower():find(q,1,true)~=nil
        for _,w in ipairs(c.frame:GetDescendants()) do
            if w:IsA("TextLabel") or w:IsA("TextButton") then found=found or w.Text:lower():find(q,1,true)~=nil end
        end
        c.frame.Visible=found
        if found then first=first or table.find(names,c.tab);hasActive=hasActive or names[active]==c.tab end
    end
    if first and not hasActive then selectTab(first) end
end)
selectTab(1)
local enabled,window=false,180
local model,hand,offset
local swords,index={},1
target=card("Combat",1,"Timing")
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
target=card("Cosmetics",1,"Espadas")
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
target=card("Config",1,"Panel")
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
