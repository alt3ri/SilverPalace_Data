local v_CharacterTalent_TrainingChainLink = {}

function v_CharacterTalent_TrainingChainLink:OnConstruct(owner_controller)
  self._owner = owner_controller
end

function v_CharacterTalent_TrainingChainLink:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_TrainingChainLink:Attach: Parameter widget is nil !")
    return false
  end
  self._widget = widget
  return true
end

function v_CharacterTalent_TrainingChainLink:Detach()
  if self._widget == nil then
    return false
  end
  self._widget = nil
  return true
end

function v_CharacterTalent_TrainingChainLink:SetOwnerNode(owner_node, target_node)
  self._owner_node = owner_node
  self._target_node = target_node
  if self._widget == nil then
    return
  end
  if nil == owner_node then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if nil == target_node or target_node:GetNodeID() < 0 then
    self._widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local node_id = owner_node:GetNodeID()
  if node_id < 0 then
    self:PlayInitialAnimation(false)
    return
  end
  local training_module = self._owner:GetTrainingModule()
  if nil == training_module then
    self:PlayInitialAnimation(false)
    return
  end
  local character_data = self._owner:GetCurrentCharacterData()
  if nil == character_data then
    self:PlayInitialAnimation(false)
    return
  end
  local level = 0
  local data_system = self._owner:GetSubModuleSystem("Data")
  if training_module.PlayerDetailData:IsSkillTalentNodeFromTable(character_data.character_id, node_id) then
    level = nil ~= data_system and data_system:GetNodeSkillLevel(character_data, node_id) or 0
  else
    level = nil ~= data_system and data_system:GetNodeLevel(character_data, node_id) or 0
  end
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayInitialAnimation(level > 0)
end

function v_CharacterTalent_TrainingChainLink:Update()
end

function v_CharacterTalent_TrainingChainLink:PlayInitialAnimation(unlock_state)
  local widget = self._widget
  if nil == widget then
    return false
  end
  widget:PlayAnimation(unlock_state and widget.Unlock_Normal or widget.Normal)
  return true
end

function v_CharacterTalent_TrainingChainLink:PlayUnlockAnimation()
  local widget = self._widget
  if nil == widget then
    return false
  end
  if widget:IsAnimationPlaying(widget.Unlock) then
    widget:StopAnimation(widget.Unlock)
  end
  widget:PlayAnimation(widget.Unlock)
  return true
end

return v_CharacterTalent_TrainingChainLink
