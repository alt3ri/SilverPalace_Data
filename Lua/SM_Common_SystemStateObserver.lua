local SM_Common_SystemStateObserver = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SystemStateObserver.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SystemStateObserver/SMC_Common_SystemStateObserver"):New()
SM_Common_SystemStateObserver.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SystemStateObserver/SL_Common_SystemStateObserver"):New()

function SM_Common_SystemStateObserver:OnConstruct(MainModuleConfig)
end

function SM_Common_SystemStateObserver:OnInitialize(MainModuleConfig)
end

function SM_Common_SystemStateObserver:OnUnInitialize()
end

function SM_Common_SystemStateObserver:RegisterStateChanged(enumerate, luaobject, callback, ...)
  local Observer = self:GetSubModuleSystem("Observer")
  if not Observer then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:RegisterScenarioPlayStateChanged SubSystem Observer is nil")
    return nil
  end
  return Observer:RegisterStateChangeDelegate(enumerate, luaobject, callback, ...)
end

function SM_Common_SystemStateObserver:UnRegisterStateChanged(enumerate, bindID)
  local Observer = self:GetSubModuleSystem("Observer")
  if not Observer then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:UnRegisterScenarioPlayStateChanged SubSystem Observer is nil")
    return nil
  end
  return Observer:UnRegisterStateChangeDelegate(enumerate, bindID)
end

function SM_Common_SystemStateObserver:RegisterOnFunctionalStateChanged(game_function_enum, luaobject, callback, ...)
  local GameFuncControll = self:GetSubModuleSystem("GameFuncControll")
  if not GameFuncControll then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:RegisterOnSystemDisable SubSystem GameFuncControll is nil")
    return nil
  end
  return GameFuncControll:RegisterOnFunctionalStateChanged(game_function_enum, luaobject, callback, ...)
end

function SM_Common_SystemStateObserver:UnRegisterOnFunctionalStateChanged(bind_id)
  local GameFuncControll = self:GetSubModuleSystem("GameFuncControll")
  if not GameFuncControll then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:RegisterOnSystemDisable SubSystem GameFuncControll is nil")
    return nil
  end
  GameFuncControll:UnRegisterOnFunctionalStateChanged(bind_id)
end

function SM_Common_SystemStateObserver:GetConditionState(eSystemDisableSource)
  local Observer = self:GetSubModuleSystem("Observer")
  if not Observer then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:RegisterRidingStateChanged SubSystem Observeris nil")
    return nil
  end
  return Observer:GetConditionState(eSystemDisableSource)
end

function SM_Common_SystemStateObserver:IsGameFunctionDisabled(GameFunctionalType)
  local GameFuncControll = self:GetSubModuleSystem("GameFuncControll")
  if not GameFuncControll then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:RegisterOnSystemDisable SubSystem GameFuncControll is nil")
    return false
  end
  local Enable = GameFuncControll:GetEnableState(GameFunctionalType)
  return not Enable
end

function SM_Common_SystemStateObserver:GetGameFunctionDisabledToast(GameFunctionalType)
  local GameFuncControll = self:GetSubModuleSystem("GameFuncControll")
  if not GameFuncControll then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:RegisterOnSystemDisable SubSystem GameFuncControll is nil")
    return 0
  end
  local _, Toast = GameFuncControll:GetEnableState(GameFunctionalType)
  return Toast
end

function SM_Common_SystemStateObserver:NeedAutoTickSystem()
  return true
end

function SM_Common_SystemStateObserver:ForceUpdateObserverMonitor(eSystemDisableSource)
  local Observer = self:GetSubModuleSystem("Observer")
  if not Observer then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:ForceUpdateObserverMonitor SubSystem Observer is nil")
    return
  end
  Observer:ForceUpdateMonitor(eSystemDisableSource)
end

function SM_Common_SystemStateObserver:ForceUpdateAllObserverMonitor()
  local Observer = self:GetSubModuleSystem("Observer")
  if not Observer then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:ForceUpdateObserverMonitor SubSystem Observer is nil")
    return
  end
  Observer:ForceUpdateAllMonitor()
end

function SM_Common_SystemStateObserver:UpdateSystemDisableStateDirectly(GameFunctionalType, bDisable, Reason)
  local GameFuncController = self:GetSubModuleSystem("GameFuncControll")
  if not GameFuncController then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:RegisterOnSystemDisable SubSystem GameFuncControll is nil")
    return 0
  end
  GameFuncController:UpdateSystemDisableStateDirectly(GameFunctionalType, bDisable, Reason)
end

function SM_Common_SystemStateObserver:LogAllGameFunctionStates()
  local GameFuncController = self:GetSubModuleSystem("GameFuncControll")
  if not GameFuncController then
    _SP.Logger.LogError("[SystemStateObserver][GameFuncControll][LogAllGameFunctionStates] SubSystem is nil")
    return
  end
  GameFuncController:LogAllGameFunctionStates()
end

function SM_Common_SystemStateObserver:SetMonitorToastEnabled(eSource, bEnable)
  local DisableToast = self:GetSubModuleSystem("DisableToast")
  if not DisableToast then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:SetMonitorToastEnabled SubSystem DisableToast is nil")
    return
  end
  DisableToast:SetOperationToastEnabled(eSource, bEnable)
end

function SM_Common_SystemStateObserver:GetCurrentCharacterDisableFunctionList()
  local CharacterFuncControll = self:GetSubModuleSystem("CharacterFuncControll")
  if not CharacterFuncControll then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:GetCurrentCharacterDisableFunctionList CharacterFuncControll is nil")
    return {}
  end
  return CharacterFuncControll:GetCurrentCharacterDisableFunctionList()
end

function SM_Common_SystemStateObserver:TryShowSystemFunctionDisableToast(SystemFunctionType)
  local DisableToast = self:GetSubModuleSystem("DisableToast")
  if not DisableToast then
    _SP.Logger.LogError("SM_Common_SystemStateObserver:TryShowSystemFunctionDisableToast DisableToast is nil")
    return false
  end
  return DisableToast:TryShowSystemFunctionDisableToast(SystemFunctionType)
end

function SM_Common_SystemStateObserver:CanUseReturnPos()
  local Observer = self:GetSubModuleSystem("Observer")
  if not Observer or not Observer.CharacterInfoFacade then
    return false
  end
  local Source = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.ReturnPos
  if not Observer:GetMonitor(Source) then
    return false
  end
  Observer:ForceUpdateMonitor(Source)
  return Observer:GetConditionState(Source) == true
end

return SM_Common_SystemStateObserver
