local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

getgenv().AIMBOT_FOV = getgenv().AIMBOT_FOV or 120
getgenv().INSTANT_AIM_ENABLED = not (getgenv().INSTANT_AIM_ENABLED or false)

-- desconectar anterior
if getgenv().INSTANT_AIM_CONNECTION then
    getgenv().INSTANT_AIM_CONNECTION:Disconnect()
    getgenv().INSTANT_AIM_CONNECTION = nil
end

-- crear círculo una sola vez
if not getgenv().INSTANT_FOV_CIRCLE then
    local circle = Drawing.new("Circle")
    circle.Color = Color3.fromRGB(255, 0, 0)
    circle.Thickness = 1.5
    circle.Transparency = 1
    circle.Filled = false
    getgenv().INSTANT_FOV_CIRCLE = circle
end

local circle = getgenv().INSTANT_FOV_CIRCLE
circle.Visible = getgenv().INSTANT_AIM_ENABLED

if not getgenv().INSTANT_AIM_ENABLED then
    return
end

local function hasTool()
    local char = LocalPlayer.Character
    if not char then
        return false
    end

    for _, v in pairs(char:GetChildren()) do
        if v:IsA("Tool") then
            return true
        end
    end

    return false
end

local function isVisible(head)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {LocalPlayer.Character}
    params.FilterType = Enum.RaycastFilterType.Blacklist

    local result = workspace:Raycast(
        Camera.CFrame.Position,
        head.Position - Camera.CFrame.Position,
        params
    )

    return result
        and result.Instance
        and result.Instance:IsDescendantOf(head.Parent)
end

local function getClosest()
    local closest = nil
    local shortest = getgenv().AIMBOT_FOV
    local size = Camera.ViewportSize
    local center = Vector2.new(size.X / 2, size.Y / 2)

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")

            if head and hum and hum.Health > 0 then
                local pos, visible = Camera:WorldToViewportPoint(head.Position)

                if visible and isVisible(head) then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude

                    if dist < shortest then
                        shortest = dist
                        closest = head
                    end
                end
            end
        end
    end

    return closest
end

getgenv().INSTANT_AIM_CONNECTION = RunService.RenderStepped:Connect(function()
    local size = Camera.ViewportSize

    circle.Visible = true
    circle.Radius = getgenv().AIMBOT_FOV
    circle.Position = Vector2.new(size.X / 2, size.Y / 2)

    if not hasTool() then
        return
    end

    local target = getClosest()

    if target then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
    end
end)
