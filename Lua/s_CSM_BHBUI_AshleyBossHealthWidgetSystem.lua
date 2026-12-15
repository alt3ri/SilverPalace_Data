local s_CSM_BHBUI_AshleyBossHealthWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:OnConstruct()
  self.UILoadHandle = nil
  self.bAshleyBossHealthWidgetOpen = false
  self.AshleyBossBattlefield = nil
  self.AshleyBossBattlefield_OnStunTimePercentChange = _SP.DeclarationUtil.LuaDelegate()
  self.bStunState = false
  self.CanExecute = false
  self.IsExecuteTarget = false
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:OnInitialize()
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:OnUnInitialize()
  self.AshleyBossBattlefield_OnStunTimePercentChange:UnBind()
  self:DestroyUILoaderHandleWidget()
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:RequestAshleyBossHealthWidget()
  if self.bAshleyBossHealthWidgetOpen then
    return
  end
  if not self.UILoadHandle then
    local WidgetInfo = self.ParentSubModule.SubModuleConfig.AshleyBossWarHealthWidgetInfo
    local WidgetTypeTbl = {}
    WidgetTypeTbl[#WidgetTypeTbl + 1] = WidgetInfo
    self.UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetTypeTbl, self.ParentSubModule, "s_CSM_BHBUI_AshleyBossHealthWidgetSystem")
    if self.UILoadHandle then
      self.UILoadHandle:BindWidgetCreatedEvent(self, self.OnLoaderHandleWidgetCreated, WidgetInfo.WidgetPath)
    end
  end
  if self.UILoadHandle == nil then
    return
  end
  if not self.UILoadHandle:IsLoaded() then
    self.UILoadHandle:LoadWidget()
  end
  self.UILoadHandle:CreateWidget()
  self:RegisterAshleyBattleFieldEvent()
  self.bAshleyBossHealthWidgetOpen = true
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:OnLoaderHandleWidgetCreated(ControllerIDList, WidgetPath)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local UsedControllerID = ControllerIDList[1]
  local Controller = ViewModel:GetWidgetLuaObjectByID(UsedControllerID)
  if Controller then
    Controller:OnInitialize_ControllerBase()
    Controller:OnShow_ControllerBase()
  end
  for _, ControllerID in pairs(ControllerIDList) do
    if ControllerID ~= UsedControllerID then
      self.UILoadHandle:DestroyWidget(ControllerID)
    end
  end
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:DestroyUILoaderHandleWidget()
  if self.UILoadHandle then
    self.UILoadHandle:ReleaseAll()
    self.UILoadHandle = nil
  end
  self:UnRegisterAshleyBattleFieldEvent()
  self.bAshleyBossHealthWidgetOpen = false
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:RegisterAshleyBattleFieldEvent()
  local AshleyBossWarModule = self.ParentSubModule:GetOtherSubModule("AshleyBossWarModule")
  self.AshleyBossWarExecuteSystem = AshleyBossWarModule and AshleyBossWarModule:GetSubModuleSystem("Execute") or nil
  if self.AshleyBossWarExecuteSystem and self.AshleyBossWarExecuteSystem.ExecuteState and not self.ExecuteStateUpdateRegisterId then
    self.ExecuteStateUpdateRegisterId = self.AshleyBossWarExecuteSystem.OnExecuteStateUpdate:Register(self, self.ExecuteStateUpdate)
  end
  local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if not BattleFieldModule then
    _SP.Logger.LogError("c_UMG_Ashley_Boss_HealthWidget_New : BattleFieldModule is nil")
    return
  end
  local AshleyBossBattlefield = BattleFieldModule:GetCurrentBattleField()
  if nil == AshleyBossBattlefield then
    _SP.Logger.LogError("c_UMG_Ashley_Boss_HealthWidget_New : battlefield_ashleyboss is nil")
    return
  end
  AshleyBossBattlefield.OnStunTimePercentChange:Bind(self, self.AshleyBoss_StunTimePercentChange)
  self.AshleyBossBattlefield = AshleyBossBattlefield
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:UnRegisterAshleyBattleFieldEvent()
  if self.AshleyBossBattlefield and self.AshleyBossBattlefield.OnStunTimePercentChange then
    self.AshleyBossBattlefield.OnStunTimePercentChange:UnBind()
  end
  if self.AshleyBossWarExecuteSystem and self.AshleyBossWarExecuteSystem.OnExecuteStateUpdate and self.ExecuteStateUpdateRegisterId then
    self.AshleyBossWarExecuteSystem.OnExecuteStateUpdate:UnRegister(self.ExecuteStateUpdateRegisterId)
    self.ExecuteStateUpdateRegisterId = nil
  end
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:AshleyBoss_StunTimePercentChange()
  self.AshleyBossBattlefield_OnStunTimePercentChange:ExecuteIfBind()
  self:UpdateExecutionWidget()
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:ExecuteStateUpdate(ExecuteState)
  if not self.AshleyBossWarExecuteSystem then
    return
  end
  if ExecuteState == self.AshleyBossWarExecuteSystem.ExecuteState.CAN_EXECUTE then
    self.CanExecute = true
    self.bStunState = true
    self.IsExecuteTarget = true
    self:UpdateExecutionWidget()
  elseif ExecuteState == self.AshleyBossWarExecuteSystem.ExecuteState.STUN then
    self.bStunState = true
    if self.CanExecute then
      self.CanExecute = false
      if self.AshleyBossBattlefield then
        local StunPercent = self.AshleyBossBattlefield:GetStunRemainingTimePercent()
        if StunPercent < 0.1 then
          self.bStunState = false
        end
      end
      self:UpdateExecutionWidget()
      self.IsExecuteTarget = false
    else
      self:UpdateExecutionWidget()
    end
  elseif ExecuteState == self.AshleyBossWarExecuteSystem.ExecuteState.NORMAL then
    self.bStunState = false
    self.CanExecute = false
    self.IsExecuteTarget = false
    self:UpdateExecutionWidget()
  else
    self.bStunState = false
    self.CanExecute = false
    self.IsExecuteTarget = false
  end
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:GetBattleDynamicUIExecutionWidgetLuaObject()
  local BattleDynamicUI = self.ParentSubModule:GetOtherSubModule("BattleDynamicUI")
  if BattleDynamicUI then
    local ViewModel = BattleDynamicUI:GetViewModel()
    if ViewModel then
      local Controller = ViewModel:GetWidgetLuaObject("UMG_ExecutionMark")
      return Controller
    end
  end
end

function s_CSM_BHBUI_AshleyBossHealthWidgetSystem:UpdateExecutionWidget()
  local BattleDynamicUI = self.ParentSubModule:GetOtherSubModule("BattleDynamicUI")
  if BattleDynamicUI then
    local CurrentLockWidgetMonsterUniqueId
    local StunPercent = 0
    if self.AshleyBossBattlefield then
      StunPercent = self.AshleyBossBattlefield:GetStunRemainingTimePercent()
    end
    local LockWidgetSystem = BattleDynamicUI:GetSubModuleSystem("LockWidgetSystem")
    if LockWidgetSystem then
      CurrentLockWidgetMonsterUniqueId = LockWidgetSystem:GetCurrentLockWidgetMonsterUniqueId()
      if CurrentLockWidgetMonsterUniqueId then
        LockWidgetSystem:OnAshleyBossCanExecuteChange(CurrentLockWidgetMonsterUniqueId, self.bStunState, self.CanExecute, self.IsExecuteTarget)
      end
    end
    local ExecutionMarkWidgetSystem = BattleDynamicUI:GetSubModuleSystem("ExecutionMarkWidgetSystem")
    if ExecutionMarkWidgetSystem and CurrentLockWidgetMonsterUniqueId then
      ExecutionMarkWidgetSystem:OnAshleyBossCanExecuteChange(CurrentLockWidgetMonsterUniqueId, self.bStunState, self.CanExecute, self.IsExecuteTarget, StunPercent)
    end
  end
end

return s_CSM_BHBUI_AshleyBossHealthWidgetSystem
