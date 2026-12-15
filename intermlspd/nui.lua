local display = false
local npc

local function SetDisplay(bool)
    display = bool
    SetNuiFocus(bool, bool)
    SendNUIMessage({
        type = "ui",
        status = bool,
    })
end

RegisterNUICallback("exit", function(_, cb)
    SetDisplay(false)
    cb({ ok = true })
end)

RegisterNUICallback("main", function(data, cb)
    if type(data) ~= "table" or type(data.text) ~= "string" then
        cb({ ok = false })
        return
    end
    TriggerServerEvent("nakesh:send", data.text)
    SetDisplay(false)
    cb({ ok = true })
end)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if display then SetNuiFocus(false, false) end
    if npc and DoesEntityExist(npc) then DeleteEntity(npc) end
end)

Citizen.CreateThread(function()
    while true do
        if display then
            Citizen.Wait(0)
            DisableControlAction(0, 1, display) -- LookLeftRight
            DisableControlAction(0, 2, display) -- LookUpDown
            DisableControlAction(0, 142, display) -- MeleeAttackAlternate
            DisableControlAction(0, 18, display) -- Enter
            DisableControlAction(0, 322, display) -- ESC
            DisableControlAction(0, 106, true) -- VehicleMouseControlOverride
        else
            Citizen.Wait(100)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
	local ped = PlayerPedId()
        Citizen.Wait(1)
            if GetDistanceBetweenCoords(GetEntityCoords(ped),  Config.StandX ,Config.StandY ,Config.StandZ, true) < 2 then-- PED Position
                    if IsControlJustReleased(1, 51) then
                        SetDisplay(not display)
                    end
        end
    end
 end)

Citizen.CreateThread(function()
    local hash = GetHashKey(Config.Ped)
    if not IsModelInCdimage(hash) or not IsModelAPed(hash) then return end

    if not HasModelLoaded(hash) then
        RequestModel(hash)
        Citizen.Wait(100)
    end

    local deadline = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < deadline do
        Citizen.Wait(0)
    end

    if HasModelLoaded(hash) then
        npc = CreatePed(6, hash,  Config.StandX ,Config.StandY ,Config.StandZ-1, Config.Heading, false, false) -- PED Position
        SetModelAsNoLongerNeeded(hash)
        if npc == 0 then return end
        SetEntityInvincible(npc, true)
        FreezeEntityPosition(npc, true)
        SetPedDiesWhenInjured(npc, false)
        SetPedCanRagdollFromPlayerImpact(npc, false)
        SetPedCanRagdoll(npc, false)
        SetEntityAsMissionEntity(npc, true, true)
        SetEntityDynamic(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
    end
end)
