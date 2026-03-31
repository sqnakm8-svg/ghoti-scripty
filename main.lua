-- GUI رئيسي كبير يظهر مباشرة في الوسط
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0,400,0,600)
Main.Position = UDim2.new(0.5,-200,0.5,-300) -- وسط الشاشة
Main.BackgroundColor3 = Color3.fromRGB(30,30,30)
Main.Active = true
Main.Draggable = true
Main.BorderSizePixel = 0

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1,0,0,50)
Title.Text = "قوطي الماب - قائمة المميزات"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.BackgroundColor3 = Color3.fromRGB(50,50,50)
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true

-- ❌ زر إغلاق
local CloseBtn = Instance.new("TextButton", Main)
CloseBtn.Size = UDim2.new(0,50,0,50)
CloseBtn.Position = UDim2.new(1,-50,0,0)
CloseBtn.Text = "X"
CloseBtn.BackgroundColor3 = Color3.fromRGB(150,0,0)
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.MouseButton1Click:Connect(function()
	ScreenGui:Destroy()
end)

-- 🔽 زر تصغير
local MinBtn = Instance.new("TextButton", Main)
MinBtn.Size = UDim2.new(0,50,0,50)
MinBtn.Position = UDim2.new(1,-100,0,0)
MinBtn.Text = "-"
MinBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
MinBtn.TextColor3 = Color3.fromRGB(255,255,255)

-- 🔲 المربع الصغير لإعادة فتح GUI
local Mini = Instance.new("TextButton", ScreenGui)
Mini.Size = UDim2.new(0,70,0,70)
Mini.Position = UDim2.new(0.5,-35,0.5,-35)
Mini.Text = "قوطي"
Mini.BackgroundColor3 = Color3.fromRGB(40,40,40)
Mini.TextColor3 = Color3.fromRGB(255,255,255)
Mini.Visible = false
Mini.Active = true
Mini.Draggable = true

-- تصغير وفتح
MinBtn.MouseButton1Click:Connect(function()
	Main.Visible = false
	Mini.Visible = true
end)
Mini.MouseButton1Click:Connect(function()
	Main.Visible = true
	Mini.Visible = false
end)

-- دالة إنشاء زر
function createButton(parent,text,posY,callback)
	local btn = Instance.new("TextButton", parent)
	btn.Size = UDim2.new(1,-20,0,40)
	btn.Position = UDim2.new(0,10,0,posY)
	btn.Text = text
	btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.MouseButton1Click:Connect(callback)
end

-- 🟦 قسم الوقت والجو
local function createSection(title,startY)
	local secFrame = Instance.new("Frame", Main)
	secFrame.Size = UDim2.new(1,-20,0,120)
	secFrame.Position = UDim2.new(0,10,0,startY)
	secFrame.BackgroundColor3 = Color3.fromRGB(45,45,45)
	secFrame.BorderSizePixel = 0
	local secTitle = Instance.new("TextLabel", secFrame)
	secTitle.Size = UDim2.new(1,0,0,30)
	secTitle.Text = title
	secTitle.BackgroundColor3 = Color3.fromRGB(70,70,70)
	secTitle.TextColor3 = Color3.fromRGB(255,255,255)
	secTitle.Font = Enum.Font.GothamBold
	secTitle.TextScaled = true
	return secFrame
end

local timeSection = createSection("الوقت والجو",60)
createButton(timeSection,"ليل",40,function() game.Lighting.ClockTime=0 end)
createButton(timeSection,"نهار",80,function() game.Lighting.ClockTime=14 end)
createButton(timeSection,"بدون ضباب",120,function() game.Lighting.FogEnd=100000 end)

-- 🟩 قسم الحركة والمميزات
local movementSection = createSection("الحركة والمميزات",200)

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local flying = false
local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(1,1,1)*1000000
local UIS = game:GetService("UserInputService")

function toggleFly()
	flying = not flying
	bv.Parent = flying and hrp or nil
end
createButton(movementSection,"طيران",40,toggleFly)
createButton(movementSection,"سرعة",80,function() char.Humanoid.WalkSpeed=80 end)
local noclip=false
createButton(movementSection,"Noclip",120,function() noclip = not noclip end)
game:GetService("RunService").Stepped:Connect(function()
	if noclip then
		for _,v in pairs(char:GetDescendants()) do
			if v:IsA("BasePart") then v.CanCollide=false end
		end
	end
end)

-- Teleport & تتبع
local NameBox = Instance.new("TextBox", movementSection)
NameBox.Size=UDim2.new(1,0,0,40)
NameBox.Position=UDim2.new(0,0,0,170)
NameBox.PlaceholderText="اسم اللاعب"
NameBox.TextColor3=Color3.fromRGB(255,255,255)
NameBox.BackgroundColor3=Color3.fromRGB(50,50,50)
NameBox.Font=Enum.Font.GothamBold
NameBox.TextScaled=true

createButton(movementSection,"Teleport",220,function()
	local n=string.lower(NameBox.Text)
	for _,p in pairs(game.Players:GetPlayers()) do
		if string.sub(string.lower(p.Name),1,#n)==n and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			hrp.CFrame = p.Character.HumanoidRootPart.CFrame + Vector3.new(2,0,0)
		end
	end
end)

local follow=false
local targetPlayer=nil
createButton(movementSection,"تتبع",260,function()
	follow = not follow
	local n=string.lower(NameBox.Text)
	for _,p in pairs(game.Players:GetPlayers()) do
		if string.sub(string.lower(p.Name),1,#n)==n then
			targetPlayer=p
		end
	end
end)
game:GetService("RunService").RenderStepped:Connect(function()
	if follow and targetPlayer and targetPlayer.Character then
		hrp.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(2,0,0)
	end
end)

-- 🟧 قسم أوامر الأدمن
local adminSection = createSection("أوامر الأدمن",420)
local CmdBox = Instance.new("TextBox", adminSection)
CmdBox.Size=UDim2.new(1,0,0,40)
CmdBox.Position=UDim2.new(0,0,0,40)
CmdBox.PlaceholderText="kill / kick / bring / freeze / unfreeze / goto"
CmdBox.TextColor3=Color3.fromRGB(255,255,255)
CmdBox.BackgroundColor3=Color3.fromRGB(50,50,50)
CmdBox.Font=Enum.Font.GothamBold
CmdBox.TextScaled=true

function getPlayer(name)
	for _,p in pairs(game.Players:GetPlayers()) do
		if string.sub(string.lower(p.Name),1,#name)==name then return p end
	end
end

CmdBox.FocusLost:Connect(function(enter)
	if enter then
		local args=string.split(string.lower(CmdBox.Text)," ")
		local cmd=args[1]
		local target=args[2] and getPlayer(args[2])
		if cmd=="kill" and target and target.Character then
			target.Character.Humanoid.Health=0
		elseif cmd=="goto" and target and target.Character then
			hrp.CFrame = target.Character.HumanoidRootPart.CFrame
		elseif cmd=="bring" and target and target.Character then
			target.Character.HumanoidRootPart.CFrame = hrp.CFrame
		elseif cmd=="freeze" and target and target.Character then
			for _,v in pairs(target.Character:GetDescendants()) do
				if v:IsA("BasePart") then v.Anchored=true end
			end
		elseif cmd=="unfreeze" and target and target.Character then
			for _,v in pairs(target.Character:GetDescendants()) do
				if v:IsA("BasePart") then v.Anchored=false end
			end
		end
		CmdBox.Text=""
	end
end)
