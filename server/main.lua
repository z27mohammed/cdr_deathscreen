-- cdr_deathscreen server: validates respawns (delay, fee), counts EMS, routes the medic call.
local deaths = {}       -- [src] = GetGameTimer() when the client reported its death
local lastCall = {}     -- [src] = os.time() of the last medic call
local busy = {}         -- [src] = true while a respawn is being processed

local function dbg(...)
    if Config.Debug then print('^5[cdr_deathscreen]^0', ...) end
end

local DISPATCH = { 'ps-dispatch', 'cd_dispatch', 'qs-dispatch' }

---@return string mode 'ps-dispatch' | 'cd_dispatch' | 'qs-dispatch' | 'fallback'
local function dispatchMode()
    local want = Config.Dispatch
    if want == 'none' then return 'fallback' end
    if want ~= 'auto' then
        return GetResourceState(want) == 'started' and want or 'fallback'
    end
    for i = 1, #DISPATCH do
        if GetResourceState(DISPATCH[i]) == 'started' then return DISPATCH[i] end
    end
    return 'fallback'
end

AddEventHandler('playerDropped', function()
    deaths[source] = nil
    lastCall[source] = nil
    busy[source] = nil
end)

RegisterNetEvent('cdr_deathscreen:server:died', function()
    deaths[source] = GetGameTimer()
    dbg(('player %s died'):format(source))
end)

RegisterNetEvent('cdr_deathscreen:server:revived', function()
    deaths[source] = nil
end)

lib.callback.register('cdr_deathscreen:ems', function()
    local count = Bridge.GetEMS()
    return count
end)

-- Medic call. Returns ok, mode (which dispatch the client must use, or 'fallback' = handled here), ems on duty.
lib.callback.register('cdr_deathscreen:call', function(source, coords)
    if not deaths[source] then return false, 'not_dead' end
    local now = os.time()
    if lastCall[source] and now - lastCall[source] < Config.CallCooldown then return false, 'call_cooldown' end
    lastCall[source] = now

    local count, list = Bridge.GetEMS()
    local mode = dispatchMode()
    if mode == 'fallback' then
        local pos = type(coords) == 'vector3' and coords or GetEntityCoords(GetPlayerPed(source))
        for i = 1, #list do
            TriggerClientEvent('cdr_deathscreen:client:alert', list[i], pos)
        end
    end
    return true, mode, count
end)

-- Respawn. Returns ok, reason-or-fee-paid
lib.callback.register('cdr_deathscreen:respawn', function(source, index)
    if busy[source] then return false, 'invalid' end
    local diedAt = deaths[source]
    if not diedAt then return false, 'not_dead' end
    if type(index) ~= 'number' or not Config.Hospitals[index] then return false, 'invalid' end

    -- Asked on the server, so a spoofed "died" report does not buy a free teleport.
    if not Bridge.IsDown(source) then return false, 'not_dead' end

    local elapsed = (GetGameTimer() - diedAt) / 1000
    local ready = elapsed >= Config.RespawnDelay - 1
    if not ready and Config.RespawnIfNoEMS and Bridge.GetEMS() == 0 then ready = true end
    if not ready then return false, 'too_early' end

    busy[source] = true
    local fee = tonumber(Config.RespawnFee) or 0
    local paid = 0
    if fee > 0 then
        local first = Config.FeeAccount == 'cash' and 'cash' or 'bank'
        local second = first == 'cash' and 'bank' or 'cash'
        if Bridge.RemoveMoney(source, first, fee) or Bridge.RemoveMoney(source, second, fee) then
            paid = fee
        elseif not Config.RespawnIfBroke then
            busy[source] = nil
            return false, 'no_funds'
        end
    end

    deaths[source] = nil
    Bridge.Revive(source)
    busy[source] = nil
    return true, paid
end)

CreateThread(function()
    Wait(10000)
    if GetResourceState('esx_death') == 'started' then
        print('^3[cdr_deathscreen] esx_death is running and draws its own death screen, so cdr_deathscreen stays off. Two screens would share the same keys.^0')
    end
end)
