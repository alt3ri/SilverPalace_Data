local SM_Common_BattleDynamicUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_BattleDynamicUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleDynamicUI/SMC_Common_BattleDynamicUI"):New()
SM_Common_BattleDynamicUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleDynamicUI/SL_Common_BattleDynamicUI"):New()

function SM_Common_BattleDynamicUI:OnInitialize(MainModuleConfig)
end

function SM_Common_BattleDynamicUI:OnUnInitialize()
end

function SM_Common_BattleDynamicUI:RegisterOnQTEEndDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("DynamicUILoader"):RegisterOnQTEEndDelegate(luaobject, callback, ...)
end

function SM_Common_BattleDynamicUI:UnRegisterOnQTEEndDelegate(bindId)
  return self:GetSubModuleSystem("DynamicUILoader"):UnRegisterOnQTEEndDelegate(bindId)
end

function SM_Common_BattleDynamicUI:GetBattleEventDispatcher()
  return self:GetSubModuleSystem("BattleEventDispatcher")
end

function SM_Common_BattleDynamicUI:ShowAutoDifficultyDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
  self:GetBattleEventDispatcher():ShowAutoDifficultyDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
end

function SM_Common_BattleDynamicUI:ShowAttackTipDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
  self:GetBattleEventDispatcher():ShowAttackTipDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
end

function SM_Common_BattleDynamicUI:ShowDifficultyDowngradeDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
  self:GetBattleEventDispatcher():ShowDifficultyDowngradeDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
end

function SM_Common_BattleDynamicUI:ShowDifficultyUpgradeDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
  self:GetBattleEventDispatcher():ShowDifficultyUpgradeDialogue(luaObject, confirmCallBack, cancelCallBack, closeCallBack)
end

function SM_Common_BattleDynamicUI:ShowDifficultySelectDialogue(luaObject, selectedIndex, confirmCallBack, cancelCallBack, closeCallBack)
  self:GetBattleEventDispatcher():ShowDifficultySelectDialogue(luaObject, selectedIndex, confirmCallBack, cancelCallBack, closeCallBack)
end

function SM_Common_BattleDynamicUI:ShowBattleTips(param)
  self:GetBattleEventDispatcher():ShowBattleTips(param)
end

function SM_Common_BattleDynamicUI:ShowExecutionWidgetByMonsterUniqueId(MonsterUniqueId)
  local ExecutionMarkWidgetSystem = self:GetSubModuleSystem("ExecutionMarkWidgetSystem")
  if ExecutionMarkWidgetSystem then
    ExecutionMarkWidgetSystem:ShowExecutionWidgetByMonsterUniqueId(MonsterUniqueId)
  end
end

function SM_Common_BattleDynamicUI:HideExecutionWidgetByMonsterUniqueId(MonsterUniqueId)
  local ExecutionMarkWidgetSystem = self:GetSubModuleSystem("ExecutionMarkWidgetSystem")
  if ExecutionMarkWidgetSystem then
    ExecutionMarkWidgetSystem:HideExecutionWidgetByMonsterUniqueId(MonsterUniqueId)
  end
end

function SM_Common_BattleDynamicUI:GetCurrentCanExecuteExecutionWidget()
  local ExecutionMarkWidgetSystem = self:GetSubModuleSystem("ExecutionMarkWidgetSystem")
  if ExecutionMarkWidgetSystem then
    return ExecutionMarkWidgetSystem:GetCanExecuteMonsterExecutionWidget()
  end
  return nil
end

function SM_Common_BattleDynamicUI:RegisterLockMonsterUniqueIdChange(LuaObject, CallBack)
  local s_CSM_BDUI_LockWidgetSystem = self:GetSubModuleSystem("LockWidgetSystem")
  if s_CSM_BDUI_LockWidgetSystem then
    return s_CSM_BDUI_LockWidgetSystem:RegisterLockMonsterUniqueIdChange(LuaObject, CallBack)
  end
end

function SM_Common_BattleDynamicUI:UnRegisterLockMonsterUniqueIdChange(RegisterID)
  local s_CSM_BDUI_LockWidgetSystem = self:GetSubModuleSystem("LockWidgetSystem")
  if s_CSM_BDUI_LockWidgetSystem then
    s_CSM_BDUI_LockWidgetSystem:UnRegisterLockMonsterUniqueIdChange(RegisterID)
  end
end

function SM_Common_BattleDynamicUI:AddWidgetToLockWidgetPanel(Widget, PositionX, PositionY)
  local s_CSM_BDUI_LockWidgetSystem = self:GetSubModuleSystem("LockWidgetSystem")
  if s_CSM_BDUI_LockWidgetSystem then
    s_CSM_BDUI_LockWidgetSystem:AddWidgetToLockWidgetPanel(Widget, PositionX, PositionY)
  end
end

function SM_Common_BattleDynamicUI:NeedAutoTickSystem()
  return true
end

return SM_Common_BattleDynamicUI
