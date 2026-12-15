local gs_Trigger_ListViewScrolled = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_ListViewScrolled:_ParseParam(param)
  if type(param) ~= "string" or "" == param then
    return nil, nil
  end
  local Bar = string.find(param, "|", 1, true)
  if not Bar or Bar <= 1 or Bar >= #param then
    return nil, nil
  end
  local OffsetText = string.match(string.sub(param, 1, Bar - 1), "^%s*(.-)%s*$")
  local TargetOffset = tonumber(OffsetText)
  if nil == TargetOffset then
    return nil, nil
  end
  local FindParam = string.match(string.sub(param, Bar + 1), "^%s*(.-)%s*$")
  if not FindParam or "" == FindParam then
    return nil, nil
  end
  return TargetOffset, FindParam
end

function gs_Trigger_ListViewScrolled:Initialize(param, widget_finder)
  self._target_offset, self._find_param = self:_ParseParam(param)
  self._widget_finder = widget_finder
  self._widget = nil
  self._bind_handle = nil
  if self._target_offset == nil or not self._find_param then
    _SP.Logger.LogWarn("[Guide] gs_Trigger_ListViewScrolled: invalid param %q, expect Offset|FindType#Path", tostring(param))
    return
  end
  self:_TryBindWidget()
end

function gs_Trigger_ListViewScrolled:UnInitialize()
  self:_UnbindWidget()
  self._target_offset = nil
  self._find_param = nil
  self._widget_finder = nil
end

function gs_Trigger_ListViewScrolled:OnCoreTick_Derived(_)
  if self._triggered or self._target_offset == nil then
    return
  end
  if self._widget and UE.UKismetSystemLibrary.IsValid(self._widget) ~= true then
    self:_UnbindWidget()
  end
  if not self._bind_handle then
    self:_TryBindWidget()
  end
end

function gs_Trigger_ListViewScrolled:_TryBindWidget()
  if not (not self._bind_handle and self._widget_finder) or not self._find_param then
    return
  end
  local Widget = self._widget_finder:ResolveWidgetFindParam(self._find_param)
  if not Widget or not Widget.BP_OnListViewScrolled then
    return
  end
  local Handle = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(Widget.BP_OnListViewScrolled, self, self._OnListScrolled)
  if not Handle then
    return
  end
  self._widget = Widget
  self._bind_handle = Handle
end

function gs_Trigger_ListViewScrolled:_UnbindWidget()
  if self._bind_handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._bind_handle)
  end
  self._bind_handle = nil
  self._widget = nil
end

function gs_Trigger_ListViewScrolled:_OnListScrolled(_, InItemOffset)
  if self._target_offset == nil or type(InItemOffset) ~= "number" then
    return
  end
  local ItemOffset = math.abs(InItemOffset)
  if ItemOffset < self._target_offset then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] gs_Trigger_ListViewScrolled:_OnListScrolled: offset = %s, target = %s", tostring(ItemOffset), tostring(self._target_offset))
  self:OnTriggered()
end

return gs_Trigger_ListViewScrolled
