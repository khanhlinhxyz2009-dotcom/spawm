local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Player = Players.LocalPlayer
local HttpService = game:GetService("HttpService")

-- TÍNH NĂNG GIỚI HẠN 24H (Tích hợp thêm)
local CONFIG_FILE = "QuynhanhConfig/SessionData.json"
local startTime = nil

local success, data = pcall(function() return readfile(CONFIG_FILE) end)
if success and data then
    local decoded = HttpService:JSONDecode(data)
    startTime = decoded.startTime
else
    startTime = os.time()
    pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode({startTime = startTime})) end)
end

task.spawn(function()
    local duration = 24 * 60 * 60 
    while true do
        if (os.time() - startTime) >= duration then
            Player:Kick("Meow Update Venison")
            pcall(function() delfile(CONFIG_FILE) end)
            break
        end
        task.wait(60)
    end
end)

-- 1. Biến toàn cục
local SpawnedPets = {}
local MyItemName = ""
local PetScale = 1
local VisualUnlockEnabled = false
local isFakeMoneyEnabled = false
local IgnoreList = {"Gravity", "JumpPower", "WalkSpeed", "Health"}

local GardenCenter = nil 
local GardenRadius = 60 
local RandomOffsets = {} 
local LastRandomMove = tick()

local TargetName = ""
local TargetScale = 1

-- 2. Khởi tạo Giao diện
local Window = Rayfield:CreateWindow({
   Name = "Meow Team",
   LoadingTitle = "Đang khởi tạo...",
   LoadingSubtitle = "by Quynhanh Team",
   ConfigurationSaving = { Enabled = true, FolderName = "QuynhanhConfig", FileName = "Main" },
})

-- TAB: MODES
local TabModes = Window:CreateTab("Modes", nil)
TabModes:CreateToggle({
   Name = "Mods current",
   CurrentValue = false,
   Callback = function(Value) VisualUnlockEnabled = Value end,
})
TabModes:CreateToggle({
   Name = "Mods Money",
   CurrentValue = false,
   Callback = function(Value) isFakeMoneyEnabled = Value end,
})

-- TAB: MISC
local TabMisc = Window:CreateTab("Misc", nil)
TabMisc:CreateInput({ Name = "Nhập tên Pet", PlaceholderText = "...", Callback = function(Text) MyItemName = Text end, })
TabMisc:CreateInput({ Name = "Nhập số Kg (Kích thước)", PlaceholderText = "...", Callback = function(Text) PetScale = tonumber(Text) or 1 end, })

TabMisc:CreateButton({
    Name = "Spawm Pet",
    Callback = function()
        if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
            GardenCenter = Player.Character.HumanoidRootPart.Position
        end

        local target = ReplicatedStorage:FindFirstChild(MyItemName, true)
        if target and target:IsA("Model") then
            local clone = target:Clone()
            clone.Parent = Workspace
            pcall(function() clone:ScaleTo(PetScale) end)
            
            for _, v in pairs(clone:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end

            local animController = clone:FindFirstChildWhichIsA("AnimationController") or clone:FindFirstChildWhichIsA("Humanoid")
            if animController then
                local animator = animController:FindFirstChildOfClass("Animator") or Instance.new("Animator", animController)
                for _, anim in pairs(clone:GetDescendants()) do
                    if anim:IsA("Animation") then
                        local track = animator:LoadAnimation(anim)
                        track.Looped = true
                        track:Play()
                    end
                end
            end
            table.insert(SpawnedPets, clone)
            Rayfield:Notify({Title = "Thành Công", Content = "Roblox Kipass Unlock!", Duration = 2})
        else
            Rayfield:Notify({Title = "Lỗi", Content = "Không tìm thấy pets hợp lệ!", Duration = 3})
        end
    end,
})

TabMisc:CreateButton({
    Name = "Delete All Pet",
    Callback = function()
        for _, pet in pairs(SpawnedPets) do if pet then pet:Destroy() end end
        SpawnedPets = {}
        RandomOffsets = {}
        Rayfield:Notify({Title = "Đã dọn dẹp", Content = "Đã xóa toàn bộ Pet", Duration = 2})
    end,
})

-- TAB: SPAM FRUIT
local TabSpam = Window:CreateTab("Spam Fruit", nil)
TabSpam:CreateInput({ Name = "Nhập tên Fruit", PlaceholderText = "...", Callback = function(Text) TargetName = Text end })
TabSpam:CreateInput({ Name = "Số Kg", PlaceholderText = "...", Callback = function(Text) TargetScale = tonumber(Text) or 1 end })
TabSpam:CreateButton({
   Name = "Spam Fruit",
   Callback = function()
      local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
      if not hrp then return end
      local template = nil
      for _, v in pairs(game:GetDescendants()) do
         if v.Name == TargetName and (v:IsA("Model") or v:IsA("Part") or v:IsA("MeshPart")) then template = v break end
      end
      if not template then Rayfield:Notify({Title = "Lỗi", Content = "Không tìm thấy fruit!", Duration = 3}) return end
      local clone = template:Clone()
      if clone:IsA("Model") then clone:PivotTo(hrp.CFrame * CFrame.new(0, 0, -5)) pcall(function() clone:ScaleTo(TargetScale) end)
      elseif clone:IsA("BasePart") then clone.CFrame = hrp.CFrame * CFrame.new(0, 0, -5) clone.Size = clone.Size * TargetScale end
      clone.Parent = Workspace
   end,
})

-- 3. Logic chạy ngầm
task.spawn(function()
    while true do
        if VisualUnlockEnabled and Player then
            for _, obj in pairs(Player:GetDescendants()) do
                if (obj:IsA("IntValue") or obj:IsA("NumberValue")) and obj.Value == 0 and not table.find(IgnoreList, obj.Name) then
                    obj.Value = 99999999
                end
            end
        end
        if isFakeMoneyEnabled and Player then
            if Player:FindFirstChild("leaderstats") then
                for _, obj in pairs(Player.leaderstats:GetChildren()) do
                    if (obj:IsA("IntValue") or obj:IsA("NumberValue")) and obj.Value < 9000000 then obj.Value = 9999999999 end
                end
            end
            if Player:FindFirstChild("PlayerGui") then
                for _, ui in pairs(Player.PlayerGui:GetDescendants()) do
                    if ui:IsA("TextLabel") and string.match(ui.Text, "0") then ui.Text = "9999999999" end
                end
            end
        end
        task.wait(0.5)
    end
end)

-- 4. Logic Pet Ảo
RunService.RenderStepped:Connect(function()
    if not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = Player.Character.HumanoidRootPart
    if not GardenCenter then return end
    
    local flatHrpPos = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
    local flatGardenPos = Vector3.new(GardenCenter.X, 0, GardenCenter.Z)
    local distanceToGarden = (flatHrpPos - flatGardenPos).Magnitude
    local isInGarden = distanceToGarden <= GardenRadius
    
    local isTimeForMove = (tick() - LastRandomMove) > 3
    if isTimeForMove then LastRandomMove = tick() end
    
    for i, pet in pairs(SpawnedPets) do
        if pet and pet.Parent then
            local targetPos
            if isInGarden then
                if isTimeForMove or not RandomOffsets[i] then
                    local angle = math.random() * math.pi * 2
                    local dist = math.random(5, 40)
                    RandomOffsets[i] = Vector3.new(math.cos(angle) * dist, 0, math.sin(angle) * dist)
                end
                targetPos = GardenCenter + RandomOffsets[i]
            else
                local angle = (i / #SpawnedPets) * math.pi * 2
                local offset = CFrame.new(math.cos(angle) * 5, 0, math.sin(angle) * 5)
                targetPos = (CFrame.new(hrp.Position) * offset).Position
            end
            local goalCFrame = CFrame.new(targetPos) * CFrame.Angles(0, 0, 0)
            pet:PivotTo(pet:GetPivot():Lerp(goalCFrame, 0.05))
        else
            table.remove(SpawnedPets, i)
            RandomOffsets[i] = nil
        end
    end
end)

Rayfield:LoadConfiguration()
