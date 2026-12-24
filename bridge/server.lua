-- Server framework bridge: Qbox (qbx_core), QBCore (qb-core), ESX (es_extended). Detected at start.
Bridge = {}

local framework = 'none'
local QBCore, ESX

local function started(name)
    return GetResourceState(name) == 'started'
end

if started('qbx_core') then
    framework = 'qbx'
elseif started('qb-core') then
    framework = 'qb'
    QBCore = exports['qb-core']:GetCoreObject()
elseif started('es_extended') then
    framework = 'esx'
    ESX = exports.es_extended:getSharedObject()
else
    print('^3[cdr_deathscreen] No supported framework found (qbx_core / qb-core / es_extended). Fees and EMS counting are disabled.^0')
end

Bridge.framework = framework

local emsJobs = {}
for i = 1, #Config.EMSJobs do emsJobs[Config.EMSJobs[i]] = true end

---@param src number
---@return table? job { name, onduty }
local function getJob(src)
    if framework == 'qbx' then
        local p = exports.qbx_core:GetPlayer(src)
        local j = p and p.PlayerData and p.PlayerData.job
        if j then return { name = j.name, onduty = j.onduty ~= false } end
    elseif framework == 'qb' then
        local p = QBCore.Functions.GetPlayer(src)
        local j = p and p.PlayerData and p.PlayerData.job
        if j then return { name = j.name, onduty = j.onduty ~= false } end
    elseif framework == 'esx' then
        local x = ESX.GetPlayerFromId(src)
        if x and x.job then return { name = x.job.name, onduty = true } end
    end
    return nil
end

---@param src number
---@return boolean
function Bridge.IsEMS(src)
    local j = getJob(src)
    return j ~= nil and j.onduty and emsJobs[j.name] == true
end

---@return number count, number[] sources
function Bridge.GetEMS()
    local list = {}
    local players = GetPlayers()
    for i = 1, #players do
        local src = tonumber(players[i])
        if src and Bridge.IsEMS(src) then list[#list + 1] = src end
    end
    return #list, list
end

--- Medical scripts bring the ped back to life and play a death animation, so its health says nothing about the character.
---@param src number
---@return boolean
function Bridge.IsDown(src)
    local ped = GetPlayerPed(src)
    if ped == 0 then return false end
    if GetEntityHealth(ped) <= 101 then return true end
    if framework == 'qbx' or framework == 'qb' then
        local p = framework == 'qbx' and exports.qbx_core:GetPlayer(src) or framework == 'qb' and QBCore.Functions.GetPlayer(src)
        local m = p and p.PlayerData and p.PlayerData.metadata
        return m ~= nil and (m.isdead or m.inlaststand) and true or false
    elseif framework == 'esx' then
        local state = Player(src).state
        return (state.dead or state.isDead) and true or false
    end
    return false
end

---@param src number
---@param account 'cash'|'bank'
---@param amount number
---@return boolean
function Bridge.RemoveMoney(src, account, amount)
    if amount <= 0 then return false end
    if framework == 'qbx' or framework == 'qb' then
        -- both let the bank account go below zero, so the balance is checked here
        local p = framework == 'qbx' and exports.qbx_core:GetPlayer(src) or framework == 'qb' and QBCore.Functions.GetPlayer(src)
        local money = p and p.PlayerData and p.PlayerData.money
        if not money or (tonumber(money[account]) or 0) < amount then return false end
    end
    if framework == 'qbx' then
        return exports.qbx_core:RemoveMoney(src, account, amount, 'respawn-fee') and true or false
    elseif framework == 'qb' then
        local player = QBCore.Functions.GetPlayer(src)
        return player and player.Functions.RemoveMoney(account, amount, 'respawn-fee') and true or false
    elseif framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return false end
        local name = account == 'cash' and 'money' or 'bank'
        local acc = xPlayer.getAccount(name)
        if not acc or acc.money < amount then return false end
        xPlayer.removeAccountMoney(name, amount, 'respawn-fee')
        return true
    end
    return false
end

-- Revive through the framework's own medical system when it runs, and clear the dead flags.
-- The client resurrects the ped itself at the hospital (works even without any medical resource).
---@param src number
function Bridge.Revive(src)
    if framework == 'qbx' then
        if GetResourceState('qbx_medical') == 'started' then
            TriggerClientEvent('qbx_medical:client:playerRevived', src)
        end
        local p = exports.qbx_core:GetPlayer(src)
        if p and p.Functions and p.Functions.SetMetaData then
            p.Functions.SetMetaData('isdead', false)
            p.Functions.SetMetaData('inlaststand', false)
        end
    elseif framework == 'qb' then
        if GetResourceState('qb-ambulancejob') == 'started' then
            TriggerClientEvent('hospital:client:Revive', src)
        end
        local p = QBCore.Functions.GetPlayer(src)
        if p then
            p.Functions.SetMetaData('isdead', false)
            p.Functions.SetMetaData('inlaststand', false)
        end
    elseif framework == 'esx' then
        if GetResourceState('esx_ambulancejob') == 'started' then
            TriggerClientEvent('esx_ambulancejob:revive', src)
        end
        Player(src).state:set('dead', false, true)
        Player(src).state:set('isDead', false, true)
    end
end
