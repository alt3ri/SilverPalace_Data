local v_CharacterTalent_SkillDetails = {}

function v_CharacterTalent_SkillDetails:OnConstruct(owner_controller, value_color_index)
  self._owner = owner_controller
  self._value_color_index = value_color_index or 1
end

function v_CharacterTalent_SkillDetails:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_SkillDetails:Attach: Parameter widget is nil !")
    return false
  end
  self._widget = widget
  widget.Text_Value:SetColorAndOpacity(widget.TextColor[self._value_color_index])
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillDetails:Detach()
  if self._widget == nil then
    return false
  end
  self._widget = nil
  return true
end

function v_CharacterTalent_SkillDetails:Update()
  if self._widget == nil then
    return
  end
  if nil == self._details_data then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self._widget.Text_Effect:SetText(self._details_data.name)
  self._widget.Text_Value:SetText(self._details_data.value)
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function v_CharacterTalent_SkillDetails:GetWidget()
  return self._widget
end

function v_CharacterTalent_SkillDetails:SetDetailsData(details_data, no_update)
  self._details_data = details_data
  if not no_update then
    self:Update()
  end
end

return v_CharacterTalent_SkillDetails
