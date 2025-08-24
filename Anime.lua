-- 🟢 Parte 1: GUI con burbuja flotante + fondo anime (Kobayashi Hub)

local CoreGui = (gethui and gethui()) or game:GetService("CoreGui")

-- Eliminar GUI anterior si existe
if CoreGui:FindFirstChild("kobayashi-hub") then
    CoreGui["kobayashi-hub"]:Destroy()
end

-- Crear ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "kobayashi-hub"
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = CoreGui

-- Fondo con imagen de anime
local Background = Instance.new("ImageLabel", ScreenGui)
Background.Size = UDim2.fromScale(1,1)
Background.Image = "rbxassetid://1234567890" -- 🔴 Cambia este ID al de tu imagen anime
Background.ImageTransparency = 0.15
Background.BackgroundTransparency = 1

-- Panel principal
local Panel = Instance.new("Frame", ScreenGui)
Panel.Size = UDim2.fromScale(0.4, 0.5)
Panel.Position = UDim2.fromScale(0.3, 0.25)
Panel.BackgroundColor3 = Color3.fromRGB(25,25,25)
Panel.BackgroundTransparency = 0.2

local UICorner = Instance.new("UICorner", Panel)
UICorner.CornerRadius = UDim.new(0,12)

-- Título
local Title = Instance.new("TextLabel", Panel)
Title.Text = "🌸 Kobayashi Hub 🌸"
Title.Size = UDim2.fromScale(1,0.15)
Title.TextScaled = true
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255,200,200)
Title.Font = Enum.Font.FredokaOne

-- Burbuja flotante
local Bubble = Instance.new("ImageButton", ScreenGui)
Bubble.Size = UDim2.fromScale(0.1,0.1)
Bubble.Position = UDim2.fromScale(0.05,0.8)
Bubble.Image = "rbxassetid://1234567890" -- 🔴 Usa la MISMA imagen anime que el fondo
Bubble.BackgroundTransparency = 1
Bubble.Draggable = true -- ✅ Movible

-- Función para abrir/cerrar panel
local PanelVisible = true
Bubble.MouseButton1Click:Connect(function()
    PanelVisible = not PanelVisible
    Panel.Visible = PanelVisible
end)
-- 🔹 PARTE 2: Funciones de Blox Fruits

local ReplicatedStorage = game:GetService("ReplicatedStorage");
local Players = game:GetService("Players");
local RunService = game:GetService("RunService");
local TweenService = game:GetService("TweenService");

local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- Ajustes
local Settings = {
    TweenSpeed = 150,
    FarmDistance = 12,
    BringDistance = 150
}

-- 📌 Función: comprobar si el jugador está vivo
local function IsAlive(char)
    return char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0
end

-- 📌 Función: teletransporte con Tween
local function TweenTo(targetCFrame)
    if not IsAlive(Character) then return end
    local distance = (HumanoidRootPart.Position - targetCFrame.Position).Magnitude

    if distance < Settings.TweenSpeed then
        HumanoidRootPart.CFrame = targetCFrame
    else
        local tween = TweenService:Create(
            HumanoidRootPart,
            TweenInfo.new(distance / Settings.TweenSpeed, Enum.EasingStyle.Linear),
            { CFrame = targetCFrame }
        )
        tween:Play()
        tween.Completed:Wait()
    end
end

-- 📌 Función: traer mobs cercanos
local function BringMobs(mobsFolder)
    for _, mob in ipairs(mobsFolder:GetChildren()) do
        if mob:FindFirstChild("HumanoidRootPart") and IsAlive(mob) then
            mob.HumanoidRootPart.CFrame = HumanoidRootPart.CFrame * CFrame.new(0, 0, -Settings.FarmDistance)
        end
    end
end

-- 📌 Función: auto farm simple
local function AutoFarm(mobsFolder)
    while true do
        task.wait(1)
        if not IsAlive(Character) then continue end

        local targetMob = mobsFolder:FindFirstChildWhichIsA("Model")
        if targetMob and targetMob:FindFirstChild("HumanoidRootPart") then
            TweenTo(targetMob.HumanoidRootPart.CFrame * CFrame.new(0, 0, Settings.FarmDistance * -1))
            BringMobs(mobsFolder)
        end
    end
end

-- Ejecutar autofarm
task.spawn(function()
    local EnemiesFolder = workspace:WaitForChild("Enemies")
    AutoFarm(EnemiesFolder)
end)


-- 🔹 PARTE 3: ESP + Hitbox Expandido

local CoreGui = game:GetService("CoreGui")

-- 📌 ESP Manager
local function CreateESP(instance, color)
    local BillboardGui = Instance.new("BillboardGui")
    BillboardGui.Adornee = instance
    BillboardGui.Size = UDim2.new(0, 200, 0, 50)
    BillboardGui.StudsOffset = Vector3.new(0, 3, 0)
    BillboardGui.AlwaysOnTop = true

    local TextLabel = Instance.new("TextLabel")
    TextLabel.Parent = BillboardGui
    TextLabel.BackgroundTransparency = 1
    TextLabel.Size = UDim2.new(1, 0, 1, 0)
    TextLabel.Text = instance.Name
    TextLabel.TextColor3 = color or Color3.fromRGB(0, 255, 0)
    TextLabel.TextScaled = true

    BillboardGui.Parent = CoreGui
end

-- 📌 Activar ESP en enemigos
task.spawn(function()
    local EnemiesFolder = workspace:WaitForChild("Enemies")
    for _, mob in ipairs(EnemiesFolder:GetChildren()) do
        if mob:FindFirstChild("HumanoidRootPart") then
            CreateESP(mob.HumanoidRootPart, Color3.fromRGB(255, 50, 50))
        end
    end

    EnemiesFolder.ChildAdded:Connect(function(mob)
        task.wait(1)
        if mob:FindFirstChild("HumanoidRootPart") then
            CreateESP(mob.HumanoidRootPart, Color3.fromRGB(255, 50, 50))
        end
    end)
end)

-- 📌 Hitbox Expandido
local function ExpandHitbox(mob)
    if mob:FindFirstChild("HumanoidRootPart") then
        mob.HumanoidRootPart.Size = Vector3.new(10, 10, 10)
        mob.HumanoidRootPart.Transparency = 0.7
        mob.HumanoidRootPart.BrickColor = BrickColor.new("Really red")
        mob.HumanoidRootPart.Material = Enum.Material.Neon
        mob.HumanoidRootPart.CanCollide = false
    end
end

-- Aplicar hitbox a todos los enemigos actuales y futuros
task.spawn(function()
    local EnemiesFolder = workspace:WaitForChild("Enemies")
    for _, mob in ipairs(EnemiesFolder:GetChildren()) do
        ExpandHitbox(mob)
    end

    EnemiesFolder.ChildAdded:Connect(function(mob)
        task.wait(1)
        ExpandHitbox(mob)
    end)
end)

print("[✅ Kobayashi Hub] Script cargado con éxito: GUI + Farm + ESP + Hitbox expandido")
