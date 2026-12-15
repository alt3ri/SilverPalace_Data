local lt_CSM_TN_StepTarget_PatrolMonsterKilledCount = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskNav/StepTarget/lt_CSM_TN_StepTarget_Base")

function lt_CSM_TN_StepTarget_PatrolMonsterKilledCount:OnConstruct_CallFromBase(StepTargetUIConfig)
  self.ClusterIDList = {}
  self.ClusterMonsterCountMap = {}
  if StepTargetUIConfig and StepTargetUIConfig.ParamList1 then
    for _, ClusterID_String in ipairs(StepTargetUIConfig.ParamList1) do
      local ClusterID = tonumber(ClusterID_String)
      if ClusterID then
        table.insert(self.ClusterIDList, ClusterID)
      end
    end
  elseif StepTargetUIConfig and not StepTargetUIConfig.ParamList1 and self.TaskType and self.StepID then
    local StepConfig = self.ParentSystem:GetStepConfig(self.TaskType, self.StepID)
    if StepConfig and StepConfig.actions then
      for _, ActionID in pairs(StepConfig.actions) do
        local ActionConfig = self.ParentSystem:GetActionConfig(ActionID)
        if ActionConfig and ActionConfig.target_type == 1013 and ActionConfig.client_param1 then
          local ClusterID = tonumber(ActionConfig.client_param1)
          if ClusterID then
            table.insert(self.ClusterIDList, ClusterID)
          end
        end
      end
    end
  end
  self.CurProgress = 0
  self.MaxProgress = 0
  self.NPCMonsterModule = self:GetOtherSubModule("NPCMonster")
  if not self.NPCMonsterModule then
    return
  end
  self.OnClusterMonsterCountChangedHandle = self.NPCMonsterModule:RegisterOnNPCMonsterInstanceDead(self, self.OnClusterMonsterCountChanged)
  self.OnOnClusterDestroyedHandle = self.NPCMonsterModule:RegisterOnClusterDestroyed(self, self.OnClusterMonsterDestroyed)
  for _, ClusterID in ipairs(self.ClusterIDList) do
    local CurNum, MaxNum = self.NPCMonsterModule:GetMonsterCountByClusterID(ClusterID)
    local LeftCount = MaxNum - CurNum
    if LeftCount < 0 then
      _SP.Logger.LogWarn("lt_CSM_TN_StepTarget_PatrolMonsterKilledCount:OnConstruct_CallFromBase LeftCount < 0")
    end
    self.CurProgress = self.CurProgress + LeftCount
    self.MaxProgress = self.MaxProgress + MaxNum
    self.ClusterMonsterCountMap[ClusterID] = LeftCount
  end
  local TransID
  if StepTargetUIConfig and StepTargetUIConfig.ParamList2 then
    TransID = tonumber(StepTargetUIConfig.ParamList2[1])
  end
  local TargetInfo = {
    TransID = TransID,
    CurProgress = self.CurProgress,
    MaxProgress = self.MaxProgress
  }
  self.TargetInfo = TargetInfo
  self.TargetIndex = self:AddTargetInfo(TargetInfo)
end

function lt_CSM_TN_StepTarget_PatrolMonsterKilledCount:OnDestruct_CallFromBase()
  if self.OnClusterMonsterCountChangedHandle then
    self.NPCMonsterModule:UnRegisterOnNPCMonsterInstanceDead(self.OnClusterMonsterCountChangedHandle)
    self.OnClusterMonsterCountChangedHandle = nil
  end
  if self.OnOnClusterDestroyedHandle then
    self.NPCMonsterModule:UnRegisterOnClusterDestroyed(self.OnOnClusterDestroyedHandle)
    self.OnOnClusterDestroyedHandle = nil
  end
end

function lt_CSM_TN_StepTarget_PatrolMonsterKilledCount:OnClusterMonsterCountChanged(ClusterID)
  if not self.ClusterMonsterCountMap[ClusterID] then
    return
  end
  local CurNum, MaxNum = self.NPCMonsterModule:GetMonsterCountByClusterID(ClusterID)
  local LeftCount = MaxNum - CurNum
  if LeftCount < 0 then
    _SP.Logger.LogWarn("lt_CSM_TN_StepTarget_PatrolMonsterKilledCount:OnConstruct_CallFromBase LeftCount < 0")
  end
  self.CurProgress = self.CurProgress - self.ClusterMonsterCountMap[ClusterID]
  self.CurProgress = self.CurProgress + LeftCount
  self.ClusterMonsterCountMap[ClusterID] = LeftCount
  self:SetTargetProgress(self.TargetIndex, self.CurProgress)
end

function lt_CSM_TN_StepTarget_PatrolMonsterKilledCount:OnClusterMonsterDestroyed(ClusterID)
  if not self.ClusterMonsterCountMap[ClusterID] then
    return
  end
  local CurNum, MaxNum = self.NPCMonsterModule:GetMonsterCountByClusterID(ClusterID)
  self.CurProgress = self.CurProgress - self.ClusterMonsterCountMap[ClusterID]
  self.CurProgress = self.CurProgress + MaxNum
  self.ClusterMonsterCountMap[ClusterID] = MaxNum
  self:SetTargetProgress(self.TargetIndex, self.CurProgress)
end

function lt_CSM_TN_StepTarget_PatrolMonsterKilledCount:OnTargetInfoListRebuilt_CallFromBase()
  if self.TargetInfo then
    self.TargetIndex = self:GetTargetIndexByTargetInfo(self.TargetInfo)
  end
end

return lt_CSM_TN_StepTarget_PatrolMonsterKilledCount
