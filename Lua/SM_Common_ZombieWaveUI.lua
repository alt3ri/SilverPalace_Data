local SM_Common_ZombieWaveUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ZombieWaveUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Horde/SMC_Common_ZombieWaveUI"):New()
SM_Common_ZombieWaveUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Horde/SL_Common_ZombieWaveUI"):New()

function SM_Common_ZombieWaveUI:OnInitialize(MainModuleConfig)
  self:_registerDungeonUIDispatcher()
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
end

function SM_Common_ZombieWaveUI:OnUnInitialize()
  self:_unregisterDungeonUIDispatcher()
end

function SM_Common_ZombieWaveUI:NeedAutoTickSystem()
  return true
end

function SM_Common_ZombieWaveUI:ReqOpenRepeatableDungeons()
  local CurDungeonID = self:GetSubModuleSystem("ZombieWaveReadyUI"):GetCurDungeonID()
  if self.RepeatableDungeonSystemModule then
    self.RepeatableDungeonSystemModule:ReqEnterDungeon(CurDungeonID)
    local SysZombieWaveFightUI = self:GetSubModuleSystem("ZombieWaveFightUI")
    SysZombieWaveFightUI:InitFightData()
  end
end

function SM_Common_ZombieWaveUI:ShowDungeonSettlementUI(ParamTable)
  _SP.Logger.Log("SM_Common_ZombieWaveUI:ShowDungeonSettlementUI")
  if nil == ParamTable then
    self.DungeonsSettlementUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("ZombieWaveSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {
      false,
      {},
      false,
      60,
      nil,
      nil
    }, false)
  else
    self.DungeonsSettlementUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("ZombieWaveSettlementUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {
      ParamTable.Victory,
      ParamTable.RewardList,
      ParamTable.IsLimitReached,
      ParamTable.CountDownTime,
      ParamTable.Luaobject,
      ParamTable.KillCount,
      ParamTable.Callback
    }, false)
  end
end

function SM_Common_ZombieWaveUI:CloseDungeonSettlementUI()
  _SP.Logger.Log("SM_Common_ZombieWaveUI:CloseDungeonSettlementUI")
  if self.DungeonsSettlementUIHandle then
    self.DungeonsSettlementUIHandle:OnSystemExit()
    self.DungeonsSettlementUIHandle = nil
  end
end

function SM_Common_ZombieWaveUI:_registerDungeonUIDispatcher()
  local DungeonUIDispatcher = self:GetOtherSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcher then
    DungeonUIDispatcher:RegisterEvent(DungeonUIDispatcher.EventEnum.ShowDungeonSettlementUI, self, self.ShowDungeonSettlementUI)
    DungeonUIDispatcher:RegisterEvent(DungeonUIDispatcher.EventEnum.CloseDungeonSettlementUI, self, self.CloseDungeonSettlementUI)
    _SP.Logger.Log("SM_Common_ZombieWaveUI: _registerDungeonUIDispatcher Success")
  end
end

function SM_Common_ZombieWaveUI:_unregisterDungeonUIDispatcher()
  local DungeonUIDispatcher = self:GetOtherSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcher then
    DungeonUIDispatcher:UnRegisterEvent(DungeonUIDispatcher.EventEnum.ShowDungeonSettlementUI)
    DungeonUIDispatcher:UnRegisterEvent(DungeonUIDispatcher.EventEnum.CloseDungeonSettlementUI)
    _SP.Logger.Log("SM_Common_ZombieWaveUI: _unregisterDungeonUIDispatcher Success")
  end
end

return SM_Common_ZombieWaveUI
