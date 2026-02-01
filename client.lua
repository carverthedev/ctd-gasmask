local currentMaskState = false
local lastClothingHash = ""

-- Function to check if player is wearing any configured gas mask
local function IsWearingGasMask(ped)
    for _, mask in ipairs(Config.Masks) do
        local currentDrawable = GetPedDrawableVariation(ped, mask.componentId)
        local currentTexture = GetPedTextureVariation(ped, mask.componentId)
        
        -- Check if current clothing matches this mask configuration
        if currentDrawable == mask.drawableId and currentTexture == mask.textureId then
            return true
        end
    end
    return false
end

-- Function to generate a hash of current clothing state for change detection
local function GetClothingHash(ped)
    local hash = ""
    -- Check all component slots that might have masks configured
    local checkedComponents = {}
    for _, mask in ipairs(Config.Masks) do
        if not checkedComponents[mask.componentId] then
            checkedComponents[mask.componentId] = true
            local drawable = GetPedDrawableVariation(ped, mask.componentId)
            local texture = GetPedTextureVariation(ped, mask.componentId)
            hash = hash .. mask.componentId .. ":" .. drawable .. ":" .. texture .. "|"
        end
    end
    return hash
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Check every second instead of every frame
        
        local ped = PlayerPedId()
        local currentHash = GetClothingHash(ped)
        
        -- Only process if something changed
        if currentHash ~= lastClothingHash then
            lastClothingHash = currentHash
            
            local isWearingGasMask = IsWearingGasMask(ped)
            
            if isWearingGasMask ~= currentMaskState then
                currentMaskState = isWearingGasMask
                SetPedConfigFlag(ped, 279, isWearingGasMask)
                -- Trigger event for other scripts to hook into
                TriggerEvent('ctd-gasmask:maskStateChanged', isWearingGasMask)
            end
        end
    end
end)