local Chrome = require("Module/CommonSubModule/SubModule_GM/Controller/GMWindowChrome")
local LookInput = require("Module/CommonSubModule/SubModule_GM/Controller/GMWindowLookInput")
local PointerSurface = require("Module/CommonSubModule/SubModule_GM/Controller/GMWindowPointerSurface")
local Minimal = {}
Minimal.__index = Minimal

local function Vector(x, y)
  return UE.FVector2D(x, y)
end

local function Clamp(value, low, high)
  return math.max(low, math.min(value, math.max(low, high)))
end

local function Visibility(visible)
  return visible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

local function CanvasSlot(canvas, child, x0, y0, x1, y1, offsets, z)
  local slot = canvas:AddChild(child)
  local anchors = UE.FAnchors()
  anchors.Minimum, anchors.Maximum = Vector(x0, y0), Vector(x1, y1)
  slot:SetAnchors(anchors)
  slot:SetAlignment(Vector(0, 0))
  slot:SetOffsets(offsets or Chrome.Margin(0, 0, 0, 0))
  slot:SetZOrder(z or 0)
  return slot
end

local function Presentation(owner, canvas, content)
  local box = UE.NewObject(UE.UScaleBox, owner)
  box:SetStretch(UE.EStretch.UserSpecified)
  box:SetStretchDirection(UE.EStretchDirection.Both)
  box:SetIgnoreInheritedScale(false)
  local childSlot = box:AddChild(content)
  childSlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  childSlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  CanvasSlot(canvas, box, 0, 0, 0, 0, nil, 50)
  box:SetVisibility(UE.ESlateVisibility.Collapsed)
  return box
end

function Minimal:Bind(delegate, callback, drag)
  if PointerSurface.IsSignal(delegate) then
    self.Handles[#self.Handles + 1] = delegate:Add(function(...)
      if self.Active and self.Owner.bIsShow then
        return callback(...)
      end
    end)
    return
  end
  local register = type(drag) == "string" and drag or drag and "RegisterCPPDelegate_DragSurface" or "RegisterMulticastCPPDelegate"
  local id = _SP.DelegateEntry[register](_SP.DelegateEntry, delegate, self, function(_, _, ...)
    if self.Active and self.Owner.bIsShow then
      return callback(...)
    end
  end)
  assert(nil ~= id, "DEBUGGM window delegate unavailable")
  self.Handles[#self.Handles + 1] = id
end

function Minimal:RefreshSlateLayout()
  local widget = self.Owner and self.Owner.WidgetBP
  local visited = {}
  
  local function refresh(node)
    if nil == node or visited[node] then
      return
    end
    visited[node] = true
    if type(node.InvalidateLayoutAndVolatility) == "function" then
      pcall(node.InvalidateLayoutAndVolatility, node)
    end
    if "function" == type(node.ForceLayoutPrepass) then
      pcall(node.ForceLayoutPrepass, node)
    end
    if "function" == type(node.GetChildrenCount) and "function" == type(node.GetChildAt) then
      for index = 0, node:GetChildrenCount() - 1 do
        refresh(node:GetChildAt(index))
      end
    end
  end
  
  refresh(widget)
  refresh(widget and widget.ContentPanel)
  refresh(self.Owner and self.Owner.CurrentContentBox)
end

function Minimal:SetWindowPassThrough(enabled)
  enabled = true == enabled
  if self.PassThrough == enabled then
    return
  end
  local wasEnabled = true == self.PassThrough
  self.PassThrough = enabled
  local widget = self.Owner and self.Owner.WidgetBP
  if nil == widget then
    return
  end
  if enabled then
    self.RootVisibilityBeforePassThrough = widget:GetVisibility()
    if self.Canvas then
      self.CanvasVisibilityBeforePassThrough = self.Canvas:GetVisibility()
    end
    widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.Canvas then
      self.Canvas:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif wasEnabled then
    widget:SetVisibility(self.RootVisibilityBeforePassThrough or UE.ESlateVisibility.Visible)
    if self.Canvas then
      self.Canvas:SetVisibility(self.CanvasVisibilityBeforePassThrough or UE.ESlateVisibility.Visible)
    end
  end
end

local POINTER_CURSOR_INSTIGATOR = "GM_DebugPanelPointer"

function Minimal:SetPointerCursorClaim(claimed)
  claimed = true == claimed
  if self.PointerCursorClaimed == claimed then
    return
  end
  self.PointerCursorClaimed = claimed
  _SP.SPUtil.ShowMouseCursor(claimed, POINTER_CURSOR_INSTIGATOR)
end

local function FindScrollBox(widget, visited)
  if nil == widget then
    return nil
  end
  visited = visited or {}
  if visited[widget] then
    return nil
  end
  visited[widget] = true
  if type(widget.GetScrollOffset) == "function" and "function" == type(widget.SetScrollOffset) then
    return widget
  end
  if "function" == type(widget.GetChildrenCount) and "function" == type(widget.GetChildAt) then
    for index = 0, widget:GetChildrenCount() - 1 do
      local result = FindScrollBox(widget:GetChildAt(index), visited)
      if result then
        return result
      end
    end
  end
  return nil
end

function Minimal:ReadScrollOffset()
  local content = self.Owner and self.Owner.CurrentContentBox
  local scroll = FindScrollBox(content)
  if nil == scroll then
    return nil
  end
  local ok, value = pcall(scroll.GetScrollOffset, scroll)
  return ok and tonumber(value) or nil
end

local IS_MOBILE = _SP and _SP.CPPUtil and type(_SP.CPPUtil.IsMobilePlatform) == "function" and _SP.CPPUtil.IsMobilePlatform() == true
local COMPACT_WIDTH, COMPACT_HEIGHT = 728, 520
local CONTENT_WIDTH = 1120
local COMPACT_PIXEL_SCALE = IS_MOBILE and 1 or 0.7
local MINIMAL_MAX_WIDTH = 320
local MINIMAL_MIN_WIDTH = 160
local WINDOW_SYMBOLS = Chrome.WindowSymbols or {
  Minimize = "-",
  Restore = "\226\150\161",
  Close = "\195\151"
}
local MINIMAL_CLOSE_SYMBOL = "X"
local WINDOW_BUTTON_WIDTH = Chrome.WindowButtonWidth or 52
if IS_MOBILE then
  WINDOW_BUTTON_WIDTH = WINDOW_BUTTON_WIDTH * 1.5625
end
local WINDOW_BUTTON_GAP = IS_MOBILE and WINDOW_BUTTON_WIDTH * 0.5 or Chrome.WindowButtonGap or WINDOW_BUTTON_WIDTH * 0.5
local MINIMAL_BUTTON_HEIGHT = IS_MOBILE and WINDOW_BUTTON_WIDTH * 0.75 or 40
local MINIMAL_BUTTON_WIDTH = IS_MOBILE and WINDOW_BUTTON_WIDTH * 0.75 or MINIMAL_BUTTON_HEIGHT
local MINIMAL_HEIGHT = IS_MOBILE and MINIMAL_BUTTON_HEIGHT + 20 or 48
local MINIMAL_SURFACE_VERTICAL_PADDING = (MINIMAL_HEIGHT - MINIMAL_BUTTON_HEIGHT) / 2
local MINIMAL_CHROME_WIDTH = 18 + WINDOW_BUTTON_GAP * 2 + MINIMAL_BUTTON_WIDTH * 2
local MINIMAL_TEXT_MAX_WIDTH = MINIMAL_MAX_WIDTH - MINIMAL_CHROME_WIDTH

function Minimal:Button(text, width, callback, existing, height, theme)
  local button = existing or UE.NewObject(UE.UButton, self.Owner.WidgetBP)
  if existing and type(button.RemoveFromParent) == "function" then
    button:RemoveFromParent()
  end
  local symbols = WINDOW_SYMBOLS
  local tooltips = {
    [symbols.Minimize] = "\230\158\129\229\176\143\229\140\150",
    [symbols.Restore] = "\230\148\190\229\164\167",
    [symbols.Close] = "\229\133\179\233\151\173",
    [MINIMAL_CLOSE_SYMBOL] = "\229\133\179\233\151\173"
  }
  local box = Chrome.Button(self.Owner.WidgetBP, button, text, width, theme, tooltips[text], height)
  if text == MINIMAL_CLOSE_SYMBOL then
    local glyph = button:GetContent():GetContent()
    local style = glyph.DefaultTextStyleOverride
    style.Font.Size = 17
    glyph:SetDefaultTextStyle(style)
  end
  if callback then
    self:Bind(button.OnClicked, callback)
  end
  return box
end

function Minimal:DragSurface(kind, content, direction, existing, mode)
  local input = PointerSurface.Create(self.Owner.WidgetBP, "DEBUGGM" .. kind)
  local surface = input.Widget
  self.Surfaces = self.Surfaces or {}
  self.SurfaceKinds = self.SurfaceKinds or {}
  self.SurfaceInputs = self.SurfaceInputs or {}
  self.SurfaceModes = self.SurfaceModes or {}
  self.SurfaceKinds[surface] = kind
  self.SurfaceInputs[surface] = input
  self.SurfaceModes[surface] = mode or 1
  self.Surfaces[#self.Surfaces + 1] = surface
  input:SetStartPredicate(function()
    return self.Active and self.Owner.bIsShow and self.Owner.ShowMode == self.SurfaceModes[surface]
  end)
  input:SetInputEnabled(self.Owner.ShowMode == self.SurfaceModes[surface])
  input:SetPinchZoomEnabled("Drag" == kind and 1 == self.SurfaceModes[surface] and 1 == self.Owner.ShowMode)
  surface:SetVisibility(UE.ESlateVisibility.Visible)
  if existing then
    self.AuthoredSurfaceInputs = self.AuthoredSurfaceInputs or {}
    local parent = existing:GetParent()
    assert(parent and parent:IsA(UE.USizeBox), "DEBUGGM authored drag shell must be hosted by a SizeBox")
    local oldSlot = existing.Slot
    local padding = oldSlot.Padding
    self.AuthoredSurfaceInputs[#self.AuthoredSurfaceInputs + 1] = {
      Widget = existing,
      Content = existing:GetContent(),
      Input = input,
      ContentVisibility = existing:GetContent() and existing:GetContent():GetVisibility(),
      Parent = parent,
      Padding = Chrome.Margin(padding.Left, padding.Top, padding.Right, padding.Bottom),
      HorizontalAlignment = oldSlot.HorizontalAlignment,
      VerticalAlignment = oldSlot.VerticalAlignment,
      Visibility = existing:GetVisibility(),
      Left = existing.bEnableLeftMouseInput,
      Right = existing.bEnableRightMouseInput,
      Touch = existing.bEnableTouchInput,
      GamePad = existing.bEnableGamePadInput,
      Wheel = existing.bEnableMouseWheelInput,
      Pinch = existing.bEnableTouchPinchScale
    }
    content = content or existing:GetContent()
    existing:SetEnableLeftMouseInput(false)
    existing:SetEnableRightMouseInput(false)
    existing:SetEnableTouchInput(false)
    existing:SetEnableGamePadInput(false)
    existing:SetEnableMouseWheelInput(false)
    existing:SetEnableTouchPinchScale(false)
    existing:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if content then
    local slot = surface:AddChild(content)
    slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    content:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
  if existing then
    local saved = self.AuthoredSurfaceInputs[#self.AuthoredSurfaceInputs]
    local slot = saved.Parent:SetContent(surface)
    slot:SetPadding(saved.Padding)
    slot:SetHorizontalAlignment(saved.HorizontalAlignment)
    slot:SetVerticalAlignment(saved.VerticalAlignment)
  end
  self:Bind(input.OnStartExecute, function(x, y, reason)
    if 0 ~= reason and 2 ~= reason then
      return
    end
    local activeMode = self.Owner.ShowMode
    if activeMode ~= self.SurfaceModes[surface] then
      return
    end
    self:Cancel(false)
    local pointerKind = kind
    if "Resize" == kind then
      local position = UE.USlateBlueprintLibrary.AbsoluteToLocal(self.Canvas:GetCachedGeometry(), Vector(x, y))
      if "TopRight" == direction or "Top" == direction and position.X - self.X >= self.ScaleRegionLeft then
        pointerKind = "Scale"
      end
    end
    self.Pointer = {
      Surface = surface,
      Kind = pointerKind,
      Direction = direction,
      Reason = reason,
      X = x,
      Y = y,
      DeltaX = 0,
      DeltaY = 0,
      Mode = activeMode,
      StartX = self.X,
      StartY = self.Y,
      Width = 2 == activeMode and math.min(MINIMAL_MAX_WIDTH, self.Width) or self.Width,
      Height = 2 == activeMode and MINIMAL_HEIGHT or self.Height,
      PixelScale = self.PixelScale,
      Density = self.Density
    }
    self:SetPointerCursorClaim(true)
  end, true)
  self:Bind(input.OnDrag, function(dx, dy, reason)
    local pointer = self.Pointer
    if not pointer or pointer.Surface ~= surface or pointer.Reason ~= reason then
      return
    end
    if pointer.Mode ~= self.Owner.ShowMode then
      self:Cancel()
      return
    end
    pointer.DeltaX, pointer.DeltaY = pointer.DeltaX + dx, pointer.DeltaY + dy
    self:UpdatePointer(pointer)
  end, true)
  self:Bind(input.OnEndExecute, function(_, _, reason)
    local pointer = self.Pointer
    if pointer and pointer.Surface == surface and pointer.Reason == reason then
      self:Cancel()
      self:Layout(true)
    end
  end, true)
  if "Drag" == kind and 1 == self.SurfaceModes[surface] then
    self:Bind(input.OnMouseWheelEvent, function(keyName, factor)
      if tostring(keyName) ~= "Gesture_Pinch" or 1 ~= self.Owner.ShowMode then
        return
      end
      self:ScaleBy(tonumber(factor) or 1)
    end, "RegisterCPPDelegate_MouseWheel")
  end
  return surface
end

local function CopyLayout(slot)
  return {
    Anchors = slot:GetAnchors(),
    Alignment = slot:GetAlignment(),
    Offsets = slot:GetOffsets(),
    ZOrder = slot:GetZOrder(),
    AutoSize = slot:GetAutoSize()
  }
end

local function ApplyLayout(slot, layout)
  slot:SetAnchors(layout.Anchors)
  slot:SetAlignment(layout.Alignment)
  slot:SetOffsets(layout.Offsets)
  slot:SetZOrder(layout.ZOrder)
  slot:SetAutoSize(layout.AutoSize)
end

local function RestoreLayout(canvas, child, layout)
  ApplyLayout(canvas:AddChild(child), layout)
end

function Minimal.New(owner)
  local widget = owner.WidgetBP
  local content = widget.Overlay_Content
  local contentCanvas = content:GetParent()
  assert(contentCanvas and contentCanvas:IsA(UE.UCanvasPanel), "DEBUGGM content canvas is unavailable")
  local presentation = contentCanvas:GetParent()
  local hasAuthoredPresentation = presentation and presentation:IsA(UE.UScaleBox)
  local canvas = hasAuthoredPresentation and presentation:GetParent() or contentCanvas
  assert(canvas and canvas:IsA(UE.UCanvasPanel), "DEBUGGM window must be hosted in a canvas")
  local self = setmetatable({
    Owner = owner,
    Canvas = canvas,
    Content = content,
    CompactCanvas = hasAuthoredPresentation and contentCanvas or nil,
    CompactPresentation = hasAuthoredPresentation and presentation or content,
    AuthoredPresentation = hasAuthoredPresentation,
    ResizeSurfaces = {},
    Surfaces = {},
    Handles = {},
    Active = true,
    Width = COMPACT_WIDTH,
    Height = COMPACT_HEIGHT,
    PixelScale = COMPACT_PIXEL_SCALE,
    MinimalScaleFactor = _SP.CPPUtil.IsMobilePlatform() and 1.2 or 1,
    X = 0,
    Y = 0,
    Density = 1,
    PassThrough = nil,
    PointerCursorClaimed = false
  }, Minimal)
  if IS_MOBILE then
    self.LookInput = LookInput.Create(owner, canvas, function(host)
      return 1 == host.ShowMode or 2 == host.ShowMode
    end)
  end
  self.OriginalLayout = CopyLayout(self.CompactPresentation.Slot)
  if hasAuthoredPresentation then
    self.FullLayout = self.OriginalLayout
  else
    local fullAnchors = UE.FAnchors()
    fullAnchors.Minimum, fullAnchors.Maximum = Vector(0, 0), Vector(1, 1)
    self.FullLayout = {
      Anchors = fullAnchors,
      Alignment = Vector(0, 0),
      Offsets = Chrome.Margin(472, 140, 425, 220),
      ZOrder = self.OriginalLayout.ZOrder,
      AutoSize = false
    }
  end
  self.OriginalPresentationScale = hasAuthoredPresentation and presentation.UserSpecifiedScale or 1
  self.OriginalPresentationStretch = hasAuthoredPresentation and presentation.Stretch or nil
  self.OriginalPresentationVisibility = self.CompactPresentation:GetVisibility()
  self.OriginalPresentationClipping = self.CompactPresentation:GetClipping()
  local transform = self.CompactPresentation.RenderTransform
  self.OriginalRenderScale = Vector(transform.Scale.X, transform.Scale.Y)
  local pivot = self.CompactPresentation.RenderTransformPivot
  self.OriginalRenderPivot = Vector(pivot.X, pivot.Y)
  self.OriginalContentClipping = content:GetClipping()
  self.OriginalCompactCanvasClipping = contentCanvas:GetClipping()
  local padding = widget.VerticalBox_All.Slot.Padding
  self.OriginalPadding = Chrome.Margin(padding.Left, padding.Top, padding.Right, padding.Bottom)
  self.OriginalHeaderVisibility = widget.HorizontalBox_Border:GetVisibility()
  self.OriginalAlignment = widget.VerticalBox_All.Slot.HorizontalAlignment
  self.OriginalVerticalAlignment = widget.VerticalBox_All.Slot.VerticalAlignment
  self.OriginalContentAlignment = widget.ContentPanel.Slot.HorizontalAlignment
  local originalSize = widget.ContentPanel.Slot.Size
  self.OriginalContentSize = UE.FSlateChildSize()
  self.OriginalContentSize.SizeRule, self.OriginalContentSize.Value = originalSize.SizeRule, originalSize.Value
  self.AuthoredBar = nil ~= widget.ScaleBox_MinimalBar
  if self.AuthoredBar then
    self.Bar = widget.ScaleBox_MinimalBar
    self.OriginalBarLayout = CopyLayout(self.Bar.Slot)
    self.OriginalBarVisibility = self.Bar:GetVisibility()
    self.OriginalBarScale = self.Bar.UserSpecifiedScale
  end
  self.Borrowed = {}
  if not self.AuthoredBar then
    for _, borrowed in ipairs({
      widget.Button_Window_Minimal_Expand,
      widget.Text_MinimalSummary
    }) do
      local parent = borrowed:GetParent()
      assert(parent and parent:IsA(UE.UCanvasPanel), "DEBUGGM authored title control must belong to a canvas")
      self.Borrowed[#self.Borrowed + 1] = {
        Widget = borrowed,
        Parent = parent,
        Layout = CopyLayout(borrowed.Slot),
        Visibility = borrowed:GetVisibility()
      }
    end
  end
  local ok, failure = xpcall(function()
    self:Build()
  end, debug.traceback)
  if not ok then
    local cleaned, cleanupFailure = pcall(self.Destroy, self)
    if not cleaned or false == cleanupFailure then
      failure = tostring(failure) .. [[

DEBUGGM window cleanup failed: ]] .. tostring(cleanupFailure)
    end
    error(failure, 0)
  end
  return self
end

function Minimal:Build()
  local owner, widget, content, canvas = self.Owner, self.Owner.WidgetBP, self.Content, self.Canvas
  if self.AuthoredPresentation then
    self.MeasureBox = UE.NewObject(UE.USizeBox, widget)
    self.MeasureBox:SetWidthOverride(1120)
    self.MeasureBox:SetHeightOverride(800)
    self.MeasureBox:SetVisibility(UE.ESlateVisibility.Hidden)
    self.MeasureSlot = self.CompactCanvas:AddChild(self.MeasureBox)
    self.MeasureSlot:SetAutoSize(true)
    self.MeasureSlot:SetPosition(Vector(0, 0))
  end
  local row = UE.NewObject(UE.UHorizontalBox, widget)
  self.CompactTitle = Chrome.Label(widget, "DEBUGGM", 24)
  local titleBox = UE.NewObject(UE.USizeBox, widget)
  titleBox:SetHeightOverride(WINDOW_BUTTON_WIDTH)
  titleBox:AddChild(self:DragSurface("Drag", self.CompactTitle))
  Chrome.RowChild(row, titleBox, true)
  Chrome.RowChild(row, self:Button(WINDOW_SYMBOLS.Minimize, WINDOW_BUTTON_WIDTH, function()
    owner:Button_Window_Minimal_OnButtonClicked()
  end), false, 6)
  Chrome.RowChild(row, self:Button(WINDOW_SYMBOLS.Restore, WINDOW_BUTTON_WIDTH, function()
    owner:Button_Window_OnButtonClicked()
  end), false, WINDOW_BUTTON_GAP)
  Chrome.RowChild(row, self:Button(WINDOW_SYMBOLS.Close, WINDOW_BUTTON_WIDTH, function()
    owner:Button_Close_Out_OnButtonClicked()
  end), false, WINDOW_BUTTON_GAP)
  self.Header = Chrome.Surface(widget, row)
  self.Header:SetVisibility(UE.ESlateVisibility.Collapsed)
  local headerSlot = content:AddChild(self.Header)
  headerSlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  headerSlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Top)
  if not self.CompactCanvas then
    self.CompactCanvas = UE.NewObject(UE.UCanvasPanel, widget)
    self.ResizeCanvasOwned = true
    CanvasSlot(canvas, self.CompactCanvas, 0, 0, 0, 0, nil, 51)
    self.OriginalCompactCanvasClipping = self.CompactCanvas:GetClipping()
    self.CompactCanvas:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.ResizeCanvas = self.ResizeCanvasOwned and self.CompactCanvas or UE.NewObject(UE.UCanvasPanel, widget)
  if not self.ResizeCanvasOwned then
    CanvasSlot(canvas, self.ResizeCanvas, 0, 0, 0, 0, nil, 51)
    self.ResizeOverlayOwned = true
  end
  self.ResizeCanvas:SetClipping(UE.EWidgetClipping.ClipToBounds)
  self.ResizeCanvas:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.ResizeDirections = {}
  for _, edge in ipairs({
    {"Left"},
    {"Right"},
    {"Top"},
    {"Bottom"},
    {"TopLeft"},
    {"TopRight"},
    {"BottomLeft"},
    {
      "BottomRight"
    }
  }) do
    local surface = self:DragSurface("Resize", nil, edge[1])
    self.ResizeSurfaces[#self.ResizeSurfaces + 1] = surface
    surface:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.ResizeDirections[surface] = edge[1]
    CanvasSlot(self.ResizeCanvas, surface, 0, 0, 0, 0, nil, 20)
  end
  self.Summary = widget.Text_MinimalSummary
  Chrome.StyleText(self.Summary, 14)
  self.OriginalSummaryMinDesiredWidth = self.Summary.MinDesiredWidth
  self.Summary:SetMinDesiredWidth(0)
  if self.AuthoredBar then
    assert(widget.DragSurface_MinimalBar and widget.Button_Window_Minimal_Close, "DEBUGGM authored minimal bar controls are unavailable")
    local box = widget.SizeBox_MinimalSummary
    self.AuthoredBarBoxes = {}
    for _, controlBox in ipairs({
      widget.SizeBox_MinimalRestore,
      widget.SizeBox_MinimalClose
    }) do
      local slot = controlBox.Slot
      local originalPadding = slot and slot.Padding
      self.AuthoredBarBoxes[#self.AuthoredBarBoxes + 1] = {
        Widget = controlBox,
        Width = controlBox.WidthOverride,
        Height = controlBox.HeightOverride,
        WidthEnabled = controlBox.bOverride_WidthOverride,
        HeightEnabled = controlBox.bOverride_HeightOverride,
        Padding = originalPadding and Chrome.Margin(originalPadding.Left, originalPadding.Top, originalPadding.Right, originalPadding.Bottom)
      }
      controlBox:SetWidthOverride(MINIMAL_BUTTON_WIDTH)
      controlBox:SetHeightOverride(MINIMAL_BUTTON_HEIGHT)
      if controlBox.Slot and type(controlBox.Slot.SetPadding) == "function" then
        controlBox.Slot:SetPadding(Chrome.Margin(WINDOW_BUTTON_GAP, 0, 0, 0))
      end
    end
    if box and "function" == type(box.SetMaxDesiredWidth) then
      self.OriginalSummaryMaxWidth = box.MaxDesiredWidth
      self.OriginalSummaryMaxWidthEnabled = box.bOverride_MaxDesiredWidth
      box:SetMaxDesiredWidth(MINIMAL_TEXT_MAX_WIDTH)
    end
    if box and "function" == type(box.SetMinDesiredHeight) then
      self.MinimalSummaryBox = box
      self.OriginalSummaryMinHeight = box.MinDesiredHeight
      self.OriginalSummaryMinHeightEnabled = box.bOverride_MinDesiredHeight
      box:SetMinDesiredHeight(math.max(tonumber(box.MinDesiredHeight) or 0, MINIMAL_BUTTON_HEIGHT))
    end
    local border = widget.Border_MinimalBar
    if border and type(border.SetPadding) == "function" then
      self.AuthoredBarBorder = border
      local original = border.Padding
      self.OriginalBarPadding = Chrome.Margin(original.Left, original.Top, original.Right, original.Bottom)
      border:SetPadding(Chrome.Margin(6, MINIMAL_SURFACE_VERTICAL_PADDING, 6, MINIMAL_SURFACE_VERTICAL_PADDING))
    end
    self:DragSurface("Drag", nil, nil, widget.DragSurface_MinimalBar, 2)
  else
    local minimalRow = UE.NewObject(UE.UHorizontalBox, widget)
    self.SummaryBox = UE.NewObject(UE.USizeBox, widget)
    self.SummaryBox:SetMaxDesiredWidth(MINIMAL_TEXT_MAX_WIDTH)
    self.SummaryBox:SetHeightOverride(MINIMAL_BUTTON_HEIGHT)
    self.SummaryBox:AddChild(self:DragSurface("Drag", self.Summary, nil, nil, 2))
    Chrome.RowChild(minimalRow, self.SummaryBox, false)
    local compactTheme = "function" == type(Chrome.Theme) and Chrome.Theme("QAGM") or nil
    Chrome.RowChild(minimalRow, self:Button(WINDOW_SYMBOLS.Restore, MINIMAL_BUTTON_WIDTH, nil, widget.Button_Window_Minimal_Expand, MINIMAL_BUTTON_HEIGHT, compactTheme), false, WINDOW_BUTTON_GAP)
    Chrome.RowChild(minimalRow, self:Button(MINIMAL_CLOSE_SYMBOL, MINIMAL_BUTTON_WIDTH, function()
      owner:Button_Close_Out_OnButtonClicked()
    end, nil, MINIMAL_BUTTON_HEIGHT, compactTheme), false, WINDOW_BUTTON_GAP)
    local debugTheme = "function" == type(Chrome.Theme) and Chrome.Theme("DEBUGGM") or nil
    self.Bar = Presentation(widget, canvas, Chrome.Surface(widget, minimalRow, debugTheme, 0.3, Chrome.Margin(6, MINIMAL_SURFACE_VERTICAL_PADDING, 6, MINIMAL_SURFACE_VERTICAL_PADDING)))
  end
  self.GeometryTick = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, function(window)
    if not window.Active then
      return
    end
    if window.Owner.bIsShow then
      window:Layout()
    else
      window:Cancel()
    end
  end)
  assert(self.GeometryTick ~= nil, "DEBUGGM window ticker unavailable")
  self:Layout(true)
end

function Minimal:LayoutResizeTargets(width, height, scale)
  if not self.ResizeCanvas then
    return
  end
  local density = self.Density > 0 and self.Density or 1
  local mobile = false
  local cppUtil = _SP and _SP.CPPUtil
  if nil ~= cppUtil and type(cppUtil.IsMobilePlatform) == "function" then
    local ok, value = pcall(cppUtil.IsMobilePlatform)
    mobile = ok and true == value
  end
  local touchPixels = (mobile and 64 or 32) * self.PixelScale / COMPACT_PIXEL_SCALE
  local edge = math.min(touchPixels / density, width / 4, height / 4)
  self.ResizeThickness = edge
  local scaleHeight = math.min(height - edge, edge + 92 * scale)
  self.ScaleRegionLeft = width - edge - (WINDOW_BUTTON_WIDTH * 3 + WINDOW_BUTTON_GAP * 2 + 22) * scale
  local rectangles = {
    Left = {
      0,
      edge,
      edge,
      height - edge * 2
    },
    Right = {
      width - edge,
      scaleHeight,
      edge,
      height - scaleHeight - edge
    },
    Top = {
      edge,
      0,
      width - edge * 2,
      edge
    },
    Bottom = {
      edge,
      height - edge,
      width - edge * 2,
      edge
    },
    TopLeft = {
      0,
      0,
      edge,
      edge
    },
    TopRight = {
      width - edge,
      0,
      edge,
      scaleHeight
    },
    BottomLeft = {
      0,
      height - edge,
      edge,
      edge
    },
    BottomRight = {
      width - edge,
      height - edge,
      edge,
      edge
    }
  }
  for _, surface in ipairs(self.ResizeSurfaces) do
    local rect = rectangles[self.ResizeDirections[surface]]
    surface.Slot:SetPosition(Vector(rect[1], rect[2]))
    surface.Slot:SetSize(Vector(rect[3], rect[4]))
  end
  local inset = edge / scale
  self.Header.Slot:SetPadding(Chrome.Margin(inset, inset, inset, 0))
  local padding = self.OriginalPadding
  self.Owner.WidgetBP.VerticalBox_All.Slot:SetPadding(Chrome.Margin(math.max(padding.Left, inset), padding.Top + inset + 72, math.max(padding.Right, inset), math.max(padding.Bottom + 48, inset)))
  self.ResizeCanvas.Slot:SetPosition(Vector(self.X, self.Y))
  self.ResizeCanvas.Slot:SetSize(Vector(width, height))
end

function Minimal:Cancel(cancelNative)
  self.Pointer = nil
  self:SetPointerCursorClaim(false)
  if false ~= cancelNative then
    for _, input in pairs(self.SurfaceInputs or {}) do
      input:CancelActiveInput()
    end
    if self.LookInput then
      self.LookInput:CancelActiveInput()
    end
  end
end

function Minimal:UpdatePointer(pointer)
  local dx, dy = pointer.DeltaX / pointer.Density, pointer.DeltaY / pointer.Density
  if pointer.Kind == "Drag" then
    self.X, self.Y = pointer.StartX + dx, pointer.StartY + dy
  elseif pointer.Kind == "Scale" then
    local width, height = pointer.Width * pointer.PixelScale, pointer.Height * pointer.PixelScale
    local target = pointer.PixelScale * math.max(0.01, 1 + (pointer.DeltaX * width - pointer.DeltaY * height) / (width * width + height * height))
    self:ScaleBy(target / self.PixelScale)
    return
  else
    local scale = pointer.PixelScale / pointer.Density
    local left, top = pointer.StartX, pointer.StartY
    local right, bottom = left + pointer.Width * scale, top + pointer.Height * scale
    local direction = pointer.Direction
    local minWidth = 2 == pointer.Mode and MINIMAL_MIN_WIDTH or 720
    local minHeight = 2 == pointer.Mode and MINIMAL_HEIGHT or 360
    if direction:find("Right", 1, true) then
      right = Clamp(right + dx, left + minWidth * scale, self.ViewWidth)
    end
    if direction:find("Bottom", 1, true) then
      bottom = Clamp(bottom + dy, top + minHeight * scale, self.ViewHeight)
    end
    if direction:find("Left", 1, true) then
      left = Clamp(left + dx, 0, right - minWidth * scale)
    end
    if direction:find("Top", 1, true) then
      top = Clamp(top + dy, 0, bottom - minHeight * scale)
    end
    self.X, self.Y, self.Width, self.Height = left, top, (right - left) / scale, (bottom - top) / scale
  end
  self:ApplyGeometry()
end

function Minimal:ScaleBy(factor)
  factor = tonumber(factor) or 1
  if factor <= 0 then
    return false
  end
  local mode = self.Owner.ShowMode
  if 1 ~= mode then
    return false
  end
  local density = self.Density > 0 and self.Density or 1
  local maximum = math.min(self.ViewWidth * density / self.Width, self.ViewHeight * density / self.Height)
  local nextScale = Clamp(self.PixelScale * factor, math.min(COMPACT_PIXEL_SCALE * 0.5, maximum), maximum)
  self.X = self.X + self.Width * (self.PixelScale - nextScale) / density * 0.5
  self.Y = self.Y + self.Height * (self.PixelScale - nextScale) / density * 0.5
  self.PixelScale = nextScale
  self:ApplyGeometry()
  return true
end

function Minimal:ApplyGeometry()
  local mode = self.Owner.ShowMode
  if self.LookInput then
    self.LookInput:SetEnabled(1 == mode or 2 == mode)
  end
  if 0 == mode then
    self.CompactPresentation:SetRenderScale(self.OriginalRenderScale)
    self.CompactPresentation:SetRenderTransformPivot(self.OriginalRenderPivot)
    if self.LookInput then
      self.LookInput:SetBounds(0, 0, 0, 0)
    end
    ApplyLayout(self.CompactPresentation.Slot, self.FullLayout)
    if self.MeasureBox and self.ViewWidth and self.ViewHeight then
      local offsets = self.OriginalLayout.Offsets
      self.MeasureBox:SetWidthOverride(math.max(1, self.ViewWidth - offsets.Left - offsets.Right))
      self.MeasureBox:SetHeightOverride(math.max(1, self.ViewHeight - offsets.Top - offsets.Bottom))
    end
    if self.AuthoredPresentation then
      if self.OriginalPresentationStretch ~= nil then
        self.CompactPresentation:SetStretch(self.OriginalPresentationStretch)
      end
      self.CompactPresentation:SetUserSpecifiedScale(self.OriginalPresentationScale)
    end
    return
  end
  local scale = self.PixelScale / self.Density
  if 2 == mode then
    scale = scale * (self.MinimalScaleFactor or 1)
  end
  local width = 2 == mode and math.min(MINIMAL_MAX_WIDTH, self.Width) or self.Width
  local height = 2 == mode and MINIMAL_HEIGHT or self.Height
  if 2 ~= mode then
    self.Width = Clamp(width, math.min(720, self.ViewWidth / scale), self.ViewWidth / scale)
    self.Height = Clamp(height, math.min(360, self.ViewHeight / scale), self.ViewHeight / scale)
    width, height = self.Width, self.Height
  else
    width = Clamp(width, math.min(MINIMAL_MIN_WIDTH, self.ViewWidth / scale), self.ViewWidth / scale)
  end
  if 2 ~= mode then
    self.X = Clamp(self.X, 0, self.ViewWidth - width * scale)
    self.Y = Clamp(self.Y, 0, self.ViewHeight - height * scale)
  end
  local presentation = 2 == mode and self.Bar or self.CompactPresentation
  local anchors = UE.FAnchors()
  anchors.Minimum, anchors.Maximum = Vector(0, 0), Vector(0, 0)
  presentation.Slot:SetAnchors(anchors)
  presentation.Slot:SetAlignment(Vector(0, 0))
  presentation.Slot:SetAutoSize(2 == mode)
  presentation.Slot:SetZOrder(50)
  if self.AuthoredPresentation then
    self.CompactPresentation:SetStretch(UE.EStretch.ScaleToFit)
    self.CompactPresentation:SetStretchDirection(UE.EStretchDirection.Both)
    self.CompactPresentation:SetIgnoreInheritedScale(false)
    self.MeasureBox:SetWidthOverride(width)
    self.MeasureBox:SetHeightOverride(height)
  end
  presentation.Slot:SetPosition(Vector(self.X, self.Y))
  if 2 == mode then
    presentation:SetUserSpecifiedScale(scale)
    presentation.Slot:SetAutoSize(true)
    presentation.Slot:SetSize(Vector(width * scale, height * scale))
    if type(presentation.ForceLayoutPrepass) == "function" then
      presentation:ForceLayoutPrepass()
    end
    local desired = presentation:GetDesiredSize()
    local projectedWidth, projectedHeight = width * scale, height * scale
    if desired.X > 0 and desired.Y > 0 then
      projectedWidth, projectedHeight = desired.X, desired.Y
    end
    self.X = Clamp(self.X, 0, self.ViewWidth - projectedWidth)
    self.Y = Clamp(self.Y, 0, self.ViewHeight - projectedHeight)
    presentation.Slot:SetPosition(Vector(self.X, self.Y))
    if self.AuthoredPresentation then
      self.CompactPresentation.Slot:SetAnchors(anchors)
      self.CompactPresentation.Slot:SetAlignment(Vector(0, 0))
      self.CompactPresentation.Slot:SetAutoSize(false)
      self.CompactPresentation.Slot:SetPosition(Vector(self.X, self.Y))
      self.CompactPresentation.Slot:SetSize(Vector(width * scale, height * scale))
    end
    if self.LookInput then
      self.LookInput:SetBounds(self.X, self.Y, projectedWidth, projectedHeight)
    end
  else
    local contentScale = scale * COMPACT_WIDTH / CONTENT_WIDTH
    local layoutWidth, layoutHeight = width * scale / contentScale, height * scale / contentScale
    presentation:SetRenderTransformPivot(Vector(0, 0))
    presentation:SetRenderScale(Vector(contentScale, contentScale))
    presentation.Slot:SetSize(Vector(layoutWidth, layoutHeight))
    if self.MeasureBox then
      self.MeasureBox:SetWidthOverride(layoutWidth)
      self.MeasureBox:SetHeightOverride(layoutHeight)
    end
    if self.LookInput then
      self.LookInput:SetBounds(self.X, self.Y, width * scale, height * scale)
    end
    self:LayoutResizeTargets(width * scale, height * scale, contentScale)
  end
end

function Minimal:SyncLookInputBounds()
  if not self.LookInput then
    return
  end
  local mode = self.Owner.ShowMode
  if 0 == mode then
    self.LookInput:SetBounds(0, 0, 0, 0)
    return
  end
  local target = 2 == mode and self.Bar or self.CompactPresentation
  if target and self.LookInput:SetBoundsFromWidget(self.Canvas, target) then
    return
  end
  if 2 == mode then
    self.LookInput:SetBounds(0, 0, 0, 0)
    return
  end
  local scale = self.PixelScale / self.Density
  if 2 == mode then
    scale = scale * (_SP.CPPUtil.IsMobilePlatform() and 1.2 or 1)
  end
  local width = 2 == mode and math.min(MINIMAL_MAX_WIDTH, self.Width) or self.Width
  local height = 2 == mode and MINIMAL_HEIGHT or self.Height
  self.LookInput:SetBounds(self.X, self.Y, width * scale, height * scale)
end

function Minimal:Layout(force)
  if not self.Active then
    return
  end
  for _, input in pairs(self.SurfaceInputs or {}) do
    input:CheckCapture()
  end
  if self.LookInput then
    self.LookInput:CheckCapture()
  end
  local geometry = self.Canvas:GetCachedGeometry()
  local size = UE.USlateBlueprintLibrary.GetLocalSize(geometry)
  local origin = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, Vector(0, 0))
  local corner = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, Vector(1, 0))
  local density = math.abs(corner.X - origin.X)
  if size.X <= 0 or size.Y <= 0 or density <= 0 then
    return
  end
  local mode = self.Owner.ShowMode
  local changed = self.ViewWidth ~= size.X or self.ViewHeight ~= size.Y or self.Density ~= density
  if 1 == mode then
    local title = self.Owner:GetCurMainTabName() or "DEBUGGM"
    if self.LastTitle ~= title then
      self.LastTitle = title
      self.CompactTitle:SetText(Chrome.SingleLine(title))
    end
  end
  local modeChanged = self.LastMode ~= mode
  local scrollOffset = self:ReadScrollOffset()
  if nil ~= scrollOffset then
    self.LastScrollOffset = scrollOffset
  end
  if not changed and not modeChanged and not force then
    if 2 == mode then
      self:SyncLookInputBounds()
    end
    return
  end
  self:SetWindowPassThrough(1 == mode or 2 == mode)
  if changed then
    self:Cancel()
    if self.Initialized then
      self.X, self.Y = self.X * self.Density / density, self.Y * self.Density / density
    else
      local offsets = self.OriginalLayout.Offsets
      self.X, self.Y = offsets.Left, offsets.Top
      self.Initialized = true
    end
    self.ViewWidth, self.ViewHeight, self.Density = size.X, size.Y, density
  end
  if modeChanged then
    self:Cancel()
    self.LastMode = mode
  end
  for surface, input in pairs(self.SurfaceInputs or {}) do
    input:SetInputEnabled(mode == self.SurfaceModes[surface])
    input:SetPinchZoomEnabled(1 == mode and 1 == self.SurfaceModes[surface] and self.SurfaceKinds[surface] == "Drag")
  end
  local entryScale = 0.7 / density
  if 2 == mode then
    self.Header:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.Owner.WidgetBP.Button_Window_Minimal then
      self.Owner.WidgetBP.Button_Window_Minimal:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CompactPresentation:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.ResizeCanvasOwned then
      self.CompactCanvas:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.ResizeCanvas:SetVisibility(UE.ESlateVisibility.Collapsed)
    for _, surface in ipairs(self.ResizeSurfaces) do
      surface:SetVisibility(UE.ESlateVisibility.Collapsed)
      if surface.Slot and type(surface.Slot.SetZOrder) == "function" then
        surface.Slot:SetZOrder(20)
      end
    end
    self:ApplyGeometry()
    self:RefreshSlateLayout()
    self:SyncLookInputBounds()
    return
  end
  if 0 == mode then
    if self.Owner.WidgetBP.Button_Window_Minimal then
      self.Owner.WidgetBP.Button_Window_Minimal:SetVisibility(UE.ESlateVisibility.Visible)
    end
    self.Header:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.CompactPresentation:SetVisibility(self.OriginalPresentationVisibility)
    self.Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.ResizeCanvasOwned then
      self.CompactCanvas:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.ResizeCanvas:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.CompactPresentation:SetClipping(UE.EWidgetClipping.ClipToBounds)
    self.Content:SetClipping(UE.EWidgetClipping.ClipToBounds)
    if self.CompactCanvas then
      self.CompactCanvas:SetClipping(self.OriginalCompactCanvasClipping)
    end
    for _, surface in ipairs(self.ResizeSurfaces) do
      surface:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Owner.WidgetBP.HorizontalBox_Border:SetVisibility(self.OriginalHeaderVisibility)
    self.Owner.WidgetBP.VerticalBox_All.Slot:SetPadding(self.OriginalPadding)
    self.Owner.WidgetBP.VerticalBox_All.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    self.Owner.WidgetBP.VerticalBox_All.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    self.Owner.WidgetBP.ContentPanel.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    local fullFill = UE.FSlateChildSize()
    fullFill.SizeRule, fullFill.Value = UE.ESlateSizeRule.Fill, 1
    self.Owner.WidgetBP.ContentPanel.Slot:SetSize(fullFill)
    self:ApplyGeometry()
    self:RefreshSlateLayout()
    self:SyncLookInputBounds()
    return
  end
  if self.Owner.WidgetBP.Button_Window_Minimal then
    self.Owner.WidgetBP.Button_Window_Minimal:SetVisibility(0 == mode and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
  self.Header:SetVisibility(Visibility(1 == mode))
  self.CompactPresentation:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.ResizeCanvasOwned then
    self.CompactCanvas:SetVisibility(1 == mode and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  self.ResizeCanvas:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local clipping = UE.EWidgetClipping.ClipToBounds
  self.CompactPresentation:SetClipping(clipping)
  self.Content:SetClipping(UE.EWidgetClipping.ClipToBounds)
  if self.CompactCanvas then
    self.CompactCanvas:SetClipping(1 == mode and UE.EWidgetClipping.ClipToBounds or self.OriginalCompactCanvasClipping)
  end
  for _, surface in ipairs(self.ResizeSurfaces) do
    surface:SetVisibility(1 == mode and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
  self.Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.Owner.WidgetBP.HorizontalBox_Border:SetVisibility(UE.ESlateVisibility.Collapsed)
  local titleHeight = 1 == mode and 72 or math.max(72, 68 * entryScale)
  local padding = self.OriginalPadding
  self.Owner.WidgetBP.VerticalBox_All.Slot:SetPadding(Chrome.Margin(padding.Left, padding.Top + titleHeight, padding.Right, padding.Bottom + (1 == mode and 48 or 0)))
  if 1 == mode then
    self.Owner.WidgetBP.VerticalBox_All.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    self.Owner.WidgetBP.VerticalBox_All.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    self.Owner.WidgetBP.ContentPanel.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    local fill = UE.FSlateChildSize()
    fill.SizeRule, fill.Value = UE.ESlateSizeRule.Fill, 1
    self.Owner.WidgetBP.ContentPanel.Slot:SetSize(fill)
  else
    self.Owner.WidgetBP.VerticalBox_All.Slot:SetHorizontalAlignment(self.OriginalAlignment)
    self.Owner.WidgetBP.VerticalBox_All.Slot:SetVerticalAlignment(self.OriginalVerticalAlignment)
    self.Owner.WidgetBP.ContentPanel.Slot:SetHorizontalAlignment(self.OriginalContentAlignment)
    self.Owner.WidgetBP.ContentPanel.Slot:SetSize(self.OriginalContentSize)
  end
  self:ApplyGeometry()
  self:RefreshSlateLayout()
  self:SyncLookInputBounds()
end

function Minimal:Show(summary)
  self:Cancel()
  if self.SavedVisibility == nil then
    self.SavedVisibility = {}
    for index = 0, self.Canvas:GetChildrenCount() - 1 do
      local child = self.Canvas:GetChildAt(index)
      if child ~= self.Bar then
        self.SavedVisibility[#self.SavedVisibility + 1] = {
          Widget = child,
          Value = child:GetVisibility()
        }
        child:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  self:Layout()
  local text = tostring(summary or ""):gsub("[\r\n\t]+", " ")
  if self.Summary:IsA(UE.URichTextBlock) then
    text = Chrome.SingleLine(text)
  end
  self.Summary:SetText(text)
  self.Summary:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  self:SetWindowPassThrough(true)
  self.Bar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.ViewWidth and self.ViewHeight and self.Density then
    self:ApplyGeometry()
  end
end

function Minimal:Restore()
  self:Cancel()
  for _, entry in ipairs(self.SavedVisibility or {}) do
    entry.Widget:SetVisibility(entry.Value)
  end
  self.SavedVisibility = nil
  self.Bar:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.Owner.WidgetBP.Button_Window_Minimal then
    self.Owner.WidgetBP.Button_Window_Minimal:SetVisibility(0 == self.Owner.ShowMode and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
  self:Layout(true)
end

function Minimal:Destroy()
  if self.Owner == nil then
    return true
  end
  self:Cancel()
  self.Active = false
  if self.LookInput then
    local ok, destroyed = pcall(self.LookInput.Destroy, self.LookInput)
    if not ok or false == destroyed then
      return false
    end
    self.LookInput = nil
  end
  if self.GeometryTick then
    local ticker = _SP.LuaCoreTicker
    local ok, result = false
    if ticker and type(ticker.UnRegisterLuaCoreTick) == "function" then
      ok, result = pcall(function()
        local unregistered = ticker:UnRegisterLuaCoreTick(self.GeometryTick)
        return unregistered
      end)
    end
    if not ok or false == result then
      return false
    end
    self.GeometryTick = nil
  end
  for i = #self.Handles, 1, -1 do
    local id = self.Handles[i]
    local ok, result
    if type(id) == "table" and "function" == type(id.Disconnect) then
      ok, result = pcall(id.Disconnect, id)
    else
      ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, id)
    end
    if not ok or false == result then
      return false
    end
    table.remove(self.Handles, i)
  end
  for _, saved in ipairs(self.AuthoredSurfaceInputs or {}) do
    if saved.Content then
      saved.Widget:AddChild(saved.Content)
      saved.Content:SetVisibility(saved.ContentVisibility)
    end
    local slot = saved.Parent:SetContent(saved.Widget)
    slot:SetPadding(saved.Padding)
    slot:SetHorizontalAlignment(saved.HorizontalAlignment)
    slot:SetVerticalAlignment(saved.VerticalAlignment)
    saved.Widget:SetEnableLeftMouseInput(saved.Left)
    saved.Widget:SetEnableRightMouseInput(saved.Right)
    saved.Widget:SetEnableTouchInput(saved.Touch)
    saved.Widget:SetEnableGamePadInput(saved.GamePad)
    saved.Widget:SetEnableMouseWheelInput(saved.Wheel)
    saved.Widget:SetEnableTouchPinchScale(saved.Pinch)
    saved.Widget:SetVisibility(saved.Visibility)
  end
  self.AuthoredSurfaceInputs = nil
  for surface, input in pairs(self.SurfaceInputs or {}) do
    local ok, destroyed = pcall(input.Destroy, input)
    if not ok or false == destroyed then
      return false
    end
    self.SurfaceInputs[surface] = nil
  end
  for _, entry in ipairs(self.SavedVisibility or {}) do
    entry.Widget:SetVisibility(entry.Value)
  end
  self.SavedVisibility = nil
  ApplyLayout(self.CompactPresentation.Slot, self.OriginalLayout)
  self.CompactPresentation:SetRenderScale(self.OriginalRenderScale)
  self.CompactPresentation:SetRenderTransformPivot(self.OriginalRenderPivot)
  if self.AuthoredPresentation then
    self.CompactPresentation:SetUserSpecifiedScale(self.OriginalPresentationScale)
    if nil ~= self.OriginalPresentationStretch then
      self.CompactPresentation:SetStretch(self.OriginalPresentationStretch)
    end
  end
  self.CompactPresentation:SetVisibility(self.OriginalPresentationVisibility)
  self.CompactPresentation:SetClipping(self.OriginalPresentationClipping)
  self.Content:SetClipping(self.OriginalContentClipping)
  if self.CompactCanvas then
    self.CompactCanvas:SetClipping(self.OriginalCompactCanvasClipping)
  end
  self.Owner.WidgetBP.VerticalBox_All.Slot:SetPadding(self.OriginalPadding)
  self.Owner.WidgetBP.VerticalBox_All.Slot:SetHorizontalAlignment(self.OriginalAlignment)
  self.Owner.WidgetBP.VerticalBox_All.Slot:SetVerticalAlignment(self.OriginalVerticalAlignment)
  self.Owner.WidgetBP.ContentPanel.Slot:SetHorizontalAlignment(self.OriginalContentAlignment)
  self.Owner.WidgetBP.ContentPanel.Slot:SetSize(self.OriginalContentSize)
  self.Owner.WidgetBP.HorizontalBox_Border:SetVisibility(self.OriginalHeaderVisibility)
  for _, borrowed in ipairs(self.Borrowed or {}) do
    RestoreLayout(borrowed.Parent, borrowed.Widget, borrowed.Layout)
    borrowed.Widget:SetVisibility(borrowed.Visibility)
  end
  if self.Summary then
    self.Summary:SetMinDesiredWidth(self.OriginalSummaryMinDesiredWidth or 0)
  end
  for _, saved in ipairs(self.AuthoredBarBoxes or {}) do
    if saved.WidthEnabled == true or 1 == saved.WidthEnabled then
      saved.Widget:SetWidthOverride(saved.Width)
    elseif "function" == type(saved.Widget.ClearWidthOverride) then
      saved.Widget:ClearWidthOverride()
    else
      saved.Widget:SetWidthOverride(saved.Width or 0)
    end
    if true == saved.HeightEnabled or 1 == saved.HeightEnabled then
      saved.Widget:SetHeightOverride(saved.Height)
    elseif "function" == type(saved.Widget.ClearHeightOverride) then
      saved.Widget:ClearHeightOverride()
    else
      saved.Widget:SetHeightOverride(saved.Height or 0)
    end
  end
  for _, saved in ipairs(self.AuthoredBarBoxes or {}) do
    if saved.Padding and saved.Widget.Slot and "function" == type(saved.Widget.Slot.SetPadding) then
      saved.Widget.Slot:SetPadding(saved.Padding)
    end
  end
  self.AuthoredBarBoxes = nil
  if self.AuthoredBarBorder then
    self.AuthoredBarBorder:SetPadding(self.OriginalBarPadding)
    self.AuthoredBarBorder = nil
  end
  if self.MinimalSummaryBox then
    if true == self.OriginalSummaryMinHeightEnabled or 1 == self.OriginalSummaryMinHeightEnabled then
      self.MinimalSummaryBox:SetMinDesiredHeight(self.OriginalSummaryMinHeight)
    else
      self.MinimalSummaryBox:ClearMinDesiredHeight()
    end
    if true == self.OriginalSummaryMaxWidthEnabled or 1 == self.OriginalSummaryMaxWidthEnabled then
      self.MinimalSummaryBox:SetMaxDesiredWidth(self.OriginalSummaryMaxWidth)
    else
      self.MinimalSummaryBox:ClearMaxDesiredWidth()
    end
    self.MinimalSummaryBox = nil
  end
  for _, surface in ipairs(self.ResizeSurfaces) do
    surface:RemoveFromParent()
  end
  self.ResizeSurfaces = {}
  self.Surfaces = {}
  self.SurfaceKinds = {}
  self.SurfaceModes = {}
  self.SurfaceInputs = {}
  self.ResizeDirections = {}
  if self.MeasureBox then
    self.MeasureBox:RemoveFromParent()
    self.MeasureBox = nil
  end
  if self.ResizeCanvasOwned and self.CompactCanvas then
    self.CompactCanvas:RemoveFromParent()
    self.CompactCanvas = nil
  end
  if self.ResizeOverlayOwned and self.ResizeCanvas then
    self.ResizeCanvas:RemoveFromParent()
  end
  self.ResizeCanvas = nil
  for _, name in ipairs({"Header"}) do
    if self[name] then
      self[name]:RemoveFromParent()
      self[name] = nil
    end
  end
  if self.AuthoredBar then
    ApplyLayout(self.Bar.Slot, self.OriginalBarLayout)
    self.Bar:SetUserSpecifiedScale(self.OriginalBarScale)
    self.Bar:SetVisibility(self.OriginalBarVisibility)
  elseif self.Bar then
    self.Bar:RemoveFromParent()
  end
  self.Owner, self.Canvas, self.Content, self.Bar, self.Summary = nil, nil, nil, nil, nil
  self.CompactCanvas, self.CompactPresentation = nil, nil
  return true
end

return Minimal
