local v_CharacterTraining_HeadIcon = {}

function v_CharacterTraining_HeadIcon:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._inst_id = -1
  self.is_selected = false
  self.team_type = nil
end

function v_CharacterTraining_HeadIcon:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTraining_HeadIcon:Attach: Parameter widget is nil !")
    return false
  end
  if nil ~= self._widget then
    _SP.Logger.LogWarn("v_CharacterTraining_HeadIcon:Attach: Already attached !")
    return false
  end
  self._widget = widget
  local is_selected = self._owner.ParentSubModule:GetTargetCharacterInstID() == self._inst_id
  self._widget:WBPSetSelect(is_selected)
  if nil ~= widget.Btn_Select then
    if nil ~= self._click_delegate_id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
      self._click_delegate_id = nil
    end
    self._click_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Select.OnClicked, self, self._OnBtnClicked)
    if is_selected then
      self._owner:UpdateSelectedCharacterIndex()
    end
  else
    _SP.Logger.LogError("v_CharacterTraining_HeadIcon:Attach: Btn_Select not found in UMG_CharacterShow_HeadListItem")
  end
  if not no_update then
    self:Update()
  end
  if self._inst_id > 0 and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._red_dot_register_id = self._owner.ParentSubModule.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Head_Tab, widget.UMG_Common_RedDot, self._inst_id)
  end
  return true
end

function v_CharacterTraining_HeadIcon:Detach()
  if self._widget == nil then
    return false
  end
  self._widget = nil
  if nil ~= self._click_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
    self._click_delegate_id = nil
  end
  if nil ~= self._red_dot_register_id and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._owner.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._red_dot_register_id)
    self._red_dot_register_id = nil
  end
  return true
end

function v_CharacterTraining_HeadIcon:Update()
  if self._widget == nil then
    return
  end
  local character_data = self._owner.ParentSubModule:GetCharacterData(self._inst_id)
  if nil == character_data then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self._widget:WBPSetState(character_data.Rare_Type)
  local head_icon_path = character_data:GetHeadIcon()
  if type(head_icon_path) ~= "string" or "" == head_icon_path then
    _SP.Logger.LogWarn("v_CharacterTraining_HeadIcon:Update: HeadIcon path not found by character id = %s", tostring(character_data.character_id))
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if nil ~= self._tempChaIcon_handle then
    self._owner.IconLoader:ReleaseHandle(self._tempChaIcon_handle)
  end
  local TempIconPath = character_data:GetCornerTagIconPath()
  if TempIconPath then
    self._tempChaIcon_handle = self._owner.IconLoader:LoadIcon(TempIconPath, self, self._OnIconLoadedTempChar)
    self._widget.UMG_CornerTag_TempChar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self._widget.UMG_CornerTag_TempChar:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if nil ~= self._icon_handle then
    self._owner.IconLoader:ReleaseHandle(self._icon_handle)
  end
  local show_team_icon = self.team_type and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self._widget.Corner_Formation:SetVisibility(show_team_icon)
  self._icon_handle = self._owner.IconLoader:LoadIcon(head_icon_path, self, self._OnIconLoaded)
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateSelected()
end

function v_CharacterTraining_HeadIcon:GetInstID()
  return self._inst_id
end

function v_CharacterTraining_HeadIcon:SetInstID(inst_id, no_update)
  if type(inst_id) ~= "number" or self._inst_id == inst_id then
    return false
  end
  self._inst_id = inst_id
  if not no_update then
    self:Update()
  end
  if self._red_dot_register_id ~= nil and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._owner.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._red_dot_register_id)
    self._red_dot_register_id = nil
  end
  if self._inst_id > 0 and nil ~= self._widget and nil ~= self._owner.ParentSubModule.RedDotUI then
    self._red_dot_register_id = self._owner.ParentSubModule.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Head_Tab, self._widget.UMG_Common_RedDot, self._inst_id)
  end
  return true
end

function v_CharacterTraining_HeadIcon:SetTeamType(team_type, no_update)
  self.team_type = team_type
end

function v_CharacterTraining_HeadIcon:UpdateSelected()
  if self._widget == nil then
    return
  end
  local is_selected = self._owner.ParentSubModule:GetTargetCharacterInstID() == self._inst_id
  if self.is_selected ~= is_selected then
    self.is_selected = is_selected
    self._widget:WBPSetSelect(is_selected)
  end
end

function v_CharacterTraining_HeadIcon:_OnIconLoaded(icon_texture)
  self._icon_handle = nil
  if nil == self._widget then
    return
  end
  self._widget.Icon_Head:SetBrushFromTexture(icon_texture)
end

function v_CharacterTraining_HeadIcon:_OnIconLoadedTempChar(icon_texture)
  self._tempChaIcon_handle = nil
  if nil == self._widget then
    return
  end
  self._widget.UMG_CornerTag_TempChar.Img_Tag:SetBrushFromTexture(icon_texture)
end

function v_CharacterTraining_HeadIcon:_OnBtnClicked(delegate_id)
  if self._owner.ParentSubModule:GetTargetCharacterInstID() == self._inst_id then
    return
  end
  self._owner.ParentSubModule:SwitchCharacter(self._inst_id)
  self._owner:UpdateSelected()
end

return v_CharacterTraining_HeadIcon
