local v_CharacterTalent_AttributeNode = {}

function v_CharacterTalent_AttributeNode:OnConstruct(owner_controller)
  self._view_icon = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_AttributeIcon").New(owner_controller)
  self._view_hint = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_TrainingHint").New(owner_controller)
  self._owner = owner_controller
end

function v_CharacterTalent_AttributeNode:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_AttributeNode:Attach: Parameter widget is nil !")
    return false
  end
  self._view_icon:Attach(widget.CharTal_AttrIcon, no_update)
  self._view_hint:Attach(widget.CharTal_Hint, no_update)
  self._view_hint:Hide()
  self._widget = widget
  if nil ~= widget.Btn_Click then
    if nil ~= self._click_delegate_id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
      self._click_delegate_id = nil
    end
    self._click_delegate_id = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_Click.OnClicked, self, self._OnBtnClicked)
  else
    _SP.Logger.LogError("v_CharacterTalent_AttributeNode:Attach: Btn_Click not found in UMG_CharacterTalent_AttrItem")
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_AttributeNode:Detach()
  if self._widget == nil then
    return false
  end
  self._view_icon:Detach()
  self._view_hint:Detach()
  self._widget = nil
  if nil ~= self._click_delegate_id then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._click_delegate_id)
    self._click_delegate_id = nil
  end
  return true
end

function v_CharacterTalent_AttributeNode:Update()
  if self._widget == nil then
    return
  end
  if self._view_icon:GetNodeID() < 0 then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self._view_icon:Update()
  self:UpdateSelected()
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function v_CharacterTalent_AttributeNode:GetWidget()
  return self._widget
end

function v_CharacterTalent_AttributeNode:GetNodeID()
  return self._view_icon:GetNodeID()
end

function v_CharacterTalent_AttributeNode:SetNodeID(node_id, no_update)
  if not self._view_icon:SetNodeID(node_id, no_update) then
    return false
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_AttributeNode:UpdateHint()
  if self._view_icon:GetNodeID() < 0 then
    return
  end
  local training_module = self._owner:GetTrainingModule()
  if nil == training_module then
    return
  end
  local character_data = self._owner:GetCurrentCharacterData()
  if nil == character_data then
    return
  end
  if not character_data:IsServerData() then
    self._view_hint:Hide()
    return
  end
  local node_id = self:GetNodeID()
  local data_system = self._owner:GetSubModuleSystem("Data")
  if nil ~= data_system and data_system:IsNodeCanLevelUp(character_data, node_id) and data_system:IsNodeLevelUpCostEnough(character_data, node_id) then
    self._view_hint:Show()
  else
    self._view_hint:Hide()
  end
end

function v_CharacterTalent_AttributeNode:UpdateSelected()
  if self._widget == nil then
    return
  end
  self._widget:MarkSelected(nil ~= self._owner.GetCurrentNodeID and self._owner:GetCurrentNodeID() == self:GetNodeID())
end

function v_CharacterTalent_AttributeNode:PlayUnlockAnimation()
  return self._view_icon:PlayUnlockAnimation()
end

function v_CharacterTalent_AttributeNode:_OnBtnClicked(delegate_id)
  self._owner:ChooseNode(self:GetNodeID())
end

return v_CharacterTalent_AttributeNode
