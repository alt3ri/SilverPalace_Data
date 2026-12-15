local PointerSurface = require("Module/CommonSubModule/SubModule_GM/Controller/GMWindowPointerSurface")
local LookInput = {}
LookInput.__index = LookInput
local LOOK_SCALE = 0.1

local function Clamp(value)
  return math.max(-1, math.min(1, tonumber(value) or 0))
end

local function IsActive(owner, active)
  if nil == owner or owner.bIsShow == false then
    return false
  end
  if type(active) == "function" then
    return true == active(owner)
  end
  return true == active
end

local function Send(owner, dx, dy)
  local getter = owner and owner.GetOtherSubModule
  if type(getter) ~= "function" then
    return false
  end
  local ok, input = pcall(getter, owner, "InputSystem")
  if not ok or nil == input or "function" ~= type(input.SimulateLookInput) then
    return false
  end
  local accepted = pcall(input.SimulateLookInput, input, Clamp(-(tonumber(dy) or 0) * LOOK_SCALE), Clamp((tonumber(dx) or 0) * LOOK_SCALE), false)
  return accepted
end

function LookInput.Create(owner, canvas, active)
  assert(nil ~= owner and nil ~= canvas, "DEBUGGM look surface host is unavailable")
  local input = PointerSurface.Create(owner.WidgetBP, "GMWindowLook")
  local surface = input.Widget
  surface:SetVisibility(UE.ESlateVisibility.Collapsed)
  local slot = canvas:AddChild(surface)
  if slot and type(slot.SetAnchors) == "function" then
    local anchors = UE.FAnchors()
    anchors.Minimum, anchors.Maximum = UE.FVector2D(0, 0), UE.FVector2D(1, 1)
    slot:SetAnchors(anchors)
    slot:SetAlignment(UE.FVector2D(0, 0))
    slot:SetOffsets(UE.FMargin())
    if "function" == type(slot.SetZOrder) then
      slot:SetZOrder(-100)
    end
  end
  local self = setmetatable({
    Owner = owner,
    Canvas = canvas,
    Slot = slot,
    Surface = surface,
    Input = input,
    Active = true,
    Enabled = false,
    PointerReason = nil,
    Bounds = {
      X = 0,
      Y = 0,
      Width = 0,
      Height = 0
    },
    Handles = {},
    IsActive = active
  }, LookInput)
  
  local function bind(delegate, callback)
    local id = delegate:Add(function(...)
      if self.Active then
        return callback(...)
      end
    end)
    assert(nil ~= id, "DEBUGGM look surface delegate unavailable")
    self.Handles[#self.Handles + 1] = id
  end
  
  input:SetStartPredicate(function()
    return self.Active and self.Enabled and IsActive(self.Owner, self.IsActive) and self.Bounds.Width > 0 and self.Bounds.Height > 0
  end)
  input:SetPinchZoomEnabled(false)
  input:SetInputEnabled(false)
  bind(input.OnStartExecute, function(_, _, reason)
    if not self.Enabled or not IsActive(self.Owner, self.IsActive) then
      return
    end
    if 0 ~= reason and 2 ~= reason then
      return
    end
    self.PointerReason = reason
  end)
  bind(input.OnDrag, function(dx, dy, reason)
    if not self.Enabled or self.PointerReason ~= reason or not IsActive(self.Owner, self.IsActive) then
      return
    end
    Send(self.Owner, dx, dy)
  end)
  bind(input.OnEndExecute, function(_, _, reason)
    if self.PointerReason == reason then
      self.PointerReason = nil
    end
  end)
  
  local function HasBounds()
    local bounds = self.Bounds
    return nil ~= bounds and bounds.Width > 0 and bounds.Height > 0
  end
  
  function self:SetBounds(x, y, width, height)
    if not self.Active or self.Slot == nil then
      return false
    end
    x, y = tonumber(x) or 0, tonumber(y) or 0
    width, height = math.max(0, tonumber(width) or 0), math.max(0, tonumber(height) or 0)
    self.Bounds = {
      X = x,
      Y = y,
      Width = width,
      Height = height
    }
    local ok = pcall(function()
      local anchors = UE.FAnchors()
      anchors.Minimum, anchors.Maximum = UE.FVector2D(0, 0), UE.FVector2D(0, 0)
      self.Slot:SetAnchors(anchors)
      self.Slot:SetAlignment(UE.FVector2D(0, 0))
      if type(self.Slot.SetPosition) == "function" and "function" == type(self.Slot.SetSize) then
        self.Slot:SetPosition(UE.FVector2D(x, y))
        self.Slot:SetSize(UE.FVector2D(width, height))
      else
        self.Slot:SetOffsets(UE.FMargin(x, y, width, height))
      end
    end)
    if not ok then
      return false
    end
    if not HasBounds() then
      self:CancelActiveInput()
    end
    if self.Enabled then
      self.Surface:SetVisibility(HasBounds() and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    end
    return true
  end
  
  function self:SetBoundsFromWidget(root, widget)
    if not self.Active or nil == root or nil == widget or type(root.GetCachedGeometry) ~= "function" or type(widget.GetCachedGeometry) ~= "function" then
      return false
    end
    local ok, result = pcall(function()
      local rootGeometry, widgetGeometry = root:GetCachedGeometry(), widget:GetCachedGeometry()
      local size = UE.USlateBlueprintLibrary.GetLocalSize(widgetGeometry)
      if size.X <= 0 or size.Y <= 0 then
        return false
      end
      local origin = UE.USlateBlueprintLibrary.LocalToAbsolute(widgetGeometry, UE.FVector2D(0, 0))
      local corner = UE.USlateBlueprintLibrary.LocalToAbsolute(widgetGeometry, size)
      local localOrigin = UE.USlateBlueprintLibrary.AbsoluteToLocal(rootGeometry, origin)
      local localCorner = UE.USlateBlueprintLibrary.AbsoluteToLocal(rootGeometry, corner)
      return self:SetBounds(localOrigin.X, localOrigin.Y, localCorner.X - localOrigin.X, localCorner.Y - localOrigin.Y)
    end)
    return ok and true == result
  end
  
  function self:SetEnabled(enabled)
    enabled = true == enabled
    if self.Enabled == enabled then
      return true
    end
    self.Enabled = enabled
    self:CancelActiveInput()
    self.Input:SetInputEnabled(enabled)
    self.Surface:SetVisibility(self.Enabled and HasBounds() and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    return true
  end
  
  function self:CancelActiveInput()
    self.PointerReason = nil
    if self.Input then
      self.Input:CancelActiveInput()
    end
  end
  
  function self:CheckCapture()
    if not self.Active then
      return
    end
    if not self.Enabled or not IsActive(self.Owner, self.IsActive) then
      self:CancelActiveInput()
    elseif self.Input then
      self.Input:CheckCapture()
    end
  end
  
  function self:Destroy()
    self.Active, self.Enabled, self.PointerReason = false, false, nil
    self:CancelActiveInput()
    local destroyed = true
    for i = #self.Handles, 1, -1 do
      local handle = self.Handles[i]
      local ok, result = pcall(handle.Disconnect, handle)
      if ok and false ~= result then
        table.remove(self.Handles, i)
      else
        destroyed = false
      end
    end
    if self.Input then
      local ok, result = pcall(self.Input.Destroy, self.Input)
      if ok and false ~= result then
        self.Input, self.Surface = nil, nil
      else
        destroyed = false
      end
    end
    return destroyed and 0 == #self.Handles and nil == self.Surface
  end
  
  self:SetBounds(0, 0, 0, 0)
  self:SetEnabled(false)
  return self
end

return LookInput
