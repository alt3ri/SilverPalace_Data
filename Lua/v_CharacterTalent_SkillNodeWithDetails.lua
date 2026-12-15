local v_CharacterTalent_SkillNodeWithDetails = {}

function v_CharacterTalent_SkillNodeWithDetails:OnConstruct(owner_controller)
  self._view_node = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTalentSkill/View/v_CharacterTalent_SkillNode").New(owner_controller)
  self._owner = owner_controller
end

function v_CharacterTalent_SkillNodeWithDetails:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_SkillNode:Attach: Parameter widget is nil !")
    return false
  end
  if not self._view_node:Attach(widget.CharTal_SkillItem, no_update) then
    return false
  end
  self._widget = widget
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillNodeWithDetails:Detach()
  if self._widget == nil then
    return false
  end
  self._view_node:Detach()
  self._widget = nil
  return true
end

function v_CharacterTalent_SkillNodeWithDetails:Update()
  self._view_node:Update()
  if self._widget == nil then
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
  local node_id = self:GetNodeID()
  self._widget.Text_SkillName:SetText(training_module.PlayerDetailData:GetTalentNodeNameFromTable(character_data.character_id, node_id))
  local data_system = self._owner:GetSubModuleSystem("Data")
  local level, level_max
  if nil ~= data_system then
    level, level_max = data_system:GetNodeSkillLevel(character_data, node_id)
  end
  self._widget.Text_Level:SetText(nil ~= level and nil ~= level_max and string.format("%2d<_N_Black48_A>/%2d</>", level, level_max) or "")
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function v_CharacterTalent_SkillNodeWithDetails:GetNodeID()
  return self._view_node:GetNodeID()
end

function v_CharacterTalent_SkillNodeWithDetails:SetNodeID(node_id, no_update)
  if not self._view_node:SetNodeID(node_id, no_update) then
    return false
  end
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillNodeWithDetails:UpdateHint()
  self._view_node:UpdateHint()
end

function v_CharacterTalent_SkillNodeWithDetails:HideHint()
  self._view_node:HideHint()
end

return v_CharacterTalent_SkillNodeWithDetails
