-- Script em ServerScriptService. Instale também ServerPanel.client.lua.
local Players = game:GetService("Players")
local Teleports = game:GetService("TeleportService")
local Storage = game:GetService("ReplicatedStorage")
local studio = game:GetService("RunService"):IsStudio()

local function valid(id)
    return type(id) == "string" and #id == 36
        and id:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") ~= nil
end

local remote = Instance.new("RemoteEvent")
remote.Name = "KiyotoServers"
local public = not studio and game.PrivateServerId == "" and valid(game.JobId)
remote:SetAttribute("PublicJobId", public and game.JobId or "")
local pending, last = {}, {}

local function reply(player, message)
    if player.Parent == Players then
        remote:FireClient(player, message)
    end
end

Players.PlayerRemoving:Connect(function(player)
    pending[player], last[player] = nil, nil
end)

Teleports.TeleportInitFailed:Connect(function(player, result, _, place, options)
    local request = pending[player]
    if not request or place ~= game.PlaceId then return end
    if options and options.ServerInstanceId ~= request.id then return end
    pending[player] = nil
    local messages = {
        [Enum.TeleportResult.GameFull] = "Servidor cheio.",
        [Enum.TeleportResult.Unauthorized] = "Sua conta não tem acesso.",
        [Enum.TeleportResult.GameEnded] = "A sala foi encerrada.",
        [Enum.TeleportResult.GameNotFound] = "Sala não encontrada.",
    }
    reply(player, messages[result] or "Falha na conexão. Tente novamente.")
end)

remote.OnServerEvent:Connect(function(player, id)
    if pending[player] then return end
    local now = os.clock()
    if last[player] and now - last[player] < 3 then
        reply(player, "Aguarde três segundos.")
        return
    end
    last[player] = now
    if not public then
        reply(player, "Entre em uma sala pública no Roblox.")
        return
    end
    if not valid(id) then
        reply(player, "Cole o JobId completo, com 36 caracteres.")
        return
    end
    id = id:lower()
    if id == game.JobId:lower() then
        reply(player, "Você já está nessa sala.")
        return
    end
    local request = {id = id}
    pending[player] = request
    local options = Instance.new("TeleportOptions")
    options.ServerInstanceId = id
    task.delay(20, function()
        if pending[player] == request then
            pending[player] = nil
            reply(player, "Sem confirmação. Confira o ID e a conexão.")
        end
    end)
    local ok = pcall(function()
        Teleports:TeleportAsync(game.PlaceId, {player}, options)
    end)
    if not ok and pending[player] == request then
        pending[player] = nil
        reply(player, "Não foi possível entrar. Verifique a sala e o acesso.")
    end
end)
remote.Parent = Storage
