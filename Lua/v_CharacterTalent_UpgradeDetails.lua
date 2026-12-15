local v_CharacterTalent_UpgradeDetails = {}

function v_CharacterTalent_UpgradeDetails:OnConstruct(owner_controller)
  self._owner = owner_controller
end

function v_CharacterTalent_UpgradeDetails:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_UpgradeDetails:Attach: Parameter widget is nil !")
    return false
  end
  self._widget = widget
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_UpgradeDetails:Detach()
  if self._widget == nil then
    return false
  end
  self._widget = nil
  if nil ~= self._icon_handle then
    self._owner.IconLoader:ReleaseHandle(self._icon_handle)
    self._icon_handle = nil
  end
  return true
end

function v_CharacterTalent_UpgradeDetails:Update()
  if self._widget == nil then
    return
  end
  if nil == self._details_data then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self._widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
  self._widget.Text_Attribute:SetText(self._details_data.title)
  if self._details_data.before ~= self._details_data.after then
    self._widget.WidgetSwitcher_Text:SetActiveWidgetIndex(1)
    self._widget.Text_AttributePreValue:SetText(self._details_data.before)
    self._widget.Text_AttributeNextValue:SetText(self._details_data.after)
  else
    self._widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
    self._widget.Text_AttributeValue:SetText(self._details_data.before)
  end
  self._widget.Overlay_ReinforcemenTimes:SetVisibility(UE.ESlateVisibility.Collapsed)
  self._widget.UMG_RedDot_New:SetVisibility(UE.ESlateVisibility.Collapsed)
  if nil ~= self._details_data.icon_path then
    if nil ~= self._icon_handle then
      self._owner.IconLoader:ReleaseHandle(self._icon_handle)
    end
    self._icon_handle = self._owner.IconLoader:LoadIcon(self._details_data.icon_path, self, self._OnIconLoaded)
  else
    self._widget.Icon_Attribute:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function v_CharacterTalent_UpgradeDetails:SetDetailsData(details_data, no_update)
  self._details_data = details_data
  if not no_update then
    self:Update()
  end
end

function v_CharacterTalent_UpgradeDetails:_OnIconLoaded(icon_texture)
  self._icon_handle = nil
  if nil == self._widget then
    return
  end
  self._widget.Icon_Attribute:SetBrushFromTexture(icon_texture)
  self._widget.Icon_Attribute:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

return v_CharacterTalent_UpgradeDetails
