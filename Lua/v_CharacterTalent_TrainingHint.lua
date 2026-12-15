local v_CharacterTalent_TrainingHint = {}

function v_CharacterTalent_TrainingHint:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._show = nil
end

function v_CharacterTalent_TrainingHint:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_TrainingHint:Attach: Parameter widget is nil !")
    return false
  end
  self._widget = widget
  return true
end

function v_CharacterTalent_TrainingHint:Detach()
  if self._widget == nil then
    return false
  end
  self._widget = nil
  self._show = nil
  return true
end

function v_CharacterTalent_TrainingHint:Update()
end

function v_CharacterTalent_TrainingHint:Show()
  if self._show == true then
    return
  end
  if self._widget == nil then
    return
  end
  self._show = true
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self._widget:PlayAnimation(self._widget.Get_In)
end

function v_CharacterTalent_TrainingHint:Hide()
  if self._show == false then
    return
  end
  if self._widget == nil then
    return
  end
  self._show = false
  self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
end

return v_CharacterTalent_TrainingHint
