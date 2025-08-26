--[[
    Auto MoonCat Pet (Zerox Hub)
    ===================================
    A Roblox LocalScript that spawns a pet (MoonCat) which
    automatically returns to the middle of a "garden" area,
    interacts with plants, and comes back.

    Place this file in: StarterPlayer -> StarterPlayerScripts
    Author: YourNameHere
    License: MIT
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

-- Settings
local CONFIG = {
    GardenCenter = Vector3.new(0, 2, 0),
    ActionDelay = 3,
    PlantRadius = 20,
    MoonCatName = "MoonCat",
}

-- Utility: move all parts in a model relative to a new center
local function moveModelTo(model, targetPos)
    local parts = {}
    for _, v in ipairs(model:GetDescendants()) do
        if v:IsA("BasePart") then table.insert(parts, v) end
    end
    if #parts == 0 then return end

    local sum = Vector3.new()
    for _, p in ipairs(parts) do sum += p.Position end
    local center = sum / #parts
    local delta = targetPos - center

    for _, p in ipairs(parts) do
        p.CFrame = p.CFrame + delta
    end
end

-- Create fallback "MoonCat" if no asset is provided
local function createFallbackCat()
    local model = Instance.new("Model")
    model.Name = "MoonCat_Fallback"

    local body = Instance.new("Part")
    body.Size = Vector3.new(2, 1, 2)
    body.Anchored = true
    body.CanCollide = false
    body.Position = CONFIG.GardenCenter + Vector3.new(0, 2, 0)
    body.Name = "Body"
    body.Parent = model

    local head = Instance.new("Part")
    head.Size = Vector3.new(1, 1, 1)
    head.Anchored = true
    head.CanCollide = false
    head.Position = body.Position + Vector3.new(0, 1, 0)
    head.Name = "Head"
    head.Parent = model

    model.Parent = workspace
    return model
end

-- Try to load a MoonCat model
local catTemplate = ReplicatedStorage:FindFirstChild(CONFIG.MoonCatName)
local catModel

if catTemplate and catTemplate:IsA("Model") then
    catModel = catTemplate:Clone()
    catModel.Parent = workspace
else
    warn("No MoonCat found in ReplicatedStorage, using fallback model.")
    catModel = createFallbackCat()
end

-- Anchor all parts for visual-only sim
for _, part in ipairs(catModel:GetDescendants()) do
    if part:IsA("BasePart") then
        part.Anchored = true
        part.CanCollide = false
    end
end

-- Spawn plants in a circle
local plants = {}
for i = 1, 6 do
    local angle = (i / 6) * math.pi * 2
    local pos = CONFIG.GardenCenter + Vector3.new(
        math.cos(angle) * CONFIG.PlantRadius,
        1,
        math.sin(angle) * CONFIG.PlantRadius
    )
    local plant = Instance.new("Part")
    plant.Size = Vector3.new(2, 2, 2)
    plant.Anchored = true
    plant.CanCollide = false
    plant.Color = Color3.fromRGB(34, 139, 34)
    plant.Position = pos
    plant.Name = "Plant_" .. i
    plant.Parent = workspace
    table.insert(plants, plant)
end

-- Main action loop
task.spawn(function()
    while true do
        task.wait(CONFIG.ActionDelay)

        local plant = plants[math.random(1, #plants)]
        if not plant or not plant.Parent then continue end

        -- Move MoonCat to plant
        moveModelTo(catModel, plant.Position + Vector3.new(0, 2, 0))

        -- Fake interaction
        if math.random() < 0.5 then
            print("🌊 MoonCat waters", plant.Name)
            plant.Color = Color3.fromRGB(0, 191, 255)
        else
            print("🍎 MoonCat harvests", plant.Name)
            plant.Color = Color3.fromRGB(255, 120, 120)
        end

        task.wait(0.5)
        plant.Color = Color3.fromRGB(34, 139, 34)

        -- Return to garden center
        moveModelTo(catModel, CONFIG.GardenCenter + Vector3.new(0, 2, 0))
    end
end)

print("[MoonCat] Auto loop started.")
