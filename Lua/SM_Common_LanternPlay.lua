local SM_Common_LanternPlay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LanternPlay.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LanternPlay/SMC_Common_LanternPlay"):New()
SM_Common_LanternPlay.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LanternPlay/SL_Common_LanternPlay"):New()

function SM_Common_LanternPlay:OnConstruct(MainModuleConfig)
end

function SM_Common_LanternPlay:OnInitialize(MainModuleConfig)
end

function SM_Common_LanternPlay:OnUnInitialize()
end

function SM_Common_LanternPlay:NeedAutoTickSystem()
  return false
end

function SM_Common_LanternPlay:StartLanternPlay(PuzzleID)
  self.SubSystems.LanternPlaySystem:RequestStartLanternPlay(PuzzleID)
end

function SM_Common_LanternPlay:BindLanternPlayEndEvent(luaobject, callback, ...)
  self.SubSystems.LanternPlaySystem.OnLanternPlayEnd:Bind(luaobject, callback, ...)
end

function SM_Common_LanternPlay:UnbindLanternPlayEndEvent()
  self.SubSystems.LanternPlaySystem.OnLanternPlayEnd:UnBind()
end

function SM_Common_LanternPlay:RegisterLanternPlayResultBroadcast(luaobject, callback, ...)
  return self.SubSystems.LanternPlaySystem.LanternPlayResultBroadcast:Register(luaobject, callback, ...)
end

function SM_Common_LanternPlay:UnregisterLanternPlayResultBroadcast(bindID)
  self.SubSystems.LanternPlaySystem.LanternPlayResultBroadcast:UnRegister(bindID)
end

function SM_Common_LanternPlay:PauseGame()
  return self.SubSystems.LanternPlaySystem:PauseGame()
end

function SM_Common_LanternPlay:ResumeGame()
  return self.SubSystems.LanternPlaySystem:ResumeGame()
end

return SM_Common_LanternPlay
