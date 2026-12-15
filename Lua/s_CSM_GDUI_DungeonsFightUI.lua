local s_CSM_GDUI_DungeonsFightUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_DungeonsFightUI:OnConstruct(waitingList)
end

function s_CSM_GDUI_DungeonsFightUI:OnInitialize(waitingList)
  self.ProxyHandle_DungeonBattleEndAnimation = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonBattleEndAnimation
  })
  self.ProxyHandle_DungeonTask = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Dungeon_Task,
    WidgetName = "UMG_Dungeon_Task"
  })
  self.ProxyHandle_CharacterTrialQuickBtn = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterTrialQuickBtn,
    WidgetName = "UMG_CharacterTrial_QuickBtn"
  })
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if self.RepeatableDungeonSystemModule then
    self.OnDungeonBattleStartHandle = self.RepeatableDungeonSystemModule:RegisterDungeonBattleStart(self, self.OnDungeonBattleStart)
    self.OnDungeonBattleEndHandle = self.RepeatableDungeonSystemModule:RegisterDungeonFinish(self, self.OnDungeonBattleEnd)
  end
end

function s_CSM_GDUI_DungeonsFightUI:OnUnInitialize()
  if self.RepeatableDungeonSystemModule then
    if self.OnDungeonBattleStartHandle then
      self.RepeatableDungeonSystemModule:UnregisterDungeonBattleStart(self.OnDungeonBattleStartHandle)
      self.OnDungeonBattleStartHandle = nil
    end
    if self.OnDungeonBattleEndHandle then
      self.RepeatableDungeonSystemModule:UnregisterDungeonFinish(self.OnDungeonBattleEndHandle)
      self.OnDungeonBattleEndHandle = nil
    end
  end
end

function s_CSM_GDUI_DungeonsFightUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_GDUI_DungeonsFightUI:OnActive()
end

function s_CSM_GDUI_DungeonsFightUI:OnClear(waitingList)
end

function s_CSM_GDUI_DungeonsFightUI:CloseThisWidget()
  if self.ProxyHandle_DungeonTask then
    self.ProxyHandle_DungeonTask:TryExitSystem()
  end
end

function s_CSM_GDUI_DungeonsFightUI:OnDungeonBattleStart(BattleID)
  _SP.Logger.Log("s_CSM_GDUI_DungeonsFightUI:OnDungeonBattleEnd", BattleID)
  local Controller_Main = self.ViewModel:GetWidgetLuaObject("UMG_DungeonsMainUI")
  if Controller_Main then
    Controller_Main:PlayStartInAnimation()
  end
end

function s_CSM_GDUI_DungeonsFightUI:OnDungeonBattleEnd(bIsSuccess)
  _SP.Logger.Log("s_CSM_GDUI_DungeonsFightUI:OnDungeonBattleEnd", bIsSuccess)
  if bIsSuccess then
    _SP.SystemFunctionController:SwitchDependentGroup("Dependent_DungeonBattleEndAnimation", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  end
end

function s_CSM_GDUI_DungeonsFightUI:OnSystemFunctionActive(Params, SystemFunctionType)
  if SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonBattleEndAnimation then
    local Controller_Main = self.ViewModel:GetWidgetLuaObject("UMG_DungeonsMainUI")
    if Controller_Main then
      Controller_Main:PlayVictoryInAnimation()
    end
    self.ProxyHandle_DungeonBattleEndAnimation:OnSystemFunctionActiveFinish()
  elseif SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Dungeon_Task then
    self.SwitcherHandle = Params.SwitcherHandle
    local ParamsVars = Params.ActiveParams.active_reason
    if ParamsVars then
      local DungeonId = ParamsVars[1]
      self.bOpenShowCountdown = ParamsVars[2]
      local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonId)
      if DungeonData then
        local Sys = self.ParentSubModule:GetSubModuleSystem("DungeonInfo")
        Sys:InitDataByDungeonsSys(DungeonId, DungeonData.DungeonTypeID)
      end
    end
    self.ViewModel:OpenWidget("UMG_Dungeon_Task")
  elseif SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterTrialQuickBtn then
    local CharacterTrialSystem = self:GetOtherSubModule("CharacterTrailSystem")
    if CharacterTrialSystem and CharacterTrialSystem:GetCurrentDungeonTrailInfo() then
      self.ParentSubModule:OpenWidget("UMG_CharacterTrial_QuickBtn")
    end
  end
  self.ParentSubModule:OpenWidget("UMG_DungeonsMainUI")
  if self.bOpenShowCountdown == true then
    local Controller_Main = self.ViewModel:GetWidgetLuaObject("UMG_DungeonsMainUI")
    if Controller_Main then
      Controller_Main:SetCountdownVisibility(true)
    end
  end
  self.bOpenShowCountdown = nil
end

function s_CSM_GDUI_DungeonsFightUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonBattleEndAnimation then
    self.ProxyHandle_DungeonBattleEndAnimation:OnSystemFunctionDeActiveFinish()
  elseif SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Dungeon_Task then
    self.ParentSubModule:CloseWidget("UMG_DungeonsMainUI")
    self.ViewModel:CloseWidget("UMG_Dungeon_Task")
  elseif SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterTrialQuickBtn then
    self.ParentSubModule:CloseWidget("UMG_CharacterTrial_QuickBtn")
  end
end

function s_CSM_GDUI_DungeonsFightUI:TryExitBattleEndAnimationSystem()
  if self.ProxyHandle_DungeonBattleEndAnimation then
    self.ProxyHandle_DungeonBattleEndAnimation:TryExitSystem()
  end
end

return s_CSM_GDUI_DungeonsFightUI
