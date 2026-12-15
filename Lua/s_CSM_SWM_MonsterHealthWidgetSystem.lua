local s_CSM_SWM_MonsterHealthWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HealthWidgetDataChangedFlag = {
  Health = 1,
  Stun = 2,
  Defense = 4,
  AbnormalState = 8,
  Buff = 16,
  Execute = 32,
  Shield = 64
}

function s_CSM_SWM_MonsterHealthWidgetSystem:OnConstruct(waitingList)
  self.RegisteredMonsterHealthWidgetController = {}
  _SP.Logger.LogWithGFrameNumber("s_CSM_SWM_MonsterHealthWidgetSystem:OnConstruct")
  self.MonsterCanExecuteStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_SWM_MonsterHealthWidgetSystem:OnInitialize(waitingList)
  self.UpdateTimes = {}
  self.WeakCurve = nil
  self.WeakHandle = _SP.LoadManager:AsyncLoadAsset(self.SubModuleConfig.WeakCurvePath, self, self.OnWeakCurveLoaded, {}, "HealthWidgetSystem")
  self.SceneWidgetCreateSystem = self:GetSubModuleOtherSystem("SceneWidgetCreateSystem")
  self.MonsterCanExecuteStateChangeDataMap = {}
end

function s_CSM_SWM_MonsterHealthWidgetSystem:OnUnInitialize()
  if self.WeakHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.WeakHandle)
  end
  self.WeakHandle = nil
  self.WeakCurve = nil
  self.RegisteredMonsterHealthWidgetController = {}
  self.MonsterCanExecuteStateChangeDelegate:RemoveAll()
end

function s_CSM_SWM_MonsterHealthWidgetSystem:NeedAutoTickSystem()
  return true
end

function s_CSM_SWM_MonsterHealthWidgetSystem:OnCoreTick(DeltaTime)
  if self.ParentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) then
    return
  end
  self:OnUpdateHeathWidget()
end

function s_CSM_SWM_MonsterHealthWidgetSystem:OnWeakCurveLoaded(DelegateID, AssetObject)
  self.WeakCurve = AssetObject
end

function s_CSM_SWM_MonsterHealthWidgetSystem:UpdateAttachTransform(ActorID, SceneWidgetComponentID, Controller)
  local HealthWidgetData = self:GetHealthWidgetData(ActorID)
  if HealthWidgetData then
    local RelativeLocation = HealthWidgetData.RelativeLocation
    if Controller and Controller.WidgetType then
      local StyleTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SceneWidgetStyleTable, Controller.WidgetType)
      if StyleTable then
        local X = HealthWidgetData.RelativeLocation.X + StyleTable.OffsetPosition.x
        local Y = HealthWidgetData.RelativeLocation.Y + StyleTable.OffsetPosition.y
        local Z = HealthWidgetData.RelativeLocation.Z + StyleTable.OffsetPosition.z
        RelativeLocation = UE.FVector(X, Y, Z)
      end
    end
    self.ParentSubModule:UpdateSceneWidgetAttachSocketAndRelativeLocation(SceneWidgetComponentID, HealthWidgetData.AttachSocketName, RelativeLocation, HealthWidgetData.CapsuleHeightOffset)
  end
end

function s_CSM_SWM_MonsterHealthWidgetSystem:RegisterMonsterHealthWidgetController(ActorID, Controller, SceneWidgetComponentID)
  self.RegisteredMonsterHealthWidgetController[ActorID] = SceneWidgetComponentID
  self.UpdateTimes[ActorID] = 0
  self:UpdateAttachTransform(ActorID, SceneWidgetComponentID, Controller)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:UnRegisterMonsterHealthWidgetController(ActorID)
  self.RegisteredMonsterHealthWidgetController[ActorID] = nil
  self.MonsterCanExecuteStateChangeDataMap[ActorID] = nil
  self.UpdateTimes[ActorID] = nil
end

function s_CSM_SWM_MonsterHealthWidgetSystem:OnUpdateHeathWidget()
  if self.SceneWidgetCreateSystem == nil then
    return
  end
  local World = _SP.GetWorld()
  for MonsterID, SceneWidgetComponentID in pairs(self.RegisteredMonsterHealthWidgetController) do
    local Controller = self.SceneWidgetCreateSystem:GetControllerBySceneWidgetComponentID(SceneWidgetComponentID)
    if Controller then
      local ChangedFlag, bShowWidget, bIsHardLockTarget = self:GetMonsterWidgetDataChangedFlag(World, MonsterID)
      ChangedFlag = ChangedFlag & ~HealthWidgetDataChangedFlag.Defense
      ChangedFlag = ChangedFlag & ~HealthWidgetDataChangedFlag.Execute
      if ChangedFlag > 0 then
        local HealthWidgetData = self:GetMonsterHealthWidgetDataByChangedFlagAndConsumeChanged(World, MonsterID)
        if ChangedFlag & HealthWidgetDataChangedFlag.Health > 0 then
          Controller:UpdateHealthBar(HealthWidgetData.HealthBarData)
        end
        if ChangedFlag & HealthWidgetDataChangedFlag.Stun > 0 then
          local StunBarData = HealthWidgetData.StunBarData
          Controller:UpdateStunBar(StunBarData)
          self:CheckAndBroadcastMonsterCanExecuteStateChange(MonsterID, StunBarData)
        end
        if ChangedFlag & HealthWidgetDataChangedFlag.AbnormalState > 0 then
          local AbnormalStateData = HealthWidgetData.AbnormalStateData
          Controller:UpdateAbnormalState(AbnormalStateData)
        end
        if ChangedFlag & HealthWidgetDataChangedFlag.Buff > 0 then
          local BuffUIData = HealthWidgetData.BuffUIData
          Controller:UpdateBuffUI(BuffUIData)
        end
        if ChangedFlag & HealthWidgetDataChangedFlag.Shield > 0 then
          local ShieldUIData = HealthWidgetData.ShieldUIData
          Controller:UpdateShieldUI(ShieldUIData)
        end
      end
      Controller:UpdateVisibility(bShowWidget)
      Controller:UpdateLockTarget(bIsHardLockTarget)
    end
  end
end

function s_CSM_SWM_MonsterHealthWidgetSystem:OnHealthWidgetGuideStart(GuideInfo)
  for MonsterID, SceneWidgetComponentID in pairs(self.RegisteredMonsterHealthWidgetController) do
    local Controller = self.SceneWidgetCreateSystem:GetControllerBySceneWidgetComponentID(SceneWidgetComponentID)
    if Controller then
      Controller:LoadGuideWidget(GuideInfo)
    end
  end
end

function s_CSM_SWM_MonsterHealthWidgetSystem:OnHealthWidgetGuideEnd()
  for MonsterID, SceneWidgetComponentID in pairs(self.RegisteredMonsterHealthWidgetController) do
    local Controller = self.SceneWidgetCreateSystem:GetControllerBySceneWidgetComponentID(SceneWidgetComponentID)
    if Controller then
      Controller:ReleaseUILoaderHandle()
    end
  end
end

function s_CSM_SWM_MonsterHealthWidgetSystem:GetHealthWidgetData(ActorID)
  return UE.USPHealthWidgetSystem.GetHealthWidgetData_CPP(_SP.GetWorld(), ActorID)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:GetMonsterWidgetDataChangedFlag(World, MonsterID)
  return UE.USPHealthWidgetSystem.GetHealthWidgetDataChangedFlag_CPP(World, MonsterID)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:GetMonsterHealthWidgetDataByChangedFlagAndConsumeChanged(World, MonsterID)
  return UE.USPHealthWidgetSystem.GetHealthWidgetDataByChangedFlagAndConsume_CPP(World, MonsterID)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:IsHealthWidgetDataShowWidget(MonsterID)
  return UE.USPHealthWidgetSystem.IsHealthWidgetDataShowWidget_CPP(_SP.GetWorld(), MonsterID)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:IsMonsterHealthWidgetDataHardLockTarget(MonsterID)
  return UE.USPHealthWidgetSystem.IsHealthWidgetDataHardLockTarget_CPP(_SP.GetWorld(), MonsterID)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:RegisterMonsterCanExecuteChangeDelegate(LuaObject, Callback)
  return self.MonsterCanExecuteStateChangeDelegate:Register(LuaObject, Callback)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:UnRegisterMonsterCanExecuteChangeDelegate(BindID)
  self.MonsterCanExecuteStateChangeDelegate:UnRegister(BindID)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:BroadcastMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
  self.MonsterCanExecuteStateChangeDelegate:Broadcast(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
end

function s_CSM_SWM_MonsterHealthWidgetSystem:CheckAndBroadcastMonsterCanExecuteStateChange(MonsterUniqueId, StunBarData)
  if not StunBarData then
    return
  end
  local IsStunState = StunBarData.IsStun
  local CanBeExecute = StunBarData.CanBeExecuted
  local IsExecuteTarget = StunBarData.IsExecuteTarget
  local Stunned_Percent = StunBarData.Stunned_Percent
  local bNeedBroadcast = false
  if self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId] == nil then
    self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId] = {}
    bNeedBroadcast = true
  elseif self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsStunState ~= IsStunState or self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].CanBeExecute ~= CanBeExecute or self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsExecuteTarget ~= IsExecuteTarget then
    bNeedBroadcast = true
  elseif self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].Stunned_Percent ~= Stunned_Percent then
    bNeedBroadcast = true
  end
  self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsStunState = IsStunState
  self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].CanBeExecute = CanBeExecute
  self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsExecuteTarget = IsExecuteTarget
  self.MonsterCanExecuteStateChangeDataMap[MonsterUniqueId].Stunned_Percent = Stunned_Percent
  if bNeedBroadcast then
    self:BroadcastMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
  end
end

return s_CSM_SWM_MonsterHealthWidgetSystem
