local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera
local oldGui = playerGui:FindFirstChild("ToolCheckGui")
if oldGui then oldGui:Destroy() end
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ToolCheckGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui
local uiScaleObj = Instance.new("UIScale")
uiScaleObj.Scale = 1
uiScaleObj.Parent = screenGui
local currentGuiPct = 100
local activeDrag
UserInputService.InputChanged:Connect(function(input)
	local drag = activeDrag
	if drag and input == drag.input then
		local delta = (input.Position - drag.start) / uiScaleObj.Scale
		drag.frame.Position = UDim2.new(drag.pos.X.Scale, drag.pos.X.Offset + delta.X, drag.pos.Y.Scale, drag.pos.Y.Offset + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if activeDrag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		activeDrag = nil
	end
end)
function makeDraggable(handle, frame)
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeDrag = { frame = frame, start = input.Position, pos = frame.Position }
		end
	end)
	handle.InputChanged:Connect(function(input)
		if activeDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			activeDrag.input = input
		end
	end)
end
function makeBtn(parent, text, size, pos, bgColor, textSize)
	local b = Instance.new("TextButton")
	b.Size, b.Position, b.BackgroundColor3 = size, pos, bgColor
	b.TextColor3, b.Font, b.TextSize, b.Text = Color3.new(1, 1, 1), Enum.Font.SourceSansBold, textSize or 13, text
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	return b
end
function makeBox(parent, def, pos, size)
	local tb = Instance.new("TextBox")
	tb.Size, tb.Position, tb.BackgroundColor3, tb.TextColor3 = size, pos, Color3.fromRGB(16, 18, 24), Color3.new(1, 1, 1)
	tb.Text, tb.Font, tb.TextSize, tb.Parent = def, Enum.Font.SourceSansBold, 14, parent
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 5)
	return tb
end
local mainBar = Instance.new("Frame")
mainBar.Size, mainBar.Position, mainBar.BackgroundTransparency, mainBar.Parent = UDim2.new(0, 326, 0, 44), UDim2.new(0.5, -163, 1, -130), 1, screenGui
local checkButton = makeBtn(mainBar, "Check Inventory", UDim2.new(0, 165, 0, 44), UDim2.new(0, 0, 0, 0), Color3.fromRGB(35, 35, 45), 18)
local hideGuiBtn = makeBtn(mainBar, "Hide UI", UDim2.new(0, 68, 0, 44), UDim2.new(0, 170, 0, 0), Color3.fromRGB(55, 55, 70), 14)
local btnPanelToggle = makeBtn(mainBar, "Menu", UDim2.new(0, 56, 0, 44), UDim2.new(0, 243, 0, 0), Color3.fromRGB(50, 110, 180), 14)
makeDraggable(checkButton, mainBar)
local setupModal = Instance.new("Frame")
setupModal.Size, setupModal.Position = UDim2.new(0, 320, 0, 200), UDim2.new(0.5, -160, 0.5, -110)
setupModal.BackgroundColor3, setupModal.Visible, setupModal.ZIndex, setupModal.Parent = Color3.fromRGB(24, 26, 34), false, 10, screenGui
Instance.new("UICorner", setupModal).CornerRadius = UDim.new(0, 10)
local setupTitle = Instance.new("TextLabel")
setupTitle.Size, setupTitle.Position, setupTitle.BackgroundTransparency = UDim2.new(1, -34, 0, 28), UDim2.new(0, 10, 0, 2), 1
setupTitle.Text, setupTitle.TextColor3, setupTitle.Font, setupTitle.TextSize = "Any Shape: Square / Tall / Wide", Color3.fromRGB(230, 235, 250), Enum.Font.SourceSansBold, 15
setupTitle.TextXAlignment, setupTitle.ZIndex, setupTitle.Parent = Enum.TextXAlignment.Left, 11, setupModal
makeDraggable(setupTitle, setupModal)
local closeSetupBtn = makeBtn(setupModal, "X", UDim2.new(0, 24, 0, 24), UDim2.new(1, -28, 0, 4), Color3.fromRGB(175, 50, 50), 13)
closeSetupBtn.ZIndex = 11
closeSetupBtn.MouseButton1Click:Connect(function() setupModal.Visible = false end)
local btnPresetSmall = makeBtn(setupModal, "Square\n32x32 (0.35)", UDim2.new(0, 95, 0, 38), UDim2.new(0, 10, 0, 36), Color3.fromRGB(50, 95, 165), 13)
local btnPresetClassic = makeBtn(setupModal, "Classic\n40x24 (0.35)", UDim2.new(0, 96, 0, 38), UDim2.new(0, 112, 0, 36), Color3.fromRGB(45, 145, 85), 13)
local btnPresetLarge = makeBtn(setupModal, "HD Wide\n64x36 (0.22)", UDim2.new(0, 95, 0, 38), UDim2.new(0, 215, 0, 36), Color3.fromRGB(50, 95, 165), 13)
for _, b in ipairs({btnPresetSmall, btnPresetClassic, btnPresetLarge}) do b.ZIndex = 11 end
local boxCols = makeBox(setupModal, "40", UDim2.new(0, 10, 0, 104), UDim2.new(0, 94, 0, 32))
local boxRows = makeBox(setupModal, "24", UDim2.new(0, 113, 0, 104), UDim2.new(0, 94, 0, 32))
local boxStud = makeBox(setupModal, "0.35", UDim2.new(0, 216, 0, 104), UDim2.new(0, 94, 0, 32))
boxCols.ZIndex, boxRows.ZIndex, boxStud.ZIndex = 11, 11, 11
local btnCustomBuild = makeBtn(setupModal, "Build Custom Screen (Auto-Res)", UDim2.new(1, -20, 0, 38), UDim2.new(0, 10, 0, 146), Color3.fromRGB(125, 75, 185), 14)
btnCustomBuild.ZIndex = 11
local controlPanel = Instance.new("Frame")
controlPanel.Size, controlPanel.Position = UDim2.new(0, 340, 0, 224), UDim2.new(0.5, -170, 1, -362)
controlPanel.BackgroundColor3, controlPanel.Visible, controlPanel.Parent = Color3.fromRGB(25, 25, 32), false, screenGui
Instance.new("UICorner", controlPanel).CornerRadius = UDim.new(0, 10)
local panelTitle = Instance.new("TextLabel")
panelTitle.Size, panelTitle.Position, panelTitle.BackgroundTransparency = UDim2.new(1, -36, 0, 24), UDim2.new(0, 8, 0, 2), 1
panelTitle.Text, panelTitle.TextColor3, panelTitle.Font, panelTitle.TextSize = "F3X Screen (Drag)", Color3.fromRGB(220, 225, 240), Enum.Font.SourceSansBold, 14
panelTitle.TextXAlignment, panelTitle.Parent = Enum.TextXAlignment.Left, controlPanel
makeDraggable(panelTitle, controlPanel)
makeBtn(controlPanel, "_", UDim2.new(0, 24, 0, 20), UDim2.new(1, -28, 0, 2), Color3.fromRGB(70, 75, 95), 13).MouseButton1Click:Connect(function() controlPanel.Visible = false end)
btnPanelToggle.MouseButton1Click:Connect(function() controlPanel.Visible = not controlPanel.Visible end)
local tabEffectsBtn = makeBtn(controlPanel, "Effects", UDim2.new(0, 104, 0, 26), UDim2.new(0, 10, 0, 26), Color3.fromRGB(50, 120, 200), 13)
local tabGamesBtn = makeBtn(controlPanel, "Games", UDim2.new(0, 104, 0, 26), UDim2.new(0, 118, 0, 26), Color3.fromRGB(45, 48, 62), 13)
local tabToolsBtn = makeBtn(controlPanel, "Tools & Settings", UDim2.new(0, 104, 0, 26), UDim2.new(0, 226, 0, 26), Color3.fromRGB(45, 48, 62), 12)
local pageEffects = Instance.new("Frame")
pageEffects.Size, pageEffects.Position, pageEffects.BackgroundTransparency, pageEffects.Parent = UDim2.new(1, 0, 0, 122), UDim2.new(0, 0, 0, 56), 1, controlPanel
local pageGames = Instance.new("Frame")
pageGames.Size, pageGames.Position, pageGames.BackgroundTransparency, pageGames.Visible, pageGames.Parent = UDim2.new(1, 0, 0, 122), UDim2.new(0, 0, 0, 56), 1, false, controlPanel
local pageTools = Instance.new("Frame")
pageTools.Size, pageTools.Position, pageTools.BackgroundTransparency, pageTools.Visible, pageTools.Parent = UDim2.new(1, 0, 0, 122), UDim2.new(0, 0, 0, 56), 1, false, controlPanel
function switchTab(tabName)
	pageEffects.Visible = (tabName == "Effects")
	pageGames.Visible = (tabName == "Games")
	pageTools.Visible = (tabName == "Tools")
	tabEffectsBtn.BackgroundColor3 = (tabName == "Effects") and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(45, 48, 62)
	tabGamesBtn.BackgroundColor3 = (tabName == "Games") and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(45, 48, 62)
	tabToolsBtn.BackgroundColor3 = (tabName == "Tools") and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(45, 48, 62)
end
tabEffectsBtn.MouseButton1Click:Connect(function() switchTab("Effects") end)
tabGamesBtn.MouseButton1Click:Connect(function() switchTab("Games") end)
tabToolsBtn.MouseButton1Click:Connect(function() switchTab("Tools") end)
local btnCapture = makeBtn(pageEffects, "1. Capture", UDim2.new(0, 102, 0, 32), UDim2.new(0, 10, 0, 2), Color3.fromRGB(50, 120, 200))
local btnRainbowWave = makeBtn(pageEffects, "2. Rainbow", UDim2.new(0, 102, 0, 32), UDim2.new(0, 119, 0, 2), Color3.fromRGB(45, 45, 60))
local btnOceanWave = makeBtn(pageEffects, "3. Ocean", UDim2.new(0, 102, 0, 32), UDim2.new(0, 228, 0, 2), Color3.fromRGB(45, 45, 60))
local btnPlasma = makeBtn(pageEffects, "4. Plasma", UDim2.new(0, 102, 0, 32), UDim2.new(0, 10, 0, 40), Color3.fromRGB(45, 45, 60))
local btnMatrix = makeBtn(pageEffects, "5. Matrix", UDim2.new(0, 102, 0, 32), UDim2.new(0, 119, 0, 40), Color3.fromRGB(45, 45, 60))
local btnFire = makeBtn(pageEffects, "6. Fire", UDim2.new(0, 102, 0, 32), UDim2.new(0, 228, 0, 40), Color3.fromRGB(45, 45, 60))
local btnKaleido = makeBtn(pageEffects, "7. Kaleido", UDim2.new(0, 156, 0, 32), UDim2.new(0, 10, 0, 78), Color3.fromRGB(45, 45, 60))
local btnDrawMode = makeBtn(pageEffects, "8. Draw Pad", UDim2.new(0, 156, 0, 32), UDim2.new(0, 174, 0, 78), Color3.fromRGB(165, 75, 145))
local btnTowerDef = makeBtn(pageGames, "9. TD", UDim2.new(0, 102, 0, 32), UDim2.new(0, 10, 0, 2), Color3.fromRGB(185, 85, 45))
local btnSnake = makeBtn(pageGames, "10. Snake", UDim2.new(0, 102, 0, 32), UDim2.new(0, 119, 0, 2), Color3.fromRGB(45, 165, 80))
local btnPong = makeBtn(pageGames, "11. Pong", UDim2.new(0, 102, 0, 32), UDim2.new(0, 228, 0, 2), Color3.fromRGB(65, 115, 200))
local btnMinecraft = makeBtn(pageGames, "12. Minecraft", UDim2.new(0, 76, 0, 32), UDim2.new(0, 10, 0, 40), Color3.fromRGB(55, 135, 65), 11)
local btnChess = makeBtn(pageGames, "13. Chess", UDim2.new(0, 76, 0, 32), UDim2.new(0, 91, 0, 40), Color3.fromRGB(140, 105, 55), 11)
local btnTicTacToe = makeBtn(pageGames, "14. TTT", UDim2.new(0, 76, 0, 32), UDim2.new(0, 172, 0, 40), Color3.fromRGB(55, 115, 155), 11)
local btnNotepad = makeBtn(pageGames, "15. Note", UDim2.new(0, 76, 0, 32), UDim2.new(0, 254, 0, 40), Color3.fromRGB(70, 90, 130), 11)
local btnFNF = makeBtn(pageGames, "16. FNF Chart", UDim2.new(0, 156, 0, 30), UDim2.new(0, 10, 0, 78), Color3.fromRGB(165, 75, 145), 12)
local btnLessLag = makeBtn(pageTools, "Less Lag: OFF", UDim2.new(0, 156, 0, 32), UDim2.new(0, 10, 0, 2), Color3.fromRGB(75, 65, 125))
local btnHideBlocks = makeBtn(pageTools, "Hide Blocks: OFF", UDim2.new(0, 156, 0, 32), UDim2.new(0, 174, 0, 2), Color3.fromRGB(65, 95, 125))
local btnGuiDown = makeBtn(pageTools, "GUI -", UDim2.new(0, 44, 0, 32), UDim2.new(0, 10, 0, 40), Color3.fromRGB(55, 60, 75), 12)
local lblGuiScale = Instance.new("TextLabel")
lblGuiScale.Size, lblGuiScale.Position, lblGuiScale.BackgroundColor3 = UDim2.new(0, 62, 0, 32), UDim2.new(0, 57, 0, 40), Color3.fromRGB(18, 20, 26)
lblGuiScale.Text, lblGuiScale.TextColor3, lblGuiScale.Font, lblGuiScale.TextSize, lblGuiScale.Parent = "100%", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 13, pageTools
Instance.new("UICorner", lblGuiScale).CornerRadius = UDim.new(0, 6)
local btnGuiUp = makeBtn(pageTools, "GUI +", UDim2.new(0, 44, 0, 32), UDim2.new(0, 122, 0, 40), Color3.fromRGB(55, 60, 75), 12)
local btnChatCmds = makeBtn(pageTools, "Chat Cmds: OFF", UDim2.new(0, 156, 0, 32), UDim2.new(0, 174, 0, 40), Color3.fromRGB(65, 65, 85))
local btnSaveCapture = makeBtn(pageTools, "Save Capture", UDim2.new(0, 156, 0, 30), UDim2.new(0, 10, 0, 78), Color3.fromRGB(45, 135, 85), 12)
local btnLoadCapture = makeBtn(pageTools, "Load Capture", UDim2.new(0, 156, 0, 30), UDim2.new(0, 174, 0, 78), Color3.fromRGB(55, 105, 175), 12)
local btnTogglePlay = makeBtn(controlPanel, "Stop / Pause", UDim2.new(0, 320, 0, 34), UDim2.new(0, 10, 0, 182), Color3.fromRGB(185, 55, 55), 14)
function updateGuiScale(delta)
	currentGuiPct = math.clamp(currentGuiPct + delta, 50, 200)
	uiScaleObj.Scale = currentGuiPct / 100
	lblGuiScale.Text = currentGuiPct .. "%"
end
btnGuiDown.MouseButton1Click:Connect(function() updateGuiScale(-10) end)
btnGuiUp.MouseButton1Click:Connect(function() updateGuiScale(10) end)
local presetButtons = {
	Capture = btnCapture, RainbowWave = btnRainbowWave, OceanWave = btnOceanWave,
	Plasma = btnPlasma, Matrix = btnMatrix, Fire = btnFire, Kaleido = btnKaleido,
	Draw = btnDrawMode, TowerDef = btnTowerDef, Snake = btnSnake, Pong = btnPong,
	Minecraft = btnMinecraft, Chess = btnChess, TicTacToe = btnTicTacToe, Notepad = btnNotepad, FNF = btnFNF,
}
local effectIndexMap = {
	"Capture", "RainbowWave", "OceanWave", "Plasma", "Matrix", "Fire", "Kaleido",
	"Draw", "TowerDef", "Snake", "Pong", "Minecraft", "Chess", "TicTacToe", "Notepad", "FNF"
}
local isActivated, isPaused, isUiHidden, chatCmdsEnabled = false, false, false, false
local lessLagEnabled, hideBlocksHost = false, false
local currentMode = "Capture"
local renderConnection = nil
local createdParts, gridMap = {}, {}
local savedCaptureColors, savedCaptureManifest, capturePlayback = nil, nil, false
local savedCaptureWidth, savedCaptureHeight = 0, 0
local CAPTURE_FILE = "ToolCheck_Capture.json"
local notepadText = "HELLO ROBLOX!"
local fontScales = { 0.5, 0.75, 1, 2, 3 }
local fontScaleIdx, notepadFontScale = 3, 1
local drawFrames = { {} }
local currentFrameIdx = 1
local isPlayingAnim = false
local animFps = 6
local activeBrushColor = Color3.fromRGB(255, 50, 50)
local isDrawingMouse = false
local DRAW_W, DRAW_H = 40, 24
local pixelArtMode = true
local penSize = 1
local drawFrame, drawPadArea, rebuildDrawGrid, loadAnimationCodeString
do
	drawFrame = Instance.new("Frame")
	drawFrame.Size, drawFrame.Position = UDim2.new(0, 300, 0, 298), UDim2.new(0.04, 0, 0.12, 0)
	drawFrame.BackgroundColor3, drawFrame.Visible, drawFrame.Parent = Color3.fromRGB(22, 24, 30), false, screenGui
	Instance.new("UICorner", drawFrame).CornerRadius = UDim.new(0, 8)
	local drawTitle = Instance.new("TextLabel")
	drawTitle.Size, drawTitle.Position, drawTitle.BackgroundTransparency = UDim2.new(1, -155, 0, 24), UDim2.new(0, 8, 0, 2), 1
	drawTitle.Text, drawTitle.TextColor3, drawTitle.Font, drawTitle.TextSize = "Draw Pad (Auto-Res)", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 13
	drawTitle.TextXAlignment, drawTitle.Parent = Enum.TextXAlignment.Left, drawFrame
	makeDraggable(drawTitle, drawFrame)
	local btnAnimCode = makeBtn(drawFrame, "Code", UDim2.new(0, 42, 0, 22), UDim2.new(1, -148, 0, 2), Color3.fromRGB(115, 70, 175), 11)
	local btnClearDraw = makeBtn(drawFrame, "Clear", UDim2.new(0, 44, 0, 22), UDim2.new(1, -102, 0, 2), Color3.fromRGB(80, 85, 105), 11)
	local btnFillDraw = makeBtn(drawFrame, "Fill", UDim2.new(0, 30, 0, 22), UDim2.new(1, -55, 0, 2), Color3.fromRGB(50, 120, 190), 11)
	makeBtn(drawFrame, "_", UDim2.new(0, 20, 0, 22), UDim2.new(1, -22, 0, 2), Color3.fromRGB(70, 75, 95), 12).MouseButton1Click:Connect(function() drawFrame.Visible = false end)
	local paletteColors = {
		Color3.fromRGB(255, 45, 45), Color3.fromRGB(255, 145, 25), Color3.fromRGB(255, 230, 40),
		Color3.fromRGB(45, 215, 85), Color3.fromRGB(0, 195, 255), Color3.fromRGB(75, 95, 255),
		Color3.fromRGB(195, 55, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(18, 18, 22)
	}
	for i, col in ipairs(paletteColors) do
		makeBtn(drawFrame, "", UDim2.new(0, 28, 0, 22), UDim2.new(0, 8 + (i - 1) * 31, 0, 28), col, 10).MouseButton1Click:Connect(function() activeBrushColor = col end)
	end
	local btnPrevFrame = makeBtn(drawFrame, "<", UDim2.new(0, 24, 0, 22), UDim2.new(0, 8, 0, 54), Color3.fromRGB(55, 60, 78), 12)
	local lblFrameNum = Instance.new("TextLabel")
	lblFrameNum.Size, lblFrameNum.Position, lblFrameNum.BackgroundColor3 = UDim2.new(0, 56, 0, 22), UDim2.new(0, 34, 0, 54), Color3.fromRGB(16, 18, 24)
	lblFrameNum.Text, lblFrameNum.TextColor3, lblFrameNum.Font, lblFrameNum.TextSize, lblFrameNum.Parent = "1 / 1", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 12, drawFrame
	Instance.new("UICorner", lblFrameNum).CornerRadius = UDim.new(0, 5)
	local btnNextFrame = makeBtn(drawFrame, ">", UDim2.new(0, 24, 0, 22), UDim2.new(0, 92, 0, 54), Color3.fromRGB(55, 60, 78), 12)
	local btnAddFrame = makeBtn(drawFrame, "+Frame", UDim2.new(0, 50, 0, 22), UDim2.new(0, 120, 0, 54), Color3.fromRGB(45, 145, 85), 11)
	local btnDupFrame = makeBtn(drawFrame, "Copy", UDim2.new(0, 40, 0, 22), UDim2.new(0, 174, 0, 54), Color3.fromRGB(65, 105, 165), 11)
	local btnPlayAnim = makeBtn(drawFrame, "Play", UDim2.new(0, 72, 0, 22), UDim2.new(0, 218, 0, 54), Color3.fromRGB(165, 80, 140), 11)
	local btnFpsDown = makeBtn(drawFrame, "FPS-", UDim2.new(0, 42, 0, 22), UDim2.new(0, 8, 0, 80), Color3.fromRGB(55, 60, 78), 11)
	local lblFpsVal = Instance.new("TextLabel")
	lblFpsVal.Size, lblFpsVal.Position, lblFpsVal.BackgroundColor3 = UDim2.new(0, 62, 0, 22), UDim2.new(0, 52, 0, 80), Color3.fromRGB(16, 18, 24)
	lblFpsVal.Text, lblFpsVal.TextColor3, lblFpsVal.Font, lblFpsVal.TextSize, lblFpsVal.Parent = "6 FPS", Color3.fromRGB(140, 220, 170), Enum.Font.SourceSansBold, 11, drawFrame
	Instance.new("UICorner", lblFpsVal).CornerRadius = UDim.new(0, 5)
	local btnFpsUp = makeBtn(drawFrame, "FPS+", UDim2.new(0, 42, 0, 22), UDim2.new(0, 116, 0, 80), Color3.fromRGB(55, 60, 78), 11)
	local btnDelFrame = makeBtn(drawFrame, "Del Frame", UDim2.new(0, 128, 0, 22), UDim2.new(0, 162, 0, 80), Color3.fromRGB(165, 55, 55), 11)
	local btnPixelArt = makeBtn(drawFrame, "Pixel Art: ON", UDim2.new(0, 138, 0, 22), UDim2.new(0, 8, 0, 106), Color3.fromRGB(45, 145, 85), 11)
	local btnPenSize = makeBtn(drawFrame, "Pen Size: 1", UDim2.new(0, 138, 0, 22), UDim2.new(0, 152, 0, 106), Color3.fromRGB(55, 105, 175), 11)
	btnPixelArt.MouseButton1Click:Connect(function()
		pixelArtMode = not pixelArtMode
		btnPixelArt.Text = pixelArtMode and "Pixel Art: ON" or "Pixel Art: OFF (Circle)"
		btnPixelArt.BackgroundColor3 = pixelArtMode and Color3.fromRGB(45, 145, 85) or Color3.fromRGB(165, 85, 145)
	end)
	btnPenSize.MouseButton1Click:Connect(function()
		penSize = (penSize % 5) + 1
		btnPenSize.Text = "Pen Size: " .. penSize
	end)
	drawPadArea = Instance.new("Frame")
	drawPadArea.Size, drawPadArea.Position = UDim2.new(0, 284, 0, 158), UDim2.new(0, 8, 0, 132)
	drawPadArea.BackgroundColor3, drawPadArea.Parent = Color3.fromRGB(245, 247, 252), drawFrame
	local drawCells = {}
	local function syncDrawCanvasUi()
		lblFrameNum.Text = currentFrameIdx .. " / " .. #drawFrames
		local frameData = drawFrames[currentFrameIdx] or {}
		for key, cell in pairs(drawCells) do cell.BackgroundColor3 = frameData[key] or Color3.fromRGB(245, 247, 252) end
	end
	local function applyBrushAt(cc, cr)
		local rad = (penSize - 1) * 0.65
		local minOff, maxOff = -math.ceil(rad), math.ceil(rad)
		for dy = minOff, maxOff do
			for dx = minOff, maxOff do
				local tc, tr = cc + dx, cr + dy
				if tc >= 1 and tc <= DRAW_W and tr >= 1 and tr <= DRAW_H then
					local inside = pixelArtMode or ((dx * dx + dy * dy) <= (rad * rad + 0.25))
					if inside then
						local key = tc .. "_" .. tr
						drawFrames[currentFrameIdx][key] = activeBrushColor
						if drawCells[key] then drawCells[key].BackgroundColor3 = activeBrushColor end
					end
				end
			end
		end
	end
	rebuildDrawGrid = function(w, h)
		DRAW_W, DRAW_H = w, h
		drawFrames, currentFrameIdx, drawCells = { {} }, 1, {}
		for _, ch in ipairs(drawPadArea:GetChildren()) do ch:Destroy() end
		for r = 1, DRAW_H do
			for c = 1, DRAW_W do
				local cell = Instance.new("TextButton")
				cell.BorderSizePixel, cell.Size = 0, UDim2.new(1 / DRAW_W, 0, 1 / DRAW_H, 0)
				cell.Position, cell.BackgroundColor3, cell.Text, cell.Parent = UDim2.new((c - 1) / DRAW_W, 0, (DRAW_H - r) / DRAW_H, 0), Color3.fromRGB(245, 247, 252), "", drawPadArea
				drawCells[c .. "_" .. r] = cell
				cell.MouseButton1Down:Connect(function() isDrawingMouse = true; applyBrushAt(c, r) end)
				cell.MouseEnter:Connect(function() if isDrawingMouse then applyBrushAt(c, r) end end)
			end
		end
		syncDrawCanvasUi()
	end
	rebuildDrawGrid(40, 24)
	local animCodeModal = Instance.new("Frame")
	animCodeModal.Size, animCodeModal.Position = UDim2.new(0, 300, 0, 152), UDim2.new(0.5, -150, 0.5, -76)
	animCodeModal.BackgroundColor3, animCodeModal.Visible, animCodeModal.ZIndex, animCodeModal.Parent = Color3.fromRGB(20, 22, 28), false, 15, screenGui
	Instance.new("UICorner", animCodeModal).CornerRadius = UDim.new(0, 8)
	local codeTitle = Instance.new("TextLabel")
	codeTitle.Size, codeTitle.Position, codeTitle.BackgroundTransparency = UDim2.new(1, -30, 0, 24), UDim2.new(0, 8, 0, 2), 1
	codeTitle.Text, codeTitle.TextColor3, codeTitle.Font, codeTitle.TextSize = "Animation Code (Export / Import)", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 13
	codeTitle.TextXAlignment, codeTitle.ZIndex, codeTitle.Parent = Enum.TextXAlignment.Left, 16, animCodeModal
	makeDraggable(codeTitle, animCodeModal)
	local closeCodeBtn = makeBtn(animCodeModal, "X", UDim2.new(0, 22, 0, 22), UDim2.new(1, -24, 0, 2), Color3.fromRGB(175, 50, 50), 11)
	closeCodeBtn.ZIndex = 16; closeCodeBtn.MouseButton1Click:Connect(function() animCodeModal.Visible = false end)
	local codeBox = makeBox(animCodeModal, "", UDim2.new(0, 8, 0, 28), UDim2.new(1, -16, 0, 78))
	codeBox.ZIndex, codeBox.TextWrapped, codeBox.TextSize, codeBox.ClearTextOnFocus = 16, true, 10, false
	local btnExportCode = makeBtn(animCodeModal, "Get Code", UDim2.new(0, 136, 0, 30), UDim2.new(0, 8, 0, 114), Color3.fromRGB(50, 120, 200), 12)
	local btnImportCode = makeBtn(animCodeModal, "Load Code", UDim2.new(0, 136, 0, 30), UDim2.new(1, -144, 0, 114), Color3.fromRGB(45, 155, 85), 12)
	btnExportCode.ZIndex, btnImportCode.ZIndex = 16, 16
	loadAnimationCodeString = function(raw)
		local fpsPart, sw, sh, body = string.match(raw, "^(%d+)@(%d+)x(%d+)|(.*)$")
		if not fpsPart then fpsPart, body = string.match(raw, "^(%d+)|(.*)$"); sw, sh = DRAW_W, DRAW_H end
		if not fpsPart then return end
		animFps = math.clamp(tonumber(fpsPart) or 6, 1, 15); lblFpsVal.Text = animFps .. " FPS"
		local loaded = {}
		for fChunk in string.gmatch(body .. "#", "(.-)#") do
			local frm = {}
			for entryStr in string.gmatch(fChunk, "([^;]+)") do
				local k, r, g, b = string.match(entryStr, "^(%d+_%d+):(%d+),(%d+),(%d+)$")
				if k then
					local oc, orow = string.match(k, "^(%d+)_(%d+)$")
					local mc = math.clamp(math.ceil((tonumber(oc) / tonumber(sw)) * DRAW_W), 1, DRAW_W)
					local mr = math.clamp(math.ceil((tonumber(orow) / tonumber(sh)) * DRAW_H), 1, DRAW_H)
					frm[mc .. "_" .. mr] = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
				end
			end
			table.insert(loaded, frm)
		end
		if #loaded > 0 then drawFrames = loaded; currentFrameIdx = 1; syncDrawCanvasUi() end
	end
	btnAnimCode.MouseButton1Click:Connect(function() animCodeModal.Visible = not animCodeModal.Visible end)
	btnExportCode.MouseButton1Click:Connect(function()
		local fStrs = {}
		for _, frm in ipairs(drawFrames) do
			local pStrs = {}
			for key, col in pairs(frm) do table.insert(pStrs, key .. ":" .. math.floor(col.R * 255) .. "," .. math.floor(col.G * 255) .. "," .. math.floor(col.B * 255)) end
			table.insert(fStrs, table.concat(pStrs, ";"))
		end
		codeBox.Text = animFps .. "@" .. DRAW_W .. "x" .. DRAW_H .. "|" .. table.concat(fStrs, "#")
	end)
	btnImportCode.MouseButton1Click:Connect(function() loadAnimationCodeString(codeBox.Text) end)
	btnPrevFrame.MouseButton1Click:Connect(function() currentFrameIdx = (currentFrameIdx > 1) and (currentFrameIdx - 1) or #drawFrames; syncDrawCanvasUi() end)
	btnNextFrame.MouseButton1Click:Connect(function() currentFrameIdx = (currentFrameIdx % #drawFrames) + 1; syncDrawCanvasUi() end)
	btnAddFrame.MouseButton1Click:Connect(function() table.insert(drawFrames, currentFrameIdx + 1, {}); currentFrameIdx += 1; syncDrawCanvasUi() end)
	btnDupFrame.MouseButton1Click:Connect(function() local cp = {}; for k, v in pairs(drawFrames[currentFrameIdx]) do cp[k] = v end; table.insert(drawFrames, currentFrameIdx + 1, cp); currentFrameIdx += 1; syncDrawCanvasUi() end)
	btnDelFrame.MouseButton1Click:Connect(function() if #drawFrames > 1 then table.remove(drawFrames, currentFrameIdx); currentFrameIdx = math.clamp(currentFrameIdx, 1, #drawFrames); syncDrawCanvasUi() end end)
	btnPlayAnim.MouseButton1Click:Connect(function() isPlayingAnim = not isPlayingAnim; btnPlayAnim.Text = isPlayingAnim and "Stop" or "Play"; btnPlayAnim.BackgroundColor3 = isPlayingAnim and Color3.fromRGB(185, 55, 55) or Color3.fromRGB(165, 80, 140) end)
	btnFpsDown.MouseButton1Click:Connect(function() animFps = math.clamp(animFps - 1, 1, 15); lblFpsVal.Text = animFps .. " FPS" end)
	btnFpsUp.MouseButton1Click:Connect(function() animFps = math.clamp(animFps + 1, 1, 15); lblFpsVal.Text = animFps .. " FPS" end)
	UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then isDrawingMouse = false end end)
	btnClearDraw.MouseButton1Click:Connect(function() drawFrames[currentFrameIdx] = {}; syncDrawCanvasUi() end)
	btnFillDraw.MouseButton1Click:Connect(function() for r = 1, DRAW_H do for c = 1, DRAW_W do drawFrames[currentFrameIdx][c .. "_" .. r] = activeBrushColor end end; syncDrawCanvasUi() end)
end
local tdTowers, tdBloons = {}, {}
local tdCash, tdLives, tdRound, tdSpawnTimer, tdToSpawn = 160, 25, 1, 0, 7
local tdSelectedShop = "dart"
local tdSelectedTileKey = nil
local tdTrack = {
	{1,8},{2,8},{3,8},{4,8},{4,7},{4,6},{4,5},{5,5},{6,5},{7,5},{7,6},{7,7},{7,8},{8,8},{9,8},{10,8},
	{10,7},{10,6},{10,5},{10,4},{10,3},{11,3},{12,3},{13,3},{13,4},{13,5},{13,6},{14,6},{15,6},{16,6}
}
local tdPathLookup = {}
for _, wp in ipairs(tdTrack) do tdPathLookup[wp[1] .. "_" .. wp[2]] = true end
local tdFrame, resetTowerDefense, updateTdHud
do
	tdFrame = Instance.new("Frame")
	tdFrame.Size, tdFrame.Position = UDim2.new(0, 324, 0, 268), UDim2.new(0.04, 0, 0.14, 0)
	tdFrame.BackgroundColor3, tdFrame.Visible, tdFrame.Parent = Color3.fromRGB(22, 24, 30), false, screenGui
	Instance.new("UICorner", tdFrame).CornerRadius = UDim.new(0, 8)
	local tdHeader = Instance.new("TextLabel")
	tdHeader.Size, tdHeader.Position, tdHeader.BackgroundTransparency = UDim2.new(1, -28, 0, 24), UDim2.new(0, 8, 0, 2), 1
	tdHeader.Text, tdHeader.TextColor3, tdHeader.Font, tdHeader.TextSize = "TD: $160 | ♥25 | Rnd 1", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 13
	tdHeader.TextXAlignment, tdHeader.Parent = Enum.TextXAlignment.Left, tdFrame
	makeDraggable(tdHeader, tdFrame)
	makeBtn(tdFrame, "_", UDim2.new(0, 22, 0, 22), UDim2.new(1, -24, 0, 2), Color3.fromRGB(70, 75, 95), 12).MouseButton1Click:Connect(function() tdFrame.Visible = false end)
	local shopScroll = Instance.new("ScrollingFrame")
	shopScroll.Size, shopScroll.Position = UDim2.new(1, -16, 0, 38), UDim2.new(0, 8, 0, 26)
	shopScroll.BackgroundColor3, shopScroll.ScrollBarThickness = Color3.fromRGB(16, 18, 24), 4
	shopScroll.CanvasSize, shopScroll.Parent = UDim2.new(0, 430, 0, 0), tdFrame
	Instance.new("UICorner", shopScroll).CornerRadius = UDim.new(0, 6)
	local shopDefs = {
		{ id = "dart", name = "Dart ($50)", cost = 50, col = Color3.fromRGB(165, 105, 50) },
		{ id = "tack", name = "Tack ($85)", cost = 85, col = Color3.fromRGB(205, 65, 115) },
		{ id = "ice", name = "Ice ($110)", cost = 110, col = Color3.fromRGB(65, 185, 235) },
		{ id = "sniper", name = "Sniper ($140)", cost = 140, col = Color3.fromRGB(75, 135, 75) },
	}
	local shopCostMap = { dart = 50, tack = 85, ice = 110, sniper = 140 }
	local shopBtns = {}
	for i, item in ipairs(shopDefs) do
		local sb = makeBtn(shopScroll, item.name, UDim2.new(0, 100, 0, 28), UDim2.new(0, 4 + (i - 1) * 105, 0, 3), item.col, 11)
		sb.BorderColor3, sb.BorderSizePixel = Color3.new(1, 1, 1), (i == 1) and 2 or 0
		shopBtns[item.id] = sb
		sb.MouseButton1Click:Connect(function()
			tdSelectedShop = item.id
			for k, b in pairs(shopBtns) do b.BorderSizePixel = (k == item.id) and 2 or 0 end
		end)
	end
	local mapBox = Instance.new("Frame")
	mapBox.Size, mapBox.Position = UDim2.new(0, 304, 0, 150), UDim2.new(0, 10, 0, 68)
	mapBox.BackgroundColor3, mapBox.Parent = Color3.fromRGB(45, 115, 50), tdFrame
	local btnUpgradeTd = makeBtn(tdFrame, "Upgrade", UDim2.new(0, 84, 0, 34), UDim2.new(0, 8, 0, 224), Color3.fromRGB(50, 135, 215), 11)
	local btnSellTd = makeBtn(tdFrame, "Sell", UDim2.new(0, 72, 0, 34), UDim2.new(0, 96, 0, 224), Color3.fromRGB(195, 75, 65), 11)
	local btnNextRound = makeBtn(tdFrame, "Next Rnd", UDim2.new(0, 74, 0, 34), UDim2.new(0, 172, 0, 224), Color3.fromRGB(45, 150, 85), 11)
	local btnResetTd = makeBtn(tdFrame, "Reset", UDim2.new(0, 66, 0, 34), UDim2.new(0, 250, 0, 224), Color3.fromRGB(75, 80, 100), 11)
	local tileBtns = {}
	local function refreshTdMapUi()
		tdHeader.Text = "TD: $" .. tdCash .. " | ♥" .. tdLives .. " | Rnd " .. tdRound
		for r = 1, 10 do
			for c = 1, 16 do
				local key = c .. "_" .. r
				local b = tileBtns[key]
				local tw = tdTowers[key]
				if tdPathLookup[key] then b.BackgroundColor3 = Color3.fromRGB(200, 175, 125); b.Text = ""
				elseif tw then
					b.BackgroundColor3 = (tw.kind == "tack") and Color3.fromRGB(215, 70, 135) or ((tw.kind == "ice") and Color3.fromRGB(65, 185, 235) or ((tw.kind == "sniper") and Color3.fromRGB(50, 115, 55) or Color3.fromRGB(165, 105, 50)))
					b.Text = "L" .. tw.lvl
				else b.BackgroundColor3 = Color3.fromRGB(60, 155, 65); b.Text = "" end
				b.BorderSizePixel = (tdSelectedTileKey == key) and 2 or 0
				b.BorderColor3 = Color3.new(1, 1, 1)
			end
		end
		local selTw = tdSelectedTileKey and tdTowers[tdSelectedTileKey]
		if selTw then
			local upCost = selTw.lvl * 60
			btnUpgradeTd.Text = (selTw.lvl < 3) and ("Up ($" .. upCost .. ")") or "MAX LVL"
			btnSellTd.Text = "Sell ($" .. math.floor(selTw.spent * 0.7) .. ")"
		else btnUpgradeTd.Text = "Upgrade"; btnSellTd.Text = "Sell" end
	end
	updateTdHud = refreshTdMapUi
	for r = 1, 10 do
		for c = 1, 16 do
			local key = c .. "_" .. r
			local tb = Instance.new("TextButton")
			tb.Size, tb.Position = UDim2.new(1/16, -1, 1/10, -1), UDim2.new((c-1)/16, 0, (10-r)/10, 0)
			tb.Font, tb.TextSize, tb.TextColor3, tb.Parent = Enum.Font.SourceSansBold, 9, Color3.new(1, 1, 1), mapBox
			tileBtns[key] = tb
			tb.MouseButton1Click:Connect(function()
				if tdPathLookup[key] then return end
				if tdTowers[key] then tdSelectedTileKey = key; refreshTdMapUi()
				else
					local cost = shopCostMap[tdSelectedShop] or 50
					if tdCash >= cost then
						tdCash -= cost
						tdTowers[key] = { c = c, r = r, kind = tdSelectedShop, lvl = 1, spent = cost, cd = 0 }
						tdSelectedTileKey = key; refreshTdMapUi()
					end
				end
			end)
		end
	end
	btnUpgradeTd.MouseButton1Click:Connect(function()
		local tw = tdSelectedTileKey and tdTowers[tdSelectedTileKey]
		if tw and tw.lvl < 3 then
			local cost = tw.lvl * 60
			if tdCash >= cost then tdCash -= cost; tw.lvl += 1; tw.spent += cost; refreshTdMapUi() end
		end
	end)
	btnSellTd.MouseButton1Click:Connect(function()
		local tw = tdSelectedTileKey and tdTowers[tdSelectedTileKey]
		if tw then tdCash += math.floor(tw.spent * 0.7); tdTowers[tdSelectedTileKey] = nil; tdSelectedTileKey = nil; refreshTdMapUi() end
	end)
	resetTowerDefense = function()
		tdTowers, tdBloons, tdCash, tdLives, tdRound, tdSpawnTimer, tdToSpawn, tdSelectedTileKey = {}, {}, 160, 25, 1, 0, 7, nil
		refreshTdMapUi()
	end
	btnNextRound.MouseButton1Click:Connect(function() if tdToSpawn == 0 and #tdBloons == 0 then tdRound += 1; tdToSpawn = 6 + tdRound * 3 end end)
	btnResetTd.MouseButton1Click:Connect(resetTowerDefense)
	refreshTdMapUi()
end
local snakeBody = { {10,6},{9,6},{8,6} }
local snakeDir, snakeNextDir = {1, 0}, {1, 0}
local snakeApple = {15, 6}
local snakeScore, snakeStepTimer = 0, 0
local pongBall = { x = 0.5, y = 0.5, vx = 0.55, vy = 0.38 }
local pongP1Y, pongAiY = 0.5, 0.5
local pongScoreP1, pongScoreAi = 0, 0
local pongUpHeld, pongDownHeld = false, false
local arcadeFrame, resetSnake, resetPong
do
	arcadeFrame = Instance.new("Frame")
	arcadeFrame.Size, arcadeFrame.Position = UDim2.new(0, 210, 0, 176), UDim2.new(0.05, 0, 0.2, 0)
	arcadeFrame.BackgroundColor3, arcadeFrame.Visible, arcadeFrame.Parent = Color3.fromRGB(22, 24, 30), false, screenGui
	Instance.new("UICorner", arcadeFrame).CornerRadius = UDim.new(0, 8)
	local arcTitle = Instance.new("TextLabel")
	arcTitle.Size, arcTitle.Position, arcTitle.BackgroundTransparency = UDim2.new(1, -28, 0, 24), UDim2.new(0, 8, 0, 2), 1
	arcTitle.Text, arcTitle.TextColor3, arcTitle.Font, arcTitle.TextSize = "Arcade Controls (Drag)", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 13
	arcTitle.TextXAlignment, arcTitle.Parent = Enum.TextXAlignment.Left, arcadeFrame
	makeDraggable(arcTitle, arcadeFrame)
	makeBtn(arcadeFrame, "_", UDim2.new(0, 22, 0, 22), UDim2.new(1, -24, 0, 2), Color3.fromRGB(70, 75, 95), 12).MouseButton1Click:Connect(function() arcadeFrame.Visible = false end)
	local btnUp = makeBtn(arcadeFrame, "▲", UDim2.new(0, 56, 0, 42), UDim2.new(0, 77, 0, 28), Color3.fromRGB(55, 115, 195), 16)
	local btnDown = makeBtn(arcadeFrame, "▼", UDim2.new(0, 56, 0, 42), UDim2.new(0, 77, 0, 120), Color3.fromRGB(55, 115, 195), 16)
	local btnLeft = makeBtn(arcadeFrame, "◀", UDim2.new(0, 56, 0, 42), UDim2.new(0, 15, 0, 74), Color3.fromRGB(55, 115, 195), 16)
	local btnRight = makeBtn(arcadeFrame, "▶", UDim2.new(0, 56, 0, 42), UDim2.new(0, 139, 0, 74), Color3.fromRGB(55, 115, 195), 16)
	local btnResetArc = makeBtn(arcadeFrame, "Reset", UDim2.new(0, 56, 0, 42), UDim2.new(0, 77, 0, 74), Color3.fromRGB(175, 65, 65), 12)
	resetSnake = function()
		snakeBody = { {10,6},{9,6},{8,6} }; snakeDir, snakeNextDir = {1, 0}, {1, 0}; snakeApple = {15, 6}; snakeScore = 0
	end
	resetPong = function()
		pongBall = { x = 0.5, y = 0.5, vx = 0.55, vy = 0.38 }; pongP1Y, pongAiY = 0.5, 0.5; pongScoreP1, pongScoreAi = 0, 0
	end
	btnUp.InputBegan:Connect(function() pongUpHeld = true; if snakeDir[2] ~= -1 then snakeNextDir = {0, 1} end end)
	btnUp.InputEnded:Connect(function() pongUpHeld = false end)
	btnDown.InputBegan:Connect(function() pongDownHeld = true; if snakeDir[2] ~= 1 then snakeNextDir = {0, -1} end end)
	btnDown.InputEnded:Connect(function() pongDownHeld = false end)
	btnLeft.MouseButton1Click:Connect(function() if snakeDir[1] ~= 1 then snakeNextDir = {-1, 0} end end)
	btnRight.MouseButton1Click:Connect(function() if snakeDir[1] ~= -1 then snakeNextDir = {1, 0} end end)
	btnResetArc.MouseButton1Click:Connect(function() if currentMode == "Snake" then resetSnake() elseif currentMode == "Pong" then resetPong() end end)
end
local tttBoard = { "", "", "", "", "", "", "", "", "" }
local tttTurn, tttStatus = "X", "X's Turn"
local tttFrame, playTttCell, resetTtt
do
	local tttButtons = {}
	tttFrame = Instance.new("Frame")
	tttFrame.Size, tttFrame.Position = UDim2.new(0, 210, 0, 240), UDim2.new(0.05, 0, 0.2, 0)
	tttFrame.BackgroundColor3, tttFrame.Visible, tttFrame.Parent = Color3.fromRGB(22, 24, 30), false, screenGui
	Instance.new("UICorner", tttFrame).CornerRadius = UDim.new(0, 8)
	local tttHeader = Instance.new("TextLabel")
	tttHeader.Size, tttHeader.Position, tttHeader.BackgroundTransparency = UDim2.new(1, -28, 0, 26), UDim2.new(0, 8, 0, 2), 1
	tttHeader.Text, tttHeader.TextColor3, tttHeader.Font, tttHeader.TextSize = "TTT: X's Turn", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 14
	tttHeader.TextXAlignment, tttHeader.Parent = Enum.TextXAlignment.Left, tttFrame
	makeDraggable(tttHeader, tttFrame)
	makeBtn(tttFrame, "_", UDim2.new(0, 22, 0, 22), UDim2.new(1, -24, 0, 2), Color3.fromRGB(70, 75, 95), 13).MouseButton1Click:Connect(function() tttFrame.Visible = false end)
	local function checkTttWinner()
		local wins = {{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
		for _, w in ipairs(wins) do
			if tttBoard[w[1]] ~= "" and tttBoard[w[1]] == tttBoard[w[2]] and tttBoard[w[2]] == tttBoard[w[3]] then return tttBoard[w[1]] .. " Wins!" end
		end
		for i = 1, 9 do if tttBoard[i] == "" then return nil end end
		return "Draw!"
	end
	resetTtt = function()
		tttBoard = { "", "", "", "", "", "", "", "", "" }
		tttTurn, tttStatus = "X", "X's Turn"; tttHeader.Text = "TTT: " .. tttStatus
		for i = 1, 9 do tttButtons[i].Text = tostring(i); tttButtons[i].BackgroundColor3 = Color3.fromRGB(45, 50, 65) end
	end
	playTttCell = function(idx)
		if idx < 1 or idx > 9 or tttBoard[idx] ~= "" or string.find(tttStatus, "Wins") or tttStatus == "Draw!" then return end
		tttBoard[idx], tttButtons[idx].Text = tttTurn, tttTurn
		tttButtons[idx].BackgroundColor3 = (tttTurn == "X") and Color3.fromRGB(200, 60, 60) or Color3.fromRGB(50, 120, 210)
		local res = checkTttWinner()
		if res then tttStatus = res else tttTurn = (tttTurn == "X") and "O" or "X"; tttStatus = tttTurn .. "'s Turn" end
		tttHeader.Text = "TTT: " .. tttStatus
	end
	for i = 1, 9 do
		local r, c = math.floor((i - 1) / 3), (i - 1) % 3
		local b = makeBtn(tttFrame, tostring(i), UDim2.new(0, 58, 0, 52), UDim2.new(0, 12 + c * 64, 0, 32 + r * 56), Color3.fromRGB(45, 50, 65), 20)
		tttButtons[i] = b; b.MouseButton1Click:Connect(function() playTttCell(i) end)
	end
	makeBtn(tttFrame, "Reset Board", UDim2.new(1, -24, 0, 28), UDim2.new(0, 12, 0, 204), Color3.fromRGB(60, 130, 80), 13).MouseButton1Click:Connect(resetTtt)
end
local chessBoard, chessTurn, selectedSquare = {}, "W", nil
local chessFrame, moveChessSquare, resetChess
do
	local chessButtons = {}
	chessFrame = Instance.new("Frame")
	chessFrame.Size, chessFrame.Position = UDim2.new(0, 260, 0, 290), UDim2.new(0.05, 0, 0.15, 0)
	chessFrame.BackgroundColor3, chessFrame.Visible, chessFrame.Parent = Color3.fromRGB(22, 24, 30), false, screenGui
	Instance.new("UICorner", chessFrame).CornerRadius = UDim.new(0, 8)
	local chessHeader = Instance.new("TextLabel")
	chessHeader.Size, chessHeader.Position, chessHeader.BackgroundTransparency = UDim2.new(1, -85, 0, 26), UDim2.new(0, 8, 0, 2), 1
	chessHeader.Text, chessHeader.TextColor3, chessHeader.Font, chessHeader.TextSize = "Chess: White Turn", Color3.new(1, 1, 1), Enum.Font.SourceSansBold, 13
	chessHeader.TextXAlignment, chessHeader.Parent = Enum.TextXAlignment.Left, chessFrame
	makeDraggable(chessHeader, chessFrame)
	local resetChessBtn = makeBtn(chessFrame, "Reset", UDim2.new(0, 48, 0, 22), UDim2.new(1, -76, 0, 2), Color3.fromRGB(60, 130, 80), 11)
	makeBtn(chessFrame, "_", UDim2.new(0, 22, 0, 22), UDim2.new(1, -24, 0, 2), Color3.fromRGB(70, 75, 95), 13).MouseButton1Click:Connect(function() chessFrame.Visible = false end)
	local function refreshChessGui()
		chessHeader.Text = "Chess: " .. (chessTurn == "W" and "White" or "Black") .. " Turn"
		for r = 1, 8 do
			for c = 1, 8 do
				local btn, piece = chessButtons[r][c], chessBoard[r][c]
				btn.BackgroundColor3 = ((r + c) % 2 == 1) and Color3.fromRGB(225, 200, 160) or Color3.fromRGB(130, 90, 55)
				if selectedSquare and selectedSquare.r == r and selectedSquare.c == c then btn.BackgroundColor3 = Color3.fromRGB(85, 195, 95) end
				btn.Text = (piece ~= "") and string.sub(piece, 2, 2) or ""
				btn.TextColor3 = (piece ~= "" and string.sub(piece, 1, 1) == "W") and Color3.new(1, 1, 1) or Color3.fromRGB(15, 15, 20)
			end
		end
	end
	resetChess = function()
		chessBoard = {
			{"WR","WN","WB","WQ","WK","WB","WN","WR"}, {"WP","WP","WP","WP","WP","WP","WP","WP"},
			{"","","","","","","",""}, {"","","","","","","",""}, {"","","","","","","",""}, {"","","","","","","",""},
			{"BP","BP","BP","BP","BP","BP","BP","BP"}, {"BR","BN","BB","BQ","BK","BB","BN","BR"},
		}
		chessTurn, selectedSquare = "W", nil; refreshChessGui()
	end
	moveChessSquare = function(r1, c1, r2, c2)
		if not chessBoard[r1] or not chessBoard[r2] then return end
		local p, target = chessBoard[r1][c1], chessBoard[r2][c2]
		if p == "" or (target ~= "" and string.sub(target, 1, 1) == string.sub(p, 1, 1)) then return end
		chessBoard[r2][c2], chessBoard[r1][c1], chessTurn, selectedSquare = p, "", (chessTurn == "W") and "B" or "W", nil
		refreshChessGui()
	end
	for r = 1, 8 do
		chessButtons[r] = {}
		for c = 1, 8 do
			local b = Instance.new("TextButton")
			b.BorderSizePixel, b.Size, b.Position = 0, UDim2.new(0, 30, 0, 31), UDim2.new(0, 10 + (c - 1) * 30, 0, 30 + (8 - r) * 31)
			b.Font, b.TextSize, b.Parent = Enum.Font.SourceSansBold, 16, chessFrame
			chessButtons[r][c] = b
			b.MouseButton1Click:Connect(function()
				local p = chessBoard[r][c]
				if selectedSquare then
					if selectedSquare.r == r and selectedSquare.c == c then selectedSquare = nil; refreshChessGui()
					elseif p ~= "" and string.sub(p, 1, 1) == chessTurn then selectedSquare = { r = r, c = c }; refreshChessGui()
					else moveChessSquare(selectedSquare.r, selectedSquare.c, r, c) end
				elseif p ~= "" and string.sub(p, 1, 1) == chessTurn then selectedSquare = { r = r, c = c }; refreshChessGui() end
			end)
		end
	end
	resetChessBtn.MouseButton1Click:Connect(resetChess); resetChess()
end
local notepadFrame
do
	notepadFrame = Instance.new("Frame")
	notepadFrame.Size, notepadFrame.Position = UDim2.new(0, 340, 0, 260), UDim2.new(0.05, 0, 0.16, 0)
	notepadFrame.BackgroundColor3, notepadFrame.Visible, notepadFrame.Parent = Color3.fromRGB(22, 24, 30), false, screenGui
	Instance.new("UICorner", notepadFrame).CornerRadius = UDim.new(0, 8)
	local noteTitle = Instance.new("TextLabel")
	noteTitle.Size, noteTitle.Position, noteTitle.BackgroundTransparency = UDim2.new(1, -135, 0, 26), UDim2.new(0, 8, 0, 0), 1
	noteTitle.Text, noteTitle.TextColor3, noteTitle.Font, noteTitle.TextSize = "Notepad (Symbols + Micro Font)", Color3.fromRGB(220, 225, 240), Enum.Font.SourceSansBold, 12
	noteTitle.TextXAlignment, noteTitle.Parent = Enum.TextXAlignment.Left, notepadFrame
	makeDraggable(noteTitle, notepadFrame)
	local btnFontSize = makeBtn(notepadFrame, "Font: 1x", UDim2.new(0, 76, 0, 22), UDim2.new(1, -128, 0, 2), Color3.fromRGB(65, 115, 195), 11)
	btnFontSize.MouseButton1Click:Connect(function()
		fontScaleIdx = (fontScaleIdx % #fontScales) + 1
		notepadFontScale = fontScales[fontScaleIdx]; btnFontSize.Text = "Font: " .. notepadFontScale .. "x"
	end)
	makeBtn(notepadFrame, "_", UDim2.new(0, 44, 0, 22), UDim2.new(1, -48, 0, 2), Color3.fromRGB(70, 75, 95), 13).MouseButton1Click:Connect(function() notepadFrame.Visible = false end)
	local noteDisplay = makeBox(notepadFrame, notepadText, UDim2.new(0, 8, 0, 28), UDim2.new(1, -16, 0, 38))
	noteDisplay.BackgroundColor3, noteDisplay.TextColor3, noteDisplay.Font, noteDisplay.ClearTextOnFocus = Color3.fromRGB(245, 247, 252), Color3.fromRGB(20, 25, 35), Enum.Font.Code, false
	noteDisplay:GetPropertyChangedSignal("Text"):Connect(function() notepadText = string.upper(noteDisplay.Text) end)
	local kbFrame = Instance.new("Frame")
	kbFrame.Size, kbFrame.Position, kbFrame.BackgroundTransparency, kbFrame.Parent = UDim2.new(1, -16, 1, -92), UDim2.new(0, 8, 0, 70), 1, notepadFrame
	local rowsKeys = {
		{"1","2","3","4","5","6","7","8","9","0","-","=","+","/"},
		{"Q","W","E","R","T","Y","U","I","O","P","!","@","#","$"},
		{"A","S","D","F","G","H","J","K","L","%","&","*","(",")"},
		{"Z","X","C","V","B","N","M","?",":",";",".",",","SPACE","DEL"}
	}
	for rIdx, keyRow in ipairs(rowsKeys) do
		for kIdx, keyChar in ipairs(keyRow) do
			local w = 1 / #keyRow
			local kBtn = makeBtn(kbFrame, keyChar, UDim2.new(w, -1, 0.24, -1), UDim2.new((kIdx - 1) * w, 0, (rIdx - 1) * 0.25, 0), Color3.fromRGB(48, 52, 66), 10)
			kBtn.TextScaled = true
			kBtn.MouseButton1Click:Connect(function()
				if keyChar == "DEL" then notepadText = string.sub(notepadText, 1, math.max(0, #notepadText - 1))
				elseif keyChar == "SPACE" then notepadText = notepadText .. " "
				else notepadText = notepadText .. keyChar end
				noteDisplay.Text = notepadText
			end)
		end
	end
	local scaleHandle = makeBtn(notepadFrame, "↘", UDim2.new(0, 22, 0, 22), UDim2.new(1, -22, 1, -22), Color3.fromRGB(75, 130, 210), 12)
	local scaling, scaleStart, startSize = false, nil, nil
	scaleHandle.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then scaling, scaleStart, startSize = true, inp.Position, notepadFrame.Size end end)
	UserInputService.InputChanged:Connect(function(inp) if scaling and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then local d = (inp.Position - scaleStart) / uiScaleObj.Scale; notepadFrame.Size = UDim2.new(0, math.max(220, startSize.X.Offset + d.X), 0, math.max(160, startSize.Y.Offset + d.Y)) end end)
	UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then scaling = false end end)
end
local PLAYER_EYE_HEIGHT = 2.7
local mcWorld, mcWorldType, mcMobs = {}, "Flatworld", {}
local mcCam = { x = 6.0, y = 4.0 + PLAYER_EYE_HEIGHT, z = 6.0, yaw = 0.78, pitch = -0.25, vy = 0, grounded = false }
function setBlock(x, y, z, val) mcWorld[x .. "_" .. y .. "_" .. z] = val end
function getBlock(x, y, z) return mcWorld[x .. "_" .. y .. "_" .. z] end
local mcActionFrame, mcHotbar, btnMcWorldFlat, btnMcWorldOne, btnMcWorldSky
local resetMinecraftChunk, getLookVector, castVoxelRay, mcMine, mcPlace, mcJump
local lookingUp, lookingDown, turningLeft, turningRight = false, false, false, false
do
	mcActionFrame = Instance.new("Frame")
	mcActionFrame.Size, mcActionFrame.Position, mcActionFrame.BackgroundTransparency, mcActionFrame.Visible, mcActionFrame.Parent = UDim2.new(0, 216, 0, 245), UDim2.new(1, -305, 1, -330), 1, false, screenGui
	local btnLeftClick = makeBtn(mcActionFrame, "Mine/Hit\n(L-Click)", UDim2.new(0, 68, 0, 64), UDim2.new(0, 146, 0, 34), Color3.fromRGB(190, 60, 60))
	local btnRightClick = makeBtn(mcActionFrame, "Use/Place\n(R-Click)", UDim2.new(0, 68, 0, 64), UDim2.new(0, 146, 0, 104), Color3.fromRGB(55, 145, 75))
	local btnMcJump = makeBtn(mcActionFrame, "MC Jump", UDim2.new(0, 68, 0, 64), UDim2.new(0, 146, 0, 174), Color3.fromRGB(50, 120, 200))
	local btnLookUp = makeBtn(mcActionFrame, "Look ▲", UDim2.new(0, 66, 0, 64), UDim2.new(0, 74, 0, 69), Color3.fromRGB(60, 65, 80))
	local btnLookDown = makeBtn(mcActionFrame, "Look ▼", UDim2.new(0, 66, 0, 64), UDim2.new(0, 74, 0, 139), Color3.fromRGB(60, 65, 80))
	local btnTurnLeft = makeBtn(mcActionFrame, "Turn ◀", UDim2.new(0, 66, 0, 64), UDim2.new(0, 2, 0, 69), Color3.fromRGB(70, 80, 105))
	local btnTurnRight = makeBtn(mcActionFrame, "Turn ▶", UDim2.new(0, 66, 0, 64), UDim2.new(0, 2, 0, 139), Color3.fromRGB(70, 80, 105))
	btnMcWorldFlat = makeBtn(mcActionFrame, "Flatworld", UDim2.new(0, 68, 0, 28), UDim2.new(0, 2, 0, 0), Color3.fromRGB(50, 120, 200), 11)
	btnMcWorldOne = makeBtn(mcActionFrame, "One Block", UDim2.new(0, 68, 0, 28), UDim2.new(0, 74, 0, 0), Color3.fromRGB(55, 60, 75), 11)
	btnMcWorldSky = makeBtn(mcActionFrame, "Skyblock", UDim2.new(0, 68, 0, 28), UDim2.new(0, 146, 0, 0), Color3.fromRGB(55, 60, 75), 11)
	mcHotbar = Instance.new("Frame")
	mcHotbar.Size, mcHotbar.Position, mcHotbar.BackgroundColor3, mcHotbar.Visible, mcHotbar.Parent = UDim2.new(0, 356, 0, 44), UDim2.new(0.5, -178, 1, -182), Color3.fromRGB(20, 20, 25), false, screenGui
	Instance.new("UICorner", mcHotbar).CornerRadius = UDim.new(0, 8)
	local mcSlots = {
		{ id = "grass", name = "1\nGrass", col = Color3.fromRGB(85, 165, 65) }, { id = "dirt", name = "2\nDirt", col = Color3.fromRGB(135, 95, 60) },
		{ id = "stone", name = "3\nStone", col = Color3.fromRGB(125, 125, 130) }, { id = "wood", name = "4\nWood", col = Color3.fromRGB(110, 75, 40) },
		{ id = "water", name = "5\nWater", col = Color3.fromRGB(40, 135, 230) }, { id = "lava", name = "6\nLava", col = Color3.fromRGB(235, 95, 25) },
		{ id = "pickaxe", name = "7\nPick", col = Color3.fromRGB(95, 185, 210) }, { id = "sword", name = "8\nSword", col = Color3.fromRGB(185, 195, 210) },
	}
	local selectedSlot, slotButtons = 1, {}
	for i, slot in ipairs(mcSlots) do
		local sb = makeBtn(mcHotbar, slot.name, UDim2.new(0, 40, 0, 38), UDim2.new(0, 4 + (i - 1) * 44, 0, 3), slot.col, 10)
		sb.BorderColor3, sb.BorderSizePixel = Color3.new(1, 1, 1), (i == 1) and 3 or 0
		slotButtons[i] = sb
		sb.MouseButton1Click:Connect(function() selectedSlot = i; for idx, b in ipairs(slotButtons) do b.BorderSizePixel = (idx == i) and 3 or 0 end end)
	end
	resetMinecraftChunk = function(wType)
		mcWorldType = wType or mcWorldType; mcWorld = {}
		btnMcWorldFlat.BackgroundColor3 = (mcWorldType == "Flatworld") and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(55, 60, 75)
		btnMcWorldOne.BackgroundColor3 = (mcWorldType == "One Block") and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(55, 60, 75)
		btnMcWorldSky.BackgroundColor3 = (mcWorldType == "Skyblock") and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(55, 60, 75)
		if mcWorldType == "Flatworld" then
			for x = 1, 32 do for y = 1, 3 do for z = 1, 32 do setBlock(x, y, z, y == 1 and "stone" or (y == 2 and "dirt" or "grass")) end end end
			for _, tr in ipairs({ {8,8}, {18,14}, {25,22} }) do
				setBlock(tr[1], 4, tr[2], "wood"); setBlock(tr[1], 5, tr[2], "wood"); setBlock(tr[1], 6, tr[2], "wood")
				for lx = tr[1]-1, tr[1]+1 do for lz = tr[2]-1, tr[2]+1 do setBlock(lx, 6, lz, "leaf"); setBlock(lx, 7, lz, "leaf") end end
			end
			mcCam = { x = 6.0, y = 4.0 + PLAYER_EYE_HEIGHT, z = 6.0, yaw = 0.78, pitch = -0.25, vy = 0, grounded = false }
			mcMobs = {
				{ kind = "zombie", x = 12, y = 4, z = 11, hp = 10, dir = 1 }, { kind = "skeleton", x = 14, y = 4, z = 8, hp = 8, dir = -1 },
				{ kind = "sheep", x = 9, y = 4, z = 13, hp = 6, dir = 1 }, { kind = "cow", x = 11, y = 4, z = 9, hp = 8, dir = -1 },
			}
		elseif mcWorldType == "One Block" then
			setBlock(16, 3, 16, "grass"); mcMobs = {}
			mcCam = { x = 16.5, y = 4.0 + PLAYER_EYE_HEIGHT, z = 16.5, yaw = 0.78, pitch = -1.25, vy = 0, grounded = false }
		elseif mcWorldType == "Skyblock" then
			for x = 10, 15 do for z = 10, 12 do setBlock(x, 2, z, "dirt"); setBlock(x, 3, z, "grass") end end
			for x = 10, 12 do for z = 13, 15 do setBlock(x, 2, z, "dirt"); setBlock(x, 3, z, "grass") end end
			setBlock(11, 4, 11, "chest"); setBlock(13, 3, 11, "water"); setBlock(15, 3, 11, "lava"); setBlock(14, 3, 11, "stone")
			setBlock(11, 4, 14, "wood"); setBlock(11, 5, 14, "wood"); setBlock(11, 6, 14, "wood")
			for lx = 10, 12 do for lz = 13, 15 do setBlock(lx, 6, lz, "leaf") end end
			mcCam = { x = 11.5, y = 4.0 + PLAYER_EYE_HEIGHT, z = 12.2, yaw = 0.2, pitch = -0.35, vy = 0, grounded = false }
			mcMobs = { { kind = "sheep", x = 12, y = 4, z = 13, hp = 6, dir = 1 }, { kind = "zombie", x = 14, y = 4, z = 12, hp = 10, dir = -1 } }
		end
	end
	resetMinecraftChunk("Flatworld")
	btnMcWorldFlat.MouseButton1Click:Connect(function() resetMinecraftChunk("Flatworld") end)
	btnMcWorldOne.MouseButton1Click:Connect(function() resetMinecraftChunk("One Block") end)
	btnMcWorldSky.MouseButton1Click:Connect(function() resetMinecraftChunk("Skyblock") end)
	getLookVector = function() local cp = math.cos(mcCam.pitch); return math.cos(mcCam.yaw) * cp, math.sin(mcCam.pitch), math.sin(mcCam.yaw) * cp end
	castVoxelRay = function(ox, oy, oz, dx, dy, dz)
		local prevX, prevY, prevZ = math.floor(ox), math.floor(oy), math.floor(oz)
		for dist = 0.25, 14.0, 0.16 do
			local px, py, pz = ox + dx * dist, oy + dy * dist, oz + dz * dist
			local fogAmt = math.clamp((dist - 7.5) / 6.5, 0, 1)
			for _, mb in ipairs(mcMobs) do
				if mb.hp > 0 and math.abs(px - mb.x) < 0.42 and math.abs(pz - mb.z) < 0.42 and py >= mb.y and py <= mb.y + 1.6 then
					return "mob_" .. mb.kind, 0, 0, 0, prevX, prevY, prevZ, 1.0, fogAmt
				end
			end
			local bx, by, bz = math.floor(px), math.floor(py), math.floor(pz)
			if bx >= 1 and bx <= 32 and by >= 1 and by <= 10 and bz >= 1 and bz <= 32 then
				local blk = getBlock(bx, by, bz)
				if blk then
					local fx, fy, fz = px - bx, py - by, pz - bz
					local edge = (fx < 0.08 or fx > 0.92 or fy < 0.08 or fy > 0.92 or fz < 0.08 or fz > 0.92) and 0.86 or 1.0
					local faceShade = (by ~= prevY) and 1.05 or ((bx ~= prevX) and 0.88 or 0.74)
					return blk, bx, by, bz, prevX, prevY, prevZ, faceShade * edge, fogAmt, fx, fy, fz
				end
			end
			prevX, prevY, prevZ = bx, by, bz
		end
		return nil
	end
	local oneBlockCycle, oneBlockCount = { "grass", "dirt", "wood", "stone", "leaf" }, 1
	mcMine = function()
		local dx, dy, dz = getLookVector()
		local dmg = (mcSlots[selectedSlot].id == "sword") and 5 or 2
		for _, mb in ipairs(mcMobs) do
			local dx, dz = mb.x - mcCam.x, mb.z - mcCam.z
			if mb.hp > 0 and dx * dx + dz * dz < 20.25 then mb.hp -= dmg; return end
		end
		local blk, bx, by, bz = castVoxelRay(mcCam.x, mcCam.y, mcCam.z, dx, dy, dz)
		if blk and by >= 1 then
			if blk == "chest" then selectedSlot = 7; for idx, b in ipairs(slotButtons) do b.BorderSizePixel = (idx == 7) and 3 or 0 end; return end
			if mcWorldType == "One Block" and bx == 16 and by == 3 and bz == 16 then
				oneBlockCount = (oneBlockCount % #oneBlockCycle) + 1; setBlock(16, 3, 16, oneBlockCycle[oneBlockCount])
			else setBlock(bx, by, bz, nil) end
		end
	end
	mcPlace = function()
		local item = mcSlots[selectedSlot].id
		if item == "pickaxe" or item == "sword" then mcMine(); return end
		local dx, dy, dz = getLookVector()
		local blk, _, _, _, px, py, pz = castVoxelRay(mcCam.x, mcCam.y, mcCam.z, dx, dy, dz)
		if blk and px >= 1 and px <= 32 and py >= 1 and py <= 10 and pz >= 1 and pz <= 32 and not getBlock(px, py, pz) then
			setBlock(px, py, pz, item)
			for _, off in ipairs({ {1,0},{-1,0},{0,1},{0,-1} }) do
				local nb = getBlock(px + off[1], py, pz + off[2])
				if (item == "water" and nb == "lava") or (item == "lava" and nb == "water") then setBlock(px, py, pz, "stone") end
			end
		end
	end
	mcJump = function() if mcCam.grounded then mcCam.vy = 7.2; mcCam.grounded = false end end
	btnLeftClick.MouseButton1Click:Connect(mcMine); btnRightClick.MouseButton1Click:Connect(mcPlace); btnMcJump.MouseButton1Click:Connect(mcJump)
	btnLookUp.InputBegan:Connect(function() lookingUp = true end); btnLookUp.InputEnded:Connect(function() lookingUp = false end)
	btnLookDown.InputBegan:Connect(function() lookingDown = true end); btnLookDown.InputEnded:Connect(function() lookingDown = false end)
	btnTurnLeft.InputBegan:Connect(function() turningLeft = true end); btnTurnLeft.InputEnded:Connect(function() turningLeft = false end)
	btnTurnRight.InputBegan:Connect(function() turningRight = true end); btnTurnRight.InputEnded:Connect(function() turningRight = false end)
end
function applyHostBlockVisibility()
	local mod = hideBlocksHost and 1 or 0
	for _, entry in ipairs(gridMap) do if entry.part and entry.part.Parent then entry.part.LocalTransparencyModifier = mod end end
end
btnHideBlocks.MouseButton1Click:Connect(function()
	hideBlocksHost = not hideBlocksHost; btnHideBlocks.Text = hideBlocksHost and "Hide Blocks: ON" or "Hide Blocks: OFF"
	btnHideBlocks.BackgroundColor3 = hideBlocksHost and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(65, 95, 125); applyHostBlockVisibility()
end)
btnLessLag.MouseButton1Click:Connect(function()
	lessLagEnabled = not lessLagEnabled; btnLessLag.Text = lessLagEnabled and "Less Lag: ON" or "Less Lag: OFF"
	btnLessLag.BackgroundColor3 = lessLagEnabled and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(75, 65, 125)
	for _, entry in ipairs(gridMap) do
		local part = entry.part
		if part and part.Parent then
			part.Material = Enum.Material.SmoothPlastic
			part.CastShadow = not lessLagEnabled
		end
	end
end)

-- Four-lane rhythm chart editor/generator. This is an arrow/chart tool only; it does not include copyrighted songs or audio.
local fnfChart, fnfBpm, fnfPlaying, fnfPage = {}, 120, false, 1
local fnfStartClock, fnfPlayOffset = 0, 0
local fnfFrame = Instance.new("Frame")
fnfFrame.Size, fnfFrame.Position = UDim2.new(0, 360, 0, 250), UDim2.new(0.58, -180, 0.12, 0)
fnfFrame.BackgroundColor3, fnfFrame.Visible, fnfFrame.Parent = Color3.fromRGB(20, 22, 30), false, screenGui
Instance.new("UICorner", fnfFrame).CornerRadius = UDim.new(0, 8)
local fnfTitle = Instance.new("TextLabel")
fnfTitle.Size, fnfTitle.Position, fnfTitle.BackgroundTransparency = UDim2.new(1, -40, 0, 24), UDim2.new(0, 8, 0, 2), 1
fnfTitle.Text, fnfTitle.TextColor3, fnfTitle.Font, fnfTitle.TextSize = "FNF Arrows / Chart Editor", Color3.new(1,1,1), Enum.Font.SourceSansBold, 13
fnfTitle.TextXAlignment, fnfTitle.Parent = Enum.TextXAlignment.Left, fnfFrame
makeDraggable(fnfTitle, fnfFrame)
makeBtn(fnfFrame, "X", UDim2.new(0, 22, 0, 22), UDim2.new(1, -25, 0, 2), Color3.fromRGB(170,55,55), 11).MouseButton1Click:Connect(function() fnfFrame.Visible = false end)
local fnfBpmBox = makeBox(fnfFrame, "120", UDim2.new(0, 8, 0, 29), UDim2.new(0, 54, 0, 24))
fnfBpmBox.TextSize = 12
local fnfBpmLabel = Instance.new("TextLabel")
fnfBpmLabel.Size, fnfBpmLabel.Position, fnfBpmLabel.BackgroundTransparency = UDim2.new(0, 40, 0, 24), UDim2.new(0, 65, 0, 29), 1
fnfBpmLabel.Text, fnfBpmLabel.TextColor3, fnfBpmLabel.Font, fnfBpmLabel.TextSize, fnfBpmLabel.Parent = "BPM", Color3.new(1,1,1), Enum.Font.SourceSansBold, 12, fnfFrame
local fnfStepLabel = Instance.new("TextLabel")
fnfStepLabel.Size, fnfStepLabel.Position, fnfStepLabel.BackgroundTransparency = UDim2.new(0, 130, 0, 24), UDim2.new(0, 112, 0, 29), 1
fnfStepLabel.Text, fnfStepLabel.TextColor3, fnfStepLabel.Font, fnfStepLabel.TextSize, fnfStepLabel.Parent = "Tap cells to add/remove notes", Color3.fromRGB(185,195,215), Enum.Font.SourceSans, 10, fnfFrame
local fnfRefreshGrid
local fnfPrevPage=makeBtn(fnfFrame,"<",UDim2.new(0,22,0,22),UDim2.new(1,-54,0,30),Color3.fromRGB(55,60,78),10)
local fnfNextPage=makeBtn(fnfFrame,">",UDim2.new(0,22,0,22),UDim2.new(1,-29,0,30),Color3.fromRGB(55,60,78),10)
fnfPrevPage.MouseButton1Click:Connect(function() fnfPage=math.max(1,fnfPage-1); fnfRefreshGrid() end)
fnfNextPage.MouseButton1Click:Connect(function() fnfPage=math.min(4,fnfPage+1); fnfRefreshGrid() end)
local fnfGrid = Instance.new("Frame")
fnfGrid.Size, fnfGrid.Position, fnfGrid.BackgroundColor3, fnfGrid.Parent = UDim2.new(1, -16, 0, 128), UDim2.new(0, 8, 0, 58), Color3.fromRGB(13,15,21), fnfFrame
local fnfCellButtons = {}
local fnfLaneColors = { Color3.fromRGB(65,145,255), Color3.fromRGB(75,225,120), Color3.fromRGB(190,95,255), Color3.fromRGB(255,85,95) }
function fnfHasNote(beat, lane)
	for _, n in ipairs(fnfChart) do if n.beat == beat and n.lane == lane then return true end end
	return false
end
fnfRefreshGrid = function()
	for column=1,16 do for lane=1,4 do
		local beat=(fnfPage-1)*16+column
		local cell = fnfCellButtons[(lane-1)*16+column]
		cell.BackgroundColor3 = fnfHasNote(beat,lane) and fnfLaneColors[lane] or ((beat%4==1) and Color3.fromRGB(48,52,65) or Color3.fromRGB(29,32,42))
	end end
	fnfStepLabel.Text = "Page "..fnfPage.."/4  •  "..#fnfChart.." notes"
end
for lane=1,4 do
	for column=1,16 do
		local beat=(fnfPage-1)*16+column
		local laneNum, columnNum = lane, column
		local cell=Instance.new("TextButton")
		cell.Size=UDim2.new(1/16,-2,1/4,-3)
		cell.Position=UDim2.new((column-1)/16,1,(lane-1)/4,2)
		cell.BorderSizePixel=0
		cell.Text=(beat==1) and ({"L","D","U","R"})[lane] or ""
		cell.TextColor3=Color3.new(1,1,1)
		cell.Font=Enum.Font.SourceSansBold
		cell.TextSize=9
		cell.Parent=fnfGrid
		fnfCellButtons[(lane-1)*16+column]=cell
		cell.MouseButton1Click:Connect(function()
			local beatNum=(fnfPage-1)*16+columnNum
			for i=#fnfChart,1,-1 do if fnfChart[i].beat==beatNum and fnfChart[i].lane==laneNum then table.remove(fnfChart,i); fnfRefreshGrid(); return end end
			table.insert(fnfChart,{beat=beatNum,lane=laneNum})
			fnfRefreshGrid()
		end)
	end
end
local fnfGenerateBtn=makeBtn(fnfFrame,"Generate",UDim2.new(0,72,0,27),UDim2.new(0,8,0,192),Color3.fromRGB(55,135,85),11)
local fnfPlayBtn=makeBtn(fnfFrame,"Play Chart",UDim2.new(0,72,0,27),UDim2.new(0,84,0,192),Color3.fromRGB(55,105,175),11)
local fnfExportBtn=makeBtn(fnfFrame,"Export",UDim2.new(0,58,0,27),UDim2.new(0,160,0,192),Color3.fromRGB(115,75,165),11)
local fnfImportBtn=makeBtn(fnfFrame,"Import",UDim2.new(0,58,0,27),UDim2.new(0,222,0,192),Color3.fromRGB(55,135,95),11)
local fnfClearBtn=makeBtn(fnfFrame,"Clear",UDim2.new(0,58,0,27),UDim2.new(0,284,0,192),Color3.fromRGB(160,65,65),11)
local fnfCodeBox=makeBox(fnfFrame,"",UDim2.new(0,8,0,222),UDim2.new(1,-16,0,22))
fnfCodeBox.TextSize, fnfCodeBox.ClearTextOnFocus = 9, false
fnfGenerateBtn.MouseButton1Click:Connect(function()
	fnfBpm=math.clamp(tonumber(fnfBpmBox.Text) or 120,60,300); fnfBpmBox.Text=tostring(fnfBpm); fnfChart={}; fnfPage=1
	for beat=1,64 do
		if beat%4==1 then table.insert(fnfChart,{beat=beat,lane=((beat*3)%4)+1})
		elseif beat%4==3 then table.insert(fnfChart,{beat=beat,lane=((beat+1)%4)+1}) end
		if beat%8==6 then table.insert(fnfChart,{beat=beat,lane=math.random(1,4)}) end
	end
	fnfRefreshGrid()
end)
fnfPlayBtn.MouseButton1Click:Connect(function()
	fnfBpm=math.clamp(tonumber(fnfBpmBox.Text) or 120,60,300); fnfBpmBox.Text=tostring(fnfBpm)
	fnfPlaying=not fnfPlaying
	if fnfPlaying then fnfStartClock=os.clock()-fnfPlayOffset; fnfPlayBtn.Text="Stop Chart"
	else fnfPlayOffset=0; fnfPlayBtn.Text="Play Chart" end
end)
fnfExportBtn.MouseButton1Click:Connect(function()
	local out={}; for _,n in ipairs(fnfChart) do table.insert(out,tostring(n.beat)..","..tostring(n.lane)) end
	fnfCodeBox.Text=tostring(fnfBpm).."|"..table.concat(out,";")
end)
fnfImportBtn.MouseButton1Click:Connect(function()
	local bpm,body=string.match(fnfCodeBox.Text,"^(%d+)|(.*)$")
	if not bpm then return end
	local loaded={}; for token in string.gmatch(body..";","(.-);") do
		local beat,lane=string.match(token,"^(%d+),(%d+)$")
		if beat and lane and tonumber(beat)>=1 and tonumber(lane)>=1 and tonumber(lane)<=4 then table.insert(loaded,{beat=tonumber(beat),lane=tonumber(lane)}) end
	end
	fnfBpm=math.clamp(tonumber(bpm),60,300); fnfBpmBox.Text=tostring(fnfBpm); fnfChart=loaded; fnfPage=1; fnfRefreshGrid()
end)
fnfClearBtn.MouseButton1Click:Connect(function() fnfChart={}; fnfPage=1; fnfPlaying=false; fnfPlayOffset=0; fnfPlayBtn.Text="Play Chart"; fnfRefreshGrid() end)
fnfRefreshGrid()

-- Optional executor file persistence. Roblox's normal LocalScript sandbox has no local-file API.
function scanTextureManifest()
	local manifest, seen = {}, {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		local assetId
		if obj:IsA("Decal") or obj:IsA("Texture") then
			assetId = obj.Texture
		elseif obj:IsA("SurfaceAppearance") then
			assetId = obj.ColorMap
		elseif obj:IsA("SpecialMesh") then
			assetId = obj.TextureId
		elseif obj:IsA("MeshPart") then
			assetId = obj.TextureID
		end
		if assetId and assetId ~= "" and not seen[assetId] and #manifest < 5000 then
			seen[assetId] = true
			table.insert(manifest,{asset=assetId,kind=obj.ClassName,name=obj.Name})
		end
	end
	return manifest
end
function loadCaptureFile()
	if type(readfile) ~= "function" then return false end
	local ok, raw = pcall(function() return readfile(CAPTURE_FILE) end)
	if not ok or type(raw) ~= "string" or raw == "" then return false end
	local decodedOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if not decodedOk or type(data) ~= "table" or data.version ~= 1 then return false end
	savedCaptureColors, savedCaptureManifest = data.pixels, data.textures or {}
	savedCaptureWidth, savedCaptureHeight = tonumber(data.width) or 0, tonumber(data.height) or 0
	capturePlayback = type(savedCaptureColors)=="table"
	return capturePlayback
end
function saveCaptureFile()
	if currentMode ~= "Capture" then btnSaveCapture.Text="Use Capture Mode"; task.delay(2,function() btnSaveCapture.Text="Save Capture" end); return end
	if type(writefile) ~= "function" then
		btnSaveCapture.Text = "No File API"
		task.delay(2,function() btnSaveCapture.Text="Save Capture" end)
		return
	end
	if #gridMap == 0 then return end
	local pixels, maxCol, maxRow = {}, 0, 0
	for i,entry in ipairs(gridMap) do
		local c=entry.lastColor
		if not c or c.R < 0 then return end
		pixels[i]={math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5)}
		maxCol, maxRow=math.max(maxCol,entry.col),math.max(maxRow,entry.row)
	end
	local data={version=1,width=maxCol,height=maxRow,pixels=pixels,textures=scanTextureManifest()}
	local ok=pcall(function() writefile(CAPTURE_FILE,HttpService:JSONEncode(data)) end)
	if ok then
		savedCaptureColors, savedCaptureManifest, capturePlayback = pixels, data.textures, true
		savedCaptureWidth, savedCaptureHeight = maxCol, maxRow
		btnSaveCapture.Text="Saved!"
	else btnSaveCapture.Text="Save Failed" end
	task.delay(2,function() btnSaveCapture.Text="Save Capture" end)
end
function applySavedCapture()
	if not savedCaptureColors or #savedCaptureColors ~= #gridMap then return false end
	local maxCol,maxRow=0,0; for _,entry in ipairs(gridMap) do maxCol,maxRow=math.max(maxCol,entry.col),math.max(maxRow,entry.row) end
	if maxCol~=savedCaptureWidth or maxRow~=savedCaptureHeight then return false end
	for i,entry in ipairs(gridMap) do
		local rgb=savedCaptureColors[i]
		if type(rgb)=="table" and #rgb>=3 then
			entry.lastColor=Color3.fromRGB(math.clamp(rgb[1],0,255),math.clamp(rgb[2],0,255),math.clamp(rgb[3],0,255))
		end
	end
	capturePlayback=true
	return true
end
loadCaptureFile()
btnSaveCapture.MouseButton1Click:Connect(saveCaptureFile)
btnLoadCapture.MouseButton1Click:Connect(function()
	loadCaptureFile()
	if applySavedCapture() then
		btnLoadCapture.Text="Loaded!"
	else btnLoadCapture.Text="No Match" end
	task.delay(2,function() btnLoadCapture.Text="Load Capture" end)
end)
local fnfArrowShapes = {
	[1]={"...#...","..###..",".#####.","...#...","...#...","...#...","...#..."},
	[2]={"...#...","...#...","...#...","...#...",".#####.","..###..","...#..."},
	[3]={"...#...","..##...",".###...","#######",".###...","..##...","...#..."},
	[4]={"...#...","...##..","...###.","#######","...###.","...##..","...#..."},
}
function fnfArrowPixel(dir,x,y)
	local line=fnfArrowShapes[dir][y]
	return line and string.sub(line,x,x)=="#"
end
function setMode(newMode)
	currentMode = newMode
	notepadFrame.Visible = (newMode == "Notepad" and not isUiHidden)
	fnfFrame.Visible = (newMode == "FNF" and not isUiHidden)
	drawFrame.Visible = (newMode == "Draw" and not isUiHidden)
	tttFrame.Visible = (newMode == "TicTacToe" and not isUiHidden)
	chessFrame.Visible = (newMode == "Chess" and not isUiHidden)
	tdFrame.Visible = (newMode == "TowerDef" and not isUiHidden)
	arcadeFrame.Visible = ((newMode == "Snake" or newMode == "Pong") and not isUiHidden)
	mcHotbar.Visible, mcActionFrame.Visible = (newMode == "Minecraft"), (newMode == "Minecraft")
	if newMode == "Minecraft" then resetMinecraftChunk("Flatworld") elseif newMode == "TowerDef" then resetTowerDefense() elseif newMode == "Snake" then resetSnake() elseif newMode == "Pong" then resetPong() elseif newMode == "FNF" then fnfPlaying=false; fnfPlayOffset=0; fnfPlayBtn.Text="Play Chart" end
	for modeName, btn in pairs(presetButtons) do btn.BackgroundColor3 = (modeName == newMode) and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(45, 45, 60) end
end
btnCapture.MouseButton1Click:Connect(function() capturePlayback=false; setMode("Capture") end); btnRainbowWave.MouseButton1Click:Connect(function() setMode("RainbowWave") end)
btnOceanWave.MouseButton1Click:Connect(function() setMode("OceanWave") end); btnPlasma.MouseButton1Click:Connect(function() setMode("Plasma") end)
btnMatrix.MouseButton1Click:Connect(function() setMode("Matrix") end); btnFire.MouseButton1Click:Connect(function() setMode("Fire") end)
btnKaleido.MouseButton1Click:Connect(function() setMode("Kaleido") end); btnDrawMode.MouseButton1Click:Connect(function() setMode("Draw") end)
btnTowerDef.MouseButton1Click:Connect(function() setMode("TowerDef") end); btnSnake.MouseButton1Click:Connect(function() setMode("Snake") end)
btnPong.MouseButton1Click:Connect(function() setMode("Pong") end); btnMinecraft.MouseButton1Click:Connect(function() setMode("Minecraft") end)
btnChess.MouseButton1Click:Connect(function() setMode("Chess") end); btnTicTacToe.MouseButton1Click:Connect(function() setMode("TicTacToe") end)
btnNotepad.MouseButton1Click:Connect(function() setMode("Notepad") end)
btnFNF.MouseButton1Click:Connect(function() setMode("FNF") end)
btnTogglePlay.MouseButton1Click:Connect(function() isPaused = not isPaused; btnTogglePlay.Text = isPaused and "Reactivate" or "Stop / Pause"; btnTogglePlay.BackgroundColor3 = isPaused and Color3.fromRGB(45, 160, 75) or Color3.fromRGB(185, 55, 55) end)
function sendChatFromPlayer(msg)
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local general = TextChatService:FindFirstChild("TextChannels") and TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			if general then general:SendAsync(msg); return end
		end
		local sayEvent = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") and ReplicatedStorage.DefaultChatSystemChatEvents:FindFirstChild("SayMessageRequest")
		if sayEvent then sayEvent:FireServer(msg, "All") end
	end)
end
function handleChatCommand(rawMsg)
	if not chatCmdsEnabled or type(rawMsg) ~= "string" then return end
	local msg = string.lower(rawMsg)
	local effNum = tonumber(string.match(msg, "^change effect%s+(%d+)"))
	if effNum and effectIndexMap[effNum] then setMode(effectIndexMap[effNum]); return end
	local tttNum = tonumber(string.match(msg, "^ttt%s+(%d+)"))
	if tttNum then playTttCell(tttNum); return end
	if msg == "ttt reset" then resetTtt(); return end
	local f1, r1, f2, r2 = string.match(msg, "^chess%s+([a-h])([1-8])%s+([a-h])([1-8])")
	if f1 and r1 and f2 and r2 then moveChessSquare(tonumber(r1), string.byte(f1) - 96, tonumber(r2), string.byte(f2) - 96); return end
	if msg == "chess reset" then resetChess(); return end
	if msg == "mc jump" then mcJump() elseif msg == "mc mine" then mcMine() elseif msg == "mc place" then mcPlace() end
end
for _, p in ipairs(Players:GetPlayers()) do p.Chatted:Connect(handleChatCommand) end
Players.PlayerAdded:Connect(function(p) p.Chatted:Connect(handleChatCommand) end)
btnChatCmds.MouseButton1Click:Connect(function()
	chatCmdsEnabled = not chatCmdsEnabled; btnChatCmds.Text = chatCmdsEnabled and "Chat Cmds: ON" or "Chat Cmds: OFF"
	btnChatCmds.BackgroundColor3 = chatCmdsEnabled and Color3.fromRGB(45, 160, 85) or Color3.fromRGB(65, 65, 85)
	if chatCmdsEnabled then sendChatFromPlayer("screen commands\nChange effect (number from 1 to 15)") end
end)
hideGuiBtn.MouseButton1Click:Connect(function()
	isUiHidden = not isUiHidden; hideGuiBtn.Text = isUiHidden and "Show UI" or "Hide UI"
	hideGuiBtn.BackgroundColor3 = isUiHidden and Color3.fromRGB(50, 120, 200) or Color3.fromRGB(55, 55, 70)
	checkButton.Visible, btnPanelToggle.Visible = not isUiHidden, not isUiHidden
	controlPanel.Visible = (not isUiHidden and isActivated)
	notepadFrame.Visible = (not isUiHidden and currentMode == "Notepad")
	fnfFrame.Visible = (not isUiHidden and currentMode == "FNF")
	drawFrame.Visible = (not isUiHidden and currentMode == "Draw")
	tttFrame.Visible = (not isUiHidden and currentMode == "TicTacToe")
	chessFrame.Visible = (not isUiHidden and currentMode == "Chess")
	tdFrame.Visible = (not isUiHidden and currentMode == "TowerDef")
	arcadeFrame.Visible = (not isUiHidden and (currentMode == "Snake" or currentMode == "Pong"))
	setupModal.Visible = false
end)
local targetKeywords = { "building tools", "f3x", "fork3x", "forkf3x", "fork", "btools" }
function findBuildingToolAndEndpoint()
	for _, keyword in ipairs(targetKeywords) do
		for _, container in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
			if container then
				for _, item in ipairs(container:GetChildren()) do
					if (item:IsA("Tool") or item:IsA("HopperBin")) and string.find(string.lower(item.Name), keyword, 1, true) then
						local syncApi = item:FindFirstChild("SyncAPI", true)
						return item, syncApi and syncApi:FindFirstChild("ServerEndpoint")
					end
				end
			end
		end
	end
	return nil, nil
end
local font5x7 = {
	["A"]={"01110","10001","10001","11111","10001","10001","10001"}, ["B"]={"11110","10001","10001","11110","10001","10001","11110"},
	["C"]={"01111","10000","10000","10000","10000","10000","01111"}, ["D"]={"11110","10001","10001","10001","10001","10001","11110"},
	["E"]={"11111","10000","10000","11110","10000","10000","11111"}, ["F"]={"11111","10000","10000","11110","10000","10000","10000"},
	["G"]={"01111","10000","10000","10111","10001","10001","01111"}, ["H"]={"10001","10001","10001","11111","10001","10001","10001"},
	["I"]={"11111","00100","00100","00100","00100","00100","11111"}, ["J"]={"00111","00010","00010","00010","10010","10010","01100"},
	["K"]={"10001","10010","10100","11000","10100","10010","10001"}, ["L"]={"10000","10000","10000","10000","10000","10000","11111"},
	["M"]={"10001","11011","10101","10001","10001","10001","10001"}, ["N"]={"10001","11001","10101","10011","10001","10001","10001"},
	["O"]={"01110","10001","10001","10001","10001","10001","01110"}, ["P"]={"11110","10001","10001","11110","10000","10000","10000"},
	["Q"]={"01110","10001","10001","10001","10101","10010","01101"}, ["R"]={"11110","10001","10001","11110","10100","10010","10001"},
	["S"]={"01111","10000","10000","01110","00001","00001","11110"}, ["T"]={"11111","00100","00100","00100","00100","00100","00100"},
	["U"]={"10001","10001","10001","10001","10001","10001","01110"}, ["V"]={"10001","10001","10001","10001","10001","01010","00100"},
	["W"]={"10001","10001","10001","10001","10101","11011","10001"}, ["X"]={"10001","10001","01010","00100","01010","10001","10001"},
	["Y"]={"10001","10001","01010","00100","00100","00100","00100"}, ["Z"]={"11111","00001","00010","00100","01000","10000","11111"},
	["0"]={"01110","10001","10011","10101","11001","10001","01110"}, ["1"]={"00100","01100","00100","00100","00100","00100","01110"},
	["2"]={"01110","10001","00001","00110","01000","10000","11111"}, ["3"]={"11110","00001","00001","01110","00001","00001","11110"},
	["4"]={"00010","00110","01010","10010","11111","00010","00010"}, ["5"]={"11111","10000","11110","00001","00001","10001","01110"},
	["6"]={"01110","10000","10000","11110","10001","10001","01110"}, ["7"]={"11111","00001","00010","00100","01000","01000","01000"},
	["8"]={"01110","10001","10001","01110","10001","10001","01110"}, ["9"]={"01110","10001","10001","01111","00001","00001","01110"},
	["!"]={"00100","00100","00100","00100","00100","00000","00100"}, ["?"]={"01110","10001","00001","00110","00100","00000","00100"},
	["."]={"00000","00000","00000","00000","00000","01100","01100"}, [","]={"00000","00000","00000","00000","00100","00100","01000"},
	["-"]={"00000","00000","00000","11111","00000","00000","00000"}, ["+"]={"00000","00100","00100","11111","00100","00100","00000"},
	["="]={"00000","00000","11111","00000","11111","00000","00000"}, ["/"]={"00001","00010","00010","00100","01000","01000","10000"},
	[":"]={"00000","01100","01100","00000","01100","01100","00000"}, [";"]={"00000","01100","01100","00000","01100","00100","01000"},
	["@"]={"01110","10001","10111","10101","10111","10000","01110"}, ["#"]={"01010","11111","01010","01010","11111","01010","00000"},
	["$"]={"00100","01111","10100","01110","00101","11110","00100"}, ["%"]={"11001","11010","00100","00100","01011","10011","00000"},
	["&"]={"01100","10010","10100","01000","10101","10010","01101"}, ["*"]={"00000","00100","10101","01110","10101","00100","00000"},
	["("]={"00010","00100","01000","01000","01000","00100","00010"}, [")"]={"01000","00100","00010","00010","00010","00100","01000"},
	["|"]={"00100","00100","00100","00100","00100","00100","00100"}, [" "]={"00000","00000","00000","00000","00000","00000","00000"},
}
function createF3XScreen(tool, endpoint, customCols, customRows, customPixelSize)
	setupModal.Visible = false
	if renderConnection then renderConnection:Disconnect(); renderConnection = nil end
	if #createdParts > 0 then
		for i = 1, #createdParts, 250 do
			local chunk = {}
			for j = i, math.min(i + 249, #createdParts) do table.insert(chunk, createdParts[j]) end
			pcall(function() endpoint:InvokeServer("Remove", chunk) end)
		end
		createdParts = {}
	end
	gridMap = {}
	local character = player.Character or player.CharacterAdded:Wait()
	local rootPart = character:WaitForChild("HumanoidRootPart")
	local cols, rows, pixelSize = customCols or 40, customRows or 24, customPixelSize or 0.35
	local aspect = cols / rows
	panelTitle.Text = cols .. "x" .. rows .. " (Auto-Res)"
	rebuildDrawGrid(cols, rows)
	local screenOrigin = rootPart.CFrame * CFrame.new(0, 1.5, -16)
	local coords = table.create(cols * rows)
	for r = 1, rows do
		for c = 1, cols do
			local xOffset = (c - (cols / 2) - 0.5) * pixelSize
			local yOffset = (r - 0.5) * pixelSize
			local zJitter = ((r + c) % 2 == 0) and 0.002 or 0
			table.insert(coords, { row = r, col = c, cframe = screenOrigin * CFrame.new(xOffset, yOffset, zJitter) })
		end
	end
	for startIdx = 1, #coords, 50 do
		local endIdx = math.min(startIdx + 49, #coords)
		local doneInWave, targetInWave = 0, endIdx - startIdx + 1
		for i = startIdx, endIdx do
			local info = coords[i]
			task.spawn(function()
				local spawnPos = info.cframe * CFrame.new(0, 50, 0)
				local ok, part = pcall(function() return endpoint:InvokeServer("CreatePart", "Normal", spawnPos, workspace) end)
				if not ok or not part then task.wait(0.15); ok, part = pcall(function() return endpoint:InvokeServer("CreatePart", "Normal", spawnPos, workspace) end) end
				if ok and part then
					if hideBlocksHost then part.LocalTransparencyModifier = 1 end
					part.CastShadow = not lessLagEnabled
					table.insert(createdParts, part)
					table.insert(gridMap, { part = part, row = info.row, col = info.col, cframe = info.cframe, lastColor = Color3.new(-1, -1, -1) })
				end
				doneInWave += 1
			end)
		end
		local t0 = os.clock()
		while doneInWave < targetInWave and (os.clock() - t0 < 3) do task.wait() end
		task.wait(0.05)
	end
	for i = 1, #gridMap, 250 do
		local resizeBatch, anchorBatch, collisionBatch, materialBatch = {}, {}, {}, {}
		for j = i, math.min(i + 249, #gridMap) do
			local entry = gridMap[j]
			table.insert(anchorBatch, { Part = entry.part, Anchored = true }); table.insert(collisionBatch, { Part = entry.part, CanCollide = false })
			table.insert(materialBatch, { Part = entry.part, Material = Enum.Material.SmoothPlastic })
			table.insert(resizeBatch, { Part = entry.part, CFrame = entry.cframe, Size = Vector3.new(pixelSize, pixelSize, pixelSize) })
		end
		pcall(function() endpoint:InvokeServer("SyncAnchor", anchorBatch) end); pcall(function() endpoint:InvokeServer("SyncCollision", collisionBatch) end)
		pcall(function() endpoint:InvokeServer("SyncMaterial", materialBatch) end); pcall(function() endpoint:InvokeServer("SyncResize", resizeBatch) end)
	end
	applyHostBlockVisibility()
	applySavedCapture()
	isActivated, isPaused = true, false
	btnTogglePlay.Text, btnTogglePlay.BackgroundColor3 = "Stop / Pause", Color3.fromRGB(185, 55, 55)
	if not isUiHidden then controlPanel.Visible = true end
	-- Keep every avatar in the capture ray. Exclude only the screen pixels themselves.
	local excludeList = table.create(#createdParts)
	for i, p in ipairs(createdParts) do excludeList[i] = p end
	local rayParams = RaycastParams.new(); rayParams.FilterType = Enum.RaycastFilterType.Exclude; rayParams.FilterDescendantsInstances = excludeList
	local terrainColors = { [Enum.Material.Water]=Color3.fromRGB(45,130,190), [Enum.Material.Grass]=Color3.fromRGB(75,135,65), [Enum.Material.Sand]=Color3.fromRGB(215,195,145), [Enum.Material.Rock]=Color3.fromRGB(115,115,115), [Enum.Material.Snow]=Color3.fromRGB(240,245,250) }
	local blockPalette = {
		grass=Color3.fromRGB(85,165,65), dirt=Color3.fromRGB(135,95,60), stone=Color3.fromRGB(125,125,130), wood=Color3.fromRGB(110,75,40), leaf=Color3.fromRGB(45,135,45),
		water=Color3.fromRGB(45,145,235), lava=Color3.fromRGB(240,95,20), chest=Color3.fromRGB(195,140,45),
		mob_zombie=Color3.fromRGB(65,155,65), mob_skeleton=Color3.fromRGB(225,225,230), mob_sheep=Color3.fromRGB(245,245,250), mob_cow=Color3.fromRGB(120,75,45),
	}
	local FOG_COLOR = Color3.fromRGB(165, 205, 245)
	-- Small deterministic patterns give Minecraft blocks recognizable pixel textures.
	local function minecraftTexture(blk, fx, fy, fz)
		local ix, iy, iz = math.floor(fx * 16), math.floor(fy * 16), math.floor(fz * 16)
		local n = (ix * 37 + iy * 71 + iz * 113 + #blk * 19) % 17
		local base = blockPalette[blk] or Color3.new(1, 1, 1)
		local factor = 0.88 + (n / 16) * 0.22
		if blk == "grass" then
			if fy > 0.82 then base = Color3.fromRGB(85, 165, 65) elseif fy > 0.68 then base = Color3.fromRGB(115, 105, 60) else base = Color3.fromRGB(135, 95, 60) end
		elseif blk == "dirt" then factor = (n % 4 == 0) and 0.72 or factor
		elseif blk == "stone" then factor = (n % 5 == 0) and 0.68 or factor
		elseif blk == "wood" then factor = ((ix + iz) % 5 == 0) and 0.62 or (0.92 + (iy % 4) * 0.025)
		elseif blk == "leaf" then factor = (n % 3 == 0) and 0.68 or factor
		elseif blk == "water" then factor = 0.82 + ((ix + iy + math.floor(os.clock() * 3)) % 5) * 0.045
		elseif blk == "lava" then factor = (n % 4 == 0) and 1 or 0.72
		elseif blk == "chest" then factor = (ix == 0 or ix == 15 or iy == 0 or iy == 15) and 0.58 or factor
		elseif string.sub(blk, 1, 4) == "mob_" then factor = (iy < 3 or iy > 12) and 0.72 or factor
		end
		return Color3.new(math.clamp(base.R * factor, 0, 1), math.clamp(base.G * factor, 0, 1), math.clamp(base.B * factor, 0, 1))
	end
	local bloonCols = { Color3.fromRGB(230, 45, 45), Color3.fromRGB(45, 115, 235), Color3.fromRGB(45, 195, 65) }
	local lastUpdate, isUpdating = 0, false
	renderConnection = RunService.Heartbeat:Connect(function(dt)
		if not isPaused then
			if currentMode == "Minecraft" then
				if lookingUp then mcCam.pitch = math.clamp(mcCam.pitch + dt * 1.4, -1.55, 1.55) end
				if lookingDown then mcCam.pitch = math.clamp(mcCam.pitch - dt * 1.4, -1.55, 1.55) end
				if turningLeft then mcCam.yaw -= dt * 1.65 end
				if turningRight then mcCam.yaw += dt * 1.65 end
				local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				local moveDir = hum and hum.MoveDirection or Vector3.zero
				if moveDir.Magnitude > 0.1 then
					local camLook, camRight = camera.CFrame.LookVector, camera.CFrame.RightVector
					local flatFwd, flatRight = Vector3.new(camLook.X, 0, camLook.Z).Unit, Vector3.new(camRight.X, 0, camRight.Z).Unit
					local fwdWalk, strafeWalk = moveDir:Dot(flatFwd) * dt * 3.2, moveDir:Dot(flatRight) * dt * 2.8
					local rgtX, rgtZ = -math.sin(mcCam.yaw), math.cos(mcCam.yaw)
					mcCam.x = math.clamp(mcCam.x + math.cos(mcCam.yaw) * fwdWalk + rgtX * strafeWalk, 1.2, 31.8)
					mcCam.z = math.clamp(mcCam.z + math.sin(mcCam.yaw) * fwdWalk + rgtZ * strafeWalk, 1.2, 31.8)
				end
				mcCam.vy -= 18 * dt; mcCam.y += mcCam.vy * dt
				local gx, gz = math.clamp(math.floor(mcCam.x), 1, 32), math.clamp(math.floor(mcCam.z), 1, 32)
				local groundY = PLAYER_EYE_HEIGHT
				for y = 10, 1, -1 do if getBlock(gx, y, gz) then groundY = y + PLAYER_EYE_HEIGHT; break end end
				if mcCam.y <= groundY then mcCam.y = groundY; mcCam.vy = 0; mcCam.grounded = true end
				for _, mb in ipairs(mcMobs) do
					if mb.hp > 0 then
						if mb.kind == "zombie" or mb.kind == "skeleton" then
							local dx, dz = mcCam.x - mb.x, mcCam.z - mb.z; local d = math.sqrt(dx*dx + dz*dz)
							if d > 1.2 and d < 12 then mb.x += (dx / d) * dt * 1.3; mb.z += (dz / d) * dt * 1.3 end
						else mb.x = math.clamp(mb.x + mb.dir * dt * 0.7, 2, 30); if mb.x <= 2 or mb.x >= 30 then mb.dir = -mb.dir end end
					end
				end
			elseif currentMode == "FNF" then
				if fnfPlaying then fnfPlayOffset=(os.clock()-fnfStartClock)*fnfBpm/60 end
			elseif currentMode == "TowerDef" then
				if tdToSpawn > 0 then tdSpawnTimer += dt; if tdSpawnTimer >= 0.95 then tdSpawnTimer = 0; tdToSpawn -= 1; table.insert(tdBloons, { idx = 1, layer = math.min(3, tdRound), slow = 0 }) end end
				for _, tur in pairs(tdTowers) do
					tur.cd -= dt
					if tur.cd <= 0 then
						local rng = (tur.kind == "sniper") and 99 or (2 + tur.lvl)
						for i = #tdBloons, 1, -1 do
							local bl = tdBloons[i]; local wp = tdTrack[math.floor(bl.idx)]
							if wp and math.abs(wp[1] - tur.c) <= rng and math.abs(wp[2] - tur.r) <= rng then
								bl.layer -= tur.lvl; if tur.kind == "ice" then bl.slow = 1.5 end
								tur.cd = math.max(0.25, ((tur.kind == "tack") and 0.48 or 0.72) - tur.lvl * 0.1); tdCash += 6; updateTdHud()
								if bl.layer <= 0 then table.remove(tdBloons, i) end
								if tur.kind ~= "tack" then break end
							end
						end
					end
				end
				for i = #tdBloons, 1, -1 do
					local bl = tdBloons[i]; if bl.slow > 0 then bl.slow -= dt end
					local spd = ((bl.slow > 0) and 0.9 or 1.8) + bl.layer * 0.25
					bl.idx += dt * spd
					if bl.idx > #tdTrack then tdLives = math.max(0, tdLives - bl.layer); table.remove(tdBloons, i); updateTdHud() end
				end
			elseif currentMode == "Snake" then
				snakeStepTimer += dt
				if snakeStepTimer >= 0.16 then
					snakeStepTimer = 0; snakeDir = snakeNextDir
					local head = snakeBody[1]
					local nx, ny = ((head[1] - 1 + snakeDir[1]) % 20) + 1, ((head[2] - 1 + snakeDir[2]) % 12) + 1
					table.insert(snakeBody, 1, {nx, ny})
					if nx == snakeApple[1] and ny == snakeApple[2] then
						snakeScore += 1; snakeApple = { math.random(1, 20), math.random(1, 12) }
					else table.remove(snakeBody) end
				end
			elseif currentMode == "Pong" then
				if pongUpHeld then pongP1Y = math.clamp(pongP1Y + dt * 0.9, 0.14, 0.86) end
				if pongDownHeld then pongP1Y = math.clamp(pongP1Y - dt * 0.9, 0.14, 0.86) end
				pongAiY = math.clamp(pongAiY + math.clamp(pongBall.y - pongAiY, -1, 1) * dt * 0.65, 0.14, 0.86)
				pongBall.x += pongBall.vx * dt; pongBall.y += pongBall.vy * dt
				if pongBall.y <= 0.04 or pongBall.y >= 0.96 then pongBall.vy = -pongBall.vy end
				if pongBall.x <= 0.08 and math.abs(pongBall.y - pongP1Y) < 0.16 then pongBall.vx = math.abs(pongBall.vx) * 1.04 end
				if pongBall.x >= 0.92 and math.abs(pongBall.y - pongAiY) < 0.16 then pongBall.vx = -math.abs(pongBall.vx) * 1.04 end
				if pongBall.x < 0 or pongBall.x > 1 then pongBall = { x = 0.5, y = 0.5, vx = (pongBall.x < 0) and 0.55 or -0.55, vy = 0.35 } end
			end
		end
		local now = os.clock()
		local updateInterval = lessLagEnabled and 0.18 or 0.085
		if isPaused or isUpdating or (now - lastUpdate < updateInterval) then return end
		lastUpdate = now
		isUpdating = true
		local t, viewportSize, colorBatch = os.clock(), camera.ViewportSize, {}
		local fwdX, fwdY, fwdZ = getLookVector(); local rightX, rightZ = -math.sin(mcCam.yaw), math.cos(mcCam.yaw)
		local midCol, midRow = math.floor(cols / 2), math.floor(rows / 2)
		for _, entry in ipairs(gridMap) do
			if entry.part and entry.part.Parent then
				local sampledColor
				if currentMode == "Capture" then
					if capturePlayback and savedCaptureColors and #savedCaptureColors == #gridMap and savedCaptureColors[_] then
						local rgb=savedCaptureColors[_]; sampledColor=Color3.fromRGB(rgb[1],rgb[2],rgb[3])
					else
					local unitRay = camera:ViewportPointToRay(((entry.col - 0.5) / cols) * viewportSize.X, (((rows - entry.row) + 0.5) / rows) * viewportSize.Y)
					local rayResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, rayParams)
					if rayResult and rayResult.Instance then
						local hitPart = rayResult.Instance
						local baseColor = hitPart:IsA("Terrain") and (terrainColors[rayResult.Material] or Color3.fromRGB(90, 120, 80)) or hitPart.Color
						-- Decal/Texture Color3 is a tint, so preserve it when available.
						if not hitPart:IsA("Terrain") then
							for _, child in ipairs(hitPart:GetChildren()) do
								if child:IsA("Decal") or child:IsA("Texture") then baseColor = Color3.new(baseColor.R * child.Color3.R, baseColor.G * child.Color3.G, baseColor.B * child.Color3.B); break end
							end
						end
						local shade = math.clamp(1 - (rayResult.Distance / 450), 0.72, 1.05) * (0.9 + rayResult.Normal.Y * 0.12)
						sampledColor = Color3.new(math.clamp(baseColor.R * shade, 0, 1), math.clamp(baseColor.G * shade, 0, 1), math.clamp(baseColor.B * shade, 0, 1))
					else sampledColor = Color3.fromRGB(110, 175, 245):Lerp(Color3.fromRGB(205, 230, 255), 1 - (entry.row / rows)) end
					end
				elseif currentMode == "Draw" then
					local activeIdx = (isPlayingAnim and #drawFrames > 1) and ((math.floor(t * animFps) % #drawFrames) + 1) or currentFrameIdx
					sampledColor = (drawFrames[activeIdx] or drawFrames[1])[entry.col .. "_" .. entry.row] or Color3.fromRGB(245, 247, 252)
				elseif currentMode == "FNF" then
					local lane = math.clamp(math.floor(((entry.col-1)/cols)*4)+1,1,4)
					local localX = math.floor((((entry.col-1)/cols)*4 - (lane-1))*7)+1
					local localY = math.floor(((entry.row-1)/rows)*7)+1
					local targetRow = math.floor(rows*0.78)
					local isArrow = false
					local targetLocalY = math.clamp(math.floor(((entry.row-targetRow)/math.max(1,rows))*28)+4,1,7)
					local bg = ((entry.col%2)==0) and Color3.fromRGB(24,27,37) or Color3.fromRGB(30,33,44)
					sampledColor = bg
					if math.abs(entry.row-targetRow)<=0 then
						if fnfArrowPixel(lane,localX,4) then sampledColor=fnfLaneColors[lane] end
					end
					if fnfPlaying then
						local beatNow=(os.clock()-fnfStartClock)*fnfBpm/60
						for _,note in ipairs(fnfChart) do
							local noteRow=targetRow-math.floor((note.beat-beatNow)*rows*0.42)
							if math.abs(entry.row-noteRow)<=3 and fnfArrowPixel(note.lane,localX,math.clamp(entry.row-noteRow+4,1,7)) then sampledColor=fnfLaneColors[note.lane] end
						end
					else
						for _,note in ipairs(fnfChart) do
							if note.beat<=16 then
								local noteRow=targetRow-math.floor((note.beat-1)*rows/20)
								if math.abs(entry.row-noteRow)<=3 and fnfArrowPixel(note.lane,localX,math.clamp(entry.row-noteRow+4,1,7)) then sampledColor=fnfLaneColors[note.lane] end
							end
						end
					end
					if entry.row==targetRow then sampledColor=Color3.fromRGB(220,225,240) end
				elseif currentMode == "TowerDef" then
					local gc, gr = math.clamp(math.ceil((entry.col / cols) * 16), 1, 16), math.clamp(math.ceil((entry.row / rows) * 10), 1, 10)
					local key = gc .. "_" .. gr
					sampledColor = tdPathLookup[key] and Color3.fromRGB(205, 180, 130) or Color3.fromRGB(65, 165, 70)
					local tw = tdTowers[key]
					if tw then sampledColor = (tw.kind == "tack") and Color3.fromRGB(220, 75, 145) or ((tw.kind == "ice") and Color3.fromRGB(65, 185, 235) or ((tw.kind == "sniper") and Color3.fromRGB(45, 110, 50) or Color3.fromRGB(155, 95, 45))) end
					for _, bl in ipairs(tdBloons) do local wp = tdTrack[math.floor(bl.idx)]; if wp and wp[1] == gc and wp[2] == gr then sampledColor = bloonCols[bl.layer] or bloonCols[1] end end
				elseif currentMode == "Snake" then
					local sc, sr = math.clamp(math.ceil((entry.col / cols) * 20), 1, 20), math.clamp(math.ceil((entry.row / rows) * 12), 1, 12)
					sampledColor = ((sc + sr) % 2 == 0) and Color3.fromRGB(26, 32, 42) or Color3.fromRGB(32, 38, 50)
					if sc == snakeApple[1] and sr == snakeApple[2] then sampledColor = Color3.fromRGB(230, 45, 45) end
					for idx, seg in ipairs(snakeBody) do if seg[1] == sc and seg[2] == sr then sampledColor = (idx == 1) and Color3.fromRGB(120, 255, 110) or Color3.fromRGB(45, 195, 75) end end
				elseif currentMode == "Pong" then
					local nx, ny = (entry.col - 0.5) / cols, (entry.row - 0.5) / rows
					sampledColor = (math.abs(nx - 0.5) < 0.012 and (entry.row % 2 == 0)) and Color3.fromRGB(90, 95, 115) or Color3.fromRGB(16, 18, 24)
					if nx < 0.06 and math.abs(ny - pongP1Y) < 0.14 then sampledColor = Color3.fromRGB(65, 165, 255)
					elseif nx > 0.94 and math.abs(ny - pongAiY) < 0.14 then sampledColor = Color3.fromRGB(240, 75, 75)
					elseif math.abs(nx - pongBall.x) < 0.03 and math.abs(ny - pongBall.y) < 0.045 then sampledColor = Color3.new(1, 1, 1) end
				elseif currentMode == "TicTacToe" then
					sampledColor = Color3.fromRGB(240, 244, 250)
					local gx, gy = math.floor(((entry.col - 1) / cols) * 3) + 1, 3 - math.floor(((entry.row - 1) / rows) * 3)
					local isGridLine = (math.abs((entry.col / cols) - 1/3) < (0.6 / cols)) or (math.abs((entry.col / cols) - 2/3) < (0.6 / cols)) or (math.abs((entry.row / rows) - 1/3) < (0.6 / rows)) or (math.abs((entry.row / rows) - 2/3) < (0.6 / rows))
					if isGridLine then sampledColor = Color3.fromRGB(25, 30, 45)
					else
						local mark = tttBoard[(gy - 1) * 3 + gx]
						local lx, ly = (((entry.col - 1) / cols) * 3) % 1, (((entry.row - 1) / rows) * 3) % 1
						if mark == "X" and lx > 0.18 and lx < 0.82 and ly > 0.18 and ly < 0.82 and (math.abs(lx - ly) < 0.14 or math.abs((1 - lx) - ly) < 0.14) then sampledColor = Color3.fromRGB(215, 45, 45)
						elseif mark == "O" and math.sqrt((lx - 0.5)^2 + (ly - 0.5)^2) > 0.2 and math.sqrt((lx - 0.5)^2 + (ly - 0.5)^2) < 0.34 then sampledColor = Color3.fromRGB(40, 110, 220) end
					end
				elseif currentMode == "Chess" then
					local br, bc = math.clamp(math.ceil((entry.row / rows) * 8), 1, 8), math.clamp(math.ceil((entry.col / cols) * 8), 1, 8)
					sampledColor = ((br + bc) % 2 == 1) and Color3.fromRGB(225, 200, 160) or Color3.fromRGB(130, 90, 55)
					if selectedSquare and selectedSquare.r == br and selectedSquare.c == bc then sampledColor = Color3.fromRGB(85, 195, 95) end
					local piece = chessBoard[br] and chessBoard[br][bc] or ""
					if piece ~= "" then
						local lx, ly = (((entry.col - 1) / cols) * 8) % 1, (((entry.row - 1) / rows) * 8) % 1
						if lx > 0.24 and lx < 0.76 and ly > 0.22 and ly < 0.78 then sampledColor = (string.sub(piece, 1, 1) == "W") and Color3.fromRGB(250, 250, 255) or Color3.fromRGB(20, 20, 26) end
					end
				elseif currentMode == "Minecraft" then
					local u, v = (((entry.col - 0.5) / cols) * 2 - 1) * (0.72 * aspect), (((entry.row - 0.5) / rows) * 2 - 1) * 0.72
					local blk, _, _, _, _, _, _, shade, fogAmt, tx, ty, tz = castVoxelRay(mcCam.x, mcCam.y, mcCam.z, fwdX + rightX * u, fwdY + v, fwdZ + rightZ * u)
					if blk and blockPalette[blk] then
						local tex = minecraftTexture(blk, tx or 0, ty or 0, tz or 0)
						local lit = Color3.new(math.min(1, tex.R * shade), math.min(1, tex.G * shade), math.min(1, tex.B * shade))
						sampledColor = lit:Lerp(FOG_COLOR, fogAmt or 0)
					else sampledColor = FOG_COLOR end
					if entry.col == midCol and entry.row == midRow then sampledColor = Color3.new(1, 1, 1) end
				elseif currentMode == "Notepad" then
					sampledColor = Color3.fromRGB(245, 247, 252)
					local sc = notepadFontScale; local cellH, cellW = math.max(1, math.floor(8 * sc)), math.max(1, math.floor(6 * sc))
					local lineIdx, fontRow = math.floor((rows - entry.row) / cellH), math.clamp(math.floor(((rows - entry.row) % cellH) / sc) + 1, 1, 7)
					local charSlot, charCol = math.floor((entry.col - 2) / cellW), math.clamp(math.floor(((entry.col - 2) % cellW) / sc) + 1, 1, 5)
					local charsPerLine = math.max(1, math.floor((cols - 2) / cellW))
					local strIdx = lineIdx * charsPerLine + charSlot + 1
					if charSlot >= 0 and charSlot < charsPerLine and strIdx <= #notepadText then
						local glyph = font5x7[string.sub(notepadText, strIdx, strIdx)] or font5x7[" "]
						if string.sub(glyph[fontRow], charCol, charCol) == "1" then sampledColor = Color3.fromRGB(20, 25, 40) end
					end
				elseif currentMode == "Fire" then
					local heat = math.clamp(1.12 - (entry.row / rows) + math.sin(entry.col * 0.45 + t * 11) * 0.14, 0, 1)
					sampledColor = Color3.fromHSV(heat * 0.12, 0.95, heat)
				elseif currentMode == "Kaleido" then
					local nx, ny = (entry.col / cols) * 2 - 1, (entry.row / rows) * 2 - 1
					sampledColor = Color3.fromHSV((math.sqrt(nx^2 + ny^2) * 0.6 + math.abs(((math.atan2(ny, nx) * 3 + t * 1.5) % 3.14) - 1.57) * 0.4 - t * 0.25) % 1, 0.9, 1)
				elseif currentMode == "RainbowWave" then
					sampledColor = Color3.fromHSV(((entry.col / cols) + (entry.row + math.sin(entry.col * 0.2 - t * 4) * 3.5) * 0.025 - t * 0.25) % 1, 0.85, 1)
				elseif currentMode == "OceanWave" then
					local wh = (rows * 0.5) + math.sin(entry.col * 0.18 - t * 3.5) * (rows * 0.22)
					sampledColor = (entry.row <= wh - 1.6) and Color3.fromRGB(15, 85, 175) or ((entry.row <= wh) and Color3.fromRGB(185, 240, 255) or Color3.fromRGB(12, 22, 45))
				elseif currentMode == "Plasma" then
					sampledColor = Color3.fromHSV(((math.sin(entry.col * 0.15 + t * 3) + math.sin(entry.row * 0.22 + t * 2.5) + 2) / 4) % 1, 0.9, 0.95)
				elseif currentMode == "Matrix" then
					local dropPos = rows - ((t * (11 + (entry.col % 6)) + (entry.col * 7.13) % rows) % (rows + 8))
					local dist = entry.row - dropPos
					sampledColor = (dist >= 0 and dist < 1.6) and Color3.fromRGB(190, 255, 190) or ((dist >= 1.6 and dist < 10) and Color3.fromRGB(0, math.floor(220 * (1 - dist / 10)), 50) or Color3.fromRGB(5, 15, 8))
				end
				local quantized = Color3.fromRGB(math.floor(sampledColor.R * 255), math.floor(sampledColor.G * 255), math.floor(sampledColor.B * 255))
				if quantized ~= entry.lastColor then
					entry.lastColor = quantized
					table.insert(colorBatch, { Part = entry.part, Color = quantized, UnionColoring = true })
				end
			end
		end
		if #colorBatch > 0 then
			task.spawn(function()
				for i = 1, #colorBatch, 250 do
					local subBatch = table.create(math.min(250, #colorBatch - i + 1))
					for j = i, math.min(i + 249, #colorBatch) do
						subBatch[#subBatch + 1] = colorBatch[j]
					end
					pcall(function() endpoint:InvokeServer("SyncColor", subBatch) end)
				end
				isUpdating = false
			end)
		else isUpdating = false end
	end)
end
function launchWithSize(c, r, s)
	local tool, endpoint = findBuildingToolAndEndpoint()
	if tool and endpoint then
		checkButton.Text, checkButton.BackgroundColor3 = "Building Screen...", Color3.fromRGB(45, 160, 75)
		task.spawn(function() createF3XScreen(tool, endpoint, c, r, s); checkButton.Text, checkButton.BackgroundColor3 = "Check Inventory", Color3.fromRGB(35, 35, 45) end)
	end
end
btnPresetSmall.MouseButton1Click:Connect(function() launchWithSize(32, 32, 0.35) end)
btnPresetClassic.MouseButton1Click:Connect(function() launchWithSize(40, 24, 0.35) end)
btnPresetLarge.MouseButton1Click:Connect(function() launchWithSize(64, 36, 0.22) end)
btnCustomBuild.MouseButton1Click:Connect(function() launchWithSize(math.clamp(math.floor(tonumber(boxCols.Text) or 40), 8, 90), math.clamp(math.floor(tonumber(boxRows.Text) or 24), 8, 90), math.clamp(tonumber(boxStud.Text) or 0.35, 0.05, 3.0)) end)
checkButton.MouseButton1Click:Connect(function()
local tool, endpoint = findBuildingToolAndEndpoint()
if tool and endpoint then setupModal.Visible = true
else checkButton.Text = tool and "Found, no SyncAPI!" or "No F3X/Fork3X Found"; checkButton.BackgroundColor3 = Color3.fromRGB(170, 50, 50); task.wait(2.5); checkButton.Text, checkButton.BackgroundColor3 = "Check Inventory", Color3.fromRGB(35, 35, 45) end
end)
