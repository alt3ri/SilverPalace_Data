local gs_Trigger_OnDragSurfaceDrag = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")
local EventProperty = {
  OnDrag = {
    Property = "OnDrag",
    Register = "DragSurface"
  },
  OnLeftMouseStart = {
    Property = "OnLeftMouseStartExecute",
    Register = "DragSurface"
  },
  OnLeftMouseEnd = {
    Property = "OnLeftMouseEndExecute",
    Register = "DragSurface"
  },
  OnTouchStart = {
    Property = "OnTouchStartExecute",
    Register = "DragSurface"
  },
  OnTouchEnd = {
    Property = "OnTouchEndExecute",
    Register = "DragSurface"
  },
  OnRightMouseStart = {
    Property = "OnRightMouseStartExecute",
    Register = "DragSurface"
  },
  OnRightMouseEnd = {
    Property = "OnRightMouseEndExecute",
    Register = "DragSurface"
  },
  OnMiddleMouseStart = {
    Property = "OnMiddleMouseStartExecute",
    Register = "DragSurface"
  },
  OnMiddleMouseEnd = {
    Property = "OnMiddleMouseEndExecute",
    Register = "DragSurface"
  },
  OnClick = {
    Property = "OnClickExecute",
    Register = "DragSurface"
  },
  OnStart = {
    Property = "OnStartExecute",
    Register = "DragSurface"
  },
  OnEnd = {
    Property = "OnEndExecute",
    Register = "DragSurface"
  },
  OnMouseWheel = {
    Property = "OnMouseWheelEvent",
    Register = "MouseWheel"
  },
  OnTouchPinchScale = {
    Property = "OnMouseWheelEvent",
    Register = "MouseWheel"
  },
  OnTouchTwoFingerDrag = {
    Property = "OnTouchTwoFingerDrag",
    Register = "DragSurface"
  }
}

function gs_Trigger_OnDragSurfaceDrag:_Trim(Text)
  if type(Text) ~= "string" then
    return ""
  end
  return string.match(Text, "^%s*(.-)%s*$") or ""
end

function gs_Trigger_OnDragSurfaceDrag:_ParseParam(param)
  if type(param) ~= "string" or "" == param then
    return nil, nil
  end
  local Bar = string.find(param, "|", 1, true)
  if not Bar or Bar <= 1 or Bar >= #param then
    return nil, nil
  end
  local Specs = {}
  local SeenProperty = {}
  for Segment in string.gmatch(string.sub(param, 1, Bar - 1), "[^#]+") do
    local Name = self:_Trim(Segment)
    if "" ~= Name then
      local Spec = EventProperty[Name]
      if not Spec then
        _SP.Logger.LogWarn("[Guide] gs_Trigger_OnDragSurfaceDrag: unsupported event %q", Name)
      elseif not SeenProperty[Spec.Property] then
        SeenProperty[Spec.Property] = true
        Specs[#Specs + 1] = Spec
      end
    end
  end
  if 0 == #Specs then
    return nil, nil
  end
  return Specs, self:_Trim(string.sub(param, Bar + 1))
end

function gs_Trigger_OnDragSurfaceDrag:Initialize(param, widget_finder)
  self._event_specs, self._find_param = self:_ParseParam(param)
  self._widget_finder = widget_finder
  self._widget = nil
  self._bind_handles = nil
  if not (self._event_specs and self._find_param) or self._find_param == "" then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_OnDragSurfaceDrag: invalid param %q, expect Event[#Event]|FindType#Path", tostring(param))
    return
  end
  self:_TryBindWidget()
end

function gs_Trigger_OnDragSurfaceDrag:UnInitialize()
  self:_UnbindWidget()
  self._event_specs = nil
  self._find_param = nil
  self._widget_finder = nil
end

function gs_Trigger_OnDragSurfaceDrag:OnCoreTick_Derived(_)
  if self._triggered or not self._event_specs then
    return
  end
  if self._widget and UE.UKismetSystemLibrary.IsValid(self._widget) ~= true then
    self:_UnbindWidget()
  end
  if not self._bind_handles then
    self:_TryBindWidget()
  end
end

function gs_Trigger_OnDragSurfaceDrag:_TryBindWidget()
  if not (not self._bind_handles and self._widget_finder and self._find_param) or not self._event_specs then
    return
  end
  local Widget = self._widget_finder:ResolveWidgetFindParam(self._find_param)
  if not Widget then
    return
  end
  local Handles = {}
  for _, Spec in ipairs(self._event_specs) do
    local Delegate = Widget[Spec.Property]
    if Delegate then
      local Handle
      if Spec.Register == "MouseWheel" then
        Handle = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(Delegate, self, self._OnSurfaceEvent)
      else
        Handle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(Delegate, self, self._OnSurfaceEvent)
      end
      if Handle then
        Handles[#Handles + 1] = Handle
      end
    end
  end
  if 0 == #Handles then
    return
  end
  self._widget = Widget
  self._bind_handles = Handles
end

function gs_Trigger_OnDragSurfaceDrag:_UnbindWidget()
  if self._bind_handles then
    for _, Handle in ipairs(self._bind_handles) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  self._bind_handles = nil
  self._widget = nil
end

function gs_Trigger_OnDragSurfaceDrag:_OnSurfaceEvent()
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_OnDragSurfaceDrag:_OnSurfaceEvent")
  self:OnTriggered()
end

return gs_Trigger_OnDragSurfaceDrag
