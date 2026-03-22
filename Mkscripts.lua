--// MK HUB V3

local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")

-- STATES
local flying = false
local anchored = false
local focusing = false
local espEnabled = false
local noclip = false

-- FLY
local speed = 60
local control = {f=0,b=0,l=0,r=0,u=0,d=0}

local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(1,1,1)*100000

-- GUI
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "MK_HUB"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,200,0,300)
frame.Position = UDim2.new(0,10,0.3,0)
frame.BackgroundColor3 = Color3.fromRGB(10,10,10)

local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,40)
title.Text = "MK HUB"
title.Font = Enum.Font.Code
title.TextColor3 = Color3.fromRGB(0,255,100)
title.BackgroundTransparency = 1
title.TextScaled = true

-- TIGER
local tiger = Instance.new("TextLabel", frame)
tiger.Size = UDim2.new(0,40,0,40)
tiger.Position = UDim2.new(1,-40,0,0)
tiger.Text = "🐯"
tiger.BackgroundTransparency = 1
tiger.TextScaled = true

-- BUTTON FUNC
local function makeButton(text, y, parent)
	local b = Instance.new("TextButton", parent)
	b.Size = UDim2.new(1,-10,0,35)
	b.Position = UDim2.new(0,5,0,y)
	b.Text = text
	b.BackgroundColor3 = Color3.fromRGB(20,20,20)
	b.TextColor3 = Color3.fromRGB(0,200,255)
	b.Font = Enum.Font.Code
	b.TextScaled = true
	
	local s = Instance.new("UIStroke", b)
	s.Thickness = 1
	
	return b
end

-- PAGE 1
local flyBtn = makeButton("Fly (X)",50,frame)
local focusBtn = makeButton("Aim (1)",90,frame)
local anchorBtn = makeButton("Anchor (Z)",130,frame)
local nextBtn = makeButton("Next Page",170,frame)

-- PAGE 2
local page2 = Instance.new("Frame", gui)
page2.Size = frame.Size
page2.Position = frame.Position
page2.BackgroundColor3 = frame.BackgroundColor3
page2.Visible = false

local stroke2 = Instance.new("UIStroke", page2)

local espBtn = makeButton("ESP",50,page2)
local noclipBtn = makeButton("Noclip (N)",100,page2)
local backBtn = makeButton("Back",150,page2)

-- AIM CIRCLE (LITT OPP)
local circle = Instance.new("Frame", gui)
circle.Size = UDim2.new(0,150,0,150)
circle.Position = UDim2.new(0.5,-75,0.45,-75)
circle.BackgroundTransparency = 1
circle.Visible = false

local corner = Instance.new("UICorner", circle)
corner.CornerRadius = UDim.new(1,0)

local circleStroke = Instance.new("UIStroke", circle)

-- ESP
local espObjects = {}

local function createESP(plr)
	if espObjects[plr] then return end
	
	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.new(0,200,0,50)
	bill.AlwaysOnTop = true
	
	local text = Instance.new("TextLabel", bill)
	text.Size = UDim2.new(1,0,1,0)
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.fromRGB(200,0,255)
	text.Font = Enum.Font.Code
	text.TextScaled = true
	
	espObjects[plr] = {gui = bill, label = text}
end

-- INPUT
UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	
	if input.KeyCode == Enum.KeyCode.X then
		flying = not flying
		bv.Parent = flying and hrp or nil
	end
	
	if input.KeyCode == Enum.KeyCode.One then
		focusing = not focusing
		circle.Visible = focusing
	end
	
	if input.KeyCode == Enum.KeyCode.Z then
		anchored = not anchored
		hrp.Anchored = anchored
	end
	
	if input.KeyCode == Enum.KeyCode.N then
		noclip = not noclip
	end
	
	-- movement
	if input.KeyCode == Enum.KeyCode.W then control.f = 1 end
	if input.KeyCode == Enum.KeyCode.S then control.b = 1 end
	if input.KeyCode == Enum.KeyCode.A then control.l = 1 end
	if input.KeyCode == Enum.KeyCode.D then control.r = 1 end
	if input.KeyCode == Enum.KeyCode.Space then control.u = 1 end
	if input.KeyCode == Enum.KeyCode.LeftShift then control.d = 1 end
end)

UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.W then control.f = 0 end
	if input.KeyCode == Enum.KeyCode.S then control.b = 0 end
	if input.KeyCode == Enum.KeyCode.A then control.l = 0 end
	if input.KeyCode == Enum.KeyCode.D then control.r = 0 end
	if input.KeyCode == Enum.KeyCode.Space then control.u = 0 end
	if input.KeyCode == Enum.KeyCode.LeftShift then control.d = 0 end
end)

-- BUTTONS
flyBtn.MouseButton1Click:Connect(function()
	flying = not flying
	bv.Parent = flying and hrp or nil
end)

focusBtn.MouseButton1Click:Connect(function()
	focusing = not focusing
	circle.Visible = focusing
end)

anchorBtn.MouseButton1Click:Connect(function()
	anchored = not anchored
	hrp.Anchored = anchored
end)

espBtn.MouseButton1Click:Connect(function()
	espEnabled = not espEnabled
end)

noclipBtn.MouseButton1Click:Connect(function()
	noclip = not noclip
end)

nextBtn.MouseButton1Click:Connect(function()
	frame.Visible = false
	page2.Visible = true
end)

backBtn.MouseButton1Click:Connect(function()
	frame.Visible = true
	page2.Visible = false
end)

-- TARGET (MER AGGRESSIV)
local function getScreenTarget()
	local cam = workspace.CurrentCamera
	local closest = nil
	local dist = math.huge
	
	for _,plr in pairs(game.Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			local pos, onScreen = cam:WorldToViewportPoint(plr.Character.HumanoidRootPart.Position)
			
			if onScreen then
				local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
				local mag = (Vector2.new(pos.X,pos.Y) - center).Magnitude
				
				if mag < dist then
					dist = mag
					closest = plr
				end
			end
		end
	end
	
	return closest
end

-- LOOP
local hue = 0

RunService.RenderStepped:Connect(function()
	hue += 0.01
	if hue > 1 then hue = 0 end
	
	local col = Color3.fromHSV(hue,1,1)
	stroke.Color = col
	stroke2.Color = col
	circleStroke.Color = col
	
	-- FLY
	if flying then
		local cam = workspace.CurrentCamera
		
		local move =
			(cam.CFrame.LookVector * (control.f - control.b)) +
			(cam.CFrame.RightVector * (control.r - control.l)) +
			(Vector3.new(0,1,0) * (control.u - control.d))
		
		bv.Velocity = move.Magnitude > 0 and move.Unit * speed or Vector3.zero
	end
	
	-- STRONG FOCUS (RASKERE)
	if focusing then
		local target = getScreenTarget()
		
		if target and target.Character then
			local t = target.Character:FindFirstChild("HumanoidRootPart")
			if t then
				local cam = workspace.CurrentCamera
				cam.CFrame = cam.CFrame:Lerp(
					CFrame.new(cam.CFrame.Position, t.Position),
					0.25 -- raskere (mer "snap")
				)
			end
		end
	end
	
	-- ESP
	if espEnabled then
		for _,plr in pairs(game.Players:GetPlayers()) do
			if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
				createESP(plr)
				
				local esp = espObjects[plr]
				local head = plr.Character.Head
				
				esp.gui.Parent = head
				
				local dist = math.floor((head.Position - hrp.Position).Magnitude)
				esp.label.Text = plr.Name.." | "..dist.." studs"
			end
		end
	end
	
	-- NOCLIP
	if noclip and char then
		for _,part in pairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)