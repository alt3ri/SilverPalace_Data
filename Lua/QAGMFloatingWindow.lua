local FloatingWindow = {}
FloatingWindow.__index = FloatingWindow
local DEFAULT_SCALE_STEP = 0.05
local DEFAULT_POINTER_SCALE_SENSITIVITY = 100
local DEFAULT_MIN_TARGET = 44
local MAX_SCALE = 0.9
local Primitives = require("Module/CommonSubModule/SubModule_QAGM/QAGMFloatingWindowPrimitives")
local Interaction = require("Module/CommonSubModule/SubModule_QAGM/QAGMFloatingWindowInteraction")
local Number = Primitives.Number
local Positive = Primitives.Positive
local Clamp = Primitives.Clamp
local Size = Primitives.Size
local Point = Primitives.Point
local CopyPoint = Primitives.CopyPoint

function FloatingWindow.New(options)
  options = type(options) == "table" and options or {}
  local self = setmetatable({
    Mode = options.Mode == "Minimal" and "Minimal" or (options.Mode == "Compact" or options.Mode == "Minimized") and "Compact" or "Maximized",
    PreviousMode = nil,
    State = "Idle",
    ViewModel = options.ViewModel,
    Profile = tostring(options.Profile or "default"),
    PersistencePath = options.PersistencePath or "Saved/QAGM/WindowLayout.json",
    ScaleStep = Positive(options.ScaleStep) or DEFAULT_SCALE_STEP,
    MinScale = Positive(options.MinScale),
    MaxScale = Positive(options.MaxScale) or MAX_SCALE,
    ScalePointerSensitivity = Positive(options.ScalePointerSensitivity) or DEFAULT_POINTER_SCALE_SENSITIVITY,
    MinimumTarget = Positive(options.MinimumTarget) or DEFAULT_MIN_TARGET,
    MinimalHeight = Positive(options.MinimalHeight) or 72,
    AuthoredSize = Size(options.AuthoredSize),
    DesiredSize = Size(options.DesiredSize),
    RequiredSize = Size(options.RequiredSize),
    Position = Point(options.Position),
    Scale = Positive(options.Scale) or 1,
    CompactScaleFactor = Positive(options.CompactScaleFactor) or 1,
    PresentationScaleFactor = Positive(options.PresentationScaleFactor) or 1,
    MinimalWidthFactor = Positive(options.MinimalWidthFactor) or 1,
    Diagnostics = {},
    ScrollOffset = 0,
    ScrollContentHeight = 0,
    ScrollViewportHeight = 0,
    CaptureTarget = nil,
    CaptureCallback = options.CapturePointer,
    ReleaseCallback = options.ReleasePointer,
    ApplyGeometry = options.ApplyGeometry,
    PersistCallback = options.Persist,
    LocalCoordinates = options.LocalCoordinates == true,
    Clock = options.Clock,
    DragTolerance = Positive(options.DragTolerance)
  }, FloatingWindow)
  self:SetViewport(Number(not options.ViewportWidth and options.Viewport and options.Viewport.Width, 0), Number(not options.ViewportHeight and options.Viewport and options.Viewport.Height, 0), Number(not options.DPI and options.Viewport and options.Viewport.DPI, 1))
  self:RecomputeDefaults()
  if nil == options.Position then
    self:Center()
  end
  return self
end

function FloatingWindow:Diagnostic(code, detail)
  self.Diagnostics[#self.Diagnostics + 1] = {
    Code = tostring(code),
    Detail = detail
  }
end

function FloatingWindow:SetViewport(width, height, dpi)
  width = Positive(width)
  height = Positive(height)
  dpi = Positive(dpi) or 1
  if nil == width or nil == height then
    return false
  end
  local divisor = self.LocalCoordinates and 1 or dpi
  local previous = self.Viewport
  if previous and (previous.Width ~= width / divisor or previous.Height ~= height / divisor or previous.DPI ~= dpi) then
    self:EndInteraction(false)
  end
  self.Viewport = {
    Width = width / divisor,
    Height = height / divisor,
    DPI = dpi
  }
  self:ClampGeometry()
  self:ClampScroll()
  return true
end

function FloatingWindow:GetViewport()
  return {
    Width = self.Viewport and self.Viewport.Width or 0,
    Height = self.Viewport and self.Viewport.Height or 0,
    DPI = self.Viewport and self.Viewport.DPI or 1
  }
end

function FloatingWindow:GetMinimumSize()
  local required = self.RequiredSize or {}
  local desired = self.DesiredSize or {}
  local width = math.max(required.Width or 0, desired.Width or 0, self.MinimumTarget)
  local height = math.max(required.Height or 0, desired.Height or 0, self.MinimumTarget)
  return {Width = width, Height = height}
end

function FloatingWindow:RecomputeDefaults()
  local authored = self.AuthoredSize or {}
  local desired = self.DesiredSize or {}
  local minimum = self:GetMinimumSize()
  local width = math.max(authored.Width or 0, desired.Width or 0, minimum.Width)
  local height = math.max(authored.Height or 0, desired.Height or 0, minimum.Height)
  local viewport = self:GetViewport()
  if width <= 0 then
    width = viewport.Width
  end
  if height <= 0 then
    height = viewport.Height
  end
  self.Size = {Width = width, Height = height}
  self:ClampGeometry()
end

function FloatingWindow:Center()
  local viewport = self:GetViewport()
  local effective = self:GetEffectiveSize()
  self.Position = {
    X = math.max(0, (viewport.Width - effective.Width) * 0.5),
    Y = math.max(0, (viewport.Height - effective.Height) * 0.5)
  }
  self:ClampGeometry()
  return true
end

function FloatingWindow:GetEffectiveSize()
  local size = self.Size or {Width = 0, Height = 0}
  local scale = self:GetPresentationScale()
  local height = self.Mode == "Minimal" and math.min(size.Height, self.MinimalHeight) or size.Height
  local widthFactor = self.Mode == "Minimal" and self.MinimalWidthFactor or 1
  return {
    Width = size.Width * widthFactor * scale,
    Height = height * scale
  }
end

function FloatingWindow:GetPresentationScale()
  local scale = Positive(self.Scale) or self.ScaleStep
  if self.Mode == "Compact" then
    return scale * self.CompactScaleFactor * self.PresentationScaleFactor
  end
  if self.Mode == "Minimal" then
    return scale * self.PresentationScaleFactor
  end
  return scale
end

function FloatingWindow:ClampGeometry()
  local viewport = self:GetViewport()
  if viewport.Width <= 0 or viewport.Height <= 0 then
    return
  end
  local minimum = self:GetMinimumSize()
  local scale = Clamp(Positive(self.Scale) or self.ScaleStep, self.MinScale or self.ScaleStep, self.MaxScale)
  self.Scale = scale
  local presentationScale = self:GetPresentationScale()
  local widthFactor = self.Mode == "Minimal" and self.MinimalWidthFactor or 1
  local maxWidth = math.max(0, viewport.Width / (presentationScale * widthFactor))
  local maxHeight = math.max(0, viewport.Height / presentationScale)
  local minWidth = math.min(minimum.Width, maxWidth)
  local minHeight = math.min(minimum.Height, maxHeight)
  local current = self.Size or minimum
  self.Size = {
    Width = Clamp(current.Width, minWidth, maxWidth),
    Height = Clamp(current.Height, minHeight, maxHeight)
  }
  local effective = self:GetEffectiveSize()
  self.Position = {
    X = Clamp(self.Position.X, 0, math.max(0, viewport.Width - effective.Width)),
    Y = Clamp(self.Position.Y, 0, math.max(0, viewport.Height - effective.Height))
  }
  if type(self.ApplyGeometry) == "function" then
    self.ApplyGeometry(self:GetSnapshot())
  end
end

function FloatingWindow:SetPosition(position, persist)
  position = Point(position)
  self.Position = position
  self:ClampGeometry()
  return self:PersistIfRequested(persist)
end

function FloatingWindow:SetSize(width, height, persist)
  local current = self.Size or self:GetMinimumSize()
  self.Size = {
    Width = Number(width, current.Width),
    Height = Number(height, current.Height)
  }
  self:ClampGeometry()
  return self:PersistIfRequested(persist)
end

function FloatingWindow:SetScale(value, persist)
  local scale = Positive(value) or self.ScaleStep
  scale = math.floor(scale / self.ScaleStep + 0.5) * self.ScaleStep
  scale = Clamp(scale, self.MinScale or self.ScaleStep, self.MaxScale)
  local previousEffective = self:GetEffectiveSize()
  local previousPosition = self.Position or {X = 0, Y = 0}
  local center = {
    X = previousPosition.X + previousEffective.Width * 0.5,
    Y = previousPosition.Y + previousEffective.Height * 0.5
  }
  self.Scale = scale
  local nextEffective = self:GetEffectiveSize()
  self.Position = {
    X = center.X - nextEffective.Width * 0.5,
    Y = center.Y - nextEffective.Height * 0.5
  }
  self:ClampGeometry()
  return self:PersistIfRequested(persist)
end

function FloatingWindow:Maximize()
  self.Mode = "Maximized"
  self.PreviousMode = nil
  self:EndInteraction(false)
  return true
end

function FloatingWindow:Minimize()
  self:EndInteraction(false)
  if self.Mode ~= "Minimal" then
    self.PreviousMode = self.Mode
  end
  self.Mode = "Compact"
  self:ClampGeometry()
  return true
end

function FloatingWindow:EnterMinimal()
  self:EndInteraction(false)
  if self.Mode ~= "Minimal" then
    self.PreviousMode = self.Mode
  end
  self.Mode = "Minimal"
  self:ClampGeometry()
  return true
end

function FloatingWindow:RestoreFromMinimal()
  local previous = self.PreviousMode
  self.PreviousMode = nil
  self.Mode = "Compact" == previous and "Compact" or "Maximized"
  self:EndInteraction(false)
  self:ClampGeometry()
  if self.Mode == "Maximized" and not self.LocalCoordinates then
    self:Center()
    self.ScrollOffset = 0
    if self.ViewModel and type(self.ViewModel.ResetCompactScroll) == "function" then
      self.ViewModel:ResetCompactScroll()
    end
  end
  return true
end

function FloatingWindow:Restore()
  self.Mode = "Maximized"
  self.PreviousMode = nil
  self:EndInteraction(false)
  if not self.LocalCoordinates then
    self:Center()
    self.ScrollOffset = 0
    if self.ViewModel and type(self.ViewModel.ResetCompactScroll) == "function" then
      self.ViewModel:ResetCompactScroll()
    end
  end
  return true
end

function FloatingWindow:SerializeLayout()
  return {
    schemaVersion = 1,
    profile = self.Profile,
    position = CopyPoint(self.Position),
    size = {
      Width = self.Size.Width,
      Height = self.Size.Height
    },
    scale = self.Scale
  }
end

function FloatingWindow:SerializeLayoutJson()
  local ok, Json = pcall(require, "Util/Json/dkjson")
  if not ok or type(Json) ~= "table" or type(Json.encode) ~= "function" then
    self:Diagnostic("JsonUnavailable", "layout JSON encoder unavailable")
    return nil
  end
  local encoded, errorMessage = Json.encode(self:SerializeLayout())
  if nil == encoded then
    self:Diagnostic("JsonEncodeFailed", errorMessage)
    return nil
  end
  return encoded
end

function FloatingWindow:LoadLayoutJson(content, profile)
  if type(content) ~= "string" or "" == content then
    self:Diagnostic("InvalidLayoutJson", "layout content is empty")
    self:RecomputeDefaults()
    return false
  end
  local ok, Json = pcall(require, "Util/Json/dkjson")
  if not ok or type(Json) ~= "table" or type(Json.decode) ~= "function" then
    self:Diagnostic("JsonUnavailable", "layout JSON decoder unavailable")
    self:RecomputeDefaults()
    return false
  end
  local decodedOk, layout = pcall(Json.decode, content)
  if not decodedOk or type(layout) ~= "table" then
    self:Diagnostic("InvalidLayoutJson", "layout JSON could not be decoded")
    self:RecomputeDefaults()
    return false
  end
  return self:LoadLayout(layout, profile)
end

function FloatingWindow:LoadLayout(layout, profile)
  profile = tostring(profile or self.Profile)
  local valid = type(layout) == "table" and 1 == tonumber(layout.schemaVersion or layout.SchemaVersion) and (layout.profile == nil or tostring(layout.profile) == profile)
  local rawPosition = valid and layout.position or nil
  local position = type(rawPosition) == "table" and nil ~= Number(rawPosition.X, nil) and nil ~= Number(rawPosition.Y, nil) and Point(rawPosition) or nil
  local size = valid and Size(layout.size) or nil
  local scale = valid and Positive(layout.scale) or nil
  if nil ~= scale then
    scale = Clamp(scale, self.MinScale or self.ScaleStep, self.MaxScale)
  end
  local minimum = self:GetMinimumSize()
  local viewport = self:GetViewport()
  if not valid or nil == position or nil == size or nil == scale or size.Width < minimum.Width or size.Height < minimum.Height or viewport.Width <= 0 or viewport.Height <= 0 then
    self:Diagnostic("InvalidLayout", "layout ignored; viewport-derived defaults retained")
    self:RecomputeDefaults()
    return false
  end
  self.Profile = profile
  self.Position = position
  self.Size = size
  self.Scale = scale
  self:ClampGeometry()
  return true
end

function FloatingWindow:PersistIfRequested(enabled)
  if false == enabled then
    return true
  end
  if type(self.PersistCallback) ~= "function" then
    return true
  end
  local viewport = self:GetViewport()
  if viewport.Width <= 0 or viewport.Height <= 0 then
    self:Diagnostic("InvalidGeometry", "cannot persist before layout")
    return false
  end
  local ok, result = pcall(self.PersistCallback, self.PersistencePath, self:SerializeLayout())
  if not ok or false == result then
    self:Diagnostic("PersistFailed", result)
    return false
  end
  return true
end

function FloatingWindow:GetSnapshot()
  return {
    Mode = self.Mode,
    PreviousMode = self.PreviousMode,
    State = self.State,
    Position = CopyPoint(self.Position),
    Size = {
      Width = self.Size.Width,
      Height = self.Size.Height
    },
    EffectiveSize = self:GetEffectiveSize(),
    Scale = self.Scale,
    PresentationScale = self:GetPresentationScale(),
    ScrollOffset = self.ScrollOffset,
    ScrollMaximum = math.max(0, self.ScrollContentHeight - self.ScrollViewportHeight),
    Viewport = self:GetViewport()
  }
end

for methodName, method in pairs(Interaction) do
  FloatingWindow[methodName] = method
end
return FloatingWindow
