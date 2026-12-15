local SM_BW_NPCMonster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_NPCMonster.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCMonster/SMC_BW_NPCMonster"):New()
SM_BW_NPCMonster.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCMonster/SL_BW_NPCMonster"):New()

function SM_BW_NPCMonster:OnConstruct(MainModuleConfig)
end

function SM_BW_NPCMonster:OnInitialize(MainModuleConfig)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.NPCMonsterEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, self, self.OnNPCMonsterStateChanged)
  end
end

function SM_BW_NPCMonster:OnNPCMonsterStateChanged(bDisable)
  if bDisable then
    self:OnPauseNPCMonsters()
  else
    self:OnContinueNPCMonsters()
  end
end

function SM_BW_NPCMonster:IsMonsterInCD(ClusterID)
  return self:GetSubModuleSystem("NPCMonster_ServerData"):IsMonsterInCD(ClusterID)
end

function SM_BW_NPCMonster:OnUnInitialize()
  if self.NPCMonsterEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.NPCMonsterEnableHandle)
    self.NPCMonsterEnableHandle = nil
  end
end

function SM_BW_NPCMonster:GetClusterInfoByInstanceID(NPCID)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetClusterInfoByInstanceID(NPCID)
end

function SM_BW_NPCMonster:GetClusterTransform(ClusterID)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetClusterTransform(ClusterID)
end

function SM_BW_NPCMonster:GetNPCAlertValue(NPCInstanceID)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetNPCAlertValue(NPCInstanceID)
end

function SM_BW_NPCMonster:GetNPCBBValueAsBool(InstanceID, KeyName)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetNPCBBValueAsBool(InstanceID, KeyName)
end

function SM_BW_NPCMonster:GetNPCBBValueAsFloat(InstanceID, KeyName)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetNPCBBValueAsFloat(InstanceID, KeyName)
end

function SM_BW_NPCMonster:NeedAutoTickSystem()
  return true
end

function SM_BW_NPCMonster:RegisterOnClusterDestroyed(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnClusterDestroyedDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnClusterDestroyed(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnClusterDestroyedDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:RegisterOnClusterEnterBattle(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnClusterEnterBattleDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnClusterEnterBattle(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnClusterEnterBattleDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:RegisterOnPatrolAssassinated(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnPatrolAssassinatedDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnPatrolAssassinated(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnPatrolAssassinatedDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:RegisterOnPatrolAssassinateStarted(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnPatrolAssassinateStartedDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnPatrolAssassinateStarted(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnPatrolAssassinateStartedDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:RegisterOnNPCMonsterInstanceDead(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterInstanceDeadDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnNPCMonsterInstanceDead(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterInstanceDeadDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:RegisterOnClusterStateChanged(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnClusterStateChangedDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnClusterStateChanged(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnClusterStateChangedDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:OnPauseNPCMonsters()
  self:GetSubModuleSystem("NPCMonsterManager"):OnPauseNPCMonsters()
end

function SM_BW_NPCMonster:OnContinueNPCMonsters()
  self:GetSubModuleSystem("NPCMonsterManager"):OnContinueNPCMonsters()
end

function SM_BW_NPCMonster:AddDungeonCluster(ClusterID)
  self:GetSubModuleSystem("NPCMonsterManager"):AddDungeonCluster(ClusterID)
end

function SM_BW_NPCMonster:SetDungeonClusterHidden(ClusterID, bHidden)
  self:GetSubModuleSystem("NPCMonsterManager"):SetDungeonClusterHidden(ClusterID, bHidden)
end

function SM_BW_NPCMonster:RemoveDungeonCluster(ClusterID)
  self:GetSubModuleSystem("NPCMonsterManager"):RemoveDungeonCluster(ClusterID)
end

function SM_BW_NPCMonster:AddTrackableCluster(ClusterID)
  self:GetSubModuleSystem("NPCMonsterManager"):AddTrackableCluster(ClusterID)
end

function SM_BW_NPCMonster:RemoveTrackableCluster(ClusterID)
  self:GetSubModuleSystem("NPCMonsterManager"):RemoveTrackableCluster(ClusterID)
end

function SM_BW_NPCMonster:SetTrackableClusterHidden(ClusterID, bHidden)
  self:GetSubModuleSystem("NPCMonsterManager"):SetTrackableClusterHidden(ClusterID, bHidden)
end

function SM_BW_NPCMonster:GetMonsterIDs(ClusterID, Category, ClusterType)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetMonsterIDs(ClusterID, Category, ClusterType)
end

function SM_BW_NPCMonster:GetMonsterInstanceIDList(ClusterID)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetMonsterInstanceIDList(ClusterID)
end

function SM_BW_NPCMonster:IsMonsterInstanceAssassinated(ClusterID, InstanceID)
  return self:GetSubModuleSystem("NPCMonsterManager"):IsMonsterInstanceAssassinated(ClusterID, InstanceID)
end

function SM_BW_NPCMonster:GetMonsterCountByClusterID(ClusterID)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetMonsterCountByClusterID(ClusterID)
end

function SM_BW_NPCMonster:IsPatrolMonsterExist(ClusterID)
  return self:GetSubModuleSystem("NPCMonsterManager"):IsPatrolMonsterExist(ClusterID)
end

function SM_BW_NPCMonster:RegisterOnPatrolMonsterRefresh(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnPatrolMonsterRefresh:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnPatrolMonsterRefresh(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnPatrolMonsterRefresh:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:GetAssassinatableNPCIDs()
  return self:GetSubModuleSystem("NPCMonsterManager"):GetAssassinatableNPCIDs()
end

function SM_BW_NPCMonster:TriggerMonsterInstanceNextPathPoint(ClusterID, InstanceID)
  _SP.Logger.Log("SM_BW_NPCMonster:TriggerMonsterInstanceNextPathPoint ClusterID:%s, InstanceID:%s", tostring(ClusterID), tostring(InstanceID))
  local EventSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UNPCMonsterEventSystem.StaticClass())
  if EventSystem then
    EventSystem:TriggerMonsterInstanceNextPathPoint(ClusterID, InstanceID)
  else
    _SP.Logger.LogError("SM_BW_NPCMonster:TriggerMonsterInstanceNextPathPoint EventSystem nil ClusterID:%s, InstanceID:%s", tostring(ClusterID), tostring(InstanceID))
  end
end

function SM_BW_NPCMonster:GetMonsterSocketTransformByNPCID(MonsterID, SocketName)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetMonsterSocketTransformByNPCID(MonsterID, SocketName)
end

function SM_BW_NPCMonster:GetBubbleContentIDByWidgetCompID(WidgetCompID)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetBubbleContentIDByWidgetCompID(WidgetCompID)
end

function SM_BW_NPCMonster:GetNPCLevelByWidgetCompID(WidgetCompID)
  return self:GetSubModuleSystem("NPCMonsterManager"):GetNPCLevelByWidgetCompID(WidgetCompID)
end

function SM_BW_NPCMonster:RegisterOnNPCMonsterBehaviorFinished(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterBehaviorFinishedDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnNPCMonsterBehaviorFinished(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterBehaviorFinishedDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:RegisterOnNPCMonsterBehaviorChanged(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterBehaviorChangedDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnNPCMonsterBehaviorChanged(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterBehaviorChangedDelegate:UnRegister(DelegateHandle)
end

function SM_BW_NPCMonster:RegisterOnNPCMonsterSplinePointArrive(DelegateObject, DelegateFunction)
  return self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterSplinePointArriveDelegate:Register(DelegateObject, DelegateFunction)
end

function SM_BW_NPCMonster:UnRegisterOnNPCMonsterSplinePointArrive(DelegateHandle)
  self:GetSubModuleSystem("NPCMonsterManager").OnNPCMonsterSplinePointArriveDelegate:UnRegister(DelegateHandle)
end

return SM_BW_NPCMonster
