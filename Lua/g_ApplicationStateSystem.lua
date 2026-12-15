local ApplicationStateSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function ApplicationStateSystem:OnInitialize()
  self.profileName = "g_ApplicationStateSystem"
  self.bIsDeactive = false
  self.OnApplicationWillDeactiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnApplicationHasReactiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWindowResizeBeginDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWindowResizeEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local ThirdPartyCppEventCenter = _SP.ThirdPartyCppEventCenter
  if ThirdPartyCppEventCenter then
    self.ApplicationWillDeactiveEventID = ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnApplicationWillDeactive, self, self.OnApplicationWillDeactiveFromCpp)
    self.ApplicationHasReactiveEventID = ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnApplicationHasReactive, self, self.OnApplicationHasReactiveFromCpp)
    self.WindowResizeBeginEventID = ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnWindowResizeBegin, self, self.OnWindowResizeBeginFromCpp)
    self.WindowResizeEndEventID = ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnWindowResizeEnd, self, self.OnWindowResizeEndFromCpp)
  else
    _SP.Logger.LogError("ApplicationStateSystem: ThirdPartyCppEventCenter is nil")
  end
  _SP.Logger.Log("ApplicationStateSystem:OnInitialize completed")
end

function ApplicationStateSystem:OnUnInitialize()
  local ThirdPartyCppEventCenter = _SP.ThirdPartyCppEventCenter
  if ThirdPartyCppEventCenter then
    if self.ApplicationWillDeactiveEventID then
      ThirdPartyCppEventCenter:UnRegisterCppEvent(self.ApplicationWillDeactiveEventID)
    end
    if self.ApplicationHasReactiveEventID then
      ThirdPartyCppEventCenter:UnRegisterCppEvent(self.ApplicationHasReactiveEventID)
    end
    if self.WindowResizeBeginEventID then
      ThirdPartyCppEventCenter:UnRegisterCppEvent(self.WindowResizeBeginEventID)
    end
    if self.WindowResizeEndEventID then
      ThirdPartyCppEventCenter:UnRegisterCppEvent(self.WindowResizeEndEventID)
    end
  end
  if self.OnApplicationWillDeactiveDelegate then
    self.OnApplicationWillDeactiveDelegate:RemoveAll()
  end
  if self.OnApplicationHasReactiveDelegate then
    self.OnApplicationHasReactiveDelegate:RemoveAll()
  end
  if self.OnWindowResizeBeginDelegate then
    self.OnWindowResizeBeginDelegate:RemoveAll()
  end
  if self.OnWindowResizeEndDelegate then
    self.OnWindowResizeEndDelegate:RemoveAll()
  end
  _SP.Logger.Log("ApplicationStateSystem:OnUnInitialize completed")
end

function ApplicationStateSystem:OnApplicationWillDeactiveFromCpp()
  _SP.Logger.Log("ApplicationStateSystem: App will deactive")
  self.bIsDeactive = true
  self.OnApplicationWillDeactiveDelegate:Broadcast()
end

function ApplicationStateSystem:OnApplicationHasReactiveFromCpp()
  _SP.Logger.Log("ApplicationStateSystem: App has reactive")
  self.bIsDeactive = false
  self.OnApplicationHasReactiveDelegate:Broadcast()
end

function ApplicationStateSystem:OnWindowResizeBeginFromCpp()
  _SP.Logger.Log("[WindowResize][Lua] Begin")
  self.OnWindowResizeBeginDelegate:Broadcast()
end

function ApplicationStateSystem:OnWindowResizeEndFromCpp()
  _SP.Logger.Log("[WindowResize][Lua] End")
  self.OnWindowResizeEndDelegate:Broadcast()
end

function ApplicationStateSystem:RegisterApplicationWillDeactive(luaObject, callback)
  return self.OnApplicationWillDeactiveDelegate:Register(luaObject, callback)
end

function ApplicationStateSystem:RegisterApplicationHasReactive(luaObject, callback)
  return self.OnApplicationHasReactiveDelegate:Register(luaObject, callback)
end

function ApplicationStateSystem:UnRegisterApplicationWillDeactive(bindID)
  if bindID then
    self.OnApplicationWillDeactiveDelegate:UnRegister(bindID)
  end
end

function ApplicationStateSystem:UnRegisterApplicationHasReactive(bindID)
  if bindID then
    self.OnApplicationHasReactiveDelegate:UnRegister(bindID)
  end
end

function ApplicationStateSystem:RegisterWindowResizeBegin(luaObject, callback)
  return self.OnWindowResizeBeginDelegate:Register(luaObject, callback)
end

function ApplicationStateSystem:RegisterWindowResizeEnd(luaObject, callback)
  return self.OnWindowResizeEndDelegate:Register(luaObject, callback)
end

function ApplicationStateSystem:UnRegisterWindowResizeBegin(bindID)
  if bindID then
    self.OnWindowResizeBeginDelegate:UnRegister(bindID)
  end
end

function ApplicationStateSystem:UnRegisterWindowResizeEnd(bindID)
  if bindID then
    self.OnWindowResizeEndDelegate:UnRegister(bindID)
  end
end

function ApplicationStateSystem:IsDeactive()
  return self.bIsDeactive
end

return ApplicationStateSystem
