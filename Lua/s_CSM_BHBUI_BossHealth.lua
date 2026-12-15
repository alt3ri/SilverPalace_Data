local s_CSM_BHBUI_BossHealth = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BHBUI_BossHealth:OnConstruct()
  self.OnBattleMonsterSpawnedRegisterId = nil
  self.OnBattleMonsterDiedRegisterId = nil
  self.OnCoreTickMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MonsterCanExecuteStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LockMonsterUniqueIdChangeRegisterId = nil
  self.CurrentBossHealthMonsterUniqueId = nil
  self.RegisteredBossMonsterUniqueId = {}
  self.BossMonsterCanExecuteStateChangeDataMap = {}
  self.TeamBossHealthBarType = 5
  self.HealthBarTypeByMonsterUniqueId = {}
  self.BattleMonsterUniqueIdToInstanceId = {}
  self.BossMonsterHealthBarShowState = {}
end

function s_CSM_BHBUI_BossHealth:OnInitialize()
  self:RegisterBattleMonsterEvent()
  self.WeakCurve = nil
  self.WeakHandle = _SP.LoadManager:AsyncLoadAsset(self.SubModuleConfig.WeakCurvePath, self, self.OnWeakCurveLoaded, {}, "BossHealthWidgetSystem")
end

function s_CSM_BHBUI_BossHealth:OnUnInitialize()
  self:UnRegisterBattleMonsterEvent()
  self:UnRegisterLockMonsterChange()
  if self.WeakHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.WeakHandle)
  end
  self.WeakHandle = nil
  self.WeakCurve = nil
  self.RegisteredBossMonsterUniqueId = {}
  self.BossMonsterCanExecuteStateChangeDataMap = {}
  self.BossMonsterHealthBarShowState = {}
  self.MonsterCanExecuteStateChangeDelegate:RemoveAll()
end

function s_CSM_BHBUI_BossHealth:OnWeakCurveLoaded(DelegateID, AssetObject)
  self.WeakCurve = AssetObject
end

function s_CSM_BHBUI_BossHealth:RegisterMonsterCanExecuteChangeDelegate(LuaObject, Callback)
  if self.MonsterCanExecuteStateChangeDelegate == nil then
    return nil
  end
  return self.MonsterCanExecuteStateChangeDelegate:Register(LuaObject, Callback)
end

function s_CSM_BHBUI_BossHealth:UnRegisterMonsterCanExecuteChangeDelegate(BindID)
  if self.MonsterCanExecuteStateChangeDelegate == nil then
    return
  end
  self.MonsterCanExecuteStateChangeDelegate:UnRegister(BindID)
end

function s_CSM_BHBUI_BossHealth:BroadcastMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
  if self.MonsterCanExecuteStateChangeDelegate == nil then
    return
  end
  self.MonsterCanExecuteStateChangeDelegate:Broadcast(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
end

function s_CSM_BHBUI_BossHealth:RegisterBattleMonsterEvent()
  local BattleMonsterModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterModule then
    return
  end
  self.OnBattleMonsterSpawnedRegisterId = BattleMonsterModule:RegisterOnBattleMonsterSpawn(self, self.OnBattleMonsterSpawned)
  self.OnBattleMonsterDiedRegisterId = BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.OnBattleMonsterDied)
end

function s_CSM_BHBUI_BossHealth:UnRegisterBattleMonsterEvent()
  local BattleMonsterModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterModule then
    return
  end
  if self.OnBattleMonsterSpawnedRegisterId then
    BattleMonsterModule:UnregisterOnBattleMonsterSpawn(self.OnBattleMonsterSpawnedRegisterId)
    self.OnBattleMonsterSpawnedRegisterId = nil
  end
  if self.OnBattleMonsterDiedRegisterId then
    BattleMonsterModule:UnregisterOnBattleMonsterDied(self.OnBattleMonsterDiedRegisterId)
    self.OnBattleMonsterDiedRegisterId = nil
  end
end

function s_CSM_BHBUI_BossHealth:OnBattleMonsterSpawned(MonsterUniqueId, InstanceID, ArchetypeID)
  local bIsHealthBarBossType, HealtBarType = self.ParentSubModule:IsMonsterHealthBarBossType(MonsterUniqueId)
  if bIsHealthBarBossType then
    self.BattleMonsterUniqueIdToInstanceId[MonsterUniqueId] = InstanceID
    self.HealthBarTypeByMonsterUniqueId[MonsterUniqueId] = HealtBarType
    self:RegisterBossMonsterUniqueId(MonsterUniqueId)
    local Controller = self.ParentSubModule:GetBossHealthBarWidgetController()
    if Controller then
      local HealthWidgetData = self:GetHealthWidgetData(MonsterUniqueId)
      Controller:UpdateHealthWidgetInfo(HealthWidgetData)
    end
    _SP.Logger.Log("s_CSM_BHBUI_BossHealth:OnBattleMonsterSpawned : MonsterUniqueId" .. MonsterUniqueId)
  end
end

function s_CSM_BHBUI_BossHealth:OnBattleMonsterDied(MonsterUniqueId)
  if not self.ParentSubModule:IsMonsterHealthBarBossType(MonsterUniqueId) then
    return
  end
  _SP.Logger.Log("s_CSM_BHBUI_BossHealth:OnBattleMonsterDied : MonsterUniqueId" .. MonsterUniqueId)
  self.BattleMonsterUniqueIdToInstanceId[MonsterUniqueId] = nil
  self.HealthBarTypeByMonsterUniqueId[MonsterUniqueId] = nil
  self:UnRegisterBossMonsterUniqueId(MonsterUniqueId)
  self.ParentSubModule:CloseBossHealthWidget()
end

function s_CSM_BHBUI_BossHealth:GetUIName(MonsterInfoID)
  local BattleMonster = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonster then
    _SP.Logger.LogError("s_CSM_BHBUI_BossHealth:GetUIName GetOtherSubModule BattleMonsterSubModule error ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  end
  local MonsterInfo = BattleMonster:GetMonsterInfoByMonsterInfoID(MonsterInfoID)
  if not MonsterInfo then
    _SP.Logger.LogError("s_CSM_BHBUI_BossHealth:GetUIName  GetMonsterInfoByMonsterInfoID error ! MonsterInfoID is %q", MonsterInfoID)
    return "NAME_None"
  else
    return MonsterInfo.Name
  end
end

function s_CSM_BHBUI_BossHealth:RegisterBossMonsterUniqueId(ActorID)
  _SP.Logger.Log("s_CSM_BHBUI_BossHealth:RegisterBossMonsterUniqueId ActorID:" .. ActorID)
  self.RegisteredBossMonsterUniqueId[ActorID] = true
  self.CurrentBossHealthMonsterUniqueId = ActorID
  self:RegisterLockMonsterChange()
end

function s_CSM_BHBUI_BossHealth:UnRegisterBossMonsterUniqueId(ActorID)
  if self.ParentSubModule:IsMonsterHealthBarBossType(ActorID) then
    self:UpdateBossHealthBarWidgetByHealthWidgetData(ActorID, true)
    _SP.Logger.Log("s_CSM_BHBUI_BossHealth:UnRegisterBossMonsterUniqueId ActorID:" .. ActorID)
  end
  self.RegisteredBossMonsterUniqueId[ActorID] = nil
  self.BossMonsterCanExecuteStateChangeDataMap[ActorID] = nil
  self.BossMonsterHealthBarShowState[ActorID] = nil
  if self.CurrentBossHealthMonsterUniqueId == ActorID then
    self.CurrentBossHealthMonsterUniqueId = nil
  end
end

function s_CSM_BHBUI_BossHealth:GetHealthWidgetData(ActorID)
  return UE.USPHealthWidgetSystem.GetHealthWidgetData_CPP(_SP.GetWorld(), ActorID)
end

function s_CSM_BHBUI_BossHealth:CheckAndBroadcastMonsterCanExecuteStateChange(MonsterUniqueId, HealthWidgetData)
  local IsStunState = HealthWidgetData.StunBarData.IsStun
  local CanBeExecute = HealthWidgetData.StunBarData.CanBeExecuted
  local Stunned_Percent = HealthWidgetData.StunBarData.Stunned_Percent
  local IsExecuteTarget = HealthWidgetData.StunBarData.IsExecuteTarget
  if IsExecuteTarget and not CanBeExecute then
    self.CurrentBossHealthMonsterUniqueId = MonsterUniqueId
  end
  local bNeedBroadcast = false
  if self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId] == nil then
    self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId] = {}
    bNeedBroadcast = true
  elseif self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsStunState ~= IsStunState or self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].CanBeExecute ~= CanBeExecute or self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsExecuteTarget ~= IsExecuteTarget then
    bNeedBroadcast = true
  elseif self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].Stunned_Percent ~= Stunned_Percent then
    bNeedBroadcast = true
  end
  self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsStunState = IsStunState
  self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].CanBeExecute = CanBeExecute
  self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].IsExecuteTarget = IsExecuteTarget
  self.BossMonsterCanExecuteStateChangeDataMap[MonsterUniqueId].Stunned_Percent = Stunned_Percent
  if bNeedBroadcast then
    self:BroadcastMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
  end
end

function s_CSM_BHBUI_BossHealth:UpdateBossHealthBarWidgetByHealthWidgetData(MonsterUniqueId, bForceUpdate)
  local Controller = self.ParentSubModule:GetBossHealthBarWidgetController()
  if nil == Controller then
    return
  end
  local HealthWidgetData = self:GetHealthWidgetData(MonsterUniqueId)
  if nil ~= HealthWidgetData then
    if HealthWidgetData.bShow2DHealthBar ~= self.BossMonsterHealthBarShowState[MonsterUniqueId] then
      self.BossMonsterHealthBarShowState[MonsterUniqueId] = HealthWidgetData.bShow2DHealthBar
      if self.BossMonsterHealthBarShowState[MonsterUniqueId] then
        self.ParentSubModule:TryOpenBossHealthWidget(MonsterUniqueId, self.BattleMonsterUniqueIdToInstanceId[MonsterUniqueId])
      else
        self.ParentSubModule:CloseBossHealthWidget()
      end
    end
    local bMarkChangedUpdated = not bForceUpdate
    if HealthWidgetData.HealthBarData.bChanged or bForceUpdate then
      Controller:UpdateHealthBar(HealthWidgetData.HealthBarData)
      if bMarkChangedUpdated then
        HealthWidgetData.HealthBarData.bChanged = false
      end
    end
    if HealthWidgetData.StunBarData.bChanged or bForceUpdate then
      Controller:UpdateStunBar(HealthWidgetData.StunBarData)
      self:CheckAndBroadcastMonsterCanExecuteStateChange(MonsterUniqueId, HealthWidgetData)
      if bMarkChangedUpdated then
        HealthWidgetData.StunBarData.bChanged = false
      end
    end
    if HealthWidgetData.AbnormalStateData.bChanged or bForceUpdate then
      Controller:UpdateAbnormalState(HealthWidgetData.AbnormalStateData)
      if bMarkChangedUpdated then
        HealthWidgetData.AbnormalStateData.bChanged = false
      end
    end
    if HealthWidgetData.BuffUIData.bChanged or bForceUpdate then
      Controller:UpdateBuffUI(HealthWidgetData.BuffUIData)
      if bMarkChangedUpdated then
        HealthWidgetData.BuffUIData.bChanged = false
      end
    end
    if HealthWidgetData.ShieldUIData.bChanged or bForceUpdate then
      Controller:UpdateShieldUI(HealthWidgetData.ShieldUIData, HealthWidgetData.HealthBarData)
      if bMarkChangedUpdated then
        HealthWidgetData.ShieldUIData.bChanged = false
      end
    end
    Controller:UpdateVisibility(HealthWidgetData.bShow2DHealthBar)
    Controller:UpdateBossName(HealthWidgetData.MonsterInfoID)
    Controller:UpdateBossNameLock(HealthWidgetData)
  end
end

function s_CSM_BHBUI_BossHealth:RegisterLockMonsterChange()
  local BattleDynamicUI = self.ParentSubModule:GetOtherSubModule("BattleDynamicUI")
  if BattleDynamicUI and not self.LockMonsterUniqueIdChangeRegisterId then
    self.LockMonsterUniqueIdChangeRegisterId = BattleDynamicUI:RegisterLockMonsterUniqueIdChange(self, self.OnLockMonsterChanged)
  end
end

function s_CSM_BHBUI_BossHealth:UnRegisterLockMonsterChange()
  local BattleDynamicUI = self.ParentSubModule:GetOtherSubModule("BattleDynamicUI")
  if BattleDynamicUI and self.LockMonsterUniqueIdChangeRegisterId then
    BattleDynamicUI:UnRegisterLockMonsterUniqueIdChange(self.LockMonsterUniqueIdChangeRegisterId)
    self.LockMonsterUniqueIdChangeRegisterId = nil
  end
end

function s_CSM_BHBUI_BossHealth:OnLockMonsterChanged(MonsterUniqueId)
  if not self.RegisteredBossMonsterUniqueId[MonsterUniqueId] then
    return
  end
  self.CurrentBossHealthMonsterUniqueId = MonsterUniqueId
  self:UpdateBossHealthBarWidgetByHealthWidgetData(MonsterUniqueId, true)
end

function s_CSM_BHBUI_BossHealth:OnCoreTick(DeltaTime)
  for MonsterUniqueId, _ in pairs(self.RegisteredBossMonsterUniqueId) do
    if self.CurrentBossHealthMonsterUniqueId then
      if MonsterUniqueId == self.CurrentBossHealthMonsterUniqueId then
        local bIsTeamBossHealtBarType = self.HealthBarTypeByMonsterUniqueId[MonsterUniqueId] == self.TeamBossHealthBarType
        self:UpdateBossHealthBarWidgetByHealthWidgetData(MonsterUniqueId, bIsTeamBossHealtBarType)
      else
        local HealthWidgetData = self:GetHealthWidgetData(MonsterUniqueId)
        if nil ~= HealthWidgetData then
          self:CheckAndBroadcastMonsterCanExecuteStateChange(MonsterUniqueId, HealthWidgetData)
        end
      end
    end
  end
  self.OnCoreTickMultiDelegate:Broadcast(DeltaTime)
end

return s_CSM_BHBUI_BossHealth
