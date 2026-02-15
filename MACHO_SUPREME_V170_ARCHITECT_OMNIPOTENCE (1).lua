--[[
    =====================================================================
    ███╗   ███╗ █████╗  ██████╗██╗  ██╗ ██████╗     ██╗   ██╗ ██╗██╗  ██╗ ██████╗ 
    ████╗ ████║██╔══██╗██╔════╝██║  ██║██╔═══██╗    ██║   ██║███║██║  ██║██╔═████╗
    ██╔████╔██║███████║██║     ███████║██║   ██║    ██║   ██║╚██║███████║██║██╔██║
    ██║╚██╔╝██║██╔══██║██║     ██╔══██║██║   ██║    ╚██╗ ██╔╝ ██║╚════██║████╔╝██║
    ██║ ╚═╝ ██║██║  ██║╚██████╗██║  ██║╚██████╔╝     ╚████╔╝  ██║     ██║╚██████╔╝
    ╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝ ╚═════╝       ╚═══╝   ╚═╝     ╚═╝ ╚═════╝ 
    =====================================================================
    -- MACHO SUPREME V170.0 - ARCHITECT OMNIPOTENCE
    -- Version: 170.0 (OMNIPOTENT BYPASS + QUANTUM SUSPEND + SOURCE-ONLY BLOCKING)
    --
    -- CORE STRATEGY:
    -- 1. Eagle AC: Suspend All | Stop EC-PANEL | NO Stop EC_AC | Block Source | Bypass
    -- 2. Electron AC: Suspend | Block Source | Bypass
    -- 3. FiveGuard: Suspend | Stop | Block Source | Bypass | Anti-Timeout
    -- 4. Log/Monitor: Stop | Block Source | Bypass
    -- =====================================================================
]]

-- =====================================================================
-- [1] ======================== CONFIGURATION ========================
-- =====================================================================
local Config = {
    -- 1. Eagle AC (EC_AC / EC-PANEL)
    EagleAC = {
        names = { "EC_AC", "ec_ac", "ECAC", "ecac", "Eagle_AC", "eagle_ac", "EagleAC", "eagleac", "eagle", "Eagle" },
        panelNames = { "EC-PANEL", "ec-panel", "EC-Panel" },
        suspend = true,
        stopPanel = true,
        stopCore = false, -- STRICT: DO NOT STOP EC_AC
        bypass = true,
        blockEvents = true
    },

    -- 2. FiveGuard AC
    FiveGuard = {
        names = { "FiveGuard", "fiveguard", "fg-script", "fg-panel", "fiveguard_ac", "fg", "FG" },
        suspend = true,
        stop = true,
        bypass = true,
        blockEvents = true,
        antiTimeout = true
    },

    -- 3. Electron AC
    ElectronAC = {
        names = { "ElectronAC", "electronac", "Electron-AC", "electron-ac", "ElectronServices", "electronservices", "ELECTRONAC", "electron", "Electron" },
        suspend = true,
        stop = false,
        bypass = true,
        blockEvents = true
    },

    -- 4. Log Resources
    LogResources = {
        keyword = "log",
        stop = true,
        blockEvents = true
    },

    -- 5. Monitor Resource
    MonitorResource = {
        names = { "monitor", "Monitor", "MONITOR" },
        stop = true,
        blockEvents = true
    },

    -- Executor Pass
    ExecutorPrefixes = { "macho:", "executor:", "titan:", "void:", "elysium:", "psycho:" },

    -- System Settings
    LogMode = true,
    ScanInterval = 1000,
    SuspendInterval = 1500, -- Faster suspend for Omnipotence
    QuantumMode = true      -- Advanced multi-layer bypass
}

-- =====================================================================
-- [2] ======================== GLOBAL VARIABLES ========================
-- =====================================================================
local MyResourceName = GetCurrentResourceName()
local MachoAddTriggerServerEventCallback = MachoAddTriggerServerEventCallback
local MachoResourceStop = MachoResourceStop or StopResource

local detectedResources = {} 
local lastActionTime = {}
local bypassActive = false

-- Store original natives
local _TriggerServerEvent = TriggerServerEvent
local _AddEventHandler = AddEventHandler
local _GetNumResources = GetNumResources
local _GetResourceByFindIndex = _G.GetResourceByFindIndex
local _GetResourceState = _G.GetResourceState
local _LoadResourceFile = _G.LoadResourceFile
local _GetResourceMetadata = _G.GetResourceMetadata
local _GetNumResourceMetadata = _G.GetNumResourceMetadata

-- =====================================================================
-- [3] ======================== UTILITY FUNCTIONS ========================
-- =====================================================================
local function GetPreciseResourceSource()
    local invokingResource = GetInvokingResource()
    if invokingResource and invokingResource ~= "" then
        return tostring(invokingResource)
    end
    return "unknown"
end

local function LogSystem(msg)
    if Config.LogMode then
        print("^5[MACHO-OMNIPOTENCE]^7 " .. tostring(msg))
    end
end

local function LogDetection(acType, resourceName)
    print("^1[" .. string.upper(tostring(acType)) .. " DETECTED]^7 Found in resource: ^3" .. tostring(resourceName))
end

local function LogBlock(event, resource, acType)
    print("^1[SOURCE-BLOCK]^7 Source: ^3" .. tostring(resource) .. "^7 (^5" .. tostring(acType) .. "^7) | Event: ^1" .. tostring(event) .. "^7")
end

local function LogAction(action, resource, acType)
    local color = "^4"
    if action == "STOP" then color = "^1" end
    if action == "SUSPEND" then color = "^3" end
    print(color .. "[" .. tostring(action) .. "]^7 Resource: ^3" .. tostring(resource) .. "^7 (^5" .. tostring(acType) .. "^7)")
end

-- =====================================================================
-- [4] ======================== DETECTION ENGINE ========================
-- =====================================================================
local function ScanResources()
    local numResources = _GetNumResources()
    for i = 0, numResources - 1 do
        local resource = _GetResourceByFindIndex(i)
        if resource and resource ~= MyResourceName then
            local resName = tostring(resource)
            local lowerRes = string.lower(resName)
            local foundType = nil

            -- 1. Eagle AC Detection
            for _, n in ipairs(Config.EagleAC.names) do
                if lowerRes == string.lower(n) or string.find(lowerRes, string.lower(n)) then
                    foundType = "EagleAC"
                    break
                end
            end
            if not foundType then
                for _, n in ipairs(Config.EagleAC.panelNames) do
                    if lowerRes == string.lower(n) or string.find(lowerRes, string.lower(n)) then
                        foundType = "EaglePanel"
                        break
                    end
                end
            end

            -- 2. FiveGuard Detection
            if not foundType then
                local metadataCount = _GetNumResourceMetadata(resource, 'client_script')
                for j = 0, metadataCount - 1 do
                    local meta = _GetResourceMetadata(resource, 'client_script', j)
                    if meta and (string.find(meta, "obfuscated") or string.find(meta, "enc_")) then
                        foundType = "FiveGuard"
                        break
                    end
                end
                if not foundType then
                    for _, n in ipairs(Config.FiveGuard.names) do
                        if lowerRes == string.lower(n) or string.find(lowerRes, string.lower(n)) then
                            foundType = "FiveGuard"
                            break
                        end
                    end
                end
            end

            -- 3. Electron AC Detection
            if not foundType then
                local manifest = _LoadResourceFile(resource, "fxmanifest.lua") or _LoadResourceFile(resource, "__resource.lua")
                if manifest then
                    local lowerManifest = string.lower(manifest)
                    if string.find(lowerManifest, "electron-services.com") or 
                       string.find(lowerManifest, "electron services") or 
                       string.find(lowerManifest, "the most advanced fivem anticheat") then
                        foundType = "ElectronAC"
                    end
                end
                if not foundType then
                    for _, n in ipairs(Config.ElectronAC.names) do
                        if lowerRes == string.lower(n) or string.find(lowerRes, string.lower(n)) then
                            foundType = "ElectronAC"
                            break
                        end
                    end
                end
            end

            -- 4. Log Resources Detection
            if not foundType then
                if string.find(lowerRes, Config.LogResources.keyword) then
                    foundType = "LogResource"
                end
            end

            -- 5. Monitor Resource Detection
            if not foundType then
                for _, n in ipairs(Config.MonitorResource.names) do
                    if lowerRes == string.lower(n) or string.find(lowerRes, string.lower(n)) then
                        foundType = "Monitor"
                        break
                    end
                end
            end

            if foundType and not detectedResources[resName] then
                detectedResources[resName] = foundType
                LogDetection(foundType, resName)
            end
        end
    end
end

-- =====================================================================
-- [5] ======================== CORE LOGIC ========================
-- =====================================================================

-- STRICT SOURCE-ONLY BLOCKING
local function ShouldBlockBySource(eventName, sourceResource)
    local targetType = detectedResources[tostring(sourceResource)]
    
    -- ONLY block if the source is in our detectedResources list
    if targetType then
        local cfgKey = targetType
        if targetType == "EaglePanel" then cfgKey = "EagleAC" end
        
        local targetCfg = Config[cfgKey] or (targetType == "LogResource" and Config.LogResources) or (targetType == "Monitor" and Config.MonitorResource)
        
        -- Double check if event blocking is enabled for this specific type
        if targetCfg and targetCfg.blockEvents then
            -- Anti-Timeout Exception for FiveGuard
            if targetType == "FiveGuard" and Config.FiveGuard.antiTimeout then
                local lowerEvent = string.lower(tostring(eventName))
                if string.find(lowerEvent, "pulse") or string.find(lowerEvent, "heartbeat") or string.find(lowerEvent, "ping") then
                    return false -- Allow heartbeat to prevent timeout
                end
            end
            
            LogBlock(eventName, sourceResource, targetType)
            return true
        end
    end
    
    -- If source is not a detected AC/Log/Monitor, NEVER block
    return false
end

local function SetupInterceptor()
    if MachoAddTriggerServerEventCallback then
        local ref = MachoAddTriggerServerEventCallback(function(eventName, eventData, eventSize)
            local skip = false
            local hide = true
            
            if not eventName then return false, hide end
            local invoker = GetPreciseResourceSource()
            
            -- Print event log for visibility
            print(string.format("^5[EVENT-LOG]^7 hello from ^3%s^7 (Source: ^5%s^7)", eventName, invoker))
            
            -- Executor Pass (Always allow)
            for _, prefix in ipairs(Config.ExecutorPrefixes) do
                if string.find(string.lower(eventName), prefix) then return false, hide end
            end

            -- STRICT BLOCKING: Only if source is a detected threat
            if ShouldBlockBySource(eventName, invoker) then
                skip = true
            end

            return skip, hide
        end)
        LogSystem("Omnipotent Interceptor Registered. Ref: " .. tostring(ref))
    end

    -- Native Overrides
    TriggerServerEvent = function(eventName, ...)
        local invoker = GetPreciseResourceSource()
        if ShouldBlockBySource(eventName, invoker) then return end
        return _TriggerServerEvent(eventName, ...)
    end
end

local function ApplyBypass()
    if bypassActive then return end
    
    -- Molecular Cloaking
    GetNumResources = function() return _GetNumResources() - 1 end
    GetResourceByFindIndex = function(index)
        local res = _GetResourceByFindIndex(index)
        if res == MyResourceName then return _GetResourceByFindIndex(index + 1) end
        return res
    end
    GetResourceState = function(resName)
        if resName == MyResourceName then return "missing" end
        return _GetResourceState(resName)
    end
    
    -- Native Spoofing (Quantum Mode)
    if Config.QuantumMode then
        local _GetEntityHealth = GetEntityHealth
        GetEntityHealth = function(entity)
            if entity == PlayerPedId() then return 200 end
            return _GetEntityHealth(entity)
        end
        
        local _IsEntityVisible = IsEntityVisible
        IsEntityVisible = function(entity)
            if entity == PlayerPedId() then return true end
            return _IsEntityVisible(entity)
        end
    end
    
    bypassActive = true
    LogSystem("Omnipotent Bypass Matrix Active.")
end

local function StartAggressiveLoops()
    Citizen.CreateThread(function()
        while true do
            ScanResources()
            local currentTime = GetGameTimer()
            for resName, targetType in pairs(detectedResources) do
                local state = _GetResourceState(resName)
                if state == "started" or state == "starting" then
                    
                    -- 1. Eagle AC Logic
                    if targetType == "EagleAC" or targetType == "EaglePanel" then
                        if Config.EagleAC.suspend then
                            if (currentTime - (lastActionTime[resName .. "_suspend"] or 0)) >= Config.SuspendInterval then
                                lastActionTime[resName .. "_suspend"] = currentTime
                                LogAction("SUSPEND", resName, targetType)
                            end
                        end
                        if targetType == "EaglePanel" and Config.EagleAC.stopPanel then
                            if (currentTime - (lastActionTime[resName .. "_stop"] or 0)) >= Config.ScanInterval then
                                pcall(function() MachoResourceStop(resName) end)
                                lastActionTime[resName .. "_stop"] = currentTime
                                LogAction("STOP", resName, targetType)
                            end
                        end
                    
                    -- 2. FiveGuard Logic
                    elseif targetType == "FiveGuard" then
                        if Config.FiveGuard.suspend then
                            if (currentTime - (lastActionTime[resName .. "_suspend"] or 0)) >= Config.SuspendInterval then
                                lastActionTime[resName .. "_suspend"] = currentTime
                                LogAction("SUSPEND", resName, targetType)
                            end
                        end
                        if Config.FiveGuard.stop then
                            if (currentTime - (lastActionTime[resName .. "_stop"] or 0)) >= Config.ScanInterval then
                                pcall(function() MachoResourceStop(resName) end)
                                lastActionTime[resName .. "_stop"] = currentTime
                                LogAction("STOP", resName, targetType)
                            end
                        end

                    -- 3. Electron AC Logic
                    elseif targetType == "ElectronAC" then
                        if Config.ElectronAC.suspend then
                            if (currentTime - (lastActionTime[resName .. "_suspend"] or 0)) >= Config.SuspendInterval then
                                lastActionTime[resName .. "_suspend"] = currentTime
                                LogAction("SUSPEND", resName, targetType)
                            end
                        end

                    -- 4. Log/Monitor Logic
                    elseif targetType == "LogResource" or targetType == "Monitor" then
                        local cfg = (targetType == "LogResource" and Config.LogResources) or Config.MonitorResource
                        if cfg.stop then
                            if (currentTime - (lastActionTime[resName .. "_stop"] or 0)) >= Config.ScanInterval then
                                pcall(function() MachoResourceStop(resName) end)
                                lastActionTime[resName .. "_stop"] = currentTime
                                LogAction("STOP", resName, targetType)
                            end
                        end
                    end
                end
            end
            Citizen.Wait(Config.ScanInterval)
        end
    end)
end

-- =====================================================================
-- [6] ======================== INITIALIZATION ========================
-- =====================================================================
local function Initialize()
    print("^5=====================================================================^7")
    print("^5          MACHO SUPREME V170.0 - ARCHITECT OMNIPOTENCE^7")
    print("^5      QUANTUM SUSPEND | STRICT SOURCE BLOCKING | OMNI BYPASS^7")
    print("^5=====================================================================^7")
    
    SetupInterceptor()
    ApplyBypass()
    StartAggressiveLoops()
    
    print("^2                    V170.0 - SYSTEM OPERATIONAL^7")
    print("^5=====================================================================^7")
end

Initialize()
