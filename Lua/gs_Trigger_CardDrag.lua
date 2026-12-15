local gs_Trigger_CardDrag = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_CardDrag:Initialize(param, widget_finder)
  self._param = param
  self._widget_finder = widget_finder
  self._target_index = nil
  self._card_id = nil
  self._panel = nil
  self:_TryAcquireCard()
end

function gs_Trigger_CardDrag:UnInitialize()
  self._param = nil
  self._widget_finder = nil
  self._target_index = nil
  self._card_id = nil
  self._panel = nil
end

function gs_Trigger_CardDrag:OnCoreTick_Derived()
  if self._card_id == nil then
    self:_TryAcquireCard()
    return
  end
  if not self._panel or nil == self._target_index then
    return
  end
  local Index = self._panel:GetIndexByCardID(self._card_id)
  if nil ~= Index and Index + 1 == self._target_index then
    self:OnTriggered()
  end
end

function gs_Trigger_CardDrag:_TryAcquireCard()
  if not self._widget_finder or not self._param then
    return
  end
  local TargetIndex, Panel, CardID, EntryWidget = self._widget_finder:ResolveCardDragParam(self._param)
  if not (nil ~= TargetIndex and Panel) or nil == CardID or CardID < 0 or not EntryWidget then
    return
  end
  self._target_index = TargetIndex
  self._panel = Panel
  self._card_id = CardID
end

return gs_Trigger_CardDrag
