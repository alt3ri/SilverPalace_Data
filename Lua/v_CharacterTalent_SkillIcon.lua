local v_CharacterTalent_SkillIcon = {}

function v_CharacterTalent_SkillIcon:OnConstruct(owner_controller)
  self._owner = owner_controller
  self._node_id = -1
end

function v_CharacterTalent_SkillIcon:Attach(widget, no_update)
  if nil == widget then
    _SP.Logger.LogError("v_CharacterTalent_SkillIcon:Attach: Parameter widget is nil !")
    return false
  end
  self._widget = widget
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillIcon:Detach()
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

function v_CharacterTalent_SkillIcon:Update()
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
  local icon_path = training_module.PlayerDetailData:GetTalentNodeIconPathFromTable(character_data.character_id, self._node_id)
  if nil ~= icon_path then
    if nil ~= self._icon_handle then
      self._owner.IconLoader:ReleaseHandle(self._icon_handle)
    end
    self._icon_handle = self._owner.IconLoader:LoadIcon(icon_path, self, self._OnIconLoaded)
  end
  local data_system = self._owner:GetSubModuleSystem("Data")
  local level = nil ~= data_system and data_system:GetNodeSkillLevel(character_data, self._node_id) or nil
  local unlocked = nil ~= level and level > 0
  self._widget.Activated:SetVisibility(unlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self._widget.NotActivated:SetVisibility(unlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self._widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if nil ~= data_system and data_system:IsNodeCanLevelUp(character_data, self._node_id) and data_system:IsNodeLevelUpCostEnough(character_data, self._node_id) then
    self:PlayCanUnlockAnimation()
  else
    self:PlayCanUnlockOutAnimation()
  end
end

function v_CharacterTalent_SkillIcon:GetNodeID()
  return self._node_id
end

function v_CharacterTalent_SkillIcon:SetNodeID(node_id, no_update)
  if type(node_id) ~= "number" or self._node_id == node_id then
    return false
  end
  self._node_id = node_id
  if not no_update then
    self:Update()
  end
  return true
end

function v_CharacterTalent_SkillIcon:PlayCanUnlockAnimation()
  local widget = self._widget
  if nil == widget then
    return false
  end
  if widget:IsAnimationPlaying(widget.CanUnlock) then
    widget:StopAnimation(widget.CanUnlock)
  end
  widget:PlayAnimation(widget.CanUnlock)
  return true
end

function v_CharacterTalent_SkillIcon:PlayCanUnlockOutAnimation()
  local widget = self._widget
  if nil == widget then
    return false
  end
  if widget:IsAnimationPlaying(widget.CanUnlock_Out) then
    widget:StopAnimation(widget.CanUnlock_Out)
  end
  widget:PlayAnimation(widget.CanUnlock_Out)
  return true
end

function v_CharacterTalent_SkillIcon:PlayUnlockAnimation()
  local widget = self._widget
  if nil == widget then
    return false
  end
  if widget:IsAnimationPlaying(widget.Unlock) then
    widget:StopAnimation(widget.Unlock)
  end
  widget:PlayAnimation(widget.Unlock)
  widget.Activated:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  widget.NotActivated:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  return true
end

function v_CharacterTalent_SkillIcon:PlayUpgradeAnimation()
  local widget = self._widget
  if nil == widget then
    return false
  end
  if widget:IsAnimationPlaying(widget.Up) then
    widget:StopAnimation(widget.Up)
  end
  widget:PlayAnimation(widget.Up)
  return true
end

function v_CharacterTalent_SkillIcon:_OnIconLoaded(icon_texture)
  self._icon_handle = nil
  if nil == self._widget then
    return
  end
  self._widget.Icon_Skill_Activated:SetBrushFromTexture(icon_texture)
  self._widget.Icon_Skill_NotActivated:SetBrushFromTexture(icon_texture)
end

return v_CharacterTalent_SkillIcon
