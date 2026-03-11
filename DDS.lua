-- ==========================================
-- [MASTER BOOTSTRAPPER] ANTI-CRASH AUTOEXEC ANDROID
-- ==========================================
task.spawn(function()
    -- Looping aman biar eksekutor gak nge-hang
    while not game:IsLoaded() do task.wait(1) end
    
    local Players = game:GetService("Players")
    while not Players.LocalPlayer do task.wait(1) end
    local player = Players.LocalPlayer
    
    while not player:FindFirstChild("PlayerGui") do task.wait(1) end
    local PlayerGui = player:WaitForChild("PlayerGui")
    
    print("[AutoFarm] 🟢 Engine Roblox & Karakter siap. Memuat script...")
    task.wait(3) -- Jeda nafas buat HP lu
    
    -- ==========================================
    -- VARIABEL & SERVICES UTAMA
    -- ==========================================
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local PathfindingService = game:GetService("PathfindingService")
    local CoreGui = game:GetService("CoreGui")
    local TeleportService = game:GetService("TeleportService")

    local jobEvents = ReplicatedStorage:WaitForChild("JobEvents", 999)
    local computersFolder = Workspace:WaitForChild("Computers", 999)

    local generateQuestion = jobEvents:WaitForChild("GenerateQuestion", 999)
    local correctAnswer = jobEvents:WaitForChild("CorrectAnswer", 999)
    local assignPrintJob = jobEvents:WaitForChild("AssignPrintJob", 999)
    local clearPrintJob = jobEvents:WaitForChild("ClearPrintJob", 999)

    local autoFarmEnabled = false
    local antiAfkEnabled = false

    local isPrinting = false
    local targetPrinterName = nil
    local currentState = "IDLE"
    local isAnswering = false 
    local isAsking = false

    -- ==========================================
    -- KONFIGURASI MEJA FAVORIT (SISTEM GPS)
    -- ==========================================
    local targetDeskCoordinate = Vector3.new(-5946.3037109375, 2.7061471939086914, -260.9524230957031) 
    local useLockedDesk = true 

    -- ==========================================
    -- MENDATA SEMUA MEJA (SETUP)
    -- ==========================================
    local allSetups = {}
    for _, v in ipairs(computersFolder:GetChildren()) do
        if v.Name == "Setup" and v:FindFirstChild("Seat") then
            table.insert(allSetups, v)
        end
    end

    -- ==========================================
    -- MEMBUAT CUSTOM UI
    -- ==========================================
    local guiName = "DragDriveSecureUI"
    local safeGuiParent = (gethui and gethui()) or CoreGui

    if safeGuiParent:FindFirstChild(guiName) then
        safeGuiParent:FindFirstChild(guiName):Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = guiName
    ScreenGui.Parent = safeGuiParent

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 220, 0, 190)
    MainFrame.Position = UDim2.new(0.5, -110, 0.5, -120)
    MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui
    MainFrame.Active = true
    MainFrame.Draggable = true 

    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 8)
    UICorner.Parent = MainFrame

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 40)
    Title.BackgroundTransparency = 1
    Title.Text = "Office Farm (Pro GPS)"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 14
    Title.Parent = MainFrame

    local function createButton(yPos, text)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 190, 0, 35)
        btn.Position = UDim2.new(0, 15, 0, yPos)
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 13
        btn.Text = text
        btn.Parent = MainFrame
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn
        return btn
    end

    local BtnAutoFarm = createButton(50, "Auto Farm : OFF")
    local BtnAntiAFK = createButton(95, "Auto-Reconnect : OFF")
    local BtnClose = createButton(140, "Tutup Menu")
    BtnClose.BackgroundColor3 = Color3.fromRGB(150, 40, 40)

    local function toggleAutoFarm(forceState)
        if forceState ~= nil then autoFarmEnabled = forceState else autoFarmEnabled = not autoFarmEnabled end
        if autoFarmEnabled then
            BtnAutoFarm.Text = "Auto Farm : ON"
            BtnAutoFarm.BackgroundColor3 = Color3.fromRGB(40, 150, 40)
        else
            BtnAutoFarm.Text = "Auto Farm : OFF"
            BtnAutoFarm.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            currentState = "IDLE"
            isPrinting = false
            targetPrinterName = nil
        end
    end

    local function toggleAntiAFK(forceState)
        if forceState ~= nil then antiAfkEnabled = forceState else antiAfkEnabled = not antiAfkEnabled end
        if antiAfkEnabled then
            BtnAntiAFK.Text = "Auto-Reconnect : ON"
            BtnAntiAFK.BackgroundColor3 = Color3.fromRGB(40, 150, 40)
            local gc = getconnections or get_signal_cons
            if gc then
                for _, connection in pairs(gc(player.Idled)) do
                    if connection.Disable then connection:Disable() elseif connection.Disconnect then connection:Disconnect() end
                end
            end
            task.spawn(function()
                while antiAfkEnabled do
                    task.wait(math.random(300, 600))
                    local character = player.Character
                    if character then
                        local humanoid = character:FindFirstChild("Humanoid")
                        if humanoid then humanoid.Jump = true end
                    end
                end
            end)
            task.spawn(function()
                while antiAfkEnabled do
                    task.wait(1) 
                    pcall(function()
                        local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
                        if promptGui then
                            local overlay = promptGui:FindFirstChild("promptOverlay")
                            if overlay and overlay:FindFirstChild("ErrorPrompt") then
                                print("[AutoFarm] 🚨 Layar Error Terdeteksi! RECONNECTING...")
                                TeleportService:Teleport(game.PlaceId, player)
                                task.wait(10)
                            end
                        end
                    end)
                end
            end)
        else
            BtnAntiAFK.Text = "Auto-Reconnect : OFF"
            BtnAntiAFK.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        end
    end

    BtnAutoFarm.MouseButton1Click:Connect(function() toggleAutoFarm() end)
    BtnAntiAFK.MouseButton1Click:Connect(function() toggleAntiAFK() end)
    BtnClose.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

    -- ==========================================
    -- [LAPIS 4] AUTO-LOBBY BYPASS (PURE REMOTE)
    -- ==========================================
    task.spawn(function()
        local mainMenu = PlayerGui:WaitForChild("mainMenuSystem", 999)
        
        -- Kita pantau terus layarnya. Begitu UI menu muncul, sikat!
        while task.wait(1) do
            if mainMenu and mainMenu.Enabled then
                print("[AutoFarm] 🏠 Menu Terdeteksi. Menembak Remote Bypass...")
                task.wait(4) -- Jeda santai biar gamenya ngerender UI dulu
                
                pcall(function()
                    local teamRemote = jobEvents:WaitForChild("TeamChangeRequest", 10)
                    if teamRemote then
                        teamRemote:FireServer("Office Worker", 0, 0, 0, "MainMenu")
                    end
                end)
                task.wait(1.5) 
                
                pcall(function()
                    local toggleRemote = ReplicatedStorage:WaitForChild("menuToggleRequest", 10)
                    if toggleRemote then toggleRemote:FireServer() end
                end)
                task.wait(1)
                
                mainMenu.Enabled = false 
                print("[AutoFarm] ✅ Berhasil Spawn!")
                
                task.wait(3)
                
                -- LANGSUNG NYALAKAN FITUR!
                toggleAutoFarm(true)
                toggleAntiAFK(true)
                break -- Keluar dari loop bypass
            end
        end
    end)

    -- ==========================================
    -- FUNGSI JALAN AMAN (PATHFINDING)
    -- ==========================================
    local function smartWalkTo(targetPosition)
        local character = player.Character
        if not character then return end
        local humanoid = character:FindFirstChild("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not rootPart then return end

        local path = PathfindingService:CreatePath({
            AgentRadius = 2,
            AgentHeight = 5,
            AgentCanJump = false 
        })

        pcall(function()
            path:ComputeAsync(rootPart.Position, targetPosition)
        end)

        if path.Status == Enum.PathStatus.Success then
            local waypoints = path:GetWaypoints()
            for _, waypoint in ipairs(waypoints) do
                if not autoFarmEnabled then return end
                humanoid:MoveTo(waypoint.Position)
                humanoid.MoveToFinished:Wait()
            end
        else
            humanoid:MoveTo(targetPosition)
            humanoid.MoveToFinished:Wait()
        end
    end

    -- ==========================================
    -- SISTEM PENJAWAB SOAL
    -- ==========================================
    generateQuestion.OnClientEvent:Connect(function(questionText, optionsTable, sessionUUID)
        if not autoFarmEnabled or isPrinting or isAnswering then return end
        isAnswering = true
        currentState = "WORKING"
        local num1, operator, num2 = string.match(questionText, "(%-?%d+)%s*([%+%-xX%*/])%s*(%-?%d+)")
        if num1 and operator and num2 then
            num1, num2 = tonumber(num1), tonumber(num2)
            local calculatedAnswer
            if operator == "+" then calculatedAnswer = num1 + num2
            elseif operator == "-" then calculatedAnswer = num1 - num2
            elseif operator == "*" or operator:lower() == "x" then calculatedAnswer = num1 * num2
            elseif operator == "/" then calculatedAnswer = num1 / num2
            end

            local correctOptionID = nil
            for _, option in ipairs(optionsTable) do
                local optNum = tonumber(string.match(tostring(option.Text), "(%-?%d+)"))
                if optNum == calculatedAnswer then correctOptionID = option.ID break end
            end

            if correctOptionID and sessionUUID then
                task.wait(1.2 + (math.random(8, 18) / 10)) 
                if autoFarmEnabled then correctAnswer:FireServer(correctOptionID, sessionUUID) end
            end
        end
        isAnswering = false
    end)

    correctAnswer.OnClientEvent:Connect(function(status)
        if not autoFarmEnabled then return end
        if status == "success" then
            task.wait(0.2)
            if not isPrinting and not isAsking and autoFarmEnabled then
                isAsking = true
                generateQuestion:FireServer()
                isAsking = false
            end
        end
    end)

    -- ==========================================
    -- SISTEM INTERAKSI PRINTER
    -- ==========================================
    assignPrintJob.OnClientEvent:Connect(function(printerName)
        if not autoFarmEnabled then return end
        targetPrinterName = printerName
        isPrinting = true
        currentState = "PRINTING"
    end)

    clearPrintJob.OnClientEvent:Connect(function()
        targetPrinterName = nil
        isPrinting = false
        currentState = "COOLDOWN" 
    end)

    -- ==========================================
    -- LOOP UTAMA PERGERAKAN
    -- ==========================================
    task.spawn(function()
        while task.wait(0.5) do
            local character = player.Character
            if not character then continue end
            local humanoid = character:FindFirstChild("Humanoid")
            if not humanoid then continue end
            
            if not autoFarmEnabled then
                if humanoid.Sit then humanoid.Sit = false end
                continue
            end
            
            if currentState == "COOLDOWN" then
                if humanoid.Sit then humanoid.Sit = false end
                local cooldownTimer = 0
                while cooldownTimer < 2 and autoFarmEnabled do
                    task.wait(1)
                    cooldownTimer = cooldownTimer + 1
                end
                if autoFarmEnabled then currentState = "IDLE" end
                continue
            end
            
            if currentState == "IDLE" then
                if humanoid.Sit then
                    humanoid.Sit = false
                    task.wait(0.5)
                end
                
                local targetSetup = nil
                
                if useLockedDesk and targetDeskCoordinate then
                    local closestDist = math.huge
                    for _, setup in ipairs(allSetups) do
                        if setup:FindFirstChild("Seat") then
                            local dist = (setup.Seat.Position - targetDeskCoordinate).Magnitude
                            if dist < closestDist then
                                closestDist = dist
                                if not setup.Seat.Occupant then targetSetup = setup end
                            end
                        end
                    end
                else
                    for _, setup in ipairs(allSetups) do
                        if not setup.Seat.Occupant then
                            targetSetup = setup
                            break
                        end
                    end
                end
                
                if targetSetup then
                    smartWalkTo(targetSetup.Seat.Position)
                    if autoFarmEnabled then
                        targetSetup.Seat:Sit(humanoid)
                        currentState = "WORKING"
                    end
                end
                
            elseif currentState == "PRINTING" and targetPrinterName then
                if humanoid.Sit then
                    humanoid.Sit = false
                    task.wait(0.5)
                end
                
                local printerFolder = computersFolder:FindFirstChild(targetPrinterName)
                if printerFolder and printerFolder:FindFirstChild("Part") then
                    local printerPart = printerFolder.Part
                    
                    smartWalkTo(printerPart.Position)
                    
                    if autoFarmEnabled then
                        local prompt = printerPart:FindFirstChildWhichIsA("ProximityPrompt")
                        if prompt then
                            local waitLimit = 0
                            while not prompt.Enabled and waitLimit < 10 do
                                task.wait(0.5)
                                waitLimit = waitLimit + 1
                            end
                            if prompt.Enabled then
                                fireproximityprompt(prompt)
                                task.wait(2)
                            end
                        end
                    end
                end
            end
        end
    end)
end)
