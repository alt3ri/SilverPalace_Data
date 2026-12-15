local v_CharacterTalent_AttributeDot = {}

function v_CharacterTalent_AttributeDot:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._node_id = -1
end

function v_CharacterTalent_AttributeDot:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_AttributeDot:Attach: Parameter widget is nil !")
    return false
  end
  if nil ~= self._widget then
    _SP.Logger.LogWarn("v_CharacterTalent_AttributeDot:Attach: Already attached !")
    return false
  end
  self._widget = widget
  if nil ~= widget.Btn_Click then
    if nil ~= self._click_delegate_id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
      self._click_delegate_id = nil
    end
    self._click_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Click.OnClicked, self, self._OnBtnClicked)
  else
    _SP.Logger.LogError("v_CharacterTalent_AttributeDot:Attach: Btn_Click not found in UMG_CharacterTalent_AttrDot")
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_AttributeDot:Detach()
  if self._widget == nil then
    return false
  end
  self._widget = nil
  if nil ~= self._click_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
    self._click_delegate_id = nil
  end
  return true
end

function v_CharacterTalent_AttributeDot:Update()
  if self._widget == nil then
    return
  end
  if self._node_id < 0 then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local training_module = self._owner:GetTrainingModule()
  if nil == training_module then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local character_data = self._owner:GetCurrentCharacterData()
  if nil == character_data then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local data_system = self._owner:GetSubModuleSystem("Data")
  local unlocked = nil ~= data_system and data_system:IsNodeUnlock(character_data, self._node_id) or false
  self._widget.WidgetSwitcher:SetActiveWidgetIndex(unlocked and 0 or 1)
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function v_CharacterTalent_AttributeDot:GetNodeID()
  return self._node_id
end

function v_CharacterTalent_AttributeDot:SetNodeID(node_id, no_update)
  if type(node_id) ~= "number" or self._node_id == node_id then
    return false
  end
  self._node_id = node_id
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_AttributeDot:_OnBtnClicked(delegate_id)
  self._owner:ChooseNode(self:GetNodeID())
end

return v_CharacterTalent_AttributeDot
