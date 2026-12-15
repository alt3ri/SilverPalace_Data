local gs_Trigger_ActivePointMove = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_ActivePointMove:Initialize(percent)
  local Percent = tonumber(percent)
  if nil == Percent or Percent <= 0 then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ActivePointMove: invalid percent %q, expect a positive shorter-edge percent", tostring(percent))
    self._percent = nil
    return
  end
  self._percent = Percent
  self._origin_x = nil
  self._origin_y = nil
  self._input_system = _SP.ModuleManager:GetSubModule("InputSystem")
end

function gs_Trigger_ActivePointMove:UnInitialize()
  self._percent = nil
  self._origin_x = nil
  self._origin_y = nil
  self._input_system = nil
end

function gs_Trigger_ActivePointMove:_GetShorterViewportEdge()
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  if nil == ViewportSize then
    return nil
  end
  local Width = ViewportSize.X
  local Height = ViewportSize.Y
  if type(Width) ~= "number" or type(Height) ~= "number" then
    return nil
  end
  local Shorter = math.min(Width, Height)
  if Shorter <= 0 then
    return nil
  end
  return Shorter
end

function gs_Trigger_ActivePointMove:OnCoreTick_Derived(_)
  if self._triggered or self._percent == nil then
    return
  end
  local InputSystem = self._input_system
  if nil == InputSystem then
    return
  end
  local X, Y = InputSystem:GetActivePointInScreenSpace()
  if type(X) ~= "number" or type(Y) ~= "number" or 0 == X and 0 == Y then
    self._origin_x = nil
    self._origin_y = nil
    return
  end
  if nil == self._origin_x or nil == self._origin_y then
    self._origin_x = X
    self._origin_y = Y
    return
  end
  local ShorterEdge = self:_GetShorterViewportEdge()
  if nil == ShorterEdge then
    return
  end
  local DeltaX = X - self._origin_x
  local DeltaY = Y - self._origin_y
  local Threshold = ShorterEdge * self._percent / 100
  if DeltaX * DeltaX + DeltaY * DeltaY < Threshold * Threshold then
    return
  end
  _SP.Logger.LogFormat("[Guide] gs_Trigger_ActivePointMove:OnCoreTick_Derived: delta = (%s, %s), percent = %s, shorter_edge = %s", tostring(DeltaX), tostring(DeltaY), tostring(self._percent), tostring(ShorterEdge))
  self:OnTriggered()
end

return gs_Trigger_ActivePointMove
