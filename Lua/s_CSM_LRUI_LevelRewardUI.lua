local s_CSM_LRUI_LevelRewardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_LRUI_LevelRewardUI:OnConstruct()
  self.BreakthroughTaskRewardDataMap = {}
end

function s_CSM_LRUI_LevelRewardUI:OnInitialize()
  self.LevelRewardModule = self:GetOtherSubModule("LevelReward")
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  self.TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem") or nil
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function s_CSM_LRUI_LevelRewardUI:OnUnInitialize()
  self.LevelRewardModule = nil
  self.TaskInfoSystem = nil
  self.RedDotUIModule = nil
  self.BreakthroughTaskRewardDataMap = {}
end

function s_CSM_LRUI_LevelRewardUI:GetCurFeatureKey()
  return self.SubModuleConfig and self.SubModuleConfig.FeatureKey or nil
end

function s_CSM_LRUI_LevelRewardUI:GetAllLevelRewardData()
  if not self.LevelRewardModule then
    self.LevelRewardModule = self:GetOtherSubModule("LevelReward")
  end
  if not self.LevelRewardModule then
    _SP.Logger.LogWarn("s_CSM_LRUI_LevelRewardUI:GetAllLevelRewardData LevelRewardModule is nil")
    return {}
  end
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig or self.SubModuleConfig
  local LevelRewardUINodeType = SubModuleConfig and SubModuleConfig.LevelRewardUINodeType
  if not LevelRewardUINodeType then
    _SP.Logger.LogWarn("s_CSM_LRUI_LevelRewardUI:GetAllLevelRewardData LevelRewardUINodeType is nil")
    return {}
  end
  local RedDotConfigType = SubModuleConfig and SubModuleConfig.RedDotConfigType
  if not RedDotConfigType then
    _SP.Logger.LogWarn("s_CSM_LRUI_LevelRewardUI:GetAllLevelRewardData RedDotConfigType is nil")
  end
  local LevelRewardUIDataList = {}
  local LevelRewardDataList = self.LevelRewardModule:GetAllLevelRewardData()
  for _, LevelRewardData in ipairs(LevelRewardDataList or {}) do
    local LevelRewardUIData = _SP.DeepCopyTable(LevelRewardData, {})
    LevelRewardUIData.NodeType = LevelRewardUINodeType.LevelReward
    LevelRewardUIData.bMilestone = false
    LevelRewardUIData.RequiredWorldLevel = 0
    LevelRewardUIData.BreakthroughTaskID = 0
    LevelRewardUIData.BreakthroughDesc = nil
    LevelRewardUIData.BreakthroughSwitcherIndex = nil
    LevelRewardUIData.RedDotConfigType = RedDotConfigType
    LevelRewardUIData.DynamicId = LevelRewardData.Level
    LevelRewardUIData.bRedDotActive = LevelRewardData.bClaimable
    self:_RefreshLevelRewardNodeRedDot(LevelRewardUIData)
    table.insert(LevelRewardUIDataList, 1, LevelRewardUIData)
    if LevelRewardData.bMilestone then
      table.insert(LevelRewardUIDataList, 1, {
        NodeType = LevelRewardUINodeType.Breakthrough,
        Level = LevelRewardData.Level,
        Desc = _SP.DeepCopyTable(LevelRewardData.BreakthroughDesc or {}, {}),
        RewardDatas = self:_GetBreakthroughTaskRewardDatas(LevelRewardData.BreakthroughTaskID),
        bMilestone = true,
        RequiredWorldLevel = LevelRewardData.RequiredWorldLevel,
        BreakthroughTaskID = LevelRewardData.BreakthroughTaskID,
        BreakthroughSwitcherIndex = LevelRewardData.BreakthroughSwitcherIndex,
        bRedDotActive = false
      })
    end
  end
  return LevelRewardUIDataList
end

function s_CSM_LRUI_LevelRewardUI:_RefreshLevelRewardNodeRedDot(InLevelRewardUIData)
  if not self.RedDotUIModule or not InLevelRewardUIData.RedDotConfigType then
    return
  end
  self.RedDotUIModule:AddDynamicRedDotNode(InLevelRewardUIData.RedDotConfigType, InLevelRewardUIData.DynamicId)
  self.RedDotUIModule:SetRedDotActive(InLevelRewardUIData.RedDotConfigType, InLevelRewardUIData.DynamicId, InLevelRewardUIData.bRedDotActive, "s_CSM_LRUI_LevelRewardUI:_RefreshLevelRewardNodeRedDot")
end

function s_CSM_LRUI_LevelRewardUI:_GetBreakthroughTaskRewardDatas(InTaskID)
  local TaskID = tonumber(InTaskID) or 0
  if TaskID <= 0 then
    _SP.Logger.LogWarn("s_CSM_LRUI_LevelRewardUI:_GetBreakthroughTaskRewardDatas Invalid TaskID:%d", TaskID)
    return {}
  end
  local CachedRewardDatas = self.BreakthroughTaskRewardDataMap[TaskID]
  if CachedRewardDatas then
    return _SP.DeepCopyTable(CachedRewardDatas, {})
  end
  if not self.TaskInfoSystem then
    local TaskModule = self:GetOtherSubModule("GameTaskSystem")
    self.TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem") or nil
  end
  if not self.TaskInfoSystem then
    _SP.Logger.LogWarn("s_CSM_LRUI_LevelRewardUI:_GetBreakthroughTaskRewardDatas TaskInfoSystem is nil, TaskID:%d", TaskID)
    return {}
  end
  local TaskUIConfig = self.TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID)
  if not TaskUIConfig then
    _SP.Logger.LogCfgError("C_TaskUITable", TaskID, nil, "s_CSM_LRUI_LevelRewardUI:_GetBreakthroughTaskRewardDatas Task UI config not found")
    return {}
  end
  local RewardItems = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id)
  if not RewardItems then
    return {}
  end
  local RewardDatas = {}
  for _, RewardInfo in ipairs(RewardItems) do
    local RewardParams = _SP.SPUtil.split(RewardInfo, "=")
    RewardDatas[#RewardDatas + 1] = {
      ItemID = tonumber(RewardParams[1]),
      ItemCount = tonumber(RewardParams[2])
    }
  end
  self.BreakthroughTaskRewardDataMap[TaskID] = RewardDatas
  return _SP.DeepCopyTable(RewardDatas, {})
end

function s_CSM_LRUI_LevelRewardUI:GM_PrintAllLevelRewardUIData()
  local LevelRewardUIDataList = self:GetAllLevelRewardData()
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig or self.SubModuleConfig
  local NodeTypeTextMap = SubModuleConfig and SubModuleConfig.LevelRewardUINodeTypeTextMap or {}
  _SP.Logger.LogFormat("s_CSM_LRUI_LevelRewardUI:GM_PrintAllLevelRewardUIData ==================== BEGIN Total:%d ====================", #LevelRewardUIDataList)
  for Index, LevelRewardUIData in ipairs(LevelRewardUIDataList) do
    local DescTextList = {}
    for _, DescID in ipairs(LevelRewardUIData.Desc or {}) do
      DescTextList[#DescTextList + 1] = tostring(DescID)
    end
    local RewardTextList = {}
    for _, RewardData in ipairs(LevelRewardUIData.RewardDatas or {}) do
      RewardTextList[#RewardTextList + 1] = string.format("%dx%d", RewardData.ItemID or 0, RewardData.ItemCount or 0)
    end
    _SP.Logger.LogFormat("s_CSM_LRUI_LevelRewardUI:GM_PrintAllLevelRewardUIData [%02d/%02d] Type=%s | Lv=%d | World=%d | Task=%d | Desc=%s | Rewards=%s | RedDot=%s/%s/%s", Index, #LevelRewardUIDataList, NodeTypeTextMap[LevelRewardUIData.NodeType] or "Invalid", LevelRewardUIData.Level or 0, LevelRewardUIData.RequiredWorldLevel or 0, LevelRewardUIData.BreakthroughTaskID or 0, #DescTextList > 0 and table.concat(DescTextList, ",") or "empty", #RewardTextList > 0 and table.concat(RewardTextList, ",") or "empty", tostring(LevelRewardUIData.RedDotConfigType or 0), tostring(LevelRewardUIData.DynamicId or 0), tostring(LevelRewardUIData.bRedDotActive))
  end
  _SP.Logger.LogFormat("s_CSM_LRUI_LevelRewardUI:GM_PrintAllLevelRewardUIData ===================== END Total:%d =====================", #LevelRewardUIDataList)
end

return s_CSM_LRUI_LevelRewardUI
