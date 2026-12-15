local PointerSurface = {}
local Surface = {}
local SignalMetatable = {}

function PointerSurface.IsSignal(value)
  return type(value) == "table" and getmetatable(value) == SignalMetatable
end

local function Signal()
  local signal = setmetatable({
    Listeners = {}
  }, SignalMetatable)
  
  function signal:Add(callback)
    assert(type(callback) == "function", "GM pointer listener must be a function")
    local handle = {Signal = self, Callback = callback}
    
    function handle:Disconnect()
      local owner = self.Signal
      if nil == owner then
        return true
      end
      for index, listener in ipairs(owner.Listeners) do
        if listener == self then
          table.remove(owner.Listeners, index)
          break
        end
      end
      self.Signal, self.Callback = nil, nil
      return true
    end
    
    self.Listeners[#self.Listeners + 1] = handle
    return handle
  end
  
  function signal:Remove(handle)
    if handle and handle.Signal == self then
      return handle:Disconnect()
    end
    return false
  end
  
  function signal:Broadcast(...)
    local snapshot = {}
    for _, handle in ipairs(self.Listeners) do
      snapshot[#snapshot + 1] = handle
    end
    for _, handle in ipairs(snapshot) do
      if handle.Signal == self then
        handle.Callback(...)
      end
    end
  end
  
  function signal:Clear()
    for _, handle in ipairs(self.Listeners) do
      handle.Signal, handle.Callback = nil, nil
    end
    self.Listeners = {}
  end
  
  return signal
end

local function Key(user, pointer)
  return tostring(user) .. ":" .. tostring(pointer)
end

local function Position(event)
  local position = UE.UKismetInputLibrary.PointerEvent_GetScreenSpacePosition(event)
  return position.X, position.Y
end

local function EventIdentity(event)
  local input = UE.UKismetInputLibrary
  local user = input.PointerEvent_GetUserIndex(event)
  local pointer = input.PointerEvent_GetPointerIndex(event)
  return Key(user, pointer), user, pointer
end

local function ReleaseReply()
  return UE.UWidgetBlueprintLibrary.ReleaseMouseCapture(UE.UWidgetBlueprintLibrary.Handled())
end

local function Distance(a, b)
  local dx, dy = a.X - b.X, a.Y - b.Y
  return math.sqrt(dx * dx + dy * dy)
end

local function WidgetValid(widget)
  if nil == widget then
    return false
  end
  local checked, valid = pcall(function()
    return widget:IsValid()
  end)
  return checked and false ~= valid
end

local SurfaceMetatable = {
  __index = function(self, name)
    local method = Surface[name]
    if nil ~= method then
      return method
    end
    local widget = rawget(self, "Widget")
    if nil == widget then
      return nil
    end
    local value = widget[name]
    if type(value) == "function" then
      return function(_, ...)
        return value(widget, ...)
      end
    end
    return value
  end
}

function Surface:_OnlyContact()
  for _, contact in pairs(self.Contacts) do
    return contact
  end
end

function Surface:_ContactsPair()
  local first, second
  for _, contact in pairs(self.Contacts) do
    if nil == first then
      first = contact
    else
      second = contact
      break
    end
  end
  return first, second
end

function Surface:_StartSingle(contact)
  contact.DownX, contact.DownY = contact.X, contact.Y
  contact.LastX, contact.LastY = contact.X, contact.Y
  contact.Dragging = false
  self.OnStartExecute:Broadcast(contact.X, contact.Y, contact.Reason)
  if self.Contacts[contact.Key] == contact then
    self.OnInteractionStateChanged:Broadcast(true, contact.X, contact.Y, contact.Reason)
  end
end

function Surface:_ClearContacts(notifyEnd)
  local last = self:_OnlyContact()
  local wasActive = self.ContactCount > 0
  for key in pairs(self.Contacts) do
    self.CancelledPointers[key] = true
  end
  self.Contacts = {}
  self.ContactCount, self.ActiveUser, self.ActiveReason = 0, nil, nil
  self.Pinching, self.PinchDistance = false, nil
  if wasActive then
    if notifyEnd then
      self.OnEndExecute:Broadcast(last.X, last.Y, last.Reason)
    end
    self.OnInteractionStateChanged:Broadcast(false, last.X, last.Y, last.Reason)
  end
end

function Surface:CancelActiveInput()
  self:_ClearContacts(false)
end

function Surface:SetStartPredicate(predicate)
  assert(nil == predicate or type(predicate) == "function", "GM pointer start predicate must be a function")
  self.StartPredicate = predicate
end

function Surface:SetInputEnabled(enabled)
  enabled = true == enabled
  if self.InputEnabled and not enabled then
    self:CancelActiveInput()
  end
  self.InputEnabled = enabled
end

function Surface:SetPinchZoomEnabled(enabled)
  enabled = true == enabled
  if self.PinchEnabled and not enabled and self.ContactCount > 1 then
    self:CancelActiveInput()
  end
  self.PinchEnabled = enabled
end

Surface.SetEnableTouchPinchScale = Surface.SetPinchZoomEnabled

function Surface:SetDragThreshold(pixels)
  pixels = tonumber(pixels)
  assert(pixels and pixels >= 0 and pixels < math.huge, "GM pointer threshold must be finite and nonnegative")
  self.DragThreshold = pixels
end

function Surface:CheckCapture()
  if self.Destroyed or self.InPointerDown or 0 == self.ContactCount then
    return false
  end
  if not WidgetValid(self.Widget) then
    self:_ClearContacts(true)
    return false
  end
  for _, contact in pairs(self.Contacts) do
    if not self.Widget:HasMouseCaptureByUser(contact.User, contact.Pointer) then
      self:_ClearContacts(true)
      return false
    end
  end
  return true
end

function Surface:_PointerDown(geometry, event)
  if self.Destroyed or not self.InputEnabled then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  if not WidgetValid(self.Widget) then
    self:CancelActiveInput()
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  if self.Widget:GetVisibility() ~= UE.ESlateVisibility.Visible then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local input = UE.UKismetInputLibrary
  local touch = input.PointerEvent_IsTouchEvent(event)
  if not touch and not input.EqualEqual_KeyKey(input.PointerEvent_GetEffectingButton(event), UE.EKeys.LeftMouseButton) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local key, user, pointer = EventIdentity(event)
  local x, y = Position(event)
  if not UE.USlateBlueprintLibrary.IsUnderLocation(geometry, UE.FVector2D(x, y)) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local reason = touch and 2 or 0
  if self.StartPredicate and not self.StartPredicate(x, y, reason, event, geometry) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  if self.ContactCount > 0 and (self.ActiveUser ~= user or self.ActiveReason ~= reason) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local existing = self.Contacts[key]
  if existing then
    return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self.Widget)
  end
  if self.ContactCount >= 2 or self.ContactCount > 0 and (not touch or not self.PinchEnabled) then
    self.CancelledPointers[key] = true
    return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self.Widget)
  end
  self.CancelledPointers[key] = nil
  local contact = {
    Key = key,
    User = user,
    Pointer = pointer,
    Reason = reason,
    X = x,
    Y = y
  }
  self.Contacts[key] = contact
  self.ContactCount = self.ContactCount + 1
  self.ActiveUser, self.ActiveReason = user, reason
  self.InPointerDown = true
  local ok, failure = xpcall(function()
    if 1 == self.ContactCount then
      self:_StartSingle(contact)
    else
      self.Pinching = true
      local first, second = self:_ContactsPair()
      self.PinchDistance = Distance(first, second)
    end
  end, debug.traceback)
  self.InPointerDown = false
  if not ok then
    self:CancelActiveInput()
    error(failure, 0)
  end
  if self.Contacts[key] ~= contact or not self.InputEnabled then
    return ReleaseReply()
  end
  return UE.UWidgetBlueprintLibrary.CaptureMouse(UE.UWidgetBlueprintLibrary.Handled(), self.Widget)
end

function Surface:_PointerMove(_, event)
  local key = EventIdentity(event)
  if self.CancelledPointers[key] then
    return ReleaseReply()
  end
  local contact = self.Contacts[key]
  if nil == contact then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  if self.Destroyed or not self.InputEnabled then
    self:_ClearContacts(false)
    return ReleaseReply()
  end
  contact.X, contact.Y = Position(event)
  if self.Pinching then
    local first, second = self:_ContactsPair()
    local distance = Distance(first, second)
    local previous = self.PinchDistance or 0
    if distance <= 0.001 or previous <= 0.001 then
      self.PinchDistance = distance
    else
      local ratio = distance / previous
      if math.abs(ratio - 1) >= 0.01 then
        self.PinchDistance = distance
        self.OnMouseWheelEvent:Broadcast("Gesture_Pinch", ratio, {
          X = (first.X + second.X) * 0.5,
          Y = (first.Y + second.Y) * 0.5
        })
      end
    end
  else
    if not contact.Dragging then
      local dx, dy = contact.X - contact.DownX, contact.Y - contact.DownY
      if dx * dx + dy * dy <= self.DragThreshold * self.DragThreshold then
        return UE.UWidgetBlueprintLibrary.Handled()
      end
      contact.Dragging = true
    end
    local dx, dy = contact.X - contact.LastX, contact.Y - contact.LastY
    contact.LastX, contact.LastY = contact.X, contact.Y
    if 0 ~= dx or 0 ~= dy then
      self.OnDragDelta:Broadcast(dx, dy, contact.Reason)
    end
  end
  if self.Contacts[key] ~= contact then
    return ReleaseReply()
  end
  return UE.UWidgetBlueprintLibrary.Handled()
end

function Surface:_PointerUp(_, event)
  local input = UE.UKismetInputLibrary
  if not input.PointerEvent_IsTouchEvent(event) and not input.EqualEqual_KeyKey(input.PointerEvent_GetEffectingButton(event), UE.EKeys.LeftMouseButton) then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  local key = EventIdentity(event)
  if self.CancelledPointers[key] then
    self.CancelledPointers[key] = nil
    return ReleaseReply()
  end
  local contact = self.Contacts[key]
  if nil == contact then
    return UE.UWidgetBlueprintLibrary.Unhandled()
  end
  contact.X, contact.Y = Position(event)
  self.Contacts[key] = nil
  self.ContactCount = self.ContactCount - 1
  if 1 == self.ContactCount and self.Pinching then
    self.Pinching, self.PinchDistance = false, nil
    self:_StartSingle(self:_OnlyContact())
  elseif 0 == self.ContactCount then
    self.ActiveUser, self.ActiveReason = nil, nil
    self.Pinching, self.PinchDistance = false, nil
    self.OnEndExecute:Broadcast(contact.X, contact.Y, contact.Reason)
    self.OnInteractionStateChanged:Broadcast(false, contact.X, contact.Y, contact.Reason)
  end
  return ReleaseReply()
end

function Surface:SetVisibility(visibility)
  if visibility ~= UE.ESlateVisibility.Visible then
    self:CancelActiveInput()
  end
  self.Widget:SetVisibility(visibility)
end

function Surface:RemoveFromParent()
  self:CancelActiveInput()
  self.Widget:RemoveFromParent()
end

function Surface:Destroy()
  if self.Destroyed then
    return true
  end
  self:CancelActiveInput()
  self.InputEnabled = false
  local valid = WidgetValid(self.Widget)
  local cleaned = true
  for index = #self.NativeDelegates, 1, -1 do
    local ok, result = true
    if valid then
      ok, result = pcall(self.NativeDelegates[index].Unbind, self.NativeDelegates[index])
    end
    if ok and false ~= result then
      table.remove(self.NativeDelegates, index)
    else
      cleaned = false
    end
  end
  for _, signal in ipairs(self.Signals) do
    signal:Clear()
  end
  self.Signals = {}
  if valid then
    local ok, result = pcall(self.Widget.RemoveFromParent, self.Widget)
    if not ok or false == result then
      cleaned = false
    end
  end
  self.CancelledPointers = {}
  self.StartPredicate = nil
  self.Destroyed = cleaned and 0 == #self.NativeDelegates
  return self.Destroyed
end

function PointerSurface.Create(ownerWidget, name)
  assert(nil ~= ownerWidget, "GM pointer surface requires an owning widget")
  local widget = UE.NewObject(UE.UBorder, ownerWidget)
  assert(nil ~= widget, "GM pointer border could not be created")
  local self = setmetatable({
    Widget = widget,
    DebugName = name,
    Contacts = {},
    ContactCount = 0,
    CancelledPointers = {},
    InputEnabled = true,
    PinchEnabled = false,
    DragThreshold = 8,
    Pinching = false,
    NativeDelegates = {},
    Signals = {}
  }, SurfaceMetatable)
  for _, event in ipairs({
    "OnStartExecute",
    "OnDragDelta",
    "OnEndExecute",
    "OnMouseWheelEvent",
    "OnInteractionStateChanged"
  }) do
    local signal = Signal()
    self[event] = signal
    self.Signals[#self.Signals + 1] = signal
  end
  self.OnDrag = self.OnDragDelta
  local ok, failure = xpcall(function()
    widget:SetPadding(UE.FMargin())
    widget:SetBrushColor(UE.FLinearColor(1, 1, 1, 0))
    widget:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    widget:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    widget:SetVisibility(UE.ESlateVisibility.Visible)
    for _, binding in ipairs({
      {
        widget.OnMouseButtonDownEvent,
        Surface._PointerDown
      },
      {
        widget.OnMouseMoveEvent,
        Surface._PointerMove
      },
      {
        widget.OnMouseButtonUpEvent,
        Surface._PointerUp
      }
    }) do
      local delegate, callback = binding[1], binding[2]
      assert(delegate and type(delegate.Bind) == "function" and "function" == type(delegate.Unbind), "GM border requires a singlecast pointer delegate")
      self.NativeDelegates[#self.NativeDelegates + 1] = delegate
      delegate:Bind(ownerWidget, function(_, geometry, event)
        return callback(self, geometry, event)
      end)
    end
  end, debug.traceback)
  if not ok then
    local cleaned, cleanupFailure = pcall(self.Destroy, self)
    if not cleaned or false == cleanupFailure then
      failure = failure .. [[

GM pointer cleanup failed: ]] .. tostring(cleanupFailure)
    end
    error(failure, 0)
  end
  return self
end

return PointerSurface
