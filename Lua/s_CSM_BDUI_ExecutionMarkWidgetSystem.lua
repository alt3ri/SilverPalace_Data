local s_CSM_SWM_ExecutionMarkWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnConstruct()
  self.SpawnedMonsterUniqueIdMap = {}
  self.NeedUpdateExecutionMarkMonsterUniqueIdMap = {}
  self.MonsterExecuteSystem = nil
  self.ControllerIDMap = {}
  self.LoadingWidgetMapByMonsterUniqueId = {}
  self.ControllerIDByMonsterUniqueIdMap = {}
  self.DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap = {}
  self.MonsterCanExecuteDelegateID = nil
  self.BossMonsterCanExecuteDelegateID = nil
  self.ExecutionMarkShowStateByMonsterUniqueId = {}
  self.PendingCreateWidgetMonsterUniqueId = {}
  self.UILoadHandle = nil
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnInitialize()
  local BattleMonsterModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if BattleMonsterModule then
    self.OnBattleMonsterSpawnedRegisterId = BattleMonsterModule:RegisterOnBattleMonsterSpawn(self, self.OnBattleMonsterSpawned)
    self.OnBattleMonsterDiedRegisterId = BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.OnBattleMonsterDied)
    local MonsterExecuteSystem = BattleMonsterModule:GetSubModuleSystem("MonsterExecuteSystem")
    if MonsterExecuteSystem then
      self.MonsterExecuteSystem = MonsterExecuteSystem
    end
  end
  self:RegisterMonsterCanExecuteChangeDelegate()
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnUnInitialize()
  self:UnregisterMonsterCanExecuteChangeDelegate()
  self:UnRegisterBattleMonsterEvent()
  self:ReleaseAllWidget()
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:UnRegisterBattleMonsterEvent()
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

function s_CSM_SWM_ExecutionMarkWidgetSystem:ReleaseAllWidget()
  for MonsterUniqueId, ControllerId in pairs(self.ControllerIDMap) do
    local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerId)
    if Controller then
      Controller:OnHide_ControllerBase()
      Controller:OnUnInitialize_ControllerBase()
    end
    if self.UILoadHandle then
      self.UILoadHandle:DestroyWidget(ControllerId)
    end
  end
  self.ControllerIDMap = {}
  if self.UILoadHandle then
    self.UILoadHandle:ReleaseAll()
    self.UILoadHandle = nil
  end
  self.LoadingWidgetMapByMonsterUniqueId = {}
  self.PendingCreateWidgetMonsterUniqueId = {}
  self.DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap = {}
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnBattleMonsterSpawned(MonsterUniqueId)
  self.SpawnedMonsterUniqueIdMap[MonsterUniqueId] = true
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnBattleMonsterDied(MonsterUniqueId)
  self.SpawnedMonsterUniqueIdMap[MonsterUniqueId] = nil
  self.NeedUpdateExecutionMarkMonsterUniqueIdMap[MonsterUniqueId] = nil
  self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] = nil
  if self.CurrentShowingExecutionMarkMonsterUniqueId == MonsterUniqueId then
    local ViewModel = self.ParentSubModule:GetViewModel()
    local Controller = ViewModel:GetWidgetLuaObject("UMG_ExecutionMark")
    self.CurrentShowingExecutionMarkMonsterUniqueId = nil
    if Controller then
      for PendingMonsterUniqueId, bShowState in pairs(self.ExecutionMarkShowStateByMonsterUniqueId) do
        if bShowState then
          self.CurrentShowingExecutionMarkMonsterUniqueId = PendingMonsterUniqueId
          Controller:SetMonsterUniqueId(PendingMonsterUniqueId)
          break
        end
      end
      if nil == self.CurrentShowingExecutionMarkMonsterUniqueId then
        Controller:PlayCommonOutAnimation()
      end
    end
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:RegisterMonsterCanExecuteChangeDelegate()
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

function s_CSM_SWM_ExecutionMarkWidgetSystem:UnregisterMonsterCanExecuteChangeDelegate()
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

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnAshleyBossCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local Controller = ViewModel:GetWidgetLuaObject("UMG_ExecutionMark")
  if Controller then
    Controller:SetUseLockPosition(true)
  end
  self:OnMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnMonsterCanExecuteChange(MonsterUniqueId, IsStunState, CanBeExecute, IsExecuteTarget, Stunned_Percent)
  if not self.SpawnedMonsterUniqueIdMap[MonsterUniqueId] then
    return
  end
  local ViewModel = self.ParentSubModule:GetViewModel()
  local Controller = ViewModel:GetWidgetLuaObject("UMG_ExecutionMark")
  local bExecutionMarkShowState = IsStunState and IsExecuteTarget and CanBeExecute
  if Controller then
    if self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] ~= bExecutionMarkShowState then
      if bExecutionMarkShowState then
        Controller:SetMonsterUniqueId(MonsterUniqueId)
        if self.CurrentShowingExecutionMarkMonsterUniqueId == nil then
          Controller:PlayCommonInAnimation()
        end
        self.CurrentShowingExecutionMarkMonsterUniqueId = MonsterUniqueId
        self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] = true
        self.NeedUpdateExecutionMarkMonsterUniqueIdMap[MonsterUniqueId] = true
      else
        self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] = nil
        if self.CurrentShowingExecutionMarkMonsterUniqueId == MonsterUniqueId then
          if IsExecuteTarget and Stunned_Percent > 0 then
            Controller:PlayExecutionAnimation()
            self.CurrentShowingExecutionMarkMonsterUniqueId = nil
          else
            self.CurrentShowingExecutionMarkMonsterUniqueId = nil
            for PendingMonsterUniqueId, bShowState in pairs(self.ExecutionMarkShowStateByMonsterUniqueId) do
              if bShowState then
                self.CurrentShowingExecutionMarkMonsterUniqueId = PendingMonsterUniqueId
                Controller:SetMonsterUniqueId(PendingMonsterUniqueId)
                break
              end
            end
            if self.CurrentShowingExecutionMarkMonsterUniqueId == nil then
              Controller:PlayCommonOutAnimation()
            end
          end
        end
        self.NeedUpdateExecutionMarkMonsterUniqueIdMap[MonsterUniqueId] = nil
      end
    end
    if bExecutionMarkShowState and MonsterUniqueId == self.CurrentShowingExecutionMarkMonsterUniqueId then
      Controller:UpdateExecutionPercent(Stunned_Percent)
    end
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnCoreTick(DeltaTime)
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:GetExecutionMarkWidgetInfo()
  return self.ParentSubModule.SubModuleConfig.ExecutionMarkWidgetInfo
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:RequestExecutionMarkWidget(MonsterUniqueId)
  local WidgetTypeInfo = self:GetExecutionMarkWidgetInfo()
  if nil == WidgetTypeInfo then
    return
  end
  _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:CreateWidgetByLoaderHandle MonsterUniqueId : %q, WidgetControllerPath:%q", MonsterUniqueId, WidgetTypeInfo.LuaFile)
  if self.LoadingWidgetMapByMonsterUniqueId[MonsterUniqueId] then
    return
  end
  local WidgetBluePrintPath = WidgetTypeInfo.WidgetPath
  if not self.UILoadHandle then
    local WidgetTypeTbl = {}
    WidgetTypeTbl[#WidgetTypeTbl + 1] = WidgetTypeInfo
    self.UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetTypeTbl, self.ParentSubModule, "s_CSM_SWM_ExecutionMarkWidgetSystem")
    self.UILoadHandle:BindWidgetCreatedEvent(self, self.OnLoaderHandleWidgetCreated, WidgetBluePrintPath)
  end
  if nil == self.UILoadHandle then
    return
  end
  self.PendingCreateWidgetMonsterUniqueId[#self.PendingCreateWidgetMonsterUniqueId + 1] = MonsterUniqueId
  self.LoadingWidgetMapByMonsterUniqueId[MonsterUniqueId] = true
  if not self.UILoadHandle:IsLoaded() then
    self.UILoadHandle:LoadWidget()
  end
  self.UILoadHandle:CreateWidget()
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnLoaderHandleWidgetCreated(ControllerIDList, WidgetPath)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local ValidControllerIDList = ControllerIDList
  while #self.PendingCreateWidgetMonsterUniqueId > 0 do
    local MonsterUniqueId = self.PendingCreateWidgetMonsterUniqueId[1]
    if next(self.LoadingWidgetMapByMonsterUniqueId) == nil or 0 == #ValidControllerIDList then
      break
    end
    if self.LoadingWidgetMapByMonsterUniqueId[MonsterUniqueId] then
      local ControllerID = ValidControllerIDList[1]
      _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:OnUIBlueprintCreated, MonsterUniqueId:%q, WidgetPath:%q", MonsterUniqueId, WidgetPath)
      local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerID)
      if Controller then
        self.ControllerIDMap[MonsterUniqueId] = ControllerID
        if nil == self.DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap then
          self:OnExecutionMarkWidgetDestroyUIBlueprint(MonsterUniqueId)
          _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:OnUIBlueprintCreated: DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap is nil")
        elseif self.DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap[MonsterUniqueId] == true then
          self:OnExecutionMarkWidgetDestroyUIBlueprint(MonsterUniqueId)
          _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:OnUIBlueprintCreated: MonsterUniqueId:%q is marked Destroyed", MonsterUniqueId)
        else
          Controller:OnInitialize_ControllerBase()
          Controller:OnShow_ControllerBase()
          Controller:SetMonsterUniqueId(MonsterUniqueId)
          if self.ExecutionMarkShowStateByMonsterUniqueId[MonsterUniqueId] then
            self.NeedUpdateExecutionMarkMonsterUniqueIdMap[MonsterUniqueId] = true
          end
        end
      end
      self.LoadingWidgetMapByMonsterUniqueId[MonsterUniqueId] = nil
      table.remove(ValidControllerIDList, 1)
    end
    table.remove(self.PendingCreateWidgetMonsterUniqueId, 1)
  end
  for _, ControllerID in pairs(ValidControllerIDList) do
    self.UILoadHandle:DestroyWidget(ControllerID)
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:GetController(MonsterUniqueId)
  if self.ControllerIDMap[MonsterUniqueId] then
    local ControllerID = self.ControllerIDMap[MonsterUniqueId]
    local ViewModel = self.ParentSubModule:GetViewModel()
    local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerID)
    return Controller
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:MarkDestroyBeforeCreate(MonsterUniqueId)
  if self.LoadingWidgetMapByMonsterUniqueId[MonsterUniqueId] then
    self.DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap[MonsterUniqueId] = true
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:RequestDestroyExecutionMarkWidget(MonsterUniqueId)
  _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:RequestDestroyExecutionMarkWidget MonsterUniqueId:%q", MonsterUniqueId)
  if self.ControllerIDMap[MonsterUniqueId] ~= nil then
    self:OnExecutionMarkWidgetDestroyUIBlueprint(MonsterUniqueId)
  else
    _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:OnExecutionMarkWidgetDestroyUIBlueprint Controller is nil MonsterUniqueId : %s", tostring(MonsterUniqueId))
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:OnExecutionMarkWidgetDestroyUIBlueprint(MonsterUniqueId)
  _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:OnExecutionMarkWidgetDestroyUIBlueprint MonsterUniqueId:%q", MonsterUniqueId)
  if self.ControllerIDMap[MonsterUniqueId] ~= nil then
    local ControllerId = self.ControllerIDMap[MonsterUniqueId]
    local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerId)
    if Controller then
      Controller:OnHide_ControllerBase()
      Controller:OnUnInitialize_ControllerBase()
    end
    self.ControllerIDMap[MonsterUniqueId] = nil
    if self.UILoadHandle then
      self.UILoadHandle:DestroyWidget(ControllerId)
    end
  elseif nil ~= self.DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap[MonsterUniqueId] then
    _SP.UIManager:UILog("s_CSM_SWM_ExecutionMarkWidgetSystem:DestroyExecutionMarkWidget MonsterUniqueId : %q is marked Destroyed", MonsterUniqueId)
    self.DestroyBeforeCreateExecutionMarkWidgetRegisterIdMap[MonsterUniqueId] = nil
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:ShowExecutionWidgetByMonsterUniqueId(MonsterUniqueId)
  local Controller = self:GetController(MonsterUniqueId)
  if Controller then
    Controller:OnShow_ControllerBase()
    self.NeedUpdateExecutionMarkMonsterUniqueIdMap[MonsterUniqueId] = true
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:HideExecutionWidgetByMonsterUniqueId(MonsterUniqueId)
  local Controller = self:GetController(MonsterUniqueId)
  if Controller then
    Controller:OnHide_ControllerBase()
    self.NeedUpdateExecutionMarkMonsterUniqueIdMap[MonsterUniqueId] = nil
  end
end

function s_CSM_SWM_ExecutionMarkWidgetSystem:GetCanExecuteMonsterExecutionWidget()
  local ViewModel = self.ParentSubModule:GetViewModel()
  local Controller = ViewModel:GetWidgetLuaObject("UMG_ExecutionMark")
  if Controller and Controller.WidgetBP and self.CurrentShowingExecutionMarkMonsterUniqueId then
    if self.MonsterExecuteSystem then
      local PositionX, PositionY = self.MonsterExecuteSystem:GetExecuteTargetScreenPosition(self.CurrentShowingExecutionMarkMonsterUniqueId)
      if Controller:UpdateCanvasPanelSlotPosition(PositionX, PositionY) then
        Controller:DirectlyShowForGuide()
      end
    end
    return Controller.WidgetBP.Execution
  end
  return nil
end

return s_CSM_SWM_ExecutionMarkWidgetSystem
