local lt_Common_TaskSystem_Action_OnClusterDestroyed = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnClusterDestroyed:OnConstruct_CallFromBase(ActionConfig, ...)
  self.ClusterID = math.floor(tonumber(ActionConfig.client_param1))
  self.ClusterType = ActionConfig.client_param2 and math.floor(tonumber(ActionConfig.client_param2)) or 2
end

function lt_Common_TaskSystem_Action_OnClusterDestroyed:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnClusterDestroyed:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnClusterDestroyed:StartAction_CallFromBase(...)
  local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
  if nil ~= NPCMonsterModule then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnClusterDestroyed:StartAction_CallFromBase, Start listening to NPCMonsterModule for cluster destroyed events, ClusterID: %q, ClusterType: %q", self.ClusterID, self.ClusterType)
    local bIsInCD = NPCMonsterModule:IsMonsterInCD(self.ClusterID)
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnClusterDestroyed:StartAction_CallFromBase, bIsInCD = %s", tostring(bIsInCD))
    if bIsInCD then
      self:OnActionEnd_Base()
    else
      local CurNum, MaxNum, bStatic = NPCMonsterModule:GetMonsterCountByClusterID(self.ClusterID)
      _SP.Logger.LogWarn(string.format("lt_Common_TaskSystem_Action_OnClusterDestroyed:StartAction_CallFromBase, %d  %d  %d", CurNum, MaxNum, self.ClusterID))
      if 0 == CurNum and not bStatic then
        self:OnActionEnd_Base()
        return
      end
      self.OnClusterDestroyedDelegateHandle = NPCMonsterModule:RegisterOnClusterDestroyed(self, self.OnClusterDestroyed)
      self.OnMonsterInstanceDeadDelegateHandle = NPCMonsterModule:RegisterOnNPCMonsterInstanceDead(self, self.OnNPCMonsterInstanceDead)
    end
  end
end

function lt_Common_TaskSystem_Action_OnClusterDestroyed:OnNPCMonsterInstanceDead(ClusterID)
  if self.ClusterID == ClusterID then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule then
      local CurNum, MaxNum = NPCMonsterModule:GetMonsterCountByClusterID(self.ClusterID)
      if 0 == CurNum then
        NPCMonsterModule:UnRegisterOnNPCMonsterInstanceDead(self.OnMonsterInstanceDeadDelegateHandle)
        self.OnMonsterInstanceDeadDelegateHandle = nil
        self:OnActionEnd_Base()
        return
      end
    end
  end
end

function lt_Common_TaskSystem_Action_OnClusterDestroyed:OnClusterDestroyed(ClusterID, ClusterType)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnClusterDestroyed:OnClusterDestroyed, ClusterID: %q, ClusterType: %q", ClusterID, ClusterType)
  if ClusterID == self.ClusterID and self.ClusterType == ClusterType then
    self:OnActionEnd_Base()
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule and self.OnClusterDestroyedDelegateHandle then
      NPCMonsterModule:UnRegisterOnClusterDestroyed(self.OnClusterDestroyedDelegateHandle)
      self.OnClusterDestroyedDelegateHandle = nil
    end
    if NPCMonsterModule and self.OnMonsterInstanceDeadDelegateHandle then
      NPCMonsterModule:UnRegisterOnNPCMonsterInstanceDead(self.OnMonsterInstanceDeadDelegateHandle)
      self.OnMonsterInstanceDeadDelegateHandle = nil
    end
  end
  if ClusterID == self.ClusterID and self.ClusterType ~= ClusterType then
    _SP.Logger.LogFormat("lt_Common_TaskSystem_Action_OnClusterDestroyed:OnClusterDestroyed, ClusterType does not match, ActionID: %q, ClusterID: %q, ParamClusterType: %q, ClusterType: %q", self.ParentAction.ActionID, ClusterID, self.ClusterType, ClusterType)
  end
end

function lt_Common_TaskSystem_Action_OnClusterDestroyed:OnUnInitialize_CallFromBase()
  if self.OnClusterDestroyedDelegateHandle then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule then
      NPCMonsterModule:UnRegisterOnClusterDestroyed(self.OnClusterDestroyedDelegateHandle)
      self.OnClusterDestroyedDelegateHandle = nil
    end
  end
  if self.OnMonsterInstanceDeadDelegateHandle then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule then
      NPCMonsterModule:UnRegisterOnNPCMonsterInstanceDead(self.OnMonsterInstanceDeadDelegateHandle)
      self.OnMonsterInstanceDeadDelegateHandle = nil
    end
  end
end

return lt_Common_TaskSystem_Action_OnClusterDestroyed
