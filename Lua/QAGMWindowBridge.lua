local FloatingWindow = require("Module/CommonSubModule/SubModule_QAGM/QAGMFloatingWindow")
local WindowChrome = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMWindowChrome")
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local LookInput = require("Module/CommonSubModule/SubModule_GM/Controller/GMWindowLookInput")
local PointerSurface = require("Module/CommonSubModule/SubModule_GM/Controller/GMWindowPointerSurface")
local Bridge = {}
Bridge.__index = Bridge

local function Vector(x, y)
  return UE.FVector2D(x, y)
end

local function Now()
  return UE.USPFunctionLibrary:GetGameElapsedSeconds()
end

local DEFAULT_PIXEL_DENSITY, MIN_PIXEL_DENSITY, MAX_PIXEL_DENSITY = 0.6, 0.5, 0.8
local COMPACT_SCALE_FACTOR = 0.65

function Bridge.New(owner)
  local self = setmetatable({
    Owner = owner,
    Handles = {},
    Surfaces = {},
    Active = true,
    GeometrySnapshot = nil,
    GeometryPollAge = 0.1,
    GeometryPollInterval = 0.1,
    PresentationMode = nil,
    PresentationSummary = nil,
    AppliedSnapshot = nil,
    FullScreen = false,
    MinimalHeight = math.max(80, WindowChrome.MinimalHeight)
  }, Bridge)
  local ok, failure = xpcall(function()
    self.Root = owner.WidgetBP.CanvasPanel_Root
    self.Compact = owner.WidgetBP.QAGMCompactInstance
    self.Compact:SetClipping(UE.EWidgetClipping.ClipToBounds)
    self.Chrome = WindowChrome.Build(self.Compact)
    local bottomRight = self.Compact.ResizeHandle_BottomRight
    if bottomRight then
      bottomRight:SetVisibility(UE.ESlateVisibility.Collapsed)
      bottomRight:SetEnableLeftMouseInput(false)
      bottomRight:SetEnableTouchInput(false)
    end
    self.CompactPresentation = owner.WidgetBP.ScaleBox_CompactPresentation
    if self.CompactPresentation == nil then
      local parent = self.Compact:GetParent()
      if parent and type(parent.SetUserSpecifiedScale) == "function" then
        self.CompactPresentation = parent
      else
        local presentation = UE.NewObject(UE.UScaleBox, owner.WidgetBP)
        assert(nil ~= presentation, "QAGM compact layout scale host could not be created")
        self.Root:AddChild(presentation)
        local childSlot = presentation:AddChild(self.Compact)
        childSlot:SetPadding(UE.FMargin())
        childSlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
        childSlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
        self.CompactPresentation = presentation
      end
    end
    self.CompactPresentation:SetStretch(UE.EStretch.UserSpecified)
    self.CompactPresentation:SetStretchDirection(UE.EStretchDirection.Both)
    self.CompactPresentation:SetIgnoreInheritedScale(false)
    self.CompactPresentation:SetVisibility(UE.ESlateVisibility.Collapsed)
    local compactSlot = self.Compact.Slot
    compactSlot:SetPadding(UE.FMargin())
    compactSlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    compactSlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    self.Compact:SetRenderScale(Vector(1, 1))
    self.Maximized = owner.WidgetBP.QAGMPanelInstance
    self.Profile = owner:GetQAGMSystem("QAGMProfileSystem")
    self.Window = FloatingWindow.New({
      LocalCoordinates = true,
      Clock = Now,
      DragTolerance = 24,
      ScalePointerSensitivity = 500,
      AuthoredSize = {Width = 520, Height = 210},
      RequiredSize = {Width = 440, Height = 204},
      Profile = "qagm-compact",
      CompactScaleFactor = COMPACT_SCALE_FACTOR,
      MinimalWidthFactor = COMPACT_SCALE_FACTOR,
      MinimalHeight = self.MinimalHeight,
      PresentationScaleFactor = _SP.CPPUtil.IsMobilePlatform() and 1.5 or 0.7,
      ApplyGeometry = function(snapshot)
        self:Apply(snapshot)
      end,
      Persist = function(_, layout)
        if self.Profile == nil then
          return false
        end
        layout.pixelScale = self.PixelScale
        layout.presentationVersion = 3
        local result = self.Profile:SetFloatingLayout("qagm-compact", layout, true)
        if result and result.Accepted == false then
          owner:ShowResult(result, "layout")
        end
        return result and result.Accepted ~= false
      end
    })
    local maxSlot = self.Maximized.Slot
    local maxAnchors = maxSlot:GetAnchors()
    maxAnchors.Minimum, maxAnchors.Maximum = Vector(0, 0), Vector(0, 0)
    maxSlot:SetAnchors(maxAnchors)
    if "function" == type(maxSlot.SetOffsets) then
      maxSlot:SetOffsets(UE.FMargin())
    end
    maxSlot:SetAlignment(Vector(0, 0))
    maxSlot:SetPosition(Vector(0, 0))
    maxSlot:SetSize(Vector(0, 0))
    self.Maximized:SetRenderScale(Vector(1, 1))
    self:BindSurface(self.Compact.DragSurface_Title, "Drag")
    if self.Compact.ScaleHandle then
      self:BindSurface(self.Compact.ScaleHandle, "Scale")
    end
    for _, direction in ipairs({
      "Left",
      "Right",
      "Top",
      "Bottom",
      "TopLeft",
      "TopRight",
      "BottomLeft"
    }) do
      self:BindSurface(self.Compact["ResizeHandle_" .. direction], "Resize", direction)
    end
    local observer = owner.WidgetBP.DragSurface_Stage
    if observer.Slot and "function" == type(observer.Slot.SetZOrder) then
      observer.Slot:SetZOrder(-100)
    end
    self.LookInput = LookInput.Create(owner, self.Root, function(host)
      local mode = self.Window and self.Window.Mode
      return "Compact" == mode or "Minimal" == mode
    end)
    observer:SetEnableLeftMouseInput(false)
    observer:SetEnableRightMouseInput(false)
    observer:SetEnableTouchInput(false)
    observer:SetEnableGamePadInput(false)
    observer:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    self:StartGeometryPolling()
    self:RefreshGeometry()
  end, debug.traceback)
  if not ok then
    local cleaned, cleanupFailure = pcall(self.Destroy, self)
    if not cleaned and _SP.Logger and _SP.Logger.LogError then
      _SP.Logger.LogError("[QAGM] window bridge cleanup failed: %s", tostring(cleanupFailure))
    end
    error(failure, 0)
  end
  return self
end

function Bridge:Bind(delegate, register, callback)
  if PointerSurface.IsSignal(delegate) then
    self.Handles[#self.Handles + 1] = delegate:Add(function(...)
      if self:IsRootValid() then
        return callback(...)
      end
    end)
    return
  end
  local id = _SP.DelegateEntry[register](_SP.DelegateEntry, delegate, self, function(_, _, ...)
    if self:IsRootValid() then
      return callback(...)
    end
  end)
  assert(nil ~= id, "QAGM native window delegate unavailable")
  self.Handles[#self.Handles + 1] = id
end

function Bridge:StopGeometryPolling()
  local handle = self.GeometryTick
  if nil == handle then
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
    return false
  end
  local ok, result = pcall(function()
    local unregistered = ticker:UnRegisterLuaCoreTick(handle)
    return unregistered
  end)
  if ok and false ~= result then
    self.GeometryTick = nil
  end
  return ok and false ~= result
end

function Bridge:Deactivate()
  self.Active = false
  self.Pointer = nil
  return self:StopGeometryPolling()
end

function Bridge:IsRootValid()
  if not self.Active then
    return false
  end
  if Support.IsWidgetValid(self.Root) and self.Owner ~= nil and Support.IsWidgetValid(self.Owner.WidgetBP) then
    return true
  end
  self:Deactivate()
  return false
end

function Bridge:LocalPoint(x, y)
  local point = UE.USlateBlueprintLibrary.AbsoluteToLocal(self.Root:GetCachedGeometry(), Vector(x, y))
  return {
    X = point.X,
    Y = point.Y
  }
end

function Bridge:BindSurface(surface, kind, direction)
  assert(nil ~= surface, "QAGM gesture host missing: " .. kind)
  local authored = surface
  local parent, oldSlot = authored:GetParent(), authored.Slot
  assert(parent and parent:IsA(UE.UCanvasPanel) and oldSlot, "QAGM gesture surface requires a canvas slot")
  surface:SetEnableLeftMouseInput(false)
  surface:SetEnableTouchInput(false)
  surface:SetEnableTouchPinchScale(false)
  surface:SetEnableRightMouseInput(false)
  surface:SetEnableGamePadInput(false)
  surface:SetEnableMouseWheelInput(false)
  local input = PointerSurface.Create(self.Owner.WidgetBP, "QAGM" .. kind .. (direction or "Title"))
  self.Surfaces[#self.Surfaces + 1] = input
  surface = input.Widget
  local slot = parent:AddChild(surface)
  slot:SetAnchors(oldSlot:GetAnchors())
  slot:SetAlignment(oldSlot:GetAlignment())
  slot:SetOffsets(oldSlot:GetOffsets())
  slot:SetAutoSize(oldSlot:GetAutoSize())
  slot:SetZOrder(oldSlot:GetZOrder())
  authored:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.Chrome.GestureWidgets = self.Chrome.GestureWidgets or {}
  local name = "Drag" == kind and "DragSurface_Title" or "Scale" == kind and "ScaleHandle" or "ResizeHandle_" .. direction
  self.Chrome.GestureWidgets[name] = surface
  input:SetPinchZoomEnabled("Scale" == kind or "Drag" == kind)
  input:SetStartPredicate(function(x, y, reason)
    if not self:IsRootValid() then
      return false
    end
    local mode = self.Window.Mode
    if "Compact" ~= mode and ("Minimal" ~= mode or "Drag" ~= kind) or self.Owner.ProductionState:GetParameterSession() then
      return false
    end
    if 0 ~= reason and 2 ~= reason then
      return false
    end
    local point = self:LocalPoint(x, y)
    local bounds = self.HitBounds
    local region = self.Chrome.HitRegions and self.Chrome.HitRegions[surface]
    return nil ~= bounds and nil ~= region and point.X >= bounds.X + region.X * bounds.Scale and point.Y >= bounds.Y + region.Y * bounds.Scale and point.X < bounds.X + (region.X + region.Width) * bounds.Scale and point.Y < bounds.Y + (region.Y + region.Height) * bounds.Scale
  end)
  input.Kind = kind
  surface:SetVisibility(UE.ESlateVisibility.Visible)
  self:Bind(input.OnStartExecute, nil, function(x, y, reason)
    local mode = self.Window.Mode
    if "Compact" ~= mode and ("Minimal" ~= mode or "Drag" ~= kind) or self.Owner.ProductionState:GetParameterSession() then
      return
    end
    if 0 ~= reason and 2 ~= reason then
      return
    end
    local point = self:LocalPoint(x, y)
    self:Cancel(false, false)
    self.Pointer = {
      X = x,
      Y = y,
      Surface = surface,
      Kind = kind,
      Reason = reason
    }
    local accepted
    if "Resize" == kind then
      accepted = self.Window:BeginResize(direction, point, surface)
    else
      accepted = self.Window["Begin" .. kind](self.Window, point, surface)
    end
    if not accepted then
      self.Pointer = nil
    end
  end)
  self:Bind(input.OnDrag, nil, function(dx, dy, reason)
    local pointer = self.Pointer
    if nil == pointer or pointer.Surface ~= surface or pointer.Reason ~= reason then
      return
    end
    pointer.X, pointer.Y = pointer.X + dx, pointer.Y + dy
    self.Window["Update" .. kind](self.Window, self:LocalPoint(pointer.X, pointer.Y))
    if self.Window.State == "Idle" and self.Pointer == pointer then
      self:Cancel(false)
    end
  end)
  self:Bind(input.OnEndExecute, nil, function(_, _, reason)
    if self.Pointer and self.Pointer.Surface == surface and self.Pointer.Reason == reason then
      self:Cancel(true)
    end
  end)
  if "Scale" == kind or "Drag" == kind then
    self:Bind(input.OnMouseWheelEvent, nil, function(keyName, factor)
      if tostring(keyName) ~= "Gesture_Pinch" then
        return
      end
      if self.Window.Mode ~= "Compact" then
        return
      end
      if self.Pointer == nil or self.Pointer.Surface ~= surface or self.Owner.ProductionState:GetParameterSession() then
        return
      end
      factor = tonumber(factor)
      if nil == factor or factor <= 0 or factor >= math.huge then
        return
      end
      self.PinchScale = math.max(self.Window.MinScale, math.min(self.Window.MaxScale, (self.PinchScale or self.Window.Scale) * factor))
      self.Window:SetScale(self.PinchScale, false)
    end)
  end
end

function Bridge:StartGeometryPolling()
  local ticker = _SP.LuaCoreTicker
  assert(nil ~= ticker and type(ticker.RegisterLuaCoreTick) == "function", "QAGM geometry ticker unavailable")
  self.GeometryTick = ticker:RegisterLuaCoreTick(self, function(bridge, deltaTime)
    if not bridge:IsRootValid() then
      return
    end
    for _, input in ipairs(bridge.Surfaces or {}) do
      input:CheckCapture()
    end
    if bridge.LookInput then
      bridge.LookInput:CheckCapture()
    end
    bridge.GeometryPollAge = (bridge.GeometryPollAge or 0) + math.max(tonumber(deltaTime) or 0, 0)
    if bridge.GeometryPollAge < (bridge.GeometryPollInterval or 0.1) then
      return
    end
    bridge.GeometryPollAge = 0
    bridge:RefreshGeometryIfChanged()
  end)
  assert(nil ~= self.GeometryTick, "QAGM geometry ticker registration failed")
end

local function GeometryChanged(previous, size, origin, corner)
  if nil == previous then
    return true
  end
  return math.abs(previous.Width - size.X) > 0.01 or math.abs(previous.Height - size.Y) > 0.01 or math.abs(previous.OriginX - origin.X) > 0.01 or math.abs(previous.OriginY - origin.Y) > 0.01 or math.abs(previous.CornerX - corner.X) > 0.01 or math.abs(previous.CornerY - corner.Y) > 0.01
end

function Bridge:RefreshGeometryIfChanged()
  if not self:IsRootValid() then
    return false
  end
  local geometry = self.Root:GetCachedGeometry()
  local size = UE.USlateBlueprintLibrary.GetLocalSize(geometry)
  if size.X <= 0 or size.Y <= 0 then
    return false
  end
  local origin = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, Vector(0, 0))
  local corner = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, size)
  if not GeometryChanged(self.GeometrySnapshot, size, origin, corner) then
    return false
  end
  self.GeometrySnapshot = {
    Width = size.X,
    Height = size.Y,
    OriginX = origin.X,
    OriginY = origin.Y,
    CornerX = corner.X,
    CornerY = corner.Y
  }
  return self:RefreshGeometry()
end

function Bridge:RefreshGeometry()
  if not self:IsRootValid() then
    return false
  end
  local geometry = self.Root:GetCachedGeometry()
  local size = UE.USlateBlueprintLibrary.GetLocalSize(geometry)
  if size.X <= 0 or size.Y <= 0 then
    return false
  end
  local origin = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, Vector(0, 0))
  local corner = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, size)
  local pixelScale = math.abs(corner.X - origin.X) / size.X
  if pixelScale <= 0 or pixelScale ~= pixelScale then
    return false
  end
  self.ViewportSize = {
    Width = size.X,
    Height = size.Y
  }
  self:Cancel(false)
  local previousPixelScale = self.PixelScale
  self.PixelScale = pixelScale
  self.Window.MinScale = MIN_PIXEL_DENSITY / pixelScale
  self.Window.MaxScale = MAX_PIXEL_DENSITY / pixelScale
  self.Window.ScaleStep = 0.025 / pixelScale
  self:ApplyMaximizedGeometry(size.X, size.Y)
  if not self.Initialized then
    self.Window.Scale = DEFAULT_PIXEL_DENSITY / pixelScale
    self.Window:SetViewport(size.X, size.Y, 1)
    self.Window:RecomputeDefaults()
    self.Window:Center()
    local layout = self.Profile and self.Profile:GetFloatingLayout("qagm-compact")
    if nil ~= layout then
      if 3 == layout.presentationVersion and type(layout.pixelScale) == "number" and layout.pixelScale > 0 and layout.pixelScale < math.huge then
        local ratio = layout.pixelScale / pixelScale
        if "number" == type(layout.scale) then
          layout.scale = layout.scale * ratio
        end
        if type(layout.position) == "table" then
          layout.position.X = (tonumber(layout.position.X) or 0) * ratio
          layout.position.Y = (tonumber(layout.position.Y) or 0) * ratio
        end
        self.Window:LoadLayout(layout, "qagm-compact")
      else
        self.Window:Diagnostic("LegacyLayoutDensity", "compact layout reset to content-fit default dimensions")
      end
    end
    self.Initialized = true
  else
    if previousPixelScale and previousPixelScale ~= pixelScale then
      local ratio = previousPixelScale / pixelScale
      self.Window.Scale = self.Window.Scale * ratio
      self.Window.Position.X = self.Window.Position.X * ratio
      self.Window.Position.Y = self.Window.Position.Y * ratio
    end
    self.Window:SetViewport(size.X, size.Y, 1)
  end
  self.Owner:ScheduleCardLayout()
  return true
end

function Bridge:ApplyMaximizedGeometry(width, height)
  if not self.Active or self.Maximized == nil then
    return false
  end
  width, height = tonumber(width) or 0, tonumber(height) or 0
  if width <= 0 or height <= 0 then
    return false
  end
  local targetWidth = self.FullScreen and width or math.min(width, math.max(math.min(520, width), width * 0.7))
  local targetHeight = self.FullScreen and height or math.min(height, math.max(math.min(360, height), height * 0.7))
  local slot = self.Maximized.Slot
  if nil == slot then
    return false
  end
  local anchors = slot:GetAnchors()
  anchors.Minimum, anchors.Maximum = Vector(0, 0), Vector(0, 0)
  slot:SetAnchors(anchors)
  slot:SetAlignment(Vector(0, 0))
  slot:SetPosition(Vector((width - targetWidth) * 0.5, (height - targetHeight) * 0.5))
  slot:SetSize(Vector(targetWidth, targetHeight))
  return true
end

function Bridge:SetFullScreen(enabled)
  if not self:IsRootValid() or self.Window.Mode ~= "Maximized" then
    return false
  end
  self.FullScreen = true == enabled
  local viewport = self.ViewportSize
  if nil == viewport then
    return false
  end
  self:ApplyMaximizedGeometry(viewport.Width, viewport.Height)
  if self.Owner and type(self.Owner.ScheduleCardLayout) == "function" then
    self.Owner:ScheduleCardLayout()
  end
  return true
end

function Bridge:SetPresentationMode(mode)
  if not self:IsRootValid() then
    return false
  end
  mode = tostring(mode or "Maximized")
  local compact = "Compact" == mode or "Minimal" == mode
  if compact then
    self.FullScreen = false
  end
  local modeChanged = self.PresentationMode ~= mode
  if modeChanged then
    self:Cancel(false)
  end
  local summary = compact and self.Owner:GetMinimalSummary() or nil
  if self.CompactPresentation and modeChanged then
    self.CompactPresentation:SetVisibility(compact and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
  if self.Maximized and modeChanged then
    self.Maximized:SetVisibility(compact and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  end
  if compact then
    if modeChanged or self.PresentationSummary ~= summary then
      WindowChrome.SetMode(self.Chrome, "Minimal" == mode, summary)
    end
    if modeChanged then
      self:ApplyTo(self.Compact, self.Window:GetSnapshot())
    end
  end
  self.PresentationMode, self.PresentationSummary = mode, summary
  for _, input in ipairs(self.Surfaces or {}) do
    input:SetPinchZoomEnabled("Compact" == mode and (input.Kind == "Drag" or input.Kind == "Scale"))
    input:SetInputEnabled(compact and ("Minimal" ~= mode or input.Kind == "Drag"))
  end
  if self.LookInput then
    self.LookInput:SetEnabled(compact)
  end
  return true
end

function Bridge:Apply(snapshot)
  if not self:IsRootValid() then
    return
  end
  if snapshot.Mode == "Compact" or snapshot.Mode == "Minimal" then
    self:ApplyTo(self.Compact, snapshot)
  end
end

function Bridge:ApplyTo(widget, snapshot)
  if not self:IsRootValid() then
    return
  end
  local previous = self.AppliedSnapshot
  local size, position = snapshot.Size or {}, snapshot.Position or {}
  local scale = snapshot.PresentationScale
  if nil ~= previous and previous.Widget == widget and previous.Mode == snapshot.Mode and previous.X == position.X and previous.Y == position.Y and previous.Width == size.Width and previous.Height == size.Height and previous.Scale == scale then
    return
  end
  local presentation = self.CompactPresentation
  local slot = presentation.Slot
  local anchors = slot:GetAnchors()
  anchors.Minimum, anchors.Maximum = Vector(0, 0), Vector(0, 0)
  slot:SetAnchors(anchors)
  slot:SetAlignment(Vector(0, 0))
  local width = snapshot.Size.Width
  if snapshot.Mode == "Minimal" then
    width = width * (self.Window.MinimalWidthFactor or 1)
  end
  local x = snapshot.Position.X
  slot:SetPosition(Vector(x, snapshot.Position.Y))
  local height = snapshot.Size.Height
  if snapshot.Mode == "Minimal" then
    height = math.min(height, self.MinimalHeight)
  end
  slot:SetSize(Vector(width * scale, height * scale))
  if self.LookInput then
    self.LookInput:SetBounds(x, snapshot.Position.Y, width * scale, height * scale)
  end
  presentation:SetUserSpecifiedScale(scale)
  WindowChrome.LayoutHitTargets(self.Chrome, width, height, scale * (self.PixelScale or 1), snapshot.Mode == "Minimal")
  self.HitBounds = {
    X = x,
    Y = snapshot.Position.Y,
    Scale = scale
  }
  self.AppliedSnapshot = {
    Widget = widget,
    Mode = snapshot.Mode,
    X = position.X,
    Y = position.Y,
    Width = size.Width,
    Height = size.Height,
    Scale = scale
  }
  self.Owner:ScheduleCardLayout()
end

function Bridge:Cancel(persist, cancelNative)
  if false ~= cancelNative then
    for _, surface in ipairs(self.Surfaces or {}) do
      if surface and type(surface.CancelActiveInput) == "function" then
        pcall(surface.CancelActiveInput, surface)
      end
    end
    if self.LookInput then
      self.LookInput:CancelActiveInput()
    end
  end
  self.Pointer = nil
  self.PinchScale = nil
  self.Window:EndInteraction(persist)
end

function Bridge:Destroy()
  self:Deactivate()
  if self.Window then
    pcall(self.Cancel, self, false)
  end
  if self.LookInput then
    local lookInput = self.LookInput
    local ok, destroyed = pcall(lookInput.Destroy, lookInput)
    if ok and false ~= destroyed then
      self.LookInput = nil
    end
  end
  for i = #self.Handles, 1, -1 do
    local handle = self.Handles[i]
    local ok, result
    if type(handle) == "table" and type(handle.Disconnect) == "function" then
      ok, result = pcall(handle.Disconnect, handle)
    else
      ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, handle)
    end
    if ok and false ~= result then
      table.remove(self.Handles, i)
    end
  end
  self.Surfaces = self.Surfaces or {}
  for i = #self.Surfaces, 1, -1 do
    local ok, result = pcall(self.Surfaces[i].Destroy, self.Surfaces[i])
    if ok and false ~= result then
      table.remove(self.Surfaces, i)
    end
  end
  if self.LookInput ~= nil or #self.Handles > 0 or #self.Surfaces > 0 or nil ~= self.GeometryTick then
    self.Destroyed = false
    return false
  end
  self.Destroyed = true
  self.Root, self.Compact, self.Maximized, self.Surfaces = nil, nil, nil, {}
  self.CompactPresentation = nil
  self.Chrome = nil
  return true
end

return Bridge
