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
local ink,muted,accent=rgb(236,241,245),rgb(169,181,192),rgb(120,158,192)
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
local menuScale=1
local function resize()
    local v=gui.AbsoluteSize
    scale.Scale=math.max(.05,math.min(menuScale*math.min(v.X/1600,v.Y/720),v.X/736,v.Y/490))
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
local function outline(widget,color,alpha)
    make("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Thickness=1,Color=color,Transparency=alpha},widget)
end
outline(panel,accent,.58)
outline(search,accent,.8)
box(panel,191,54,511,1,accent,.81)
local badge=label(gui,"Mist",0,0,92,44,16,ink,true)
badge.Name="MistLauncher"
badge.AnchorPoint=Vector2.new(.5,.5)
badge.TextXAlignment=Enum.TextXAlignment.Center
badge.Text="     Mist"
badge.AutoButtonColor=false
badge.BackgroundColor3=rgb(20,32,45)
badge.BackgroundTransparency=.04
make("UICorner",{CornerRadius=UDim.new(0,15)},badge)
outline(badge,accent,.28)
for i,width in ipairs({13,19,14}) do
    box(badge,13+(19-width)/2,13+i*4,width,2,accent,0,2)
end
panel.Visible=false
local input=game:GetService("UserInputService")
local placement=Vector2.new(.13,.47)
local function placeBadge(point)
    local v=gui.AbsoluteSize
    if v.X<=0 or v.Y<=0 then return end
    local margin=badge.AbsoluteSize/2+Vector2.new(6,6)
    local x=math.clamp(point.X,math.min(v.X/2,margin.X),math.max(v.X/2,v.X-margin.X))
    local y=math.clamp(point.Y,math.min(v.Y/2,margin.Y),math.max(v.Y/2,v.Y-margin.Y))
    placement=Vector2.new(x/v.X,y/v.Y)
    badge.Position=UDim2.fromScale(placement.X,placement.Y)
end
local function fitBadge() placeBadge(placement*gui.AbsoluteSize) end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBadge)
fitBadge()
local tween=game:GetService("TweenService")
local transitioning=false
local function switchPanel(open)
    if transitioning then return end
    transitioning=true
    local alpha=open and (panel:GetAttribute("PanelAlpha") or .10) or panel.BackgroundTransparency
    badge.Visible=false
    if open then panel.BackgroundTransparency=1;panel.Visible=true end
    local animation=tween:Create(panel,TweenInfo.new(.15),{BackgroundTransparency=open and alpha or 1,
        Position=UDim2.fromScale(.5,open and .5 or .51)})
    animation:Play()
    animation.Completed:Once(function()
        panel.Visible=open;badge.Visible=not open;transitioning=false
    end)
end
label(panel,"–",659,12,24,25,14,muted,true).Activated:Connect(function() switchPanel(false) end)
local gesture
badge.InputBegan:Connect(function(evt)
    local mouse=evt.UserInputType==Enum.UserInputType.MouseButton1
    if gesture or transitioning or (not mouse and evt.UserInputType~=Enum.UserInputType.Touch) then return end
    gesture={input=evt,mouse=mouse,start=Vector2.new(evt.Position.X,evt.Position.Y),
        origin=placement*gui.AbsoluteSize,dragging=false}
end)
local function updateGesture(evt)
    local delta=Vector2.new(evt.Position.X,evt.Position.Y)-gesture.start
    if delta.Magnitude>=7 then gesture.dragging=true end
    if gesture.dragging then placeBadge(gesture.origin+delta) end
end
local badgeMove=input.InputChanged:Connect(function(evt)
    if gesture and (evt==gesture.input or gesture.mouse and evt.UserInputType==Enum.UserInputType.MouseMovement) then
        updateGesture(evt)
    end
end)
local badgeEnd=input.InputEnded:Connect(function(evt)
    if not gesture or not (evt==gesture.input or gesture.mouse and evt.UserInputType==Enum.UserInputType.MouseButton1) then return end
    if evt.UserInputState==Enum.UserInputState.Cancel then gesture=nil;return end
    updateGesture(evt)
    local tap=not gesture.dragging
    gesture=nil
    if tap then switchPanel(true) end
end)
local badgeFocus=input.WindowFocusReleased:Connect(function() gesture=nil end)
gui.Destroying:Connect(function() badgeMove:Disconnect();badgeEnd:Disconnect();badgeFocus:Disconnect() end)
label(panel,"×",690,12,25,25,14,muted,true).Activated:Connect(function() gui:Destroy() end)
local pages,buttons,columns,cards={},{},{},{}
local names={"Combat","Detections","Automation","Cosmetics","World","Utility","Config","Clonar"}
local descriptions={"Parry and spam","Ability Detections","Queue, rewards and AI play","Skins, trails and streaks","","","","Análise de código Luau"}
local icons={"⚔","♢","▣","✧","◎","⚒","⚙","≡"}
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
    local y=({86,119,153,216,250,313,347,380})[i]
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
local http=game:GetService("HttpService")
local values={}
local file="Mist-BladeBall-v1.json"
local saved={}
if type(readfile)=="function" then
    local ok,data=pcall(function() return http:JSONDecode(readfile(file)) end)
    if ok and type(data)=="table" then saved=data end
end
local drag
local function stopDrag()
    if drag then drag.page.ScrollingEnabled=true;drag=nil end
end
local moved=input.InputChanged:Connect(function(evt)
    if drag and (evt==drag.input or drag.mouse and evt.UserInputType==Enum.UserInputType.MouseMovement) then
        drag.move(evt.Position.X)
    end
end)
local ended=input.InputEnded:Connect(function(evt)
    if drag and (evt==drag.input or drag.mouse and evt.UserInputType==Enum.UserInputType.MouseButton1) then stopDrag() end
end)
local lost=input.WindowFocusReleased:Connect(stopDrag)
gui.Destroying:Connect(function() moved:Disconnect();ended:Disconnect();lost:Disconnect() end)
local ranges={
    ["Menu scale"]={65,150,1,"%"},
    ["Menu transparency"]={0,85,1,"%"},
    ["Parry Accuracy"]={0,100,1,"%"},
    ["Accuracy Range"]={1,100,1,"%"},
    ["Spam Threshold"]={0,6,1},["Parry Count"]={1,10,1},
    ["Lifetime"]={.05,4,.05," s"},["Width"]={0,5,.05},["Trail Count"]={1,20,1},
    ["Transparency"]={0,1,.01},["Rainbow Speed"]={0,3,.05,"x"},
    ["Strafe Bias"]={-100,100,1},["Pace Multiplier"]={0,200,1,"%"},
    ["Antecedência"]={100,300,1," ms"}
}
local colors={Cyan=rgb(72,195,255),Pink=rgb(244,57,142),Purple=rgb(128,83,247)}
local choices={["Curve Type"]={"Camera","Linear","Random"},["Timing"]={"Legit","Early","Late"},
    ["Court Position"]={"Outer Ring","Center","Inner Ring"},["Temperament"]={"Steady","Aggressive","Defensive"},
    ["Preferred Mode"]={"Any","Ranked","Classic"},["Ranked Queue"]={"FFA","Duos"},
    ["Quick Color"]={"cyan","pink","purple"},["Parry Method"]={"Remote","Input"}}
local enabled,window=false,180
local function apply(name,v)
    if name=="Menu scale" then menuScale=v/100;resize()
    elseif name=="Menu transparency" then
        panel:SetAttribute("PanelAlpha",v/100)
        panel.BackgroundTransparency=v/100
        for _,c in ipairs(cards) do c.frame.BackgroundTransparency=math.clamp(v/100+.02,0,.9) end
    elseif name=="Antecedência" then window=v
    elseif name=="Aviso de parry" then enabled=v end
end
local function controls(tab,col,title,spec)
    local f=card(tab,col,title)
    for i,entry in ipairs(spec) do
        local name,default=entry[1],entry[2]
        local key=tab.."/"..title.."/"..name
        local v=default
        if type(saved[key])==type(default) then v=saved[key] end
        local r=label(f,name,0,0,228,type(default)=="number" and 42 or 29,11)
        r.LayoutOrder=i
        local function set(value) values[key]=value;apply(name,value) end
        local function field(text,x,w,onEdit)
            local t=make("TextBox",{Text=text,Size=UDim2.fromOffset(w,21),Position=UDim2.fromOffset(x,4),
                Font=Enum.Font.GothamMedium,TextSize=10,TextColor3=ink,ClearTextOnFocus=false,
                BackgroundColor3=rgb(29,36,44),BorderSizePixel=0},r)
            make("UICorner",{CornerRadius=UDim.new(0,8)},t)
            t.FocusLost:Connect(function() onEdit(t.Text) end)
        end
        if type(default)=="number" then
            local range=ranges[name] or {0,100,1}
            local lo,hi,step=range[1],range[2],range[3]
            local bar=box(r,0,32,228,5,rgb(36,42,50),0,3)
            local fill=box(bar,0,0,0,5,accent,0,3)
            local knob=box(bar,0,-2,9,9,ink,0,5)
            knob.AnchorPoint=Vector2.new(.5,0)
            local number=label(r,"",152,0,76,20,10,ink)
            number.TextXAlignment=Enum.TextXAlignment.Right
            local function update(n)
                n=math.clamp(lo+math.round((n-lo)/step)*step,lo,hi)
                local ratio=(n-lo)/(hi-lo)
                fill.Size=UDim2.fromScale(ratio,1);knob.Position=UDim2.new(ratio,0,0,-2)
                number.Text=tostring(math.round(n*100)/100)..(range[4] or "")
                set(n)
            end
            update(v)
            local hit=label(r,"",0,19,228,23,10,ink,true)
            hit.InputBegan:Connect(function(evt)
                local mouse=evt.UserInputType==Enum.UserInputType.MouseButton1
                if not mouse and evt.UserInputType~=Enum.UserInputType.Touch then return end
                stopDrag()
                local page=f:FindFirstAncestorWhichIsA("ScrollingFrame")
                local function move(x)
                    update(lo+math.clamp((x-bar.AbsolutePosition.X)/math.max(1,bar.AbsoluteSize.X),0,1)*(hi-lo))
                end
                drag={page=page,input=evt,mouse=mouse,move=move}
                page.ScrollingEnabled=false;move(evt.Position.X)
            end)
        elseif type(default)=="boolean" then
            local track=box(r,192,5,36,20,accent,0,11)
            local knob=box(track,0,3,14,14,ink,0,8)
            local function toggle(value)
                set(value);track.BackgroundColor3=value and accent or rgb(46,57,71)
                tween:Create(knob,TweenInfo.new(.12),{Position=UDim2.fromOffset(value and 18 or 3,3)}):Play()
            end
            toggle(v)
            label(r,"",0,0,228,29,10,ink,true).Activated:Connect(function() toggle(not values[key]) end)
            if entry[3] then
                local bind=key.."/key"
                values[bind]=type(saved[bind])=="string" and saved[bind] or entry[3]
                field(values[bind],148,40,function(text) values[bind]=text end)
            end
        elseif default then
            local palette=colors[default] and {"Cyan","Pink","Purple"}
            local options=palette or choices[name]
            if options then
                local pill=box(r,palette and 199 or 114,4,palette and 29 or 114,21,rgb(29,36,44),0,8)
                local b=label(pill,"",0,0,palette and 29 or 114,21,10,ink,true)
                b.TextXAlignment=Enum.TextXAlignment.Center
                local idx=table.find(options,v) or 1
                local function show()
                    set(options[idx])
                    if palette then pill.BackgroundColor3=colors[options[idx]] else b.Text=options[idx].."  ▾" end
                end
                show();b.Activated:Connect(function() idx=idx%#options+1;show() end)
            else
                set(v);field(v,114,114,set)
            end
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
local model,hand,offset
local swords,index={},1
target=card("Combat",1,"Timing")
local status=row("Aviso de parry desligado")
local lastParry=row("Última defesa: aguardando")
local animatorLink,descendantLink
local function detachParry()
    if animatorLink then animatorLink:Disconnect();animatorLink=nil end
    if descendantLink then descendantLink:Disconnect();descendantLink=nil end
end
local function watchParry(character)
    detachParry()
    local function attach(obj)
        if not obj:IsA("Animator") or not obj.Parent or not obj.Parent:IsA("Humanoid") or obj.Parent.Parent~=character then return end
        if animatorLink then animatorLink:Disconnect() end
        animatorLink=obj.AnimationPlayed:Connect(function(track)
            if track.Name=="SuccessParry" then
                lastParry.Text="SuccessParry observado · "..os.date("%H:%M:%S")
            end
        end)
    end
    descendantLink=character.DescendantAdded:Connect(attach)
    for _,obj in ipairs(character:GetDescendants()) do attach(obj) end
end
local onSpawn=player.CharacterAdded:Connect(watchParry)
local onLeave=player.CharacterRemoving:Connect(detachParry)
if player.Character then watchParry(player.Character) end
gui.Destroying:Connect(function() onSpawn:Disconnect();onLeave:Disconnect();detachParry() end)

controls("Combat",1,"Avisos",{{"Aviso de parry",false},{"Antecedência",180}})
target=card("Cosmetics",1,"Espadas")
local info=row("Espadas / catálogo local")
local hiddenParts={}
local swordAdded
local function clear()
    if swordAdded then swordAdded:Disconnect();swordAdded=nil end
    for part,original in pairs(hiddenParts) do
        if part.Parent and part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=original end
    end
    table.clear(hiddenParts)
    if model then model:Destroy();model=nil end
end
local function hideBaseSword(character)
    local function hide(part)
        if not part:IsA("BasePart") or hiddenParts[part]~=nil then return end
        local sword=part:FindFirstAncestor("Base Sword")
        if sword and sword:IsA("Model") and sword:IsDescendantOf(character) then
            hiddenParts[part]=part.LocalTransparencyModifier
            part.LocalTransparencyModifier=1
        end
    end
    swordAdded=character.DescendantAdded:Connect(hide)
    for _,part in ipairs(character:GetDescendants()) do hide(part) end
end
local characterLeaving=player.CharacterRemoving:Connect(clear)
gui.Destroying:Connect(function() characterLeaving:Disconnect() end)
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
    hideBaseSword(char)
    info.Text="Prévia equipada · "..src.Name
end)
row("Remover prévia",clear)
target=card("Config",1,"Panel")
local saveStatus=row("")
row("Salvar configurações",function()
    local ok=pcall(function() writefile(file,http:JSONEncode(values)) end)
    saveStatus.Text=ok and "Salvo · carregamento automático" or "Gravação de arquivo indisponível"
end)
controls("Config",2,"Appearance",{{"Menu scale",100},{"Menu transparency",10}})
row("Fechar painel",function()gui:Destroy()end)
local trailParts={}
local function removeTrail()
    for _,part in ipairs(trailParts) do part:Destroy() end
    table.clear(trailParts)
end
gui.Destroying:Connect(removeTrail)
local trailPrefix="Cosmetics/Player Trail/"
local function updateTrail()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not values[trailPrefix.."Player Trail"] or not root then
        if trailParts[1] then removeTrail() end
        return
    end
    if not trailParts[1] or trailParts[1].Parent~=root then
        removeTrail()
        local left=make("Attachment",{},root)
        local right=make("Attachment",{},root)
        trailParts={left,right,make("Trail",{Attachment0=left,Attachment1=right,FaceCamera=true},root)}
    end
    local width=values[trailPrefix.."Width"]/2
    trailParts[1].Position=Vector3.new(-width,0,0)
    trailParts[2].Position=Vector3.new(width,0,0)
    trailParts[3].Lifetime=values[trailPrefix.."Lifetime"]
    local color=colors[values[trailPrefix.."Color"]]
    if values[trailPrefix.."Rainbow"] then color=Color3.fromHSV(os.clock()*.18%1,.8,1) end
    trailParts[3].Color=ColorSequence.new(color)
end
-- Preserve line numbers while masking comments and literals in pasted Luau.
local function declarations(source)
    local pieces={}
    local i,start=1,1
    while i<=#source do
        local c=source:sub(i,i)
        local comment=source:sub(i,i+1)=="--"
        local at=comment and i+2 or i
        local finish
        if source:sub(at,at)=="[" then
            local first,last,equals=source:find("^%[(=*)%[",at)
            if first==at then
                local _,closing=source:find("]"..equals.."]",last+1,true)
                finish=closing or #source
            end
        end
        if not finish and comment then
            finish=(source:find("\n",at,true) or (#source+1))-1
        elseif not finish and (c=="'" or c=='"' or c=="`") then
            local j=i+1
            while j<=#source do
                local ch=source:sub(j,j)
                if ch==c then j=j+1;break end
                j=j+(ch=="\\" and 2 or 1)
            end
            finish=math.min(j-1,#source)
        end
        if finish then
            pieces[#pieces+1]=source:sub(start,i-1)
            pieces[#pieces+1]=source:sub(i,finish):gsub("[^\n]"," ")
            i=finish+1;start=i
        else i=i+1 end
    end
    pieces[#pieces+1]=source:sub(start)
    local code=table.concat(pieces)
    local hits={}
    for _,pattern in ipairs({"()%f[%w_]function%s+([%a_][%w_%.:]*)%s*%(",
        "()%f[%w_]([%a_][%w_%.]*)%s*=%s*function%s*%("}) do
        for pos,name in code:gmatch(pattern) do hits[#hits+1]={pos=pos,name=name} end
    end
    table.sort(hits,function(a,b)return a.pos<b.pos end)
    local lines={}
    local line,previous=1,1
    for _,hit in ipairs(hits) do
        local _,count=code:sub(previous,hit.pos-1):gsub("\n","")
        line=line+count;previous=hit.pos
        lines[#lines+1]=string.format("L%d  %s",line,hit.name)
    end
    return lines
end
target=card("Clonar",1,"Código-fonte")
local function sourceBox(holder,placeholder)
    local t=make("TextBox",{Size=UDim2.fromOffset(228,146),LayoutOrder=2,Text="",PlaceholderText=placeholder,
        MultiLine=true,ClearTextOnFocus=false,TextWrapped=true,ClipsDescendants=true,TextSize=11,Font=Enum.Font.Code,
        TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
        BackgroundColor3=rgb(24,29,35),TextColor3=ink,BorderSizePixel=0},holder)
    return t
end
local sourceInput=sourceBox(target,"Cole aqui o código Luau do outro painel")
local result=card("Clonar",2,"Funções encontradas")
local report=sourceBox(result,"O resultado aparece aqui")
report.AutomaticSize=Enum.AutomaticSize.Y
local note=row("Aguardando código")
row("Analisar funções",function()
    local source=sourceInput.Text
    report.Text=""
    if #source==0 then note.Text="Cole o código primeiro";return end
    if #source>512000 then note.Text="Analise em partes de até 500 KB";return end
    local lines=declarations(source)
    note.Text=tostring(#lines).." declarações encontradas"
    report.Text=#lines>0 and table.concat(lines,"\n") or "Nenhuma declaração nomeada. Se colou um loadstring, use o código-fonte do arquivo que ele carrega."
end)

target=card("Clonar",1,"Observar personagem")
local captureStatus=row("Gravação parada")
local captureOutput=sourceBox(card("Clonar",2,"Relatório da sessão"),"O relatório aparece ao parar")
local recording=false
local captureLines,sessionLinks,avatarLinks={},{},{}
local startedAt,omitted=0,0
local burst,burstAt={},-1
local movement={}
local fullReport=""
local modelEvents={}
local partLinks={}
local function disconnectAll(links)
    for _,link in ipairs(links) do link:Disconnect() end
    table.clear(links)
end
local function record(message,group)
    if not recording then return end
    local elapsed=os.clock()-startedAt
    local bucket=math.floor(elapsed*10)
    if bucket~=burstAt then burst={};burstAt=bucket end
    local existing=group and burst[message]
    if existing then existing.count=existing.count+1;return end
    if #captureLines>=3000 then omitted=omitted+1;return end
    local entry={text=string.format("%6.2fs  %s",elapsed,message),count=1}
    captureLines[#captureLines+1]=entry
    if group then burst[message]=entry end
end
local function clearPartLinks()
    for _,links in pairs(partLinks) do disconnectAll(links) end
    table.clear(partLinks)
end
local function markModel(obj,action,path)
    if (obj.ClassName=="Model" or obj:IsA("Tool")) and #modelEvents<3000 then
        table.insert(modelEvents,string.format("%6.2fs  %s · %s",os.clock()-startedAt,action,path))
    end
end
local function watchAvatar(character)
    disconnectAll(avatarLinks);clearPartLinks()
    if not character then record("Aguardando personagem");return end
    local watched={}
    local function describe(obj)
        local path={}
        local node=obj
        while node and node~=character and #path<8 do
            table.insert(path,1,node.Name:sub(1,64))
            node=node.Parent
        end
        return obj.ClassName.." "..table.concat(path,"/")
    end
    local function inspect(obj,initial)
        markModel(obj,initial and "Presente" or "Entrou",describe(obj))
        if obj:IsA("MeshPart") and not partLinks[obj] then
            local function visible() return obj.Transparency<1 and obj.LocalTransparencyModifier<1 end
            local last=visible()
            local function changed()
                local nextVisible=visible()
                if last~=nextVisible then
                    last=nextVisible
                    record((last and "Visível · " or "Oculto · ")..describe(obj))
                end
            end
            partLinks[obj]={obj:GetPropertyChangedSignal("Transparency"):Connect(changed),
                obj:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(changed)}
        end
        if obj:IsA("Animator") and not watched[obj] then
            watched[obj]=true
            avatarLinks[#avatarLinks+1]=obj.AnimationPlayed:Connect(function(track)
                local name=track.Name:sub(1,80)
                if name:match("^AnimProfile_Original_") then
                    movement[name]=(movement[name] or 0)+1
                else record("Animação iniciada · "..name) end
            end)
        end
        if obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("Trail") or obj:IsA("Beam")
            or obj:IsA("ParticleEmitter") or obj:IsA("MeshPart") and not initial then
            record((initial and "Já presente · " or "Apareceu · ")..describe(obj),obj:IsA("ParticleEmitter"))
        end
    end
    for _,obj in ipairs(character:GetDescendants()) do inspect(obj,true) end
    avatarLinks[#avatarLinks+1]=character.DescendantAdded:Connect(function(obj) inspect(obj,false) end)
    avatarLinks[#avatarLinks+1]=character.DescendantRemoving:Connect(function(obj)
        markModel(obj,"Saiu",describe(obj))
        if partLinks[obj] then disconnectAll(partLinks[obj]);partLinks[obj]=nil end
        if obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("MeshPart") or obj:IsA("Trail")
            or obj:IsA("Beam") or obj:IsA("ParticleEmitter") then record("Saiu · "..describe(obj),obj:IsA("ParticleEmitter")) end
    end)
end
local function stopCapture()
    recording=false
    disconnectAll(sessionLinks);disconnectAll(avatarLinks);clearPartLinks()
end
gui.Destroying:Connect(stopCapture)
row("Iniciar nova gravação",function()
    if recording then return end
    captureLines={};modelEvents={};movement={};burst={};burstAt=-1;fullReport="";omitted=0;startedAt=os.clock();recording=true
    captureOutput.Text="";captureStatus.Text="Gravando personagem"
    record("Início");watchAvatar(player.Character)
    sessionLinks[#sessionLinks+1]=player.CharacterAdded:Connect(function(char)
        record("Personagem reapareceu");watchAvatar(char)
    end)
end)
row("Marcar próxima ação",function()
    if recording then record("──── Próxima ação ────") end
end)
row("Parar e gerar relatório",function()
    if not recording then return end
    record("Fim");stopCapture()
    local lines={"Modelos e ferramentas no personagem"}
    for _,event in ipairs(modelEvents) do table.insert(lines,event) end
    table.insert(lines,"Eventos detalhados")
    for _,entry in ipairs(captureLines) do
        table.insert(lines,entry.text..(entry.count>1 and (" ×"..entry.count) or ""))
    end
    local summary={}
    for name,count in pairs(movement) do table.insert(summary,name.." ×"..count) end
    table.sort(summary)
    if #summary>0 then table.insert(lines,"Movimento: "..table.concat(summary,", ")) end
    if omitted>0 then table.insert(lines,("Limite atingido · %d eventos omitidos"):format(omitted)) end
    fullReport=table.concat(lines,"\n")
    captureOutput.Text=table.concat(lines,"\n",1,math.min(50,#lines))
    if #lines>50 then captureOutput.Text=captureOutput.Text.."\n… Use Copiar ou Salvar para o relatório completo." end
    captureStatus.Text="Relatório pronto"
end)
row("Copiar relatório",function()
    if recording or fullReport=="" then return end
    local ok=pcall(function() setclipboard(fullReport) end)
    captureStatus.Text=ok and "Relatório copiado" or "Use Salvar relatório"
end)

row("Salvar relatório .txt",function()
    if recording or fullReport=="" then return end
    local filename="Mist-captura-"..os.date("%Y%m%d-%H%M%S")..".txt"
    local ok=pcall(function() writefile(filename,fullReport) end)
    captureStatus.Text=ok and filename or "Gravação de arquivo indisponível"
end)
local previousPositions=setmetatable({},{__mode="k"})
local frame=Run.RenderStepped:Connect(function(dt)
    updateTrail()
    if model then
        if hand:IsDescendantOf(workspace) then
            local socket=hand:FindFirstChild("RightGripAttachment")
            model:PivotTo((socket and socket:IsA("Attachment") and socket.WorldCFrame or hand.CFrame)*offset)
        else clear() end
    end
    if not enabled then status.Text="Aviso de parry desligado";return end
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

local veil=make("CanvasGroup",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(),BackgroundTransparency=.36,
    BorderSizePixel=0,ZIndex=20,Active=true},gui)
local splash=box(veil,0,0,328,122,rgb(20,26,34),.02,16)
splash.AnchorPoint=Vector2.new(.5,.5);splash.Position=UDim2.fromScale(.5,.5)
make("UIScale",{Scale=scale.Scale},splash)
label(splash,"≋",20,14,35,42,26,accent)
label(splash,"Mist",69,16,100,22,14)
local stage=label(splash,"Loading interface",69,39,180,18,10,muted)
local percent=label(splash,"0%",287,16,40,22,11)
local rail=box(splash,17,72,294,4,rgb(52,61,72),0,3)
local progress=box(rail,0,0,0,4,ink,0,3)
label(splash,"Hide",268,83,48,26,11,ink,true).Activated:Connect(function() veil.Visible=false end)
task.spawn(function()
    for i,text in ipairs({"Loading icons","Loading controls","Ready"}) do
        if not veil.Parent then return end
        stage.Text=text;percent.Text=math.round(i/3*100).."%"
        tween:Create(progress,TweenInfo.new(.23),{Size=UDim2.fromScale(i/3,1)}):Play()
        task.wait(.26)
    end
    if veil.Parent then
        local fade=tween:Create(veil,TweenInfo.new(.25),{GroupTransparency=1})
        fade:Play();fade.Completed:Wait();veil:Destroy()
    end
end)
