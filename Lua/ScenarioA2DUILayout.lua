local ScenarioA2DUILayout = _SP.LuaClass()
local Epsilon = 1.0E-4

local function IsVisible(Widget)
  while Widget do
    if not Widget:IsVisible() then
      return false
    end
    Widget = Widget:GetParent()
  end
  return true
end

local function ToViewport(Geometry, Point, ViewportGeometry)
  local Absolute = UE.USlateBlueprintLibrary.LocalToAbsolute(Geometry, Point)
  return UE.USlateBlueprintLibrary.AbsoluteToLocal(ViewportGeometry, Absolute)
end

local function ReadTransform(Widget)
  local Transform = Widget.RenderTransform
  return {
    X = Transform.Translation.X,
    Y = Transform.Translation.Y,
    ScaleX = Transform.Scale.X,
    ScaleY = Transform.Scale.Y
  }
end

function ScenarioA2DUILayout:OnConstruct(Player)
  self.Player = Player
  self.SafeRect = Player.ScenarioModule.SafeRect
  self.Entries = {}
  self.SubtitleRects = {}
  self.Serial = 0
  self.Version = 0
end

function ScenarioA2DUILayout:Register(Controller, Definition)
  self:Unregister(Controller, true)
  if not (Definition and Definition.Widgets) or not Definition.MeasureWidgets then
    return
  end
  local Entry = {
    Definition = Definition,
    States = {},
    Dirty = true,
    ReadyAt = self.Serial + 2
  }
  for _, Widget in ipairs(Definition.Widgets) do
    if Widget then
      Entry.States[Widget] = ReadTransform(Widget)
    end
  end
  self.Entries[Controller] = Entry
end

function ScenarioA2DUILayout:Restore(Controller)
  local Entry = self.Entries[Controller]
  if not Entry then
    return
  end
  for Widget, State in pairs(Entry.States) do
    if State.Applied then
      Widget:SetRenderTranslation(UE.FVector2D(State.X, State.Y))
      Widget:SetRenderScale(UE.FVector2D(State.ScaleX, State.ScaleY))
      State.Applied = false
    end
  end
  Entry.ReadyAt = self.Serial + 2
end

function ScenarioA2DUILayout:Unregister(Controller, bRestore)
  if not bRestore then
    self:Freeze(Controller)
    return
  end
  self:Restore(Controller)
  self.Entries[Controller] = nil
end

function ScenarioA2DUILayout:Freeze(Controller)
  Controller.ScenarioUILayoutClosing = true
  local Entry = self.Entries[Controller]
  if Entry then
    Entry.Frozen = true
  end
end

function ScenarioA2DUILayout:MarkDirty(Controller)
  local Entry = self.Entries[Controller]
  if Entry and not Entry.Frozen then
    for Widget, State in pairs(Entry.States) do
      if not State.Applied then
        local Current = ReadTransform(Widget)
        State.X, State.Y = Current.X, Current.Y
        State.ScaleX, State.ScaleY = Current.ScaleX, Current.ScaleY
      end
    end
    Entry.Dirty = true
    Entry.PrepassDone = false
    Entry.ReadyAt = self.Serial + 2
  end
end

function ScenarioA2DUILayout:Clear()
  for Controller in pairs(self.Entries) do
    self:Unregister(Controller, true)
    if Controller.ScenarioUILayout == self then
      Controller.ScenarioUILayout = nil
      Controller.ScenarioUILayoutClosing = nil
    end
  end
  self.SubtitleRects = {}
end

function ScenarioA2DUILayout:GetDeviceRect(Size)
  local Controller = _SP.UIManager and _SP.UIManager.UIManager and _SP.UIManager.UIManager.SafeZoneController
  local Margin
  if Controller then
    local Key = Controller:GetCurrentMarginKey()
    local bFound
    bFound, Margin = Controller:TryGetOverrideMargin_Force(Key)
    if not bFound then
      bFound, Margin = Controller:TryGetOverrideMargin_Weak(Key)
      if not bFound then
        Margin = Controller.DefaultMargin
      end
    end
  end
  return UE.FVector2D(math.max(0, Margin and Margin.Left or 0), math.max(0, Margin and Margin.Top or 0)), UE.FVector2D(Size.X - math.max(0, Margin and Margin.Right or 0), Size.Y - math.max(0, Margin and Margin.Bottom or 0))
end

function ScenarioA2DUILayout:RefreshEnvironment()
  local World = _SP.GetWorld()
  local Scale = UE.UWidgetLayoutLibrary.GetViewportScale(World)
  if not Scale or Scale <= 0 then
    return false
  end
  local Size = UE.UWidgetLayoutLibrary.GetViewportSize(World) / Scale
  if Size.X <= 0 or Size.Y <= 0 then
    return false
  end
  local Controller = _SP.UIManager and _SP.UIManager.UIManager and _SP.UIManager.UIManager.SafeZoneController
  local bMobile = _SP.GEnv.Platform == "MOBILE"
  if Controller then
    bMobile = Controller:IsMobilePlatform()
  end
  local DeviceMin, DeviceMax = self:GetDeviceRect(Size)
  local Signature = table.concat({
    Size.X,
    Size.Y,
    Scale,
    tostring(bMobile),
    DeviceMin.X,
    DeviceMin.Y,
    DeviceMax.X,
    DeviceMax.Y
  }, ":")
  self.ViewportGeometry = UE.UWidgetLayoutLibrary.GetViewportWidgetGeometry(World)
  local GeometrySize = UE.USlateBlueprintLibrary.GetLocalSize(self.ViewportGeometry)
  if GeometrySize.X <= 0 or GeometrySize.Y <= 0 then
    return false
  end
  if Signature ~= self.Signature then
    self.Signature = Signature
    self.Version = self.Version + 1
    self.Size = Size
    self.DeviceMin, self.DeviceMax = DeviceMin, DeviceMax
    local bValid
    self.ContentMin, self.ContentMax, bValid, self.bHasLowerArea = self.SafeRect:CalcA2DContentRect(Size, bMobile)
    if not bValid then
      return false
    end
    for _, Entry in pairs(self.Entries) do
      Entry.Dirty = true
      Entry.PrepassDone = false
      Entry.ReadyAt = self.Serial + 1
    end
  end
  return true
end

function ScenarioA2DUILayout:GetStateForWidget(Entry, Widget)
  while Widget do
    local State = Entry.States[Widget]
    if State then
      return Widget, State
    end
    Widget = Widget:GetParent()
  end
end

function ScenarioA2DUILayout:GetAppliedDelta(Widget, State)
  if not State.Applied then
    return UE.FVector2D(0, 0)
  end
  local Parent = Widget:GetParent()
  if not Parent then
    return UE.FVector2D(State.DeltaX, State.DeltaY)
  end
  local Geometry = Parent:GetCachedGeometry()
  local Origin = ToViewport(Geometry, UE.FVector2D(0, 0), self.ViewportGeometry)
  local Shift = ToViewport(Geometry, UE.FVector2D(State.LocalDeltaX, State.LocalDeltaY), self.ViewportGeometry)
  return UE.FVector2D(Shift.X - Origin.X, Shift.Y - Origin.Y)
end

function ScenarioA2DUILayout:GetRawPoint(Entry, Widget, Point)
  local Root, State = self:GetStateForWidget(Entry, Widget)
  if State and State.Applied then
    local Geometry = Root:GetCachedGeometry()
    local Size = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
    local Pivot = Root.RenderTransformPivot
    local CurrentPivot = ToViewport(Geometry, UE.FVector2D(Size.X * Pivot.X, Size.Y * Pivot.Y), self.ViewportGeometry)
    local Delta = self:GetAppliedDelta(Root, State)
    return UE.FVector2D((Point.X - CurrentPivot.X) / State.Factor + CurrentPivot.X - Delta.X, (Point.Y - CurrentPivot.Y) / State.Factor + CurrentPivot.Y - Delta.Y)
  end
  return Point
end

function ScenarioA2DUILayout:Measure(Entry, Widgets, bRaw)
  local Min, Max
  for _, Widget in ipairs(Widgets) do
    if Widget and IsVisible(Widget) then
      local Geometry = Widget:GetCachedGeometry()
      local Size = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
      if Size.X <= 0 or Size.Y <= 0 then
        return nil, nil, true
      end
      for _, Local in ipairs({
        UE.FVector2D(0, 0),
        UE.FVector2D(Size.X, 0),
        UE.FVector2D(0, Size.Y),
        UE.FVector2D(Size.X, Size.Y)
      }) do
        local Point = ToViewport(Geometry, Local, self.ViewportGeometry)
        if bRaw then
          Point = self:GetRawPoint(Entry, Widget, Point)
        end
        if not Min then
          Min, Max = UE.FVector2D(Point.X, Point.Y), UE.FVector2D(Point.X, Point.Y)
        else
          Min.X, Min.Y = math.min(Min.X, Point.X), math.min(Min.Y, Point.Y)
          Max.X, Max.Y = math.max(Max.X, Point.X), math.max(Max.Y, Point.Y)
        end
      end
    end
  end
  return Min, Max, false
end

function ScenarioA2DUILayout:Apply(Entry, OffsetX, OffsetY, Factor, GroupPivot)
  local Updates = {}
  for Widget, State in pairs(Entry.States) do
    local Geometry = Widget:GetCachedGeometry()
    local Size = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
    local Parent = Widget:GetParent()
    if not Parent or Size.X <= 0 or Size.Y <= 0 then
      return false
    end
    local ParentGeometry = Parent:GetCachedGeometry()
    local ParentSize = UE.USlateBlueprintLibrary.GetLocalSize(ParentGeometry)
    if ParentSize.X <= 0 or ParentSize.Y <= 0 then
      return false
    end
    local Pivot = Widget.RenderTransformPivot
    local Point = ToViewport(Geometry, UE.FVector2D(Size.X * Pivot.X, Size.Y * Pivot.Y), self.ViewportGeometry)
    local CurrentDelta = self:GetAppliedDelta(Widget, State)
    local BasePivot = UE.FVector2D(Point.X - CurrentDelta.X, Point.Y - CurrentDelta.Y)
    local DeltaX = OffsetX + (Factor - 1) * (BasePivot.X - GroupPivot.X)
    local DeltaY = OffsetY + (Factor - 1) * (BasePivot.Y - GroupPivot.Y)
    local AbsoluteBase = UE.USlateBlueprintLibrary.LocalToAbsolute(self.ViewportGeometry, BasePivot)
    local AbsoluteTarget = UE.USlateBlueprintLibrary.LocalToAbsolute(self.ViewportGeometry, UE.FVector2D(BasePivot.X + DeltaX, BasePivot.Y + DeltaY))
    local LocalBase = UE.USlateBlueprintLibrary.AbsoluteToLocal(ParentGeometry, AbsoluteBase)
    local LocalTarget = UE.USlateBlueprintLibrary.AbsoluteToLocal(ParentGeometry, AbsoluteTarget)
    Updates[#Updates + 1] = {
      Widget = Widget,
      State = State,
      X = State.X + LocalTarget.X - LocalBase.X,
      Y = State.Y + LocalTarget.Y - LocalBase.Y,
      DeltaX = DeltaX,
      DeltaY = DeltaY
    }
  end
  for _, Update in ipairs(Updates) do
    local State, Widget = Update.State, Update.Widget
    local bIdentity = math.abs(OffsetX) < Epsilon and math.abs(OffsetY) < Epsilon and math.abs(Factor - 1) < Epsilon
    if State.Applied or not bIdentity then
      local Current = Widget.RenderTransform
      if math.abs(Current.Translation.X - Update.X) > Epsilon or math.abs(Current.Translation.Y - Update.Y) > Epsilon then
        Widget:SetRenderTranslation(UE.FVector2D(Update.X, Update.Y))
      end
      if math.abs(Current.Scale.X - State.ScaleX * Factor) > Epsilon or math.abs(Current.Scale.Y - State.ScaleY * Factor) > Epsilon then
        Widget:SetRenderScale(UE.FVector2D(State.ScaleX * Factor, State.ScaleY * Factor))
      end
    end
    State.Applied = not bIdentity
    State.Factor, State.DeltaX, State.DeltaY = Factor, Update.DeltaX, Update.DeltaY
    State.LocalDeltaX, State.LocalDeltaY = Update.X - State.X, Update.Y - State.Y
  end
  return true
end

function ScenarioA2DUILayout:Warn(Controller, Entry, Message)
  if Entry.Failure ~= Message then
    _SP.Logger.LogWarn(string.format("ScenarioA2DUILayout instance=%s controller=%s widget=%s: %s", tostring(self.Player.ScenarioInstanceID), tostring(Controller.ControllerID), tostring(Controller.WidgetName), Message))
    Entry.Failure = Message
  end
end

function ScenarioA2DUILayout:UpdateEntry(Controller, Entry, Rects)
  if not Entry.PrepassDone then
    Controller.WidgetBP:ForceLayoutPrepass()
    Entry.PrepassDone = true
    Entry.ReadyAt = self.Serial + 1
    return
  end
  local Min, Max, bPending = self:Measure(Entry, Entry.Definition.MeasureWidgets, true)
  if bPending then
    return
  end
  if not Min then
    Entry.Result = nil
    Entry.Dirty = false
    return
  end
  local DeviceMin, DeviceMax = self.DeviceMin, self.DeviceMax
  if Entry.Definition.DeviceWidget then
    local InnerMin, InnerMax, bDevicePending = self:Measure(Entry, {
      Entry.Definition.DeviceWidget
    }, false)
    if bDevicePending then
      return
    end
    if InnerMin then
      local bValid
      DeviceMin, DeviceMax, bValid = self.SafeRect:IntersectRect(UE.FVector2D(0, 0), self.Size, InnerMin, InnerMax)
      if not bValid then
        self:Warn(Controller, Entry, "device area is empty")
        self:Restore(Controller)
        Entry.Result = Entry.Definition.Role == "Subtitle" and {Min = Min, Max = Max} or nil
        Entry.Dirty = false
        return
      end
    end
  end
  local OffsetX, OffsetY, Factor, bValid
  if Entry.Definition.Role == "Subtitle" then
    OffsetX, OffsetY, Factor, bValid = self.SafeRect:CalcA2DSubtitleTransform(Min, Max, self.ContentMin, self.ContentMax, DeviceMax.Y, self.bHasLowerArea)
  else
    local SafeMin, SafeMax
    SafeMin, SafeMax, bValid = self.SafeRect:IntersectRect(self.ContentMin, self.ContentMax, DeviceMin, DeviceMax)
    if bValid then
      OffsetX, OffsetY, bValid = self.SafeRect:CalcA2DContentOffset(Min, Max, SafeMin, SafeMax, Rects)
      Factor = 1
    end
  end
  if not bValid then
    self:Warn(Controller, Entry, "content cannot fit the safe area and subtitle constraints")
    self:Restore(Controller)
    Entry.Result = Entry.Definition.Role == "Subtitle" and {Min = Min, Max = Max} or nil
    Entry.Dirty = false
    return
  end
  local Pivot = UE.FVector2D((Min.X + Max.X) * 0.5, Max.Y)
  if not self:Apply(Entry, OffsetX, OffsetY, Factor, Pivot) then
    return
  end
  Entry.Result = {
    Min = UE.FVector2D(Pivot.X + (Min.X - Pivot.X) * Factor + OffsetX, Pivot.Y + (Min.Y - Pivot.Y) * Factor + OffsetY),
    Max = UE.FVector2D(Pivot.X + (Max.X - Pivot.X) * Factor + OffsetX, Pivot.Y + (Max.Y - Pivot.Y) * Factor + OffsetY)
  }
  Entry.Failure = nil
  Entry.Dirty = false
end

function ScenarioA2DUILayout:Tick()
  if not next(self.Entries) then
    self.SubtitleRects = {}
    self.SubtitleSignature = nil
    return
  end
  self.Serial = self.Serial + 1
  if not self:RefreshEnvironment() then
    return
  end
  for Controller, Entry in pairs(self.Entries) do
    if Controller.ScenarioUILayoutClosing then
      Entry.Frozen = true
    end
    if not Controller.WidgetBP or not Controller.WidgetBP:IsValid() then
      self.Entries[Controller] = nil
    elseif not Controller.WidgetBP:IsVisible() then
      if Entry.Frozen then
        self:Unregister(Controller, true)
        if Controller.ScenarioUILayout == self then
          Controller.ScenarioUILayout = nil
          Controller.ScenarioUILayoutClosing = nil
        end
      else
        if not Entry.WasHidden then
          self:Restore(Controller)
        end
        Entry.Result = nil
        Entry.WasHidden = true
      end
    else
      if Entry.WasHidden then
        Entry.WasHidden = false
        self:MarkDirty(Controller)
      end
      local bAnimating = Controller.WidgetBP.IsAnyAnimationPlaying and Controller.WidgetBP:IsAnyAnimationPlaying()
      if bAnimating or Entry.WasAnimating then
        Entry.Dirty = true
      end
      Entry.WasAnimating = bAnimating
      if Entry.Definition.Role == "Subtitle" and Entry.Dirty and not Entry.Frozen and Entry.ReadyAt <= self.Serial then
        self:UpdateEntry(Controller, Entry)
      end
    end
  end
  local Rects = {}
  for _, Entry in pairs(self.Entries) do
    if Entry.Definition.Role == "Subtitle" and Entry.Result then
      Rects[#Rects + 1] = Entry.Result
    end
  end
  local SignatureParts = {}
  for _, Rect in ipairs(Rects) do
    SignatureParts[#SignatureParts + 1] = table.concat({
      Rect.Min.X,
      Rect.Min.Y,
      Rect.Max.X,
      Rect.Max.Y
    }, ":")
  end
  table.sort(SignatureParts)
  local Signature = table.concat(SignatureParts, ";")
  local bSubtitleChanged = Signature ~= self.SubtitleSignature
  self.SubtitleSignature, self.SubtitleRects = Signature, Rects
  for Controller, Entry in pairs(self.Entries) do
    if Entry.Definition.Role ~= "Subtitle" and not Entry.Frozen then
      if bSubtitleChanged then
        Entry.Dirty = true
      end
      if Entry.Dirty and Entry.ReadyAt <= self.Serial then
        self:UpdateEntry(Controller, Entry, Rects)
      end
    end
  end
end

return ScenarioA2DUILayout
