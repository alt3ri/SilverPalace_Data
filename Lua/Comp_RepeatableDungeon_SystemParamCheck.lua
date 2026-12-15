local Comp_RepeatableDungeon_SystemParamCheck = {}

function Comp_RepeatableDungeon_SystemParamCheck:OnConstruct(DungeonCommonSystem)
  self.DungeonCommonSystem = DungeonCommonSystem
  self:RegistCheckFunction()
end

function Comp_RepeatableDungeon_SystemParamCheck:OnUnInitialize()
  self:UnRegistCheckFunction()
end

function Comp_RepeatableDungeon_SystemParamCheck:RegistCheckFunction()
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.DungeonsLvSelectUI, self, self.CheckDungeonGroupUnLock)
end

function Comp_RepeatableDungeon_SystemParamCheck:UnRegistCheckFunction()
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.DungeonsLvSelectUI)
end

function Comp_RepeatableDungeon_SystemParamCheck:CheckDungeonGroupUnLock(Params)
  local ParamsVars
  if Params.ActiveParams.active_reason then
    ParamsVars = Params.ActiveParams.active_reason
  elseif Params.ActiveParams.CommonJump then
    ParamsVars = Params.ActiveParams.CommonJump.JumpArgs
  elseif Params.ActiveParams.SystemJump then
    ParamsVars = Params.ActiveParams.SystemJump.IntArgs
  end
  if ParamsVars then
    local DungeonGroupID = ParamsVars[1]
    return self:IsDungeonGroupUnLock(DungeonGroupID)
  end
  _SP.Logger.LogWarn("[RepeatableDungeonSystem] Comp_RepeatableDungeon_SystemParamCheck:CheckDungeonGroupUnLock Params is unknown")
  return false
end

function Comp_RepeatableDungeon_SystemParamCheck:IsDungeonTabUnLock(TabID)
  local TabData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable, TabID)
  if not TabData or not TabData.DungeonTypeInst then
    return false
  end
  local GlobalEventModule = self.DungeonCommonSystem:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] Comp_RepeatableDungeon_SystemParamCheck:IsDungeonTabUnLock GlobalEventModule not found")
    return false
  end
  local TypeData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, TabData.DungeonTypeInst)
  if not TypeData then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] Comp_RepeatableDungeon_SystemParamCheck:IsDungeonTabUnLock TabID: %q, TypeConfig not found", TabID)
    return false
  end
  if TypeData.UnlockCondition == nil then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] Comp_RepeatableDungeon_SystemParamCheck:IsDungeonTabUnLock TabID: %q, UnlockCondition is nil", TabID)
    return true
  end
  return GlobalEventModule:IsUnlockConditionReached(TypeData.UnlockCondition)
end

function Comp_RepeatableDungeon_SystemParamCheck:IsDungeonGroupUnLock(GroupID)
  local GroupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsGroupTable, GroupID)
  if not GroupData then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsGroupTable", GroupID, nil, "[RepeatableDungeonSystem] Comp_RepeatableDungeon_SystemParamCheck:IsDungeonGroupUnLock GroupID: %q not found", GroupID)
    return false
  end
  if GroupData.UnlockCondition == nil then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] Comp_RepeatableDungeon_SystemParamCheck:IsDungeonGroupUnLock GroupID: %q, UnlockCondition is nil", GroupID)
    return true
  end
  local GlobalEventModule = self.DungeonCommonSystem:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] Comp_RepeatableDungeon_SystemParamCheck:IsDungeonGroupUnLock GlobalEventModule not found")
    return false
  end
  return GlobalEventModule:IsUnlockConditionReached(GroupData.UnlockCondition)
end

return Comp_RepeatableDungeon_SystemParamCheck
