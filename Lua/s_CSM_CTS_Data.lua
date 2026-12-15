local s_CSM_CTS_Data = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingSystemBase")

function s_CSM_CTS_Data:OnConstruct()
  self._is_preview_max_level = false
end

function s_CSM_CTS_Data:OnInitialize()
  self:_BuildTalentLevelUpFlow()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self._talent_data_system = PlayerDetailDataModule:GetSubModuleSystem("TalentData")
  else
    _SP.Logger.LogError("s_CSM_CTS_Data:OnInitialize: PlayerDetailDataModule not found !")
  end
  if nil ~= self._talent_data_system then
    self._talent_level_up_bind_id = self._talent_data_system:RegisterNodeLevelUpDelegate(self, self._TalentLevelUpFlow_OnLevelUpResult)
  end
end

function s_CSM_CTS_Data:OnCoreTick(delta_time)
  if self._talent_level_up_flow ~= nil then
    self._talent_level_up_flow:Tick(delta_time)
  end
end

function s_CSM_CTS_Data:OnUnInitialize()
  if self._talent_data_system ~= nil and nil ~= self._talent_level_up_bind_id then
    self._talent_data_system:UnRegisterNodeLevelUpDelegate(self._talent_level_up_bind_id)
    self._talent_level_up_bind_id = nil
  end
  self._talent_level_up_flow:OnFlowFinish("s_CSM_CTS_Data:OnUnInitialize")
end

function s_CSM_CTS_Data:_BuildTalentLevelUpFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CTS_Data:_BuildTalentLevelUpFlow: CharacterTraining module not found !")
    return
  end
  self._talent_level_up_flow = training_module:BuildBusinessFlow("TalentLevelUpFlow")
  self._talent_level_up_flow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self._talent_level_up_flow:RegisterStep("SendRequest", self, self._TalentLevelUpFlow_SendRequest, 10)
  self._talent_level_up_flow:RegisterStepTimeout("SendRequest", self._TalentLevelUpFlow_SendRequest_Timeout)
  self._talent_level_up_flow:RegisterStep("PlayNodeAnimation", self, self._TalentLevelUpFlow_PlayNodeAnimation, 1)
  self._talent_level_up_flow:RegisterStep("PlayLinkAnimation", self, self._TalentLevelUpFlow_PlayLinkAnimation, 0.3)
  self._talent_level_up_flow:RegisterStep("WaitLevelUpResultOpen", self, self._TalentLevelUpFlow_WaitLevelUpResultOpen, 0.2)
  self._talent_level_up_flow:RegisterStep("WaitLevelUpResultClose", self, self._TalentLevelUpFlow_WaitLevelUpResultClose)
  self._talent_level_up_flow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CTS_Data:_TalentLevelUpFlow_SendRequest(flow, step_name, action_name, inst_id, node_id)
  if self._talent_data_system == nil then
    _SP.Logger.LogError("s_CSM_CTS_Data:_TalentLevelUpFlow_SendRequest: Talent data system not found")
    flow:OnFlowFinish()
    return
  end
  self._talent_data_system:Request_TalentLevelUp(inst_id, node_id)
end

function s_CSM_CTS_Data:_TalentLevelUpFlow_OnLevelUpResult(result, inst_id, node_id, level_before, level_after)
  if self._talent_level_up_flow ~= nil and self._talent_level_up_flow:IsCurrentStep("SendRequest") then
    if 0 == result then
      self._talent_level_up_flow:AppendCustomArguments(level_before, level_after)
      self._talent_level_up_flow:OnStepFinish("SendRequest")
    else
      self._talent_level_up_flow:OnFlowFinish(string.format("Abort by error code = %s", tostring(result)))
    end
  else
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterTalent_UpgradeUI")
    if nil ~= controller and controller.bIsShow then
      controller:UpdateChains()
    else
      controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterTalent")
      if nil ~= controller and controller.bIsShow then
        controller:UpdateNodes()
        controller:UpdateHint()
      end
    end
  end
end

function s_CSM_CTS_Data:_TalentLevelUpFlow_SendRequest_Timeout(flow, step_name, action_name, inst_id, node_id)
  _SP.Logger.LogError("s_CSM_CTS_Data:_TalentLevelUpFlow_SendRequest_Timeout: inst_id = %s, node_id = %s", tostring(inst_id), tostring(node_id))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CTS_Data:_TalentLevelUpFlow_PlayNodeAnimation(flow, step_name, action_name, inst_id, node_id, level_before, level_after)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterTalent_UpgradeUI")
  if nil == controller or not controller.bIsShow then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  local result = false
  if 0 == level_before then
    result = controller:PlayChainNodeUnlockAnimation(node_id)
  else
    result = controller:PlayUpgradeAnimationSequence(node_id)
  end
  if not result then
    flow:OnStepActionFinish(step_name, action_name)
  end
end

function s_CSM_CTS_Data:_TalentLevelUpFlow_PlayLinkAnimation(flow, step_name, action_name, inst_id, node_id, level_before, level_after)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterTalent_UpgradeUI")
  if nil ~= controller and controller.bIsShow then
    controller:UpdateChains()
    controller:UpdateNode()
    controller:UpdateHint()
  end
  local preview_controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterTalent_Preview")
  if nil ~= preview_controller and preview_controller.bIsShow then
    preview_controller:Update()
  end
  if 0 ~= level_before then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  if nil == controller or not controller.bIsShow then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  if not controller:PlayChainLinkUnlockAnimation(node_id) then
    flow:OnStepActionFinish(step_name, action_name)
  end
end

function s_CSM_CTS_Data:_TalentLevelUpFlow_WaitLevelUpResultOpen(flow, step_name, action_name, inst_id, node_id, level_before, level_after)
  if 0 == level_before then
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterTalent_Popup_Activate")
    if nil == controller then
      flow:OnFlowFinish("UMG_CharacterTalent_Popup_Activate not found")
      return
    end
    controller:ShowUnlockResult(inst_id, node_id)
  else
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterTalent_Popup_Upgrade")
    if nil == controller then
      flow:OnFlowFinish("UMG_CharacterTalent_Popup_Upgrade not found")
      return
    end
    controller:ShowLevelUpResult(inst_id, node_id, level_before, level_after)
  end
end

function s_CSM_CTS_Data:_TalentLevelUpFlow_WaitLevelUpResultClose(flow, step_name, action_name, inst_id, node_id, level_before, level_after)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
end

function s_CSM_CTS_Data:SetPreviewMaxLevel(value)
  self._is_preview_max_level = value
end

function s_CSM_CTS_Data:GetPreviewMaxLevel()
  return self._is_preview_max_level
end

function s_CSM_CTS_Data:_GetPreviewNodeLevel(character_id, node_id)
  if self._is_preview_max_level then
    return self._talent_data_system:GetNodeMaxLevelFromTable(character_id, node_id)
  end
  return 0
end

function s_CSM_CTS_Data:GetNodeLevel(character_data, node_id)
  if character_data:IsPreviewData() then
    return self:_GetPreviewNodeLevel(character_data.character_id, node_id)
  end
  return self._talent_data_system:GetNodeLevel(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:GetNodeLevelDetails(character_data, node_id)
  if character_data:IsPreviewData() then
    return self:_GetPreviewNodeLevel(character_data.character_id, node_id), 0
  end
  return self._talent_data_system:GetNodeLevelDetails(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:GetNodeSkillLevel(character_data, node_id)
  if character_data:IsPreviewData() then
    local node_level = self:_GetPreviewNodeLevel(character_data.character_id, node_id)
    return self._talent_data_system:GetNodeSkillLevelFromTable(character_data.character_id, node_id, node_level)
  end
  return self._talent_data_system:GetNodeSkillLevel(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:IsNodeUnlock(character_data, node_id)
  if character_data:IsPreviewData() then
    return self:_GetPreviewNodeLevel(character_data.character_id, node_id) > 0
  end
  return self._talent_data_system:IsNodeUnlock(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:IsNodeMaxLevel(character_data, node_id)
  if character_data:IsPreviewData() then
    return self._is_preview_max_level
  end
  return self._talent_data_system:IsNodeMaxLevel(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:IsNodeCanLevelUp(character_data, node_id)
  if character_data:IsPreviewData() then
    return false
  end
  return self._talent_data_system:IsNodeCanLevelUp(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:IsNodeLevelUpCostEnough(character_data, node_id)
  if character_data:IsPreviewData() then
    return false
  end
  return self._talent_data_system:IsNodeLevelUpCostEnough(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:GetNodeLevelUpCost(character_data, node_id, level)
  if character_data:IsPreviewData() then
    return nil, nil
  end
  return self._talent_data_system:GetNodeLevelUpCost(character_data.inst_id, node_id, level)
end

function s_CSM_CTS_Data:IsNodeParentUnlock(character_data, node_id)
  if character_data:IsPreviewData() then
    return self._is_preview_max_level
  end
  return self._talent_data_system:IsNodeParentUnlock(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:IsNodeUnlockLevelEnough(character_data, node_id)
  if character_data:IsPreviewData() then
    return self._is_preview_max_level
  end
  return self._talent_data_system:IsNodeUnlockLevelEnough(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:IsNodeUpgradeBreakLevelEnough(character_data, node_id)
  if character_data:IsPreviewData() then
    return self._is_preview_max_level
  end
  return self._talent_data_system:IsNodeUpgradeBreakLevelEnough(character_data.inst_id, node_id)
end

function s_CSM_CTS_Data:GetNodeUnlockCount(character_data, node_id)
  if character_data:IsPreviewData() then
    if self._is_preview_max_level then
      return self._talent_data_system:GetNodeTotalCountByCharacterFromTable(character_data.character_id)
    end
    return 0
  end
  return self._talent_data_system:GetNodeUnlockCount(character_data.inst_id)
end

function s_CSM_CTS_Data:ChooseNodeToUnlock(character_data)
  if character_data:IsPreviewData() then
    return 0
  end
  return self._talent_data_system:ChooseNodeToUnlock(character_data.inst_id)
end

function s_CSM_CTS_Data:GetNodeDisplayLevel(character_data, node_id)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return nil
  end
  if training_module.PlayerDetailData:IsSkillTalentNodeFromTable(character_data.character_id, node_id) then
    local level = self:GetNodeSkillLevel(character_data, node_id)
    return level
  else
    return self:GetNodeLevel(character_data, node_id)
  end
end

function s_CSM_CTS_Data:GetNodeDisplayUnlockCount(character_data)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return 0
  end
  local template_id = training_module.PlayerDetailData:GetCharacterTalentTemplateIDFromTable(character_data.character_id)
  if nil == template_id then
    return 0
  end
  local P_TalentNodeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TalentNodeTable)
  if nil == P_TalentNodeTable then
    return 0
  end
  local count = 0
  for _, row in pairs(P_TalentNodeTable) do
    if row.TemplateID == template_id then
      local level = self:GetNodeDisplayLevel(character_data, row.NodeID)
      if nil ~= level and level > 0 then
        count = count + 1
      end
    end
  end
  return count
end

function s_CSM_CTS_Data:GetSkillNodeIDList(character_data)
  if nil == character_data then
    _SP.Logger.LogError("s_CSM_CTS_Data:GetSkillNodeIDList: Parameter character data is nil !")
    return nil
  end
  if nil == self._talent_data_system then
    _SP.Logger.LogError("s_CSM_CTS_Data:GetSkillNodeIDList: Talent data system not found")
    return nil
  end
  local list = self._talent_data_system:GetCharacterSkillIDList(character_data.character_id, nil, true)
  if nil == list then
    return nil
  end
  if character_data:IsPreviewData() then
    for index, skill_id in ipairs(list) do
      list[index] = self._talent_data_system:GetNodeIDBySkillIDFromTable(character_data.character_id, skill_id)
    end
  else
    for index, skill_id in ipairs(list) do
      list[index] = self._talent_data_system:GetNodeIDBySkillID(character_data.inst_id, skill_id)
    end
  end
  return list
end

function s_CSM_CTS_Data:IsSkillHasDetails(character_data, node_id)
  if self._talent_data_system == nil then
    _SP.Logger.LogError("s_CSM_CTS_Data:IsSkillHasDetails: Talent data system not found")
    return false
  end
  if not self._talent_data_system:IsSkillNodeFromTable(character_data.character_id, node_id) then
    return false
  end
  local skill_id = self._talent_data_system:GetNodeSkillIDFromTable(character_data.character_id, node_id)
  if nil == skill_id then
    return false
  end
  local skill_template_data = self._talent_data_system:GetSkillGrowthTemplateData(skill_id)
  if nil == skill_template_data then
    return false
  end
  return nil ~= skill_template_data.DetailsList
end

function s_CSM_CTS_Data:GetSkillDetails(character_data, node_id, level)
  if self._talent_data_system == nil then
    _SP.Logger.LogError("s_CSM_CTS_Data:GetSkillDetails: Talent data system not found")
    return nil
  end
  local skill_id = self._talent_data_system:GetNodeSkillIDFromTable(character_data.character_id, node_id)
  if nil == skill_id then
    return nil
  end
  local skill_template_data = self._talent_data_system:GetSkillGrowthTemplateData(skill_id)
  if nil == skill_template_data then
    return nil
  end
  if nil == skill_template_data.DetailsList then
    return nil
  end
  if nil == level then
    local skill_level = self:GetNodeSkillLevel(character_data, node_id)
    if nil == skill_level then
      return nil
    end
    level = skill_level
  end
  local skill_details_list = {}
  for _, skill_details_template_data in ipairs(skill_template_data.DetailsList) do
    if nil ~= skill_details_template_data.LevelToValues[level] then
      skill_details_list[#skill_details_list + 1] = {
        name = _SP.MultiLanguageManager:GetLanguageTransData(skill_details_template_data.Name),
        value = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(skill_details_template_data.Format), table.unpack(skill_details_template_data.LevelToValues[level]))
      }
    end
  end
  return skill_details_list
end

function s_CSM_CTS_Data:GetNodeLevelUpDifference(inst_id, node_id, level_before, level_after)
  if self._talent_data_system == nil then
    _SP.Logger.LogError("s_CSM_CTS_Data:GetNodeLevelUpDifference: Talent data system not found")
    return nil
  end
  if self._talent_data_system:IsSkillNode(inst_id, node_id) then
    local skill_id = self._talent_data_system:GetNodeSkillID(inst_id, node_id)
    if nil == skill_id then
      return nil
    end
    local skill_template_data = self._talent_data_system:GetSkillGrowthTemplateData(skill_id)
    if nil == skill_template_data then
      return nil
    end
    if nil == skill_template_data.DetailsList then
      return nil
    end
    local diff_list
    for _, skill_details_template_data in ipairs(skill_template_data.DetailsList) do
      if nil ~= skill_details_template_data.LevelToValues[level_before] and nil ~= skill_details_template_data.LevelToValues[level_after] then
        local format_str = _SP.MultiLanguageManager:GetLanguageTransData(skill_details_template_data.Format)
        local before = _SP.LocalizeUtil.FormatText(format_str, table.unpack(skill_details_template_data.LevelToValues[level_before]))
        local after = _SP.LocalizeUtil.FormatText(format_str, table.unpack(skill_details_template_data.LevelToValues[level_after]))
        if before ~= after then
          if nil == diff_list then
            diff_list = {}
          end
          diff_list[#diff_list + 1] = {
            title = _SP.MultiLanguageManager:GetLanguageTransData(skill_details_template_data.Name),
            before = before,
            after = after
          }
        end
      end
    end
    return diff_list
  elseif self._talent_data_system:IsAttributeNode(inst_id, node_id) then
    local attr_display_data = self._talent_data_system:GetNodeAttributeDisplayData(inst_id, node_id)
    return nil ~= attr_display_data and {
      {
        title = attr_display_data.ShowName,
        icon = attr_display_data:GetIconPath(),
        before = attr_display_data.GetOutsideAttributeValueString(attr_display_data.ID, 0),
        after = attr_display_data.Value
      }
    } or nil
  end
  return nil
end

function s_CSM_CTS_Data:GetNodeParentList(inst_id, node_id)
  if self._talent_data_system == nil then
    _SP.Logger.LogError("s_CSM_CTS_Data:GetNodeParentList: Talent data system not found")
    return nil
  end
  return self._talent_data_system:GetNodeParentList(inst_id, node_id)
end

function s_CSM_CTS_Data:EnterLevelUpFlow(inst_id, node_id)
  if self._talent_level_up_flow == nil then
    _SP.Logger.LogError("s_CSM_CTS_Data:EnterLevelUpFlow: Level up flow not found")
    return
  end
  self._talent_level_up_flow:Execute(inst_id, node_id)
end

function s_CSM_CTS_Data:OnLevelUpResultOpen()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CTS_Data:OnLevelUpResultOpen")
  if self._talent_level_up_flow ~= nil and self._talent_level_up_flow:IsCurrentStep("WaitLevelUpResultOpen") then
    self._talent_level_up_flow:OnStepFinish("WaitLevelUpResultOpen")
  end
end

function s_CSM_CTS_Data:OnLevelUpResultClose()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CTS_Data:OnLevelUpResultClose")
  if self._talent_level_up_flow ~= nil and self._talent_level_up_flow:IsCurrentStep("WaitLevelUpResultClose") then
    self._talent_level_up_flow:OnStepFinish("WaitLevelUpResultClose")
  end
end

return s_CSM_CTS_Data
