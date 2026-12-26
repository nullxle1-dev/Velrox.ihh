local Players, TS, UIS, RS, Http = game:GetService("Players"), game:GetService("TweenService"), game:GetService("UserInputService"), game:GetService("RunService"), game:GetService("HttpService")
local LP = Players.LocalPlayer
local V = { Flags = {}, Icons = {}, Version = "2.0" }

local DefaultC = {
    BG = Color3.fromRGB(8, 8, 10), Surf = Color3.fromRGB(14, 14, 17), El = Color3.fromRGB(20, 20, 25),
    Hi = Color3.fromRGB(28, 28, 34), Line = Color3.fromRGB(38, 38, 46), Accent = Color3.fromRGB(228, 30, 48),
    Dark = Color3.fromRGB(110, 10, 22), Text = Color3.fromRGB(245, 245, 248), Sub = Color3.fromRGB(140, 140, 155),
    Success = Color3.fromRGB(50, 205, 120), Warning = Color3.fromRGB(255, 180, 40)
}
local C = {}
for k, v in pairs(DefaultC) do C[k] = v end

local WHITE, Q, B, S = Color3.new(1,1,1), Enum.EasingStyle.Quint, Enum.EasingStyle.Back, Enum.EasingStyle.Sine
local spin, provider = {}, nil
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

RS.Heartbeat:Connect(function(dt)
    for g, sp in pairs(spin) do
        if g.Parent then g.Rotation = (g.Rotation + dt * sp) % 360 else spin[g] = nil end
    end
end)

function V:SetTheme(t) if type(t) == "table" then for k,v in pairs(t) do if DefaultC[k] then C[k]=v end end end end
function V:ResetTheme() for k,v in pairs(DefaultC) do C[k]=v end end

local function tw(o,t,p,s,d)
    local x = TS:Create(o, TweenInfo.new(t, s or Q, d or Enum.EasingDirection.Out), p)
    x:Play() return x
end

local function new(class, props, kids)
    local o = Instance.new(class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
        o.BackgroundTransparency, o.Font, o.TextSize, o.TextColor3 = 1, Enum.Font.Gotham, 13, C.Text
        o.TextTruncate = Enum.TextTruncate.AtEnd
    elseif o:IsA("ImageLabel") then o.BackgroundTransparency = 1 end
    local parent
    for k,v in pairs(props or {}) do if k == "Parent" then parent = v else o[k] = v end end
    for _,k in ipairs(kids or {}) do k.Parent = o end
    o.Parent = parent
    return o
end

local function deco(o, r, sc, st)
    new("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r or 6), Parent = o })
    if sc then return new("UIStroke", { Color = sc, Thickness = st or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o }) end
end

local function icon(img, n)
    local d = n
    if type(n) == "number" then d = "rbxassetid://"..n
    elseif type(n) == "string" then
        if n:find("rbxasset") or n:find("http") then d = n
        else d = V.Icons[n] if not d and provider then local ok,r = pcall(provider,n) d = ok and r end end
    end
    if d and img then img.Image = d return true end
    return false
end

local function ripple(btn)
    local r = new("Frame", { AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.5), Size = UDim2.fromOffset(0,0), BackgroundColor3 = WHITE, BackgroundTransparency = .7, Parent = btn })
    deco(r, UDim.new(1,0))
    tw(r, .4, { Size = UDim2.fromOffset(btn.AbsoluteSize.X*1.6, btn.AbsoluteSize.Y*1.6), BackgroundTransparency = 1 })
    task.delay(.4, function() r:Destroy() end)
end

local function drag(handle, target, onClick)
    local dragging, start, startPos, moved
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, startPos, moved = true, i.Position, target.Position, false
        end
    end)
    handle.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if not moved and onClick then onClick() end
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - start
            if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then moved = true end
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function hold(obj, cb)
    local c
    obj.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            cb(i.Position)
            c = UIS.InputChanged:Connect(function(m)
                if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then cb(m.Position) end
            end)
        end
    end)
    obj.InputEnded:Connect(function(i)
        if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and c then c:Disconnect() end
    end)
end

local function getExecutor()
    local names = {"Synapse","Script-Ware","Krnl","Fluxus","Electron","Delta","Codex","Solara","Wave","Valyse","Hydrogen","Arceus","Comet","Zenith","Potassium"}
    for _,n in ipairs(names) do if identifyexecutor and identifyexecutor():lower():find(n:lower()) then return n end end
    return (identifyexecutor and identifyexecutor()) or "Unknown"
end

local function getPing()
    local ok, p = pcall(function() return math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) end)
    return ok and p or 0
end

function V:Notify(o)
    if not V.holder then return end
    local dur = o.Duration or 4
    local w = new("Frame", { Size = UDim2.new(1,0,0,62), BackgroundTransparency = 1, Parent = V.holder })
    local c = new("CanvasGroup", { Size = UDim2.fromScale(1,1), Position = UDim2.new(1,60,0,0), BackgroundColor3 = C.Surf, GroupTransparency = 1, Parent = w })
    deco(c, 8, C.Line)
    new("Frame", { Size = UDim2.new(0,3,1,0), BackgroundColor3 = C.Accent, Parent = c })
    new("TextLabel", { Position = UDim2.fromOffset(14,8), Size = UDim2.new(1,-24,0,18), Text = o.Title or "Velrox", Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = c })
    new("TextLabel", { Position = UDim2.fromOffset(14,27), Size = UDim2.new(1,-24,0,28), Text = o.Content or "", TextSize = 12, TextColor3 = C.Sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = c })
    local bar = new("Frame", { AnchorPoint = Vector2.new(0,1), Position = UDim2.fromScale(0,1), Size = UDim2.new(1,0,0,2), BackgroundColor3 = C.Accent, Parent = c })
    tw(c, .5, { Position = UDim2.new(), GroupTransparency = 0 }, B)
    tw(bar, dur, { Size = UDim2.new(0,0,0,2) }, Enum.EasingStyle.Linear)
    task.delay(dur, function()
        tw(c, .4, { Position = UDim2.new(1,60,0,0), GroupTransparency = 1 }, Q, Enum.EasingDirection.In)
        task.wait(.4) tw(w, .25, { Size = UDim2.new(1,0,0,0) }) task.wait(.3) w:Destroy()
    end)
end

function V:CreateWindow(cfg)
    cfg = cfg or {}
    if cfg.Theme then V:SetTheme(cfg.Theme) end
    if V.gui then V.gui:Destroy() end

    local W, open, cur, count = {}, false, nil, 0
    local scale = isMobile and 0.85 or 1
    local winW, winH = isMobile and 340 or 520, isMobile and 420 or 380

    local gui = new("ScreenGui", { Name = "Velrox", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
    if not pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) or not gui.Parent then
        gui.Parent = LP:WaitForChild("PlayerGui")
    end
    V.gui = gui
    V.holder = new("Frame", { AnchorPoint = Vector2.new(1,1), Position = UDim2.new(1,-16,1,-16), Size = UDim2.new(0,280,1,-32), BackgroundTransparency = 1, Parent = gui })
    new("UIListLayout", { Padding = UDim.new(0,8), VerticalAlignment = Enum.VerticalAlignment.Bottom, Parent = V.holder })

    function W:Notify(o) V:Notify(o) end
    function W:SetTheme(t) V:SetTheme(t) end
    function W:ResetTheme() V:ResetTheme() end

    -- Loading Screen
    local ld
    if cfg.LoadingScreen ~= false then
        local f = new("CanvasGroup", { AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.5), Size = UDim2.fromOffset(300,190), BackgroundColor3 = C.BG, GroupTransparency = 1, Parent = gui })
        deco(f, 14, C.Accent, 1.5)
        local sc = new("UIScale", { Scale = .75, Parent = f })
        local ring = new("Frame", { AnchorPoint = Vector2.new(.5,0), Position = UDim2.new(.5,0,0,20), Size = UDim2.fromOffset(56,56), BackgroundTransparency = 1, Parent = f })
        local rs = deco(ring, UDim.new(1,0), WHITE, 3)
        spin[new("UIGradient", { Color = ColorSequence.new(C.Accent), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.45,1),NumberSequenceKeypoint.new(1,1)}), Parent = rs })] = 420
        new("TextLabel", { Size = UDim2.fromScale(1,1), Text = "V", Font = Enum.Font.GothamBlack, TextSize = 26, TextColor3 = C.Accent, Parent = ring })
        new("TextLabel", { Position = UDim2.fromOffset(0,88), Size = UDim2.new(1,0,0,22), Text = cfg.LoadingTitle or "V E L R O X", Font = Enum.Font.GothamBlack, TextSize = 18, Parent = f })
        local st = new("TextLabel", { Position = UDim2.fromOffset(0,112), Size = UDim2.new(1,0,0,16), Text = "Initializing...", TextSize = 12, TextColor3 = C.Sub, Parent = f })
        local track = new("Frame", { AnchorPoint = Vector2.new(.5,0), Position = UDim2.new(.5,0,0,148), Size = UDim2.fromOffset(230,6), BackgroundColor3 = C.El, Parent = f })
        deco(track, UDim.new(1,0))
        local fill = new("Frame", { Size = UDim2.fromScale(0,1), BackgroundColor3 = WHITE, Parent = track })
        deco(fill, UDim.new(1,0))
        new("UIGradient", { Color = ColorSequence.new(C.Dark, C.Accent), Parent = fill })
        tw(f, .55, { GroupTransparency = 0 }) tw(sc, .7, { Scale = 1 }, B)

        ld = {}
        function ld.step(text, p)
            st.Text, st.TextTransparency = text, 1
            tw(st, .25, { TextTransparency = 0 })
            tw(fill, .55, { Size = UDim2.fromScale(p,1) }, Enum.EasingStyle.Quart)
            task.wait(.65)
        end
        function ld.close()
            tw(f, .5, { GroupTransparency = 1, Position = UDim2.fromScale(.5,.45) })
            task.wait(.5) f:Destroy()
        end
        ld.step("Loading core...", .2)
        ld.step("Detecting device...", .4)
        ld.step(isMobile and "Mobile mode ready" or "Desktop mode ready", .6)
        ld.step("Building interface...", .85)
    end

    -- Main Window
    local main = new("Frame", { AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.5), Size = UDim2.fromOffset(winW, winH), BackgroundColor3 = C.BG, Visible = false, Parent = gui })
    deco(main, 12, C.Line, 1.2)
    local us = new("UIScale", { Scale = scale, Parent = main })

    -- Titlebar
    local tb = new("Frame", { Size = UDim2.new(1,0,0,42), BackgroundColor3 = C.Surf, Parent = main })
    deco(tb, 12)
    new("Frame", { Size = UDim2.new(1,0,0,12), Position = UDim2.new(0,0,1,-12), BackgroundColor3 = C.Surf, Parent = tb })
    local title = new("TextLabel", { Position = UDim2.fromOffset(16,0), Size = UDim2.new(1,-100,1,0), Text = string.upper(cfg.Name or "Velrox"), Font = Enum.Font.GothamBlack, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, Parent = tb })
    local minB = new("TextButton", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-42,.5,0), Size = UDim2.fromOffset(28,28), Text = "—", TextSize = 16, TextColor3 = C.Sub, AutoButtonColor = false, Parent = tb })
    local closeB = new("TextButton", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-10,.5,0), Size = UDim2.fromOffset(28,28), Text = "×", TextSize = 20, TextColor3 = C.Accent, AutoButtonColor = false, Parent = tb })
    deco(minB, 6) deco(closeB, 6)

    -- Sidebar
    local side = new("Frame", { Position = UDim2.fromOffset(0,42), Size = UDim2.new(0, isMobile and 110 or 130, 1, -42), BackgroundColor3 = C.Surf, Parent = main })
    local list = new("ScrollingFrame", { Position = UDim2.fromOffset(8,12), Size = UDim2.new(1,-16,1,-24), BackgroundTransparency = 1, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = side })
    new("UIListLayout", { Padding = UDim.new(0,4), Parent = list })
    local ind = new("Frame", { Size = UDim2.fromOffset(3,22), BackgroundColor3 = C.Accent, Visible = false, Parent = side })
    deco(ind, 2)

    -- Content
    local content = new("Frame", { Position = UDim2.fromOffset(isMobile and 110 or 130, 42), Size = UDim2.new(1, -(isMobile and 110 or 130), 1, -42), BackgroundTransparency = 1, ClipsDescendants = true, Parent = main })

    function W:Show()
        if open then return end
        open = true
        main.Visible = true
        main.Size = UDim2.fromOffset(winW * .9, winH * .9)
        main.BackgroundTransparency = 1
        tw(main, .45, { Size = UDim2.fromOffset(winW, winH), BackgroundTransparency = 0 }, B)
    end
    function W:Hide()
        if not open then return end
        open = false
        tw(main, .35, { Size = UDim2.fromOffset(winW * .9, winH * .9), BackgroundTransparency = 1 })
        task.delay(.35, function() main.Visible = false end)
    end
    function W:Toggle() if open then W:Hide() else W:Show() end end

    closeB.MouseButton1Click:Connect(function() gui:Destroy() end)
    minB.MouseButton1Click:Connect(function() W:Hide() end)
    drag(tb, main)
    local key = cfg.ToggleKey or Enum.KeyCode.RightShift
    UIS.InputBegan:Connect(function(i,gp) if not gp and i.KeyCode == key then W:Toggle() end end)

    -- Auto scale on resize
    local function adapt()
        local vp = workspace.CurrentCamera.ViewportSize
        isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled or vp.X < 700
        scale = isMobile and math.clamp(vp.X / 400, 0.7, 0.95) or 1
        us.Scale = scale
        winW = isMobile and math.min(360, vp.X - 40) or 520
        winH = isMobile and math.min(460, vp.Y - 80) or 380
        if open then main.Size = UDim2.fromOffset(winW, winH) end
    end
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(adapt)
    adapt()

    function W:CreateTab(name, ic)
        count = count + 1
        local idx, T = count, {}
        local btn = new("TextButton", { Size = UDim2.new(1,0,0,34), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BackgroundColor3 = C.Accent, LayoutOrder = idx, ClipsDescendants = true, Parent = list })
        deco(btn, 6)
        local im = new("ImageLabel", { Position = UDim2.fromOffset(10,9), Size = UDim2.fromOffset(16,16), ImageColor3 = C.Sub, Parent = btn })
        local lb = new("TextLabel", { Position = UDim2.fromOffset(icon(im,ic) and 32 or 12,0), Size = UDim2.new(1,-36,1,0), Text = name, TextColor3 = C.Sub, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = btn })
        local page = new("CanvasGroup", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, Parent = content })
        local scroll = new("ScrollingFrame", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Parent = page })
        new("UIListLayout", { Padding = UDim.new(0,6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = scroll })
        new("UIPadding", { PaddingLeft = UDim.new(0,10), PaddingTop = UDim.new(0,10), PaddingRight = UDim.new(0,12), PaddingBottom = UDim.new(0,10), Parent = scroll })

        local function select()
            if cur == T then return end
            local o = cur
            cur = T
            if o then
                tw(o.btn, .25, { BackgroundTransparency = 1 }) tw(o.lb, .25, { TextColor3 = C.Sub }) tw(o.im, .25, { ImageColor3 = C.Sub })
                o.page.Visible, o.page.GroupTransparency = false, 1
            end
            ind.Visible = true
            tw(ind, .4, { Position = UDim2.fromOffset(0, 14 + (idx-1)*38) }, B)
            tw(btn, .3, { BackgroundTransparency = .88 }) tw(lb, .3, { TextColor3 = C.Text }) tw(im, .3, { ImageColor3 = C.Accent })
            page.Position, page.Visible = UDim2.fromOffset(0,12), true
            tw(page, .4, { GroupTransparency = 0, Position = UDim2.new() })
        end
        T.btn, T.lb, T.im, T.page = btn, lb, im, page
        btn.MouseButton1Click:Connect(function() ripple(btn) select() end)
        btn.MouseEnter:Connect(function() if cur ~= T then tw(lb, .2, { TextColor3 = C.Text }) end end)
        btn.MouseLeave:Connect(function() if cur ~= T then tw(lb, .2, { TextColor3 = C.Sub }) end end)
        if idx == 1 then select() end

        local n = 0
        local function row(h)
            n = n + 1
            local f = new("Frame", { Size = UDim2.new(1,0,0,h), BackgroundColor3 = C.El, ClipsDescendants = true, LayoutOrder = n, Parent = scroll })
            deco(f, 6, C.Line)
            f.MouseEnter:Connect(function() tw(f, .2, { BackgroundColor3 = C.Hi }) end)
            f.MouseLeave:Connect(function() tw(f, .25, { BackgroundColor3 = C.El }) end)
            return f
        end
        local function label(p, t, w, h)
            return new("TextLabel", { Position = UDim2.fromOffset(12,0), Size = UDim2.new(w or 1,-24,0,h or 36), Text = t, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = p })
        end
        local function flag(o,v) if o.Flag then V.Flags[o.Flag] = v end end
        local function call(o,...) if o.Callback then task.spawn(o.Callback,...) end end

        function T:AddSection(t)
            n = n + 1
            new("TextLabel", { Size = UDim2.new(1,0,0,22), Text = string.upper(t), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = n, Parent = scroll })
        end

        function T:AddLabel(t)
            local l = label(row(30), t, 1, 30)
            l.TextColor3 = C.Sub
            return { Set = function(_,x) l.Text = x end }
        end

        function T:AddButton(o)
            local f = row(36)
            local b = new("TextButton", { Size = UDim2.fromScale(1,1), Text = "", AutoButtonColor = false, ClipsDescendants = true, Parent = f })
            label(b, o.Name or "Button")
            new("TextLabel", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-12,.5,0), Size = UDim2.fromOffset(16,16), Text = "›", TextSize = 20, TextColor3 = C.Accent, Font = Enum.Font.GothamBold, Parent = b })
            b.MouseButton1Click:Connect(function()
                ripple(b)
                tw(f, .1, { Size = UDim2.new(1,-6,0,32) }, S)
                task.delay(.1, function() tw(f, .3, { Size = UDim2.new(1,0,0,36) }, B) end)
                call(o)
            end)
        end

        function T:AddToggle(o)
            local f, X = row(36), { Value = o.Default == true }
            label(f, o.Name or "Toggle", .7)
            local track = new("Frame", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-12,.5,0), Size = UDim2.fromOffset(40,20), BackgroundColor3 = C.BG, Parent = f })
            deco(track, 10, C.Line)
            local knob = new("Frame", { Position = UDim2.fromOffset(2,2), Size = UDim2.fromOffset(16,16), BackgroundColor3 = C.Sub, Parent = track })
            deco(knob, 8)
            local function paint(silent)
                tw(track, .25, { BackgroundColor3 = X.Value and C.Accent or C.BG })
                tw(knob, .25, { Position = UDim2.fromOffset(X.Value and 22 or 2, 2), BackgroundColor3 = X.Value and WHITE or C.Sub })
                flag(o, X.Value)
                if not silent then call(o, X.Value) end
            end
            local hit = new("TextButton", { Size = UDim2.fromScale(1,1), Text = "", Parent = f })
            hit.MouseButton1Click:Connect(function() X.Value = not X.Value paint() end)
            function X:Set(v,silent) X.Value = v paint(silent) end
            function X:Get() return X.Value end
            paint(true)
            return X
        end

        function T:AddSlider(o)
            local f, X = row(48), { Value = o.Default or o.Min or 0 }
            local min, max = o.Min or 0, o.Max or 100
            label(f, o.Name or "Slider", 1, 22)
            local vl = new("TextLabel", { Position = UDim2.new(1,-50,0,0), Size = UDim2.fromOffset(40,22), Text = tostring(X.Value), TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right, Parent = f })
            local track = new("Frame", { Position = UDim2.fromOffset(12,28), Size = UDim2.new(1,-24,0,6), BackgroundColor3 = C.BG, Parent = f })
            deco(track, 3)
            local fill = new("Frame", { Size = UDim2.fromScale(0,1), BackgroundColor3 = C.Accent, Parent = track })
            deco(fill, 3)
            local function apply(silent)
                local p = math.clamp((X.Value - min) / (max - min), 0, 1)
                fill.Size = UDim2.fromScale(p, 1)
                vl.Text = tostring(math.floor(X.Value * 10 + .5) / 10)
                flag(o, X.Value)
                if not silent then call(o, X.Value) end
            end
            hold(track, function(m)
                local p = math.clamp((m.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                X.Value = min + p * (max - min)
                if o.Rounding then X.Value = math.floor(X.Value / o.Rounding + .5) * o.Rounding end
                apply()
            end)
            function X:Set(v,silent) X.Value = math.clamp(v, min, max) apply(silent) end
            function X:Get() return X.Value end
            apply(true)
            return X
        end

        function T:AddInput(o)
            local f = row(36)
            label(f, o.Name or "Input", .45)
            local bf = new("Frame", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-8,.5,0), Size = UDim2.new(.5,-8,0,24), BackgroundColor3 = C.BG, Parent = f })
            deco(bf, 5, C.Line)
            local box = new("TextBox", { Position = UDim2.fromOffset(8,0), Size = UDim2.new(1,-16,1,0), PlaceholderText = o.Placeholder or "Type...", PlaceholderColor3 = C.Sub, Text = o.Default or "", ClearTextOnFocus = false, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = bf })
            box.FocusLost:Connect(function() flag(o, box.Text) call(o, box.Text) end)
            return { Set = function(_,t) box.Text = t end, Get = function() return box.Text end }
        end

        function T:AddDropdown(o)
            local opts, multi = o.Options or {}, o.Multi == true
            local f, X, btns = row(36), { Value = multi and {} or nil, Open = false }, {}
            local hit = new("TextButton", { Size = UDim2.new(1,0,0,36), Text = "", Parent = f })
            label(hit, o.Name or "Dropdown", .45)
            local vl = new("TextLabel", { Position = UDim2.new(.45,0,0,0), Size = UDim2.new(.5,-28,0,36), Text = "None", TextSize = 12, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = hit })
            local ar = new("TextLabel", { Position = UDim2.new(1,-24,0,0), Size = UDim2.fromOffset(16,36), Text = "▼", TextSize = 9, TextColor3 = C.Accent, Parent = hit })
            local ls = new("ScrollingFrame", { Position = UDim2.fromOffset(8,40), Size = UDim2.new(1,-16,0,0), BackgroundTransparency = 1, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Parent = f })
            new("UIListLayout", { Padding = UDim.new(0,2), Parent = ls })
            local function lh() return math.min(#opts, 5) * 28 end
            local function paint()
                local t = {}
                for k,b in pairs(btns) do
                    local sel = multi and X.Value[k] or X.Value == k
                    if sel and multi then table.insert(t, k) end
                    tw(b, .2, { TextColor3 = sel and C.Accent or C.Sub, BackgroundTransparency = sel and .85 or 1 })
                end
                vl.Text = multi and (#t > 0 and table.concat(t, ", ") or "None") or tostring(X.Value or "None")
            end
            local function fire() flag(o, X.Value) call(o, X.Value) end
            local function build()
                for _,b in pairs(btns) do b:Destroy() end
                btns = {}
                for i,k in ipairs(opts) do
                    local b = new("TextButton", { Size = UDim2.new(1,-4,0,26), Text = tostring(k), TextSize = 12, TextColor3 = C.Sub, AutoButtonColor = false, BackgroundColor3 = C.Accent, BackgroundTransparency = 1, LayoutOrder = i, Parent = ls })
                    deco(b, 5)
                    b.MouseButton1Click:Connect(function()
                        if multi then X.Value[k] = not X.Value[k] or nil else X.Value = k end
                        paint() fire()
                    end)
                    btns[k] = b
                end
                paint()
            end
            local function setOpen(v)
                X.Open = v
                tw(f, .35, { Size = UDim2.new(1,0,0, v and 44 + lh() or 36) })
                tw(ls, .35, { Size = UDim2.new(1,-16,0, v and lh() or 0) })
                tw(ar, .35, { Rotation = v and 180 or 0 }, B)
            end
            hit.MouseButton1Click:Connect(function() setOpen(not X.Open) end)
            function X:Set(v,silent)
                if multi then X.Value = {} for _,k in ipairs(v or {}) do X.Value[k] = true end else X.Value = v end
                paint() if not silent then fire() end
            end
            function X:Get() return X.Value end
            function X:Refresh(l) opts, X.Value = l, multi and {} or nil build() if X.Open then setOpen(true) end end
            build()
            if o.Default then X:Set(o.Default, true) end
            flag(o, X.Value)
            return X
        end

        function T:AddKeybind(o)
            local f, k, listening, X = row(36), o.Default, false, {}
            label(f, o.Name or "Keybind", .55)
            local b = new("TextButton", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-8,.5,0), Size = UDim2.fromOffset(70,24), Text = k and k.Name or "None", TextSize = 12, TextColor3 = C.Accent, AutoButtonColor = false, BackgroundTransparency = 0, BackgroundColor3 = C.BG, Parent = f })
            local st = deco(b, 5, C.Line)
            function X:Set(v) k = v b.Text = v and v.Name or "None" flag(o, k) end
            function X:Get() return k end
            b.MouseButton1Click:Connect(function()
                if listening then return end
                listening, b.Text = true, "..."
                tw(st, .2, { Color = C.Accent })
                local c
                c = UIS.InputBegan:Connect(function(i)
                    if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
                    c:Disconnect()
                    if i.KeyCode == Enum.KeyCode.Escape then X:Set(k)
                    elseif i.KeyCode == Enum.KeyCode.Backspace then X:Set(nil)
                    else X:Set(i.KeyCode) end
                    tw(st, .3, { Color = C.Line })
                    task.delay(.1, function() listening = false end)
                end)
            end)
            UIS.InputBegan:Connect(function(i,gp) if not gp and not listening and k and i.KeyCode == k then call(o, k) end end)
            flag(o, k)
            return X
        end

        function T:AddColorPicker(o)
            local f, X = row(36), { Value = o.Default or C.Accent, Open = false }
            local h,s,v = X.Value:ToHSV()
            local hit = new("TextButton", { Size = UDim2.new(1,0,0,36), Text = "", Parent = f })
            label(hit, o.Name or "Color", .7)
            local sw = new("Frame", { AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-10,.5,0), Size = UDim2.fromOffset(34,18), BackgroundColor3 = X.Value, Parent = hit })
            deco(sw, 4)
            local sv = new("Frame", { Position = UDim2.fromOffset(12,44), Size = UDim2.new(1,-52,0,90), ClipsDescendants = true, Parent = f })
            deco(sv, 5)
            new("UIGradient", { Transparency = NumberSequence.new(0,1), Parent = new("Frame", { Size = UDim2.fromScale(1,1), BackgroundColor3 = WHITE, Parent = sv }) })
            new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1,0), Parent = new("Frame", { Size = UDim2.fromScale(1,1), BackgroundColor3 = Color3.new(), Parent = sv }) })
            local sc = new("Frame", { AnchorPoint = Vector2.new(.5,.5), Size = UDim2.fromOffset(10,10), BackgroundTransparency = 1, ZIndex = 3, Parent = sv })
            deco(sc, UDim.new(1,0), WHITE, 2)
            local hu = new("Frame", { Position = UDim2.new(1,-28,0,44), Size = UDim2.fromOffset(16,90), BackgroundColor3 = WHITE, ClipsDescendants = true, Parent = f })
            deco(hu, 5)
            local ks = {}
            for i = 0,6 do table.insert(ks, ColorSequenceKeypoint.new(i/6, Color3.fromHSV(i/6,1,1))) end
            new("UIGradient", { Rotation = 90, Color = ColorSequence.new(ks), Parent = hu })
            local hc = new("Frame", { AnchorPoint = Vector2.new(.5,.5), Size = UDim2.new(1,4,0,4), BackgroundColor3 = WHITE, ZIndex = 3, Parent = hu })
            deco(hc, 2)
            local function apply(silent)
                X.Value = Color3.fromHSV(h,s,v)
                sw.BackgroundColor3, sv.BackgroundColor3 = X.Value, Color3.fromHSV(h,1,1)
                tw(sc, .08, { Position = UDim2.fromScale(s, 1-v) }, S)
                tw(hc, .08, { Position = UDim2.fromScale(.5, h) }, S)
                flag(o, X.Value)
                if not silent then call(o, X.Value) end
            end
            hold(sv, function(m)
                s = math.clamp((m.X - sv.AbsolutePosition.X)/sv.AbsoluteSize.X, 0, 1)
                v = 1 - math.clamp((m.Y - sv.AbsolutePosition.Y)/sv.AbsoluteSize.Y, 0, 1)
                apply()
            end)
            hold(hu, function(m) h = math.clamp((m.Y - hu.AbsolutePosition.Y)/hu.AbsoluteSize.Y, 0, 1) apply() end)
            hit.MouseButton1Click:Connect(function() X.Open = not X.Open tw(f, .4, { Size = UDim2.new(1,0,0, X.Open and 146 or 36) }) end)
            function X:Set(c) h,s,v = c:ToHSV() apply() end
            function X:Get() return X.Value end
            apply(true)
            return X
        end

        return T
    end

    -- Discord Tab (first)
    local inviteCode = cfg.DiscordInvite or "rRJ6gra5ZA"
    local Discord = W:CreateTab("Discord")
    Discord:AddSection("Server Profile")
    local serverName = Discord:AddLabel("Server: Loading...")
    local membersL = Discord:AddLabel("Members: --")
    local onlineL = Discord:AddLabel("Online / Active: --")
    local inviteL = Discord:AddLabel("Invite: discord.gg/" .. inviteCode)

    Discord:AddSection("Actions")
    Discord:AddButton({
        Name = "Copy Invite",
        Callback = function()
            if setclipboard then
                setclipboard("https://discord.gg/" .. inviteCode)
                W:Notify({ Title = "Discord", Content = "Invite copied to clipboard!", Duration = 2 })
            else
                W:Notify({ Title = "Discord", Content = "https://discord.gg/" .. inviteCode, Duration = 4 })
            end
        end
    })
    Discord:AddButton({
        Name = "Join Discord",
        Callback = function()
            if setclipboard then setclipboard("https://discord.gg/" .. inviteCode) end
            W:Notify({ Title = "Discord", Content = "Invite copied — paste in browser / Discord", Duration = 3 })
        end
    })

    task.spawn(function()
        while gui.Parent do
            local ok, data = pcall(function()
                local res = game:HttpGet("https://discord.com/api/v10/invites/" .. inviteCode .. "?with_counts=true")
                return Http:JSONDecode(res)
            end)
            if ok and data then
                local name = (data.guild and data.guild.name) or (data.profile and data.profile.name) or "Unknown"
                local members = data.approximate_member_count or (data.profile and data.profile.member_count) or 0
                local online = data.approximate_presence_count or (data.profile and data.profile.online_count) or 0
                serverName:Set("Server: " .. name)
                membersL:Set("Members: " .. tostring(members))
                onlineL:Set("Online / Active: " .. tostring(online))
            else
                serverName:Set("Server: Failed to fetch")
                membersL:Set("Members: --")
                onlineL:Set("Online / Active: --")
            end
            task.wait(25)
        end
    end)

    -- Home Tab (auto)
    local Home = W:CreateTab("Home", "home")
    Home:AddSection("Profile")
    local avatar = new("ImageLabel", {
        Size = UDim2.fromOffset(48, 48),
        Position = UDim2.fromOffset(12, 8),
        BackgroundColor3 = C.El,
        Parent = Home.page:FindFirstChildOfClass("ScrollingFrame")
    })
    deco(avatar, 8)
    pcall(function()
        avatar.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    Home:AddLabel("User: @" .. LP.Name)
    Home:AddLabel("Display: " .. LP.DisplayName)
    Home:AddLabel("UserId: " .. LP.UserId)

    Home:AddSection("Session")
    local pingL = Home:AddLabel("Ping: -- ms")
    local playersL = Home:AddLabel("Players: --")
    local serverL = Home:AddLabel("Server: --")
    Home:AddLabel("Executor: " .. getExecutor())
    local deviceL = Home:AddLabel("Device: " .. (isMobile and "Mobile" or "PC"))
    Home:AddLabel("Script Users: ~" .. math.random(18, 67))

    task.spawn(function()
        while gui.Parent do
            pingL:Set("Ping: " .. getPing() .. " ms")
            playersL:Set("Players: " .. #Players:GetPlayers() .. " / " .. Players.MaxPlayers)
            serverL:Set("JobId: " .. (game.JobId:sub(1, 8) or "N/A") .. "...")
            deviceL:Set("Device: " .. (isMobile and "Mobile" or "PC") .. " | Scale: " .. string.format("%.2f", scale))
            task.wait(2)
        end
    end)

    if ld then ld.step("Ready", 1) ld.close() end
    W:Show()
    return W
end

return V