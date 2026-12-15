local lt_Common_TaskSystem_Action_OnPatrolAssassinated = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnPatrolAssassinated:OnConstruct_CallFromBase(ActionConfig, ...)
  self.ClusterID = math.floor(tonumber(ActionConfig.client_param1))
  self.InstanceID = math.floor(tonumber(ActionConfig.client_param2))
  if ActionConfig.client_param3 then
    self.bAssassinatedStart = math.floor(tonumber(ActionConfig.client_param3))
  end
end

function lt_Common_TaskSystem_Action_OnPatrolAssassinated:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPatrolAssassinated:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPatrolAssassinated:StartAction_CallFromBase(...)
  local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
  if nil ~= NPCMonsterModule then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnPatrolAssassinated:StartAction_CallFromBase, Start listening to NPCMonsterModule for patrol assassinated events")
    _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterAssassinatePostIdle ClusterID:%s, InstanceID:%s  bAssassinatedStart %s", tostring(self.ClusterID), tostring(self.InstanceID), tostring(self.bAssassinatedStart))
    if NPCMonsterModule:IsMonsterInstanceAssassinated(self.ClusterID, self.InstanceID) then
      self:OnActionEnd_Base()
    elseif self.bAssassinatedStart >= 1 then
      self.bRegisteredAssassinateStarted = true
      self.OnPatrolAssassinatedDelegateHandle = NPCMonsterModule:RegisterOnPatrolAssassinateStarted(self, self.OnPatrolAssassinated)
    else
      self.bRegisteredAssassinateStarted = false
      self.OnPatrolAssassinatedDelegateHandle = NPCMonsterModule:RegisterOnPatrolAssassinated(self, self.OnPatrolAssassinated)
    end
  end
end

function lt_Common_TaskSystem_Action_OnPatrolAssassinated:UnRegisterPatrolAssassinatedDelegate(NPCMonsterModule)
  if self.bRegisteredAssassinateStarted then
    NPCMonsterModule:UnRegisterOnPatrolAssassinateStarted(self.OnPatrolAssassinatedDelegateHandle)
  else
    NPCMonsterModule:UnRegisterOnPatrolAssassinated(self.OnPatrolAssassinatedDelegateHandle)
  end
  self.OnPatrolAssassinatedDelegateHandle = nil
end

function lt_Common_TaskSystem_Action_OnPatrolAssassinated:OnPatrolAssassinated(ClusterID, InstanceID)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OnPatrolAssassinated:OnPatrolAssassinated")
  if ClusterID == self.ClusterID and InstanceID == self.InstanceID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnPatrolAssassinated:OnPatrolAssassinated Success")
    self:OnActionEnd_Base()
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule and self.OnPatrolAssassinatedDelegateHandle then
      self:UnRegisterPatrolAssassinatedDelegate(NPCMonsterModule)
    end
  end
end

function lt_Common_TaskSystem_Action_OnPatrolAssassinated:OnUnInitialize_CallFromBase()
  if self.OnPatrolAssassinatedDelegateHandle then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule then
      self:UnRegisterPatrolAssassinatedDelegate(NPCMonsterModule)
    end
  end
end

return lt_Common_TaskSystem_Action_OnPatrolAssassinated
