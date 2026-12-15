local SM_Common_DungeonUIDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_DungeonUIDispatcher.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DungeonUIDispatcher/SMC_Common_DungeonUIDispatcher"):New()
SM_Common_DungeonUIDispatcher.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DungeonUIDispatcher/SL_Common_DungeonUIDispatcher"):New()

function SM_Common_DungeonUIDispatcher:OnConstruct(MainModuleConfig)
  self.EventEnum = {
    ShowDungeonSettlementUI = "ShowDungeonSettlementUI",
    CloseDungeonSettlementUI = "CloseDungeonSettlementUI",
    SetDungeonCountDownTime = "SetDungeonCountDownTime",
    SetDungeonCountDownTimeVisibility = "SetDungeonCountDownTimeVisibility",
    SetDungeonTargetTextParam = "SetDungeonTargetTextParam",
    ResetTargetUI = "ResetTargetUI",
    SetCharacterTutorialUIMode = "SetCharacterTutorialUIMode"
  }
  for _, v in pairs(self.EventEnum) do
    self[v] = _SP.DeclarationUtil.LuaDelegate()
  end
end

function SM_Common_DungeonUIDispatcher:OnInitialize(MainModuleConfig)
end

function SM_Common_DungeonUIDispatcher:OnUnInitialize()
end

function SM_Common_DungeonUIDispatcher:RegisterEvent(EventName, LuaObject, Callback)
  if not self[EventName] then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] SM_Common_DungeonUIDispatcher:RegisterEvent no event called:%q", EventName)
    return
  end
  if self[EventName]:IsBinded() then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] SM_Common_DungeonUIDispatcher:RegisterEvent EventName:%q binded, reject", EventName)
    return
  end
  self[EventName]:Bind(LuaObject, Callback)
  _SP.Logger.LogFormat("[DungeonUIDispatcher] SM_Common_DungeonUIDispatcher:RegisterEvent event %q", EventName)
end

function SM_Common_DungeonUIDispatcher:UnRegisterEvent(EventName)
  if not self[EventName] then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] SM_Common_DungeonUIDispatcher:UnRegisterEvent no event called:%q", EventName)
    return
  end
  self[EventName]:UnBind()
  _SP.Logger.LogFormat("[DungeonUIDispatcher] SM_Common_DungeonUIDispatcher:UnRegisterEvent event %q", EventName)
end

function SM_Common_DungeonUIDispatcher:DispatchEvent(EventName, ...)
  if not self[EventName] then
    _SP.Logger.LogWarn("[DungeonUIDispatcher] SM_Common_DungeonUIDispatcher:DispatchEvent no event called:%q", EventName)
    return
  end
  if EventName == self.EventEnum.SetDungeonTargetTextParam then
    self:GetDispatcherSystem():UpdateDungeonTargetTextParam(...)
  elseif EventName == self.EventEnum.SetCharacterTutorialUIMode then
    self:GetDispatcherSystem():SetCharacterTutorialUIMode(...)
  end
  self[EventName]:ExecuteIfBind(...)
end

function SM_Common_DungeonUIDispatcher:GetCurAbyssInfo()
  return self:GetDispatcherSystem():GetCurAbyssInfo()
end

function SM_Common_DungeonUIDispatcher:IsAbyssLastLayer()
  return self:GetDispatcherSystem():IsAbyssLastLayer()
end

function SM_Common_DungeonUIDispatcher:GetCurAbyssRoomInfo()
  return self:GetDispatcherSystem():GetCurAbyssRoomInfo()
end

function SM_Common_DungeonUIDispatcher:GetCurAbyssLayerID()
  return self:GetDispatcherSystem():GetCurAbyssLayerID()
end

function SM_Common_DungeonUIDispatcher:GetCurAbyssRoomID()
  return self:GetDispatcherSystem():GetCurAbyssRoomID()
end

function SM_Common_DungeonUIDispatcher:GetCurAbyssTargetInfoList()
  return self:GetDispatcherSystem():GetCurAbyssTargetInfoList()
end

function SM_Common_DungeonUIDispatcher:GetDispatcherSystem()
  return self:GetSubModuleSystem("DungeonUIDispatcher")
end

function SM_Common_DungeonUIDispatcher:GetCurBattleMonsterNum()
  return self:GetDispatcherSystem():GetCurBattleMonsterNum()
end

function SM_Common_DungeonUIDispatcher:IsCharacterTutorialUIMode()
  return self:GetDispatcherSystem():IsCharacterTutorialUIMode()
end

function SM_Common_DungeonUIDispatcher:RegisterAbyssTargetFailed(LuaObject, Callback, ...)
  local dispatcher = self:GetDispatcherSystem()
  return dispatcher.MultiCastDelegate_OnAbyssTargetFailed:Register(LuaObject, Callback, ...)
end

function SM_Common_DungeonUIDispatcher:UnRegisterAbyssTargetFailed(Handle)
  local dispatcher = self:GetDispatcherSystem()
  dispatcher.MultiCastDelegate_OnAbyssTargetFailed:UnRegister(Handle)
end

return SM_Common_DungeonUIDispatcher
