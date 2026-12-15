local s_CSM_BDUI_LockWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BDUI_LockWidgetSystem:OnConstruct()
  self.SpawnedMonsterUniqueIdMap = {}
  self.bStunAndCanExecuteByMonsterUniqueId = {}
  self.ExecutionMarkShowStateByMonsterUniqueId = {}
  self.bCurrentLockWidgetToExecutionAnimationShowState = nil
  self.CurrentLockWidgetMonsterUniqueId = nil
  self.MonsterCanExecuteDelegateID = nil
  self.BossMonsterCanExecuteDelegateID = nil
  self.bLockWidgetShow = false
  self.bMainUIDeActiveState = false
  self.OnCurrentLockMonsterUniqueIdChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RoleManagerSubModule = nil
end

function s_CSM_BDUI_LockWidgetSystem:OnInitialize()
  local BattleMonsterModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if BattleMonsterModule then
    self.OnBattleMonsterSpawnedRegisterId = BattleMonsterModule:RegisterOnBattleMonsterSpawn(self, self.OnBattleMonsterSpawned)
    self.OnBattleMonsterDiedRegisterId = BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.OnBattleMonsterDied)
  end
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if RoleManagerSubModule then
    self.RoleManagerSubModule = RoleManagerSubModule
  end
  self:RegisterMonsterCanExecuteChangeDelegate()
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.UIControllerSubModule then
    _SP.Logger.LogWarn("s_CSM_BDUI_LockWidgetSystem: UIControllerSubModule is nil")
  else
    self.Bind_OnMainUIActive = self.UIControllerSubModule.Delegate_OnMainUIActive:Register(self, self.OnMainUIActive)
    self.Bind_OnMainUIDeActive = self.UIControllerSubModule.Delegate_OnMainUIDeActive:Register(self, self.OnMainUIDeActive)
  end
end

function s_CSM_BDUI_LockWidgetSystem:OnUnInitialize()
  self:UnRegisterBattleMonsterEvent()
  self:UnregisterMonsterCanExecuteChangeDelegate()
  self.OnCurrentLockMonsterUniqueIdChangeDelegate:RemoveAll()
  if self.UIControllerSubModule then
    self.UIControllerSubModule.Delegate_OnMainUIActive:UnRegister(self.Bind_OnMainUIActive)
    self.UIControllerSubModule.Delegate_OnMainUIDeActive:UnRegister(self.Bind_OnMainUIDeActive)
  end
end

function s_CSM_BDUI_LockWidgetSystem:UnRegisterBattleMonsterEvent()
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

function s_CSM_BDUI_LockWidgetSystem:OnBattleMonsterSpawned(MonsterUniqueId)
  self.SpawnedMonsterUniqueIdMap[MonsterUniqueId] = true
end

function s_CSM_BDUI_LockWidgetSystem:OnBattleMonsterDied(MonsterUniqueId)
  self.SpawnedMonsterUniqueIdMap[MonsterUniqueId] = nil
  self.bStunAndCanExecuteByMonsterUniqueId[MonsterUniqueId] = nil
  self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] = nil
  if nil == next(self.SpawnedMonsterUniqueIdMap) then
    self:HideLockWidget()
  end
end

function s_CSM_BDUI_LockWidgetSystem:RegisterMonsterCanExecuteChangeDelegate()
  if not self.MonsterCanExecuteDelegateID then
    local SceneWidgetManagerSubModule = self.ParentSubModule:GetOtherSubModule("SceneWidgetManager")
    if SceneWidgetManagerSubModule then
      local MonsterHealthWidgetSystem = SceneWidgetManagerSubModule:GetSubModuleSystem("MonsterHealthWidgetSystem")
      if MonsterHealthWidgetSystem then
        self.MonsterCanExecuteDelegateID = MonsterHealthWidgetSystem:RegisterMonsterCanExecuteChangeDelegate(self, self.OnMonsterCanExecuteChange)
      end
    end
  end
  if not self.BossMonsterCanExecuteDelegateID then
    local BossHealthUISubModule = self.ParentSubModule:GetOtherSubModule("BossHealthBarUI")
    if BossHealthUISubModule then
      local BossHealthSystem = BossHealthUISubModule:GetSubModuleSystem("BossHealth")
      if BossHealthSystem then
        self.BossMonsterCanExecuteDelegateID = BossHealthSystem:RegisterMonsterCanExecuteChangeDelegate(self, self.OnMonsterCanExecuteChange)
      end
    end
  end
end

function s_CSM_BDUI_LockWidgetSystem:UnregisterMonsterCanExecuteChangeDelegate()
  if self.MonsterCanExecuteDelegateID then
    local SceneWidgetManagerSubModule = self.ParentSubModule:GetOtherSubModule("SceneWidgetManager")
    if SceneWidgetManagerSubModule then
      local MonsterHealthWidgetSystem = SceneWidgetManagerSubModule:GetSubModuleSystem("MonsterHealthWidgetSystem")
      if MonsterHealthWidgetSystem then
        MonsterHealthWidgetSystem:UnRegisterMonsterCanExecuteChangeDelegate(self.MonsterCanExecuteDelegateID)
        self.MonsterCanExecuteDelegateID = nil
      end
    end
  end
  if self.BossMonsterCanExecuteDelegateID then
    local BossHealthUISubModule = self.ParentSubModule:GetOtherSubModule("BossHealthBarUI")
    if BossHealthUISubModule then
      local BossHealthSystem = BossHealthUISubModule:GetSubModuleSystem("BossHealth")
      if BossHealthSystem then
        BossHealthSystem:UnRegisterMonsterCanExecuteChangeDelegate(self.BossMonsterCanExecuteDelegateID)
        self.BossMonsterCanExecuteDelegateID = nil
      end
    end
  end
end

function s_CSM_BDUI_LockWidgetSystem:OnAshleyBossCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget)
  self:OnMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget)
end

function s_CSM_BDUI_LockWidgetSystem:OnMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent, IsNormalWeak)
  if not self.SpawnedMonsterUniqueIdMap[MonsterUniqueId] then
    return
  end
  local bStunAndCanExecute = IsStunState and CanBeExecute
  if self.bStunAndCanExecuteByMonsterUniqueId[MonsterUniqueId] ~= bStunAndCanExecute then
    self.bStunAndCanExecuteByMonsterUniqueId[MonsterUniqueId] = bStunAndCanExecute
    self:UpdateLockWidgetCanExecuteStateColor(MonsterUniqueId, bStunAndCanExecute)
  end
  local bExecutionMarkShowState = IsStunState and IsExecuteTarget and CanBeExecute
  if self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] ~= bExecutionMarkShowState then
    self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] = bExecutionMarkShowState
    self:UpdateLockWidgetToExecutionAnimation(MonsterUniqueId, bExecutionMarkShowState)
  end
end

function s_CSM_BDUI_LockWidgetSystem:OnMainUIDeActive()
  self:HideLockWidget()
  self.bMainUIDeActiveState = true
end

function s_CSM_BDUI_LockWidgetSystem:DisableLockWidgetByLockType(bHardLock)
  local LockWidgetController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_HardLockMark")
  if LockWidgetController then
    LockWidgetController:SetLockTypeVisible(bHardLock, false)
  end
end

function s_CSM_BDUI_LockWidgetSystem:EnableLockWidgetByLockType(bHardLock)
  local LockWidgetController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_HardLockMark")
  if LockWidgetController then
    LockWidgetController:SetLockTypeVisible(bHardLock, true)
  end
end

function s_CSM_BDUI_LockWidgetSystem:OnMainUIActive()
  self.bMainUIDeActiveState = false
end

function s_CSM_BDUI_LockWidgetSystem:ShowLockWidget()
  if self.bMainUIDeActiveState then
    return
  end
  if not self.bLockWidgetShow then
    self.bLockWidgetShow = true
    self.ParentSubModule:OpenWidget("UMG_HardLockMark")
  end
end

function s_CSM_BDUI_LockWidgetSystem:HideLockWidget()
  if self.bLockWidgetShow then
    self.bLockWidgetShow = false
    self.ParentSubModule:CloseWidget("UMG_HardLockMark")
  end
end

function s_CSM_BDUI_LockWidgetSystem:UpdateLockWidgetCanExecuteStateColor(MonsterUniqueId, bCanExecute)
  if self.CurrentLockWidgetMonsterUniqueId == MonsterUniqueId then
    local LockWidgetController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_HardLockMark")
    if LockWidgetController then
      LockWidgetController:UpdateLockStunStateColor(bCanExecute or false)
    end
  end
end

function s_CSM_BDUI_LockWidgetSystem:UpdateLockWidgetToExecutionAnimation(ExecutionWidgetChangeMonsterUniqueId, bShowExecution)
  if not self.SpawnedMonsterUniqueIdMap[ExecutionWidgetChangeMonsterUniqueId] then
    return
  end
  if self.CurrentLockWidgetMonsterUniqueId ~= ExecutionWidgetChangeMonsterUniqueId then
    return
  end
  bShowExecution = bShowExecution or false
  if self.bCurrentLockWidgetToExecutionAnimationShowState == bShowExecution then
    return
  end
  self.bCurrentLockWidgetToExecutionAnimationShowState = bShowExecution
  local LockWidgetController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_HardLockMark")
  if LockWidgetController then
    if bShowExecution then
      LockWidgetController:PlayLockOutAnimation()
    else
      LockWidgetController:PlayLockInAnimation()
    end
  end
end

function s_CSM_BDUI_LockWidgetSystem:GetCurrentLockWidgetMonsterUniqueId()
  return self.CurrentLockWidgetMonsterUniqueId
end

function s_CSM_BDUI_LockWidgetSystem:RegisterLockMonsterUniqueIdChange(LuaObject, CallBack)
  return self.OnCurrentLockMonsterUniqueIdChangeDelegate:Register(LuaObject, CallBack)
end

function s_CSM_BDUI_LockWidgetSystem:UnRegisterLockMonsterUniqueIdChange(RegisterID)
  self.OnCurrentLockMonsterUniqueIdChangeDelegate:UnRegister(RegisterID)
end

function s_CSM_BDUI_LockWidgetSystem:OnCoreTick(DeltaTime)
  if not next(self.SpawnedMonsterUniqueIdMap) then
    self:HideLockWidget()
    return
  end
  if self.RoleManagerSubModule then
    local MonsterUniqueId, bHardLockOrSoftLock, bOutHidden, ScreenPositionX, ScreenPositionY = self.RoleManagerSubModule:GetLockData()
    if MonsterUniqueId then
      if not self.SpawnedMonsterUniqueIdMap[MonsterUniqueId] or bOutHidden then
        self:HideLockWidget()
        return
      end
      if 0 == ScreenPositionX and 0 == ScreenPositionY or ScreenPositionX < 0 or ScreenPositionY < 0 then
        self:HideLockWidget()
        return
      end
      self:ShowLockWidget()
      local LockWidgetController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_HardLockMark")
      if LockWidgetController then
        LockWidgetController:ChangeLockType(bHardLockOrSoftLock)
      end
      if self.CurrentLockWidgetMonsterUniqueId ~= MonsterUniqueId then
        self.CurrentLockWidgetMonsterUniqueId = MonsterUniqueId
        self:UpdateLockWidgetCanExecuteStateColor(MonsterUniqueId, self.bStunAndCanExecuteByMonsterUniqueId[MonsterUniqueId])
        self:UpdateLockWidgetToExecutionAnimation(MonsterUniqueId, self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId])
        self.OnCurrentLockMonsterUniqueIdChangeDelegate:Broadcast(MonsterUniqueId)
      end
    end
  end
end

function s_CSM_BDUI_LockWidgetSystem:AddWidgetToLockWidgetPanel(Widget, PositionX, PositionY)
  local LockWidgetController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_HardLockMark")
  if LockWidgetController then
    LockWidgetController:AddWidgetToPanel(Widget, PositionX, PositionY)
  end
end

return s_CSM_BDUI_LockWidgetSystem
