local WorldStateSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function WorldStateSystem:OnInitialize()
  self.profileName = "g_WorldStateSystem"
  _SP.Logger.Log("AudioSystem:Init")
  self.OnWorldStateEnterDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWorldStateLeaveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AudioManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAudioSystem.StaticClass())
  self:GetWorldStateManager()
  self.EnterStateMethodMap = {
    [UE.EWorldState.EWS_Normal] = self.OnNormalStart,
    [UE.EWorldState.EWS_Focus] = self.OnFocusStart,
    [UE.EWorldState.EWS_Interrogate] = self.OnInterrogateStart,
    [UE.EWorldState.EWS_UISystem] = self.OnUISystemStart,
    [UE.EWorldState.EWS_LittleGame] = self.OnLittleGameStart,
    [UE.EWorldState.EWS_Fight] = self.OnBattleStartDirectly,
    [UE.EWorldState.EWS_Dialogue] = self.OnDialogueStart,
    [UE.EWorldState.EWS_Die] = self.OnDieStart,
    [UE.EWorldState.EWS_PreInteractive] = self.OnPreInteractiveStart,
    [UE.EWorldState.EWS_Interactive] = self.OnInteractiveStart,
    [UE.EWorldState.EWS_Transmit] = self.OnTransmitStart
  }
  self.LeaveStateMethodMap = {
    [UE.EWorldState.EWS_Normal] = self.OnNormalEnd,
    [UE.EWorldState.EWS_Focus] = self.OnFocusEnd,
    [UE.EWorldState.EWS_Interrogate] = self.OnInterrogateEnd,
    [UE.EWorldState.EWS_UISystem] = self.OnUISystemEnd,
    [UE.EWorldState.EWS_LittleGame] = self.OnLittleGameEnd,
    [UE.EWorldState.EWS_Fight] = self.OnBattleFinish,
    [UE.EWorldState.EWS_Dialogue] = self.OnDialogueEnd,
    [UE.EWorldState.EWS_Die] = self.OnDieEnd,
    [UE.EWorldState.EWS_PreInteractive] = self.OnPreInteractiveEnd,
    [UE.EWorldState.EWS_Interactive] = self.OnInteractiveEnd,
    [UE.EWorldState.EWS_Transmit] = self.OnTransmitEnd
  }
end

function WorldStateSystem:GetWorldStateManager()
  if self.WorldStateManager_CPP ~= nil then
    return self.WorldStateManager_CPP
  end
  self.WorldStateManager_CPP = _SP.GetSPGameSystem(UE.USPWorldStateManager.StaticClass())
  return self.WorldStateManager_CPP
end

function WorldStateSystem:OnPostInitialize()
  _SP.Logger.Log("WorldStateSystem:OnPostInitialize()")
end

function WorldStateSystem:OnUnInitialize()
  self.WorldStateManager_CPP = nil
end

function WorldStateSystem:EnterState(WorldState)
  if type(WorldState) ~= "number" then
    _SP.Logger.LogWarn("WorldStateSystem:EnterState: Invalid world state = %s", tostring(WorldState))
    return false
  end
  local Method = self.EnterStateMethodMap[WorldState]
  if type(Method) ~= "function" then
    _SP.Logger.LogWarn("WorldStateSystem:EnterState: Unsupported world state = %s !", tostring(WorldState))
    return false
  end
  Method(self)
  return true
end

function WorldStateSystem:LeaveState(WorldState)
  if type(WorldState) ~= "number" then
    _SP.Logger.LogWarn("WorldStateSystem:LeaveState: Invalid world state = %s", tostring(WorldState))
    return false
  end
  local Method = self.LeaveStateMethodMap[WorldState]
  if type(Method) ~= "function" then
    _SP.Logger.LogWarn("WorldStateSystem:LeaveState: Unsupported world state = %s !", tostring(WorldState))
    return false
  end
  Method(self)
  return true
end

function WorldStateSystem:ResetWorldState()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    return WorldStateManager:ResetWorldState()
  end
end

function WorldStateSystem:GetCurrentWorldState()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    return WorldStateManager:GetCurrentState()
  end
  return UE.EWorldState.EWS_Min
end

function WorldStateSystem:IsContainsTargetState(TargetState)
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    return WorldStateManager:IsTargetStateInQuene(TargetState)
  end
  return false
end

function WorldStateSystem:OnScenarioStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnDialogueStart()
  end
end

function WorldStateSystem:OnScenarioEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnDialogueEnd()
  end
end

function WorldStateSystem:OnBattleStartDirectly()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnBattleStartDirectly()
  end
end

function WorldStateSystem:OnBattlePreStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnBattlePreStart()
  end
end

function WorldStateSystem:OnBattleStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnBattleStart()
  end
end

function WorldStateSystem:OnLittleGameStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnLittleGameStart()
  end
end

function WorldStateSystem:OnLittleGameEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnLittleGameEnd()
  end
end

function WorldStateSystem:OnUISystemStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnUISystemStart()
  end
end

function WorldStateSystem:OnUISystemEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnUISystemEnd()
  end
end

function WorldStateSystem:OnSecondOnlineShowStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnSecondOnlineShowStateStart()
  end
end

function WorldStateSystem:OnSecondOnlineShowEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnSecondOnlineShowStateEnd()
  end
end

function WorldStateSystem:OnBattleFinish()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnBattleFinish()
  end
end

function WorldStateSystem:OnBattleFinishPost()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnBattleFinishPost()
  end
end

function WorldStateSystem:OnDialogueStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnDialogueStart()
  end
end

function WorldStateSystem:OnDialogueEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnDialogueEnd()
  end
end

function WorldStateSystem:OnFocusStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnFocusStart()
  end
end

function WorldStateSystem:OnFocusEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnFocusEnd()
  end
end

function WorldStateSystem:OnInterrogateStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnInterrogateStart()
  end
end

function WorldStateSystem:OnInterrogateEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnInterrogateEnd()
  end
end

function WorldStateSystem:OnDieStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnDieStart()
  end
end

function WorldStateSystem:OnDieEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnDieEnd()
  end
end

function WorldStateSystem:OnNormalStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnNormalStart()
  end
end

function WorldStateSystem:OnNormalEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnNormalEnd()
  end
end

function WorldStateSystem:OnPreInteractiveStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:EnterState(UE.EWorldState.EWS_PreInteractive)
  end
end

function WorldStateSystem:OnInteractiveStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:EnterState(UE.EWorldState.EWS_Interactive)
  end
end

function WorldStateSystem:OnTransmitStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:EnterState(UE.EWorldState.EWS_Transmit)
  end
end

function WorldStateSystem:OnPreInteractiveEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:LeaveState(UE.EWorldState.EWS_PreInteractive)
  end
end

function WorldStateSystem:OnInteractiveEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:LeaveState(UE.EWorldState.EWS_Interactive)
  end
end

function WorldStateSystem:OnTransmitEnd()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:LeaveState(UE.EWorldState.EWS_Transmit)
  end
end

function WorldStateSystem:OnLastStateStart()
  local WorldStateManager = self:GetWorldStateManager()
  if nil ~= WorldStateManager then
    WorldStateManager:OnLastStateStart()
  end
end

function WorldStateSystem:OnWorldStateEnter(FromWorldState, ToWorldState)
  self.OnWorldStateEnterDelegate:Broadcast(FromWorldState, ToWorldState)
end

function WorldStateSystem:OnWorldStateLeave(FromWorldState, ToWorldState)
  self.OnWorldStateLeaveDelegate:Broadcast(FromWorldState, ToWorldState)
end

function WorldStateSystem:RegisterOnWorldStateEnter(luaobject, callback, ...)
  return self.OnWorldStateEnterDelegate:Register(luaobject, callback, ...)
end

function WorldStateSystem:RegisterOnWorldStateLeave(luaobject, callback, ...)
  return self.OnWorldStateLeaveDelegate:Register(luaobject, callback, ...)
end

function WorldStateSystem:UnRegisterOnWorldStateEnter(BindID)
  self.OnWorldStateEnterDelegate:UnRegister(BindID)
end

function WorldStateSystem:UnRegisterOnWorldStateLeave(BindID)
  self.OnWorldStateLeaveDelegate:UnRegister(BindID)
end

return WorldStateSystem
