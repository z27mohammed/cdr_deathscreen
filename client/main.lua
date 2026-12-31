lib.locale()

local lang = GetConvar('ox:locale', 'en')

local dead = false
local deathAt = 0
local called = false
local helpComing = false    -- a medic was on duty when the call went out
local ems = 0
local respawning = false
local ignoreFrameworkUntil = 0
local callCooldownUntil = 0
local autoRetryAt = 0       -- throttles the bleed-out auto-respawn when the server refuses it
local lastRefusal

local function dbg(...)
    if Config.Debug then print('^5[cdr_deathscreen]^0', ...) end
end

-- qbx_medical respawns a player who holds E for 5 seconds, or whose own timer ends, past this screen, its delay and its fee.
-- Its client exports are the only switch. Found and written by Keith, Crown City RP.
local medicalOff = false
local function medicalRespawn(allow)
    if allow == not medicalOff or GetResourceState('qbx_medical') ~= 'started' then return end
    medicalOff = pcall(function()
        if allow then exports.qbx_medical:AllowRespawn() else exports.qbx_medical:DisableRespawn() end
    end) and not allow
end

-- The page cannot blur the game behind it, only the game can. The fade time is above 0 while anything is blurred:
-- then it belongs to another script and is left alone, ours follows when that one is gone.
local blurred = false
local function blurOn()
    if blurred or respawning or not dead or not Config.BlurBackground or GetScreenblurFadeCurrentTime() > 0.0 then return end
    blurred = true
    TriggerScreenblurFadeIn(800.0)
end

local function blurOff(ms)
    if not blurred then return end
    blurred = false
    if IsScreenblurFadeRunning() then DisableScreenblurFade() end
    TriggerScreenblurFadeOut(ms)
end

-- Keys sent to the NUI (everything the overlay prints)
local uiKeys = {
    'title', 'status_bleeding', 'status_called', 'label_bleed', 'ems_count', 'ems_none',
    'hint_call', 'hint_called', 'hint_calling', 'hint_wait', 'hint_respawn', 'btn_respawn', 'fee_note', 'free',
}

local function uiStrings()
    local t = {}
    for i = 1, #uiKeys do t[uiKeys[i]] = locale(uiKeys[i]) end
    return t
end

local function notify(desc, kind)
    lib.notify({ title = locale('title'), description = desc, type = kind or 'inform' })
end

-- ---------------------------------------------------------------- helpers

--- Asks the server and waits no longer than the given seconds. No answer counts as "no": it must never hold the screen for ever.
local function ask(seconds, name, ...)
    local args, answer = table.pack(...), nil
    CreateThread(function() answer = table.pack(pcall(lib.callback.await, name, false, table.unpack(args, 1, args.n))) end)
    local stop = GetGameTimer() + seconds * 1000
    while not answer and GetGameTimer() < stop do Wait(0) end
    if answer and answer[1] then return table.unpack(answer, 2, answer.n) end
end

-- Medical scripts disable most controls while the player is down
local function pressed(control)
    return IsControlPressed(0, control) or IsDisabledControlPressed(0, control)
end

local function justPressed(control)
    return IsControlJustPressed(0, control) or IsDisabledControlJustPressed(0, control)
end

local function nearestHospital(coords)
    local best, bestDist
    for i = 1, #Config.Hospitals do
        local c = Config.Hospitals[i].coords
        local d = #(coords - vec3(c.x, c.y, c.z))
        if not bestDist or d < bestDist then best, bestDist = i, d end
    end
    return best
end

local function streetName(coords)
    local hash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    return GetStreetNameFromHashKey(hash)
end

local function respawnUnlockIn()
    local left = Config.RespawnDelay - (GetGameTimer() - deathAt) / 1000
    if Config.RespawnIfNoEMS and ems == 0 then return 0 end
    return math.max(0, left)
end

local function bleedLeft()
    return math.max(0, Config.BleedoutTime - (GetGameTimer() - deathAt) / 1000)
end

-- ---------------------------------------------------------------- dispatch (client-side senders)

local function sendDispatch(mode, coords)
    local street = streetName(coords)
    local title, msg = locale('dispatch_title'), locale('dispatch_msg', street)
    if mode == 'ps-dispatch' then
        TriggerServerEvent('ps-dispatch:server:notify', {
            dispatchcodename = 'civdown', dispatchCode = '10-47', codeName = 'civdown', code = '10-47',
            priority = 1, jobs = { 'ems' }, coords = coords, street = street, message = msg,
            dispatchMessage = title, firstStreet = street, alertTime = 10, origin = coords,
            icon = 'fas fa-user-injured', blipSprite = 153, blipColour = 1, blipScale = 1.2, blipLength = 2,
        })
    elseif mode == 'cd_dispatch' then
        TriggerServerEvent('cd_dispatch:AddNotification', {
            job_table = Config.EMSJobs, coords = coords, title = '10-47 - ' .. title, message = msg,
            flash = 0, unique_id = tostring(math.random(1000000, 9999999)),
            blip = { sprite = 153, scale = 1.2, colour = 1, flashes = false, text = title, time = 5, radius = 0 },
        })
    elseif mode == 'qs-dispatch' then
        TriggerServerEvent('qs-dispatch:server:CreateDispatchCall', {
            job = Config.EMSJobs, callLocation = coords, callCode = { code = '10-47', snippet = title },
            message = msg, flashes = false,
            blip = { sprite = 153, scale = 1.3, colour = 1, flashes = true, text = title, time = 20000 },
        })
    end
end

local function callMedic()
    if called or respawning then return end
    if GetGameTimer() < callCooldownUntil then return end
    callCooldownUntil = GetGameTimer() + 3000
    SendNUIMessage({ action = 'calling' })
    local coords = GetEntityCoords(cache.ped)
    local ok, mode, count = ask(10, 'cdr_deathscreen:call', coords)
    if not ok then
        SendNUIMessage({ action = 'callFailed' })
        notify(locale(mode or 'invalid'), 'error')
        return
    end
    if mode ~= 'fallback' then sendDispatch(mode, coords) end
    called = true
    callCooldownUntil = GetGameTimer() + Config.CallCooldown * 1000     -- the server refuses a call before that
    ems = tonumber(count) or ems
    helpComing = ems > 0
    if helpComing then notify(locale('call_sent'), 'success') else notify(locale('ems_none'), 'warning') end
    SendNUIMessage({ action = 'called', help = helpComing })
end

-- Built-in alert for EMS players when no dispatch resource is running
RegisterNetEvent('cdr_deathscreen:client:alert', function(coords)
    if type(coords) ~= 'vector3' then return end
    notify(locale('alert_notify', streetName(coords)), 'warning')
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 153)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.1)
    SetBlipFlashes(blip, true)
    SetBlipRoute(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(locale('dispatch_title'))
    EndTextCommandSetBlipName(blip)
    SetTimeout(Config.FallbackBlipSeconds * 1000, function()
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end)
end)

-- ---------------------------------------------------------------- respawn

local function respawn(auto)
    if not dead or respawning then return end
    if auto and GetGameTimer() < autoRetryAt then return end
    if respawnUnlockIn() > 0 and bleedLeft() > 0 then return end
    respawning = true
    local idx = nearestHospital(GetEntityCoords(cache.ped))
    local ok, result = ask(60, 'cdr_deathscreen:respawn', idx)
    if not ok then
        respawning = false
        if auto then
            autoRetryAt = GetGameTimer() + 10000
            if lastRefusal == result then return end -- same reason again: stay quiet
        end
        lastRefusal = result
        notify(locale(result or 'invalid'), 'error')
        return
    end
    lastRefusal = nil

    local h = Config.Hospitals[idx]
    DoScreenFadeOut(600)
    -- the revive of esx_ambulancejob fades at the same time and may brighten the screen again before we saw it black
    local black = GetGameTimer() + 1500
    while not IsScreenFadedOut() and GetGameTimer() < black do Wait(0) end
    SendNUIMessage({ action = 'hide' })
    blurOff(400.0)
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)

    local c = h.coords
    RequestCollisionAtCoord(c.x, c.y, c.z)
    NetworkResurrectLocalPlayer(c.x, c.y, c.z, c.w, true, false)
    local ped = PlayerPedId()
    SetEntityCoordsNoOffset(ped, c.x, c.y, c.z, false, false, false)
    SetEntityHeading(ped, c.w)
    ClearPedTasksImmediately(ped)
    ClearPedBloodDamage(ped)
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    FreezeEntityPosition(ped, false)
    local t = GetGameTimer() + 4000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < t do Wait(50) end
    Wait(400)
    -- a framework's revive may have put the player back where they died
    if #(GetEntityCoords(PlayerPedId()) - vec3(c.x, c.y, c.z)) > 10.0 then
        SetEntityCoordsNoOffset(PlayerPedId(), c.x, c.y, c.z, false, false, false)
        SetEntityHeading(PlayerPedId(), c.w)
    end
    DoScreenFadeIn(800)

    ignoreFrameworkUntil = GetGameTimer() + 5000
    dead = false
    respawning = false
    medicalRespawn(true)
    TriggerServerEvent('cdr_deathscreen:server:revived')
    notify(locale('respawned', h.name), 'success')
    if tonumber(result) and result > 0 then notify(locale('fee_paid', result), 'inform') end
end

RegisterNUICallback('respawn', function(_, cb)
    cb('ok')
    respawn()
end)

-- ---------------------------------------------------------------- death / revive

local function refreshEms()
    local count = ask(5, 'cdr_deathscreen:ems')
    if type(count) == 'number' then ems = count end
end

local function holdLoop()
    CreateThread(function()
        local holdStart
        local lastEms = 0
        local lastTick = 0
        while dead do
            Wait(0)
            local now = GetGameTimer()
            if not respawning then
                if not called and pressed(Config.Keys.call) then
                    holdStart = holdStart or now
                    SendNUIMessage({ action = 'hold', progress = math.min(1, (now - holdStart) / Config.CallHoldTime) })
                    if now - holdStart >= Config.CallHoldTime then
                        holdStart = nil
                        SendNUIMessage({ action = 'hold', progress = 0 })
                        callMedic()
                    end
                elseif holdStart then
                    holdStart = nil
                    SendNUIMessage({ action = 'hold', progress = 0 })
                end
                if justPressed(Config.Keys.respawn) then respawn() end
            end
            if now - lastTick >= 200 then
                lastTick = now
                if ems == 0 then helpComing = false end
                -- the medic who is on duty now knows nothing of the call: the player may call again
                if called and not helpComing and ems > 0 and now >= callCooldownUntil then called = false end
                SendNUIMessage({
                    action = 'tick', bleed = bleedLeft(), unlock = respawnUnlockIn(),
                    ems = ems, called = called, help = helpComing,
                })
                blurOn()
                if bleedLeft() <= 0 and not respawning then respawn(true) end
            end
            if now - lastEms >= 15000 then
                lastEms = now
                CreateThread(refreshEms)
            end
        end
    end)
end

local function onDeath()
    dead = true
    deathAt = GetGameTimer()
    called = false
    helpComing = false
    respawning = false
    callCooldownUntil = 0
    autoRetryAt = 0
    lastRefusal = nil
    dbg('death')
    TriggerServerEvent('cdr_deathscreen:server:died')
    medicalRespawn(false)
    SendNUIMessage({
        action = 'show', lang = lang, rtl = lang == 'ar', strings = uiStrings(),
        accent = Config.AccentColor,
        bleedTotal = Config.BleedoutTime, delay = Config.RespawnDelay, fee = Config.RespawnFee,
        callKey = Config.Keys.callLabel, respawnKey = Config.Keys.respawnLabel,
    })
    blurOn()
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    CreateThread(function()
        refreshEms()
        holdLoop()
    end)
end

local function onRevive()
    medicalRespawn(true)
    dead = false
    dbg('revived')
    SendNUIMessage({ action = 'hide' })
    blurOff(400.0)
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    TriggerServerEvent('cdr_deathscreen:server:revived')
end

CreateThread(function()
    while not Bridge.IsLoaded() do Wait(1000) end
    local aliveSince
    while true do
        local now = GetGameTimer()
        -- esx_death (ESX 1.16 and newer) draws its own screen on the same keys: stay out of its way
        local isDead = GetResourceState('esx_death') ~= 'started' and Bridge.IsDead(now < ignoreFrameworkUntil)
        if isDead then
            aliveSince = nil
            if not dead and not respawning then onDeath() end
        elseif dead and not respawning then
            -- Medical scripts resurrect the ped a moment before they flag the player as down. One second alive = revived.
            aliveSince = aliveSince or now
            if now - aliveSince >= 1000 then
                aliveSince = nil
                onRevive()
            end
        end
        Wait(250)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == 'qbx_medical' then medicalOff = false end
    if res ~= GetCurrentResourceName() then return end
    medicalRespawn(true)
    blurOff(0.0)
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end)
