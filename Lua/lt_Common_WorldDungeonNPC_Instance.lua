local lt_Common_WorldDungeonNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")

function lt_Common_WorldDungeonNPC_Instance:Construct()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:Construct, ID=%d, DungeonID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0))
  self.RepeatableDungeonSystemModule = self.ParentSystem:GetOtherSubModule("RepeatableDungeonSystem")
  self.bDungeonClusterLoaded = nil
  self.RewardObjectLoadOver = false
  self.DisplayObjectLoadOver = false
  self.bHaveReward = false
  self.OnCharacterTransformUpdateHandle = nil
  self.bIsInRecoverDis = false
  self.bRewardNavigationPointSet = false
  self.WorldDungeonHide = false
  self.NPCIconHideSources = {}
  if self.TemplateData.DungeonID and self.TemplateData.DungeonID > 0 then
    self.DungeonBattleInfo = self.ParentSystem:GetBattleInfoByDungeonID(self.TemplateData.DungeonID)
    if nil == self.DungeonBattleInfo then
      _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:Construct, ID=%d, DungeonID=%d, DungeonBattleInfo is miss", self.ID, self.TemplateData.DungeonID))
      return
    end
  end
  if self.TemplateData.DungeonGroupID and self.TemplateData.DungeonGroupID > 0 then
    local Config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCConfig)[1]
    self.HideStates = {}
    if Config and Config.HideStates then
      for _, State in ipairs(Config.HideStates) do
        self.HideStates[State] = true
      end
    end
    self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
    local bWorldStateHide = self:IsWorldStateNeedHide()
    self:SetHide(self:CheckRewardState() or bWorldStateHide)
    if self.TemplateData.DisplayEntityID and self.TemplateData.DisplayEntityID > 0 then
      self:CreateDisplayObject()
    end
    if self.TemplateData.DungeonClusterID and self.TemplateData.DungeonClusterID > 0 then
      self:AddOrRemoveDungeonCluster(true)
    end
  end
end

function lt_Common_WorldDungeonNPC_Instance:Activate()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:Activate, ID=%d, DungeonID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0))
  if self.Active == true then
    return
  end
  if self.DestroyRewardTickHandle then
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:Activate, ID=%d, DungeonGroupID=%d, DestroyRewardTickHandle still exists, force unregister", self.ID, self.TemplateData.DungeonGroupID or 0))
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.DestroyRewardTickHandle)
    self.DestroyRewardTickHandle = nil
  end
  local WorldDungeonGameplayModule = self.ParentSystem:GetOtherSubModule("WorldDungeonGameplayModule")
  if not WorldDungeonGameplayModule then
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:Activate, ID=%d, WorldDungeonGameplayModule is nil", self.ID))
    return
  end
  if self.TemplateData.DungeonID and self.TemplateData.DungeonID > 0 then
    self.OnZombieWaveStartHandle = WorldDungeonGameplayModule:RegisterOnZombieWaveDungeonStart(self, self.OnZombieWaveDungeonStart)
    self.OnZombieWaveEndHandle = WorldDungeonGameplayModule:RegisterOnZombieWaveDungeonEnd(self, self.OnZombieWaveDungeonEnd)
    self:SetZombieWaveNPCHide(false)
    if self.DungeonBattleInfo then
      local BattleAreaModule = self.ParentSystem:GetBattleAreaModule()
      if nil == BattleAreaModule then
        _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:Activate, ID=%d, DungeonID=%d, BattleAreaModule is invalid", self.ID, self.TemplateData.DungeonID))
        return
      end
      BattleAreaModule:CreateBattleAreaForDungeon(self.DungeonBattleInfo.BattleAreaID, self.DungeonBattleInfo.BattleFieldID)
    end
  end
  self.SystemStateObserver = self.ParentSystem:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.DungeonNPCEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DungeonNPC, self, self.OnDungeonNPCEnableStateChanged)
  end
  if self.TemplateData.DungeonGroupID and self.TemplateData.DungeonGroupID > 0 then
    self.OnWorldRepeatableDungeonStartHandle = WorldDungeonGameplayModule:RegisterOnWorldRepeatableDungeonStart(self, self.OnDungeonBattleStart)
    self.OnWorldRepeatableDungeonEndHandle = WorldDungeonGameplayModule:RegisterOnWorldRepeatableDungeonEnd(self, self.OnDungeonBattleEnd)
  end
  self.Active = true
end

function lt_Common_WorldDungeonNPC_Instance:OnDungeonNPCEnableStateChanged(bDisable)
  if not self.TemplateData then
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonNPCEnableStateChanged, TemplateData == nil"))
    return
  end
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonNPCEnableStateChanged, ID=%d, DungeonID=%d, DungeonGroupID=%d, bDisable=%s", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0, tostring(bDisable)))
  if self.TemplateData.DungeonID and self.TemplateData.DungeonID > 0 then
    self:SetZombieWaveNPCHide(bDisable)
  elseif self.TemplateData.DungeonGroupID and self.TemplateData.DungeonGroupID > 0 then
    self:SetHide(bDisable)
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnWorldStateChange(FromWorldState, ToWorldState)
  if self.bSelfBattle or self.bHaveReward then
    self:SetNPCIconHideBySource("WorldState", false)
    return
  end
  local FightState = {
    UE.EWorldState.EWS_PostFight,
    UE.EWorldState.EWS_Fight,
    UE.EWorldState.EWS_PreFight
  }
  local Fighting = false
  for _, WorldState in ipairs(FightState) do
    if _SP.WorldStateSystem:IsContainsTargetState(WorldState) then
      Fighting = true
      break
    end
  end
  if Fighting then
    self:SetHide(true)
    self:SetNPCIconHideBySource("WorldState", true)
    return
  else
    self:SetHide(false)
    self:SetNPCIconHideBySource("WorldState", false)
  end
  if ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnWorldStateChange, ID=%d  hide true", self.ID))
    self:SetHide(true)
  else
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnWorldStateChange, ID=%d  hide false", self.ID))
    self:SetHide(false)
  end
end

function lt_Common_WorldDungeonNPC_Instance:IsWorldStateNeedHide()
  local FightState = {
    UE.EWorldState.EWS_PostFight,
    UE.EWorldState.EWS_Fight,
    UE.EWorldState.EWS_PreFight
  }
  for _, WorldState in ipairs(FightState) do
    if _SP.WorldStateSystem:IsContainsTargetState(WorldState) then
      return true
    end
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Dialogue then
    return true
  end
  return false
end

function lt_Common_WorldDungeonNPC_Instance:OnZombieWaveDungeonStart(DungeonID)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnZombieWaveDungeonStart, ID=%d, self.DungeonID=%d, EventDungeonID=%d", self.ID, self.TemplateData.DungeonID or 0, DungeonID or 0))
  if DungeonID ~= self.TemplateData.DungeonID then
    return
  end
  self.bSelfBattle = true
end

function lt_Common_WorldDungeonNPC_Instance:OnZombieWaveDungeonEnd(DungeonID, Result)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnZombieWaveDungeonEnd, ID=%d, self.DungeonID=%d, EventDungeonID=%d, Result=%s", self.ID, self.TemplateData.DungeonID or 0, DungeonID or 0, tostring(Result)))
  if DungeonID ~= self.TemplateData.DungeonID then
    return
  end
  if self.bSelfBattle and self.InteractingObjectHandle then
    self.bSelfBattle = false
    self.InteractingObjectHandle:SetInteractingObjectActive()
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnDungeonClusterLoaded(ClusterID, ClusterType, State, Category)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonClusterLoaded, ClusterID = %d Is Loaded  Type = %d  State = %d", ClusterID, ClusterType, State))
  if ClusterID == self.TemplateData.DungeonClusterID and 3 == State and 3 == ClusterType then
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonClusterLoaded, DungeonGroupID = %d Is Loaded", self.TemplateData.DungeonGroupID))
    self.bDungeonClusterLoaded = true
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule and self.OnDungeonClusterLoadedHandle then
      NPCMonsterModule:UnRegisterOnClusterStateChanged(self.OnDungeonClusterLoadedHandle)
      self.OnDungeonClusterLoadedHandle = nil
    end
  end
end

function lt_Common_WorldDungeonNPC_Instance:IsDungeonClusterLoaded()
  if not self.TemplateData.DungeonClusterID or self.TemplateData.DungeonClusterID <= 0 then
    return true
  end
  return self.bDungeonClusterLoaded == true
end

function lt_Common_WorldDungeonNPC_Instance:CreateDisplayObject()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:CreateDisplayObject, ID=%d, DungeonGroupID=%d, DisplayEntityID=%d", self.ID, self.TemplateData.DungeonGroupID or 0, self.TemplateData.DisplayEntityID or 0))
  local InteractingSubModule = self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    local InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
    if nil == InteractingSystem then
      _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:CreateDisplayObject, ID=%d, DungeonGroupID=%d, InteractingLoadSystem is nil", self.ID, self.TemplateData.DungeonGroupID or 0))
      return
    end
    local LoadingHandle = InteractingSystem:LoadInteractingObject(self.TemplateData.DisplayEntityID, "DisplayObject")
    LoadingHandle.OnLoadingOver:Bind(self, self.OnDisplayObjectLoadOver)
    self.DisplayObjectLoadingHanlde = LoadingHandle
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnDisplayObjectLoadOver()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDisplayObjectLoadOver, ID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonGroupID or 0))
  if self.DisplayObjectLoadingHanlde == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:OnDisplayObjectLoadOver, ID=%d, DungeonGroupID=%d, DisplayObjectLoadingHanlde is nil", self.ID, self.TemplateData.DungeonGroupID or 0))
    return
  end
  self.DisplayObjectLoadingHanlde.OnLoadingOver:UnBind()
  self.DisplayObjectLoadOver = true
  if not self.ObjectCreateTickHandle then
    self.ObjectCreateTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnObjectCreateTick)
  end
end

function lt_Common_WorldDungeonNPC_Instance:CheckRewardState()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:CheckRewardState, ID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonGroupID or 0))
  if self.RepeatableDungeonSystemModule then
    local PendingRewardList = self.RepeatableDungeonSystemModule:GetPendingRewardWorldDungeon()
    for _, DungeonID in ipairs(PendingRewardList) do
      local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
      if DungeonData and DungeonData.DungeonGroupID == self.TemplateData.DungeonGroupID then
        self.BattleDungeonID = DungeonID
        self.bHaveReward = true
        self.InstanceData.StartState = 5
        _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:CheckRewardState, ID=%d, DungeonGroupID=%d, HavePendingReward DungeonID=%d", self.ID, self.TemplateData.DungeonGroupID or 0, DungeonID))
        self:CreateRewardInteractingObject(DungeonID)
        return true
      end
    end
  end
  return false
end

function lt_Common_WorldDungeonNPC_Instance:Deactivate()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:Deactivate, ID=%d, DungeonID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0))
  if self.Active ~= true then
    return
  end
  local WorldDungeonGameplayModule = self.ParentSystem:GetOtherSubModule("WorldDungeonGameplayModule")
  if self.DungeonNPCEnableHandle and self.SystemStateObserver then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.DungeonNPCEnableHandle)
    self.DungeonNPCEnableHandle = nil
  end
  if self.TemplateData.DungeonID and self.TemplateData.DungeonID > 0 then
    self:SetZombieWaveNPCHide(true)
    local BattleAreaModule = self.ParentSystem:GetBattleAreaModule()
    if BattleAreaModule and self.DungeonBattleInfo then
      BattleAreaModule:DestroyBattleAreaForDungeon(self.DungeonBattleInfo.BattleAreaID)
    elseif nil == BattleAreaModule then
      _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:Deactivate, ID=%d, DungeonID=%d, BattleAreaModule is invalid", self.ID, self.TemplateData.DungeonID))
    end
    if WorldDungeonGameplayModule then
      if self.OnZombieWaveStartHandle then
        WorldDungeonGameplayModule:UnregisterOnZombieWaveDungeonStart(self.OnZombieWaveStartHandle)
        self.OnZombieWaveStartHandle = nil
      end
      if self.OnZombieWaveEndHandle then
        WorldDungeonGameplayModule:UnregisterOnZombieWaveDungeonEnd(self.OnZombieWaveEndHandle)
        self.OnZombieWaveEndHandle = nil
      end
    end
  end
  if self.TemplateData.DungeonGroupID and self.TemplateData.DungeonGroupID > 0 and WorldDungeonGameplayModule then
    if self.OnWorldRepeatableDungeonStartHandle then
      WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonStart(self.OnWorldRepeatableDungeonStartHandle)
      self.OnWorldRepeatableDungeonStartHandle = nil
    end
    if self.OnWorldRepeatableDungeonEndHandle then
      WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonEnd(self.OnWorldRepeatableDungeonEndHandle)
      self.OnWorldRepeatableDungeonEndHandle = nil
    end
  end
  if nil == WorldDungeonGameplayModule then
    _SP.Logger:LogError(string.format("lt_Common_WorldDungeonNPC_Instance:Deactivate, ID=%d, DungeonID=%d, DungeonGroupID=%d, WorldDungeonGameplayModule is nil", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0))
  end
  self.Active = false
end

function lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleStart(DungeonID)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleStart, ID=%d, self.DungeonGroupID=%d, EventDungeonID=%d", self.ID, self.TemplateData.DungeonGroupID or 0, DungeonID or 0))
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
  if self.TemplateData and self.TemplateData.DungeonGroupID and DungeonsClientTabInfo and DungeonsClientTabInfo.DungeonGroupID == self.TemplateData.DungeonGroupID then
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleStart, ID=%d, DungeonGroupID=%d, self battle start", self.ID, self.TemplateData.DungeonGroupID or 0))
    self.bSelfBattle = true
    if self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
      self.InteractingObjectHandle:SendLogicEvent("LogicEvent_StartBattle")
      self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor:SetActorEnableCollision(false)
    end
    if self.DisplayObjectHandle then
      self.DisplayObjectHandle:SetHideInGame(true, true)
    end
  else
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleStart, ID=%d, DungeonGroupID=%d, other battle start, hide self", self.ID, self.TemplateData.DungeonGroupID or 0))
    self:SetHide(true)
  end
  self:SetNPCIconHideBySource("DungeonBattle", true)
end

function lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleEnd(DungeonID, Result)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleEnd, ID=%d, self.DungeonGroupID=%d, EventDungeonID=%d, Result=%s", self.ID, self.TemplateData.DungeonGroupID or 0, DungeonID or 0, tostring(Result)))
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
  if self.TemplateData and self.TemplateData.DungeonGroupID and DungeonsClientTabInfo and DungeonsClientTabInfo.DungeonGroupID == self.TemplateData.DungeonGroupID then
    self.bSelfBattle = false
    if 1 == Result then
      self.BattleDungeonID = DungeonID
      if DungeonsClientTabInfo and DungeonsClientTabInfo.DungeonGroupID == self.TemplateData.DungeonGroupID then
        _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleEnd, ID=%d, DungeonGroupID=%d, DungeonID=%d, Create RewardObject", self.ID, self.TemplateData.DungeonGroupID or 0, DungeonID))
        self.bHaveReward = true
        self:CreateRewardInteractingObject(DungeonID)
      end
    else
      _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleEnd, ID=%d, DungeonGroupID=%d, self battle fail, end battle", self.ID, self.TemplateData.DungeonGroupID or 0))
      self.bHaveReward = false
      self:SetHide(false)
      if self.InteractingObjectHandle then
        self.InteractingObjectHandle:SendLogicEvent("LogicEvent_EndBattle")
      end
      self:AddOrRemoveDungeonCluster(true, true)
    end
  else
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDungeonBattleEnd, ID=%d, DungeonGroupID=%d, other battle finish, show self", self.ID, self.TemplateData.DungeonGroupID or 0))
    self:SetHide(false)
  end
  if self.bHaveReward then
    self:SetNPCIconHideBySource("Reward", true)
  end
  self:SetNPCIconHideBySource("DungeonBattle", false)
end

function lt_Common_WorldDungeonNPC_Instance:CreateRewardInteractingObject(DungeonID)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:CreateRewardInteractingObject, ID=%d, DungeonGroupID=%d, DungeonID=%d", self.ID, self.TemplateData.DungeonGroupID or 0, DungeonID or 0))
  local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if not DungeonData or not DungeonData.BattleID[1] then
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:CreateRewardInteractingObject, ID=%d, DungeonGroupID=%d, P_RepeatableDungeonsTable cant Find DungeonID=%d", self.ID, self.TemplateData.DungeonGroupID or 0, DungeonID))
    return
  end
  local RepeatableDungeonsBattleData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable, DungeonData.BattleID[1])
  if RepeatableDungeonsBattleData and RepeatableDungeonsBattleData.RewardNPCTemplateID and RepeatableDungeonsBattleData.RewardNPCTemplateID > 0 then
    local InteractingSubModule = self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
    if InteractingSubModule then
      local InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
      if nil == InteractingSystem then
        _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:CreateRewardInteractingObject, ID=%d, DungeonGroupID=%d, InteractingLoadSystem is nil", self.ID, self.TemplateData.DungeonGroupID or 0))
        return
      end
      self.RewardLoadingHanlde = nil
      local LoadingHandle = InteractingSystem:LoadInteractingObject(RepeatableDungeonsBattleData.RewardNPCTemplateID, "DungeonReward")
      LoadingHandle.OnLoadingOver:Bind(self, self.OnRewardObjectLoadOver)
      self.RewardLoadingHanlde = LoadingHandle
    end
  else
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:CreateRewardInteractingObject, ID=%d, DungeonGroupID=%d, Cant Find Reward EntityID DungeonID=%d", self.ID, self.TemplateData.DungeonGroupID or 0, DungeonID))
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnRewardObjectLoadOver()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnRewardObjectLoadOver, ID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonGroupID or 0))
  if self.RewardLoadingHanlde == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:OnRewardObjectLoadOver, ID=%d, DungeonGroupID=%d, RewardLoadingHanlde is nil", self.ID, self.TemplateData.DungeonGroupID or 0))
    return
  end
  self.RewardLoadingHanlde.OnLoadingOver:UnBind()
  self.RewardObjectLoadOver = true
  if not self.ObjectCreateTickHandle then
    self.ObjectCreateTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnObjectCreateTick)
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnObjectCreateTick()
  if self.RewardLoadingHanlde or self.DisplayObjectLoadingHanlde then
    if self.RewardObjectLoadOver == true then
      if self.InstanceData then
        _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnObjectCreateTick, ID=%d, DungeonGroupID=%d, create reward instance", self.ID, self.TemplateData.DungeonGroupID or 0))
        local ObjectTransformUE = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(self.InstanceData.Position.x, self.InstanceData.Position.y, self.InstanceData.Position.z), _SP.BaseType.FRotator:new(self.InstanceData.Rotation.pitch, self.InstanceData.Rotation.yaw, self.InstanceData.Rotation.roll))
        local ObjectHandle = self.RewardLoadingHanlde:CreateLoadedInteractingObject(ObjectTransformUE)
        ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnRewardObjectCreateOver)
        ObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnRewardInteractingObjectStateChange)
        self.RewardInteractingObject = ObjectHandle
      else
        _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:OnObjectCreateTick, ID=%d, DungeonGroupID=%d, Cant Find FunctionNPCTable info", self.ID, self.TemplateData.DungeonGroupID or 0))
      end
      self.RewardLoadingHanlde = nil
      self.RewardObjectLoadOver = false
    end
    if true == self.DisplayObjectLoadOver then
      _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnObjectCreateTick, ID=%d, DungeonGroupID=%d, create display instance", self.ID, self.TemplateData.DungeonGroupID or 0))
      local trans = _SP.TypeConversion.NewTransform(self.TemplateData.DisplayEntityPosition, self.TemplateData.DisplayEntityRotation)
      local ObjectHandle = self.DisplayObjectLoadingHanlde:CreateLoadedInteractingObject(trans, 0)
      self.DisplayObjectHandle = ObjectHandle
      self.DisplayObjectLoadingHanlde = nil
      self.DisplayObjectLoadOver = false
    end
  else
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnObjectCreateTick, ID=%d, DungeonGroupID=%d, unregister tick", self.ID, self.TemplateData.DungeonGroupID or 0))
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ObjectCreateTickHandle)
    self.ObjectCreateTickHandle = nil
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnRewardObjectCreateOver()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnRewardObjectCreateOver, ID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonGroupID or 0))
  self:SetHide(true)
  local WorldRegionModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule and self.RewardInteractingObject and self.OnCharacterTransformUpdateHandle == nil then
    self.OnCharacterTransformUpdateHandle = WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
  end
  local RepeatableDungeonSystemModule = self.ParentSystem:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystemModule then
    self.RewardChangeHandle = RepeatableDungeonSystemModule:RegisterWorldDungeonRewardExpire(self, self.OnRewardObjectTimeOut)
  end
  local Config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCConfig)[1]
  if Config.Reward3DUI and Config.Reward3DUI > 0 then
    local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
    if SceneWidgetSubModule then
      self.RewardIconHandle = SceneWidgetSubModule:CreateSceneWidget(Config.Reward3DUI, UE.ESPActorType.e_at_Interacting, self.RewardInteractingObject.InteractingObjectInstanceID)
    end
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnCharacterTransformUpdate(InTransform)
  if nil == InTransform or nil == InTransform.location or nil == self.RewardInteractingObject then
    return
  end
  local ConfigTable = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType and _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCConfig)
  local Config = ConfigTable and ConfigTable[1]
  if nil == Config or nil == Config.RecoverDis then
    return
  end
  local InteractingSubModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
  if nil == InteractingSubModule or nil == self.RewardInteractingObject.InteractingObjectInstanceID then
    return
  end
  local RewardLocation = InteractingSubModule:GetInteractingObjectActorLocation(self.RewardInteractingObject.InteractingObjectInstanceID)
  if nil == RewardLocation then
    return
  end
  local CharacterLocation = InTransform.location
  local DeltaX = CharacterLocation.x - RewardLocation.x
  local DeltaY = CharacterLocation.y - RewardLocation.y
  local DeltaZ = CharacterLocation.z - RewardLocation.z
  local bIsInRecoverDis = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ < Config.RecoverDis * Config.RecoverDis
  if bIsInRecoverDis then
    if not self.bIsInRecoverDis then
      local PlayerDetailDataModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("PlayerDetailDataModule")
      if PlayerDetailDataModule then
        PlayerDetailDataModule:TryHealAllCharacter()
        self.bIsInRecoverDis = true
      end
    end
  else
    self.bIsInRecoverDis = false
  end
  local RewardNavigationDis = Config.RewardNavigationDis
  if type(RewardNavigationDis) ~= "number" or RewardNavigationDis <= 0 then
    return
  end
  local RewardPointID = self.RewardInteractingObject.InteractingObjectInstanceID
  local NavigationModule = self.ParentSystem:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    local NavType = _SP.DataManager.DataEnumTypeConfig.NavType.NPC
    local bIsInRewardNavigationDis = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ < RewardNavigationDis * RewardNavigationDis
    if bIsInRewardNavigationDis then
      if not self.bRewardNavigationPointSet then
        local WorldRegionModule = self.ParentSystem:GetOtherSubModule("WorldRegionModule")
        if WorldRegionModule then
          local NavParam = NavigationModule:GetNavParam()
          NavParam.WorldID = WorldRegionModule:GetCurrentWorldID()
          NavParam.LocationX = RewardLocation.x
          NavParam.LocationY = RewardLocation.y
          NavParam.LocationZ = RewardLocation.z + 300
          NavParam.bAutoExitNav = false
          NavParam.bTrackOnBorder = false
          NavParam.ConsumerID = RewardPointID
          NavParam.IconID = Config.RewardNavigationIconID
          NavParam.FunctionConsumerType = UE.ESPActorType.e_at_None
          NavParam.ObjectSystemType = _SP.DataManager.DataEnumTypeConfig.NavObjectType.Dungeon
          NavigationModule:SetNavigationPoint(NavType, RewardPointID, NavParam)
          self.bRewardNavigationPointSet = true
        end
      end
    elseif self.bRewardNavigationPointSet then
      NavigationModule:RemoveNavigationPoint(NavType, RewardPointID)
      self.bRewardNavigationPointSet = false
    end
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnRewardObjectTimeOut(DungeonID, Type)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnRewardObjectTimeOut, ID=%d, DungeonGroupID=%d, BattleDungeonID=%d, EventDungeonID=%d Type=%s", self.ID, self.TemplateData.DungeonGroupID or 0, self.BattleDungeonID or 0, DungeonID or 0, tostring(Type)))
  if DungeonID == self.BattleDungeonID then
    local Key = "LogicEvent_FinishInteract"
    if self.RewardInteractingObject then
      self.bHaveReward = false
      if not Type or 1 == Type then
        self:SetHide(false)
        self:AddOrRemoveDungeonCluster(true, true)
        if self.InteractingObjectHandle then
          self.InteractingObjectHandle:SendLogicEvent("LogicEvent_EndBattle")
        end
      end
      self.RewardInteractingObject:SendLogicEvent(Key)
    end
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnRewardInteractingObjectStateChange(ID, LastState, CurrentState)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnRewardInteractingObjectStateChange, ID=%d, DungeonGroupID=%d, InteractingID=%s, LastState=%s, CurrentState=%s", self.ID, self.TemplateData.DungeonGroupID or 0, tostring(ID), tostring(LastState), tostring(CurrentState)))
  if 3 == CurrentState then
    local RepeatableDungeonSystemModule = self.ParentSystem:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      RepeatableDungeonSystemModule:OpenWorldDungeonRewardUI(self.BattleDungeonID, self, self.OnPlayerRewardSelect)
    else
      _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:OnRewardInteractingObjectStateChange, ID=%d, RepeatableDungeonSystemModule is nil", self.ID))
    end
    self:FinishInteractive(ID)
  end
  if 5 == CurrentState then
    self:StartDestroyReward()
  end
end

function lt_Common_WorldDungeonNPC_Instance:StartDestroyReward()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:StartDestroyReward, ID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonGroupID or 0))
  if not self.DestroyRewardTickHandle then
    self.DestroyRewardTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnDestroyRewardObjectTick)
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnDestroyRewardObjectTick()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnDestroyRewardObjectTick, ID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonGroupID or 0))
  if self.DestroyRewardTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.DestroyRewardTickHandle)
    self.DestroyRewardTickHandle = nil
  end
  self:DestroyRewardObject()
end

function lt_Common_WorldDungeonNPC_Instance:OnPlayerRewardSelect(CurrentState)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnPlayerRewardSelect, ID=%d, DungeonGroupID=%d, CurrentState=%s", self.ID, self.TemplateData.DungeonGroupID or 0, tostring(CurrentState)))
  if 0 == CurrentState or 1 == CurrentState or 2 == CurrentState then
    local RepeatableDungeonSystemModule = self.ParentSystem:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      RepeatableDungeonSystemModule:ReqWorldDungeonReward(self.BattleDungeonID, CurrentState)
    end
  end
end

function lt_Common_WorldDungeonNPC_Instance:DestroyRewardObject()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:DestroyRewardObject, ID=%d, DungeonGroupID=%d, HasReward=%s", self.ID, self.TemplateData.DungeonGroupID or 0, tostring(self.RewardInteractingObject ~= nil)))
  if self.RewardInteractingObject and self.bRewardNavigationPointSet then
    local NavigationModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("NavigationSubModule")
    if NavigationModule then
      NavigationModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.RewardInteractingObject.InteractingObjectInstanceID)
    end
    self.bRewardNavigationPointSet = false
  end
  local WorldRegionModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule and self.OnCharacterTransformUpdateHandle then
    WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
  end
  self.OnCharacterTransformUpdateHandle = nil
  self.bIsInRecoverDis = false
  if self.RewardInteractingObject then
    self.bHaveReward = false
    self.RewardInteractingObject:DestroyInteractingObject()
    self.RewardInteractingObject = nil
    if not self.bSelfBattle then
      self:SetHide(false)
    end
    if self.RewardChangeHandle then
      local RepeatableDungeonSystemModule = self.ParentSystem:GetOtherSubModule("RepeatableDungeonSystem")
      if RepeatableDungeonSystemModule then
        RepeatableDungeonSystemModule:UnregisterWorldDungeonRewardExpire(self.RewardChangeHandle)
      end
      self.RewardChangeHandle = nil
    end
    self.BattleDungeonID = 0
    if self.RewardIconHandle then
      local SceneWidgetSubModule = self.ParentSystem:GetOtherSubModule("SceneWidgetManager")
      if SceneWidgetSubModule then
        SceneWidgetSubModule:RequestDestroySceneWidget(self.RewardIconHandle)
      end
      self.RewardIconHandle = nil
    end
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectStateChange, ID=%d, DungeonID=%d, DungeonGroupID=%d, InteractingID=%s, LastState=%s, CurrentState=%s", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0, tostring(ID), tostring(LastState), tostring(CurrentState)))
  local RepeatableDungeonSystemModule = self.ParentSystem:GetOtherSubModule("RepeatableDungeonSystem")
  if not RepeatableDungeonSystemModule then
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectStateChange, ID=%d, Cant Find RepeatableDungeonSystemModule", self.ID))
    return
  end
  if self.ParentSystem.Config.TargetState == CurrentState then
    if self.TemplateData.DungeonGroupID > 0 then
      _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectStateChange, ID=%d, DungeonGroupID=%d, OpenWorldDungeonSelectUI", self.ID, self.TemplateData.DungeonGroupID))
      RepeatableDungeonSystemModule:OpenWorldDungeonSelectUI(self.TemplateData.DungeonGroupID)
    else
      _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectStateChange, ID=%d, DungeonID=%d, Zombie OnInteractingFunctionalNPC", self.ID, self.TemplateData.DungeonID))
      RepeatableDungeonSystemModule:OnInteractingFunctionalNPC(self.TemplateData.DungeonID)
    end
    self:FinishInteractive(self.InteractingObjectHandle.InteractingObjectInstanceID)
  elseif CurrentState == self.ParentSystem.Config.UnLockState and self.TemplateData.DungeonGroupID > 0 then
    _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectStateChange, ID=%d, DungeonGroupID=%d, ReqUnlockWorldDungeonGroup", self.ID, self.TemplateData.DungeonGroupID))
    RepeatableDungeonSystemModule:ReqUnlockWorldDungeonGroup(self.TemplateData.DungeonGroupID)
  end
  if 5 == CurrentState and -1 ~= LastState then
    self:SetHide(true)
  end
  if 3 == CurrentState then
    self:SetNPCIconHideBySource("Reward", false)
  end
end

function lt_Common_WorldDungeonNPC_Instance:FinishInteractive(InstanceID)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:FinishInteractive, ID=%d, DungeonID=%d, DungeonGroupID=%d, InstanceID=%s", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0, tostring(InstanceID)))
  local InteractiveSystem = self.ParentSystem.ParentSubModule.SubSystems.InteractiveSystem
  InteractiveSystem:FinishInteractiveAtOne(InstanceID)
end

function lt_Common_WorldDungeonNPC_Instance:OnWorldDungeonNPCUnlock(GroupID)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnWorldDungeonNPCUnlock, ID=%d, self.DungeonGroupID=%d, EventGroupID=%d", self.ID, self.TemplateData.DungeonGroupID or 0, GroupID or 0))
  if self.TemplateData.DungeonGroupID == GroupID then
    self.InteractingObjectHandle:SendLogicEvent("LogicKey_UnLock")
    self:RefreshIcon(2)
  end
end

function lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectCreateOver(ID)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:OnInteractingObjectCreateOver, ID=%d, DungeonID=%d, DungeonGroupID=%d, InteractingID=%s", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0, tostring(ID)))
  local InteractingSubModule = self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
  if InteractingSubModule and self.InteractingObjectHandle then
    InteractingSubModule:RegisterAlwaysTick(self.InteractingObjectHandle.InteractingObjectInstanceID)
  end
  if self.bHaveReward then
    self:SetHide(true)
    self:SetNPCIconHideBySource("Reward", true)
  end
end

function lt_Common_WorldDungeonNPC_Instance:Destroy()
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:Destroy, ID=%d, DungeonID=%d, DungeonGroupID=%d", self.ID, self.TemplateData.DungeonID or 0, self.TemplateData.DungeonGroupID or 0))
  self:DestroyRewardObject()
  if self.DisplayObjectLoadingHanlde then
    self.DisplayObjectLoadingHanlde.OnLoadingOver:UnBind()
    self.DisplayObjectLoadingHanlde:Cancel()
    self.DisplayObjectLoadingHanlde = nil
  end
  if self.DungeonNPCEnableHandle and self.SystemStateObserver then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.DungeonNPCEnableHandle)
    self.DungeonNPCEnableHandle = nil
  end
  if self.RewardLoadingHanlde then
    self.RewardLoadingHanlde.OnLoadingOver:UnBind()
    self.RewardLoadingHanlde:Cancel()
    self.RewardLoadingHanlde:OnUnInitialize()
    self.RewardLoadingHanlde = nil
  end
  if self.ObjectCreateTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ObjectCreateTickHandle)
    self.ObjectCreateTickHandle = nil
  end
  if self.DestroyRewardTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.DestroyRewardTickHandle)
    self.DestroyRewardTickHandle = nil
  end
  local InteractingSubModule = self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
  if InteractingSubModule and self.InteractingObjectHandle then
    InteractingSubModule:UnregisterAlwaysTick(self.InteractingObjectHandle.InteractingObjectInstanceID)
  end
  if self.DisplayObjectHandle then
    self.DisplayObjectHandle:DestroyInteractingObject()
    self.DisplayObjectHandle = nil
  end
  local WorldDungeonGameplayModule = self.ParentSystem:GetOtherSubModule("WorldDungeonGameplayModule")
  if WorldDungeonGameplayModule then
    if self.OnZombieWaveStartHandle then
      WorldDungeonGameplayModule:UnregisterOnZombieWaveDungeonStart(self.OnZombieWaveStartHandle)
      self.OnZombieWaveStartHandle = nil
    end
    if self.OnZombieWaveEndHandle then
      WorldDungeonGameplayModule:UnregisterOnZombieWaveDungeonEnd(self.OnZombieWaveEndHandle)
      self.OnZombieWaveEndHandle = nil
    end
    if self.OnWorldRepeatableDungeonStartHandle then
      WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonStart(self.OnWorldRepeatableDungeonStartHandle)
      self.OnWorldRepeatableDungeonStartHandle = nil
    end
    if self.OnWorldRepeatableDungeonEndHandle then
      WorldDungeonGameplayModule:UnregisterOnWorldRepeatableDungeonEnd(self.OnWorldRepeatableDungeonEndHandle)
      self.OnWorldRepeatableDungeonEndHandle = nil
    end
  end
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  if self.OnDungeonClusterLoadedHandle then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule then
      NPCMonsterModule:UnRegisterOnClusterStateChanged(self.OnDungeonClusterLoadedHandle)
    end
    self.OnDungeonClusterLoadedHandle = nil
  end
  self.SystemStateObserver = nil
  self:AddOrRemoveDungeonCluster(false)
  self:Destroy_Base()
end

function lt_Common_WorldDungeonNPC_Instance:SetNPCIconHideBySource(Source, bHide)
  self.NPCIconHideSources = self.NPCIconHideSources or {}
  local FuncNPCInfoSystem = self.ParentSystem:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if not FuncNPCInfoSystem then
    return
  end
  if self.NPCIconHideSources[Source] == bHide then
    return
  end
  self.NPCIconHideSources[Source] = bHide
  if bHide then
    FuncNPCInfoSystem:SetNPCIconOverride(self.ID, nil, true)
  else
    FuncNPCInfoSystem:RemoveNPCIconOverride(self.ID)
  end
end

function lt_Common_WorldDungeonNPC_Instance:SetHide(NewHide)
  if self.bHaveReward and false == NewHide then
    return
  end
  if self.WorldDungeonHide == NewHide then
    return
  end
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:SetHide, ID=%d, DungeonGroupID=%d, NewHide=%s", self.ID, self.TemplateData.DungeonGroupID or 0, tostring(NewHide)))
  if self.InteractingObjectHandle ~= nil and self.InteractingObjectHandle:IsInteractingObjectCreated() then
    self.WorldDungeonHide = NewHide
    if false == NewHide then
      self.InteractingObjectHandle:ResetSafePosition()
      self.InteractingObjectHandle:SetInteractingObjectActive()
    else
      self.InteractingObjectHandle:SetInteractingObjectDeActive()
    end
    self.InteractingObjectHandle:SetHideInGame(NewHide, true)
    if self.DisplayObjectHandle then
      self.DisplayObjectHandle:SetHideInGame(NewHide, true)
    end
  else
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:SetHide, InteractingObjectHandle is nil or not created, ID=%s, DungeonID=%s, DungeonGroupID=%s, NewHide=%s, HasHandle=%s, bCreated=%s", tostring(self.ID), tostring(self.TemplateData and self.TemplateData.DungeonID), tostring(self.TemplateData and self.TemplateData.DungeonGroupID), tostring(NewHide), tostring(self.InteractingObjectHandle ~= nil), tostring(self.InteractingObjectHandle ~= nil and self.InteractingObjectHandle:IsInteractingObjectCreated())))
  end
end

function lt_Common_WorldDungeonNPC_Instance:SetZombieWaveNPCHide(NewHide)
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:SetZombieWaveNPCHide, ID=%d, DungeonID=%d, NewHide=%s", self.ID, self.TemplateData.DungeonID or 0, tostring(NewHide)))
  if self.InteractingObjectHandle ~= nil and self.InteractingObjectHandle:IsInteractingObjectCreated() then
    if false == NewHide then
      self.InteractingObjectHandle:ResetSafePosition()
      if not self.bSelfBattle then
        self.InteractingObjectHandle:SetInteractingObjectActive()
      end
    else
      self.InteractingObjectHandle:SetInteractingObjectDeActive()
    end
    self.InteractingObjectHandle:SetHideInGame(NewHide, true)
    self:SetNPCIconHideBySource("ZombieWave", NewHide)
  else
    _SP.Logger.LogWarn(string.format("lt_Common_WorldDungeonNPC_Instance:SetZombieWaveNPCHide, InteractingObjectHandle is nil or not created, ID=%s, DungeonID=%s, DungeonGroupID=%s, NewHide=%s, HasHandle=%s, bCreated=%s", tostring(self.ID), tostring(self.TemplateData and self.TemplateData.DungeonID), tostring(self.TemplateData and self.TemplateData.DungeonGroupID), tostring(NewHide), tostring(self.InteractingObjectHandle ~= nil), tostring(self.InteractingObjectHandle ~= nil and self.InteractingObjectHandle:IsInteractingObjectCreated())))
  end
end

function lt_Common_WorldDungeonNPC_Instance:AddOrRemoveDungeonCluster(bAdd, bJustHide)
  if not (self.TemplateData and self.TemplateData.DungeonClusterID) or self.TemplateData.DungeonClusterID <= 0 then
    return
  end
  _SP.Logger.Log(string.format("lt_Common_WorldDungeonNPC_Instance:AddOrRemoveDungeonCluster, ID=%d, DungeonGroupID=%d, DungeonClusterID=%d, bAdd=%s   bJustHide=%s", self.ID, self.TemplateData.DungeonGroupID or 0, self.TemplateData and self.TemplateData.DungeonClusterID or 0, tostring(bAdd), tostring(bJustHide)))
  local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
  if not NPCMonsterModule then
    _SP.Logger.LogError("lt_Common_WorldDungeonNPC_Instance:AddOrRemoveDungeonCluster  Not NPCMonsterModule")
    return
  end
  if bJustHide then
    NPCMonsterModule:SetDungeonClusterHidden(self.TemplateData.DungeonClusterID, not bAdd)
    return
  end
  if bAdd then
    NPCMonsterModule:AddDungeonCluster(self.TemplateData.DungeonClusterID)
    if not self.OnDungeonClusterLoadedHandle and self.bDungeonClusterLoaded ~= true then
      self.OnDungeonClusterLoadedHandle = NPCMonsterModule:RegisterOnClusterStateChanged(self, self.OnDungeonClusterLoaded)
    end
  else
    if self.OnDungeonClusterLoadedHandle then
      NPCMonsterModule:UnRegisterOnClusterStateChanged(self.OnDungeonClusterLoadedHandle)
      self.OnDungeonClusterLoadedHandle = nil
    end
    NPCMonsterModule:RemoveDungeonCluster(self.TemplateData.DungeonClusterID)
    self.bDungeonClusterLoaded = nil
  end
end

function lt_Common_WorldDungeonNPC_Instance:CheckCanToggleHide(bHide)
  return false
end

return lt_Common_WorldDungeonNPC_Instance
