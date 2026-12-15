local LuaGCManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")

function LuaGCManager:OnInitialize()
  self.CoreTickHandle = nil
  self.OnWorldStateChangeHandle = nil
  self.OnLevelSwitchEventHandle = nil
  self.need_gc_world_states = {
    UE.EWorldState.EWS_Dialogue
  }
  self.OnWorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLevelSwitchEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitch)
  _SP.Logger.Log("LuaGCManager: Initialization successful.")
end

function LuaGCManager:OnUnInitialize()
  if self.OnWorldStateEnterHandle ~= nil and -1 ~= self.OnWorldStateEnterHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterHandle)
    self.OnWorldStateEnterHandle = -1
  end
  if nil ~= self.OnLevelSwitchEventHandle and -1 ~= self.OnLevelSwitchEventHandle then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.OnLevelSwitchEventHandle)
    self.OnLevelSwitchEventHandle = -1
  end
end

function LuaGCManager:OnCoreTick(DeltaTime)
end

function LuaGCManager:OnEnterWorldState(FromWorldState, ToWorldState)
  for i, v in ipairs(self.need_gc_world_states) do
    if v == ToWorldState.EWS then
      _SP.Logger.Log("LuaGCManager: OnEnterWorldState %d.", ToWorldState.EWS)
      self:CollectGarbage()
    end
  end
end

function LuaGCManager:OnMainLevelSwitch(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  if ArriveState == UE.ESPGameMainLevelSwitchState.AfterShowLoading then
    self:ForceTriggerFullGC()
    _SP.Logger.Log("LuaGCManager: call force trigger full on AfterShowLoading.")
  end
  if ArriveState == UE.ESPGameMainLevelSwitchState.BeforeTravelToEmptyLevel then
    self:SetActive(false)
    _SP.Logger.Log("LuaGCManager: set active to false on BeforeTravelToEmptyLevel.")
  end
  if ArriveState == UE.ESPGameMainLevelSwitchState.AfterTravelMainLevel then
    self:SetActive(true)
    _SP.Logger.Log("LuaGCManager: set active to true on AfterTravelMainLevel.")
  end
  if ArriveState == UE.ESPGameMainLevelSwitchState.BeforeHideLoading then
    self:ForceTriggerFullGC()
    _SP.Logger.Log("LuaGCManager: call collect garbage on BeforeHideLoading.")
  end
end

function LuaGCManager:ForceTriggerFullGC()
  _SP.Logger.Log("LuaGCManager: ForceTriggerFullGC start")
  self.GCManager = UE.USPGCManager.Get(_SP.GetWorld())
  if self.GCManager == nil then
    _SP.Logger.LogError("LuaGCManager: GCManager is nil.")
    return
  end
  self.GCManager:ForceTriggerFullGC()
  _SP.Logger.Log("LuaGCManager: ForceTriggerFullGC end")
end

function LuaGCManager:ForceTriggerYoungGC()
  _SP.Logger.Log("LuaGCManager: ForceTriggerYoungGC start")
  self.GCManager = UE.USPGCManager.Get(_SP.GetWorld())
  if self.GCManager == nil then
    _SP.Logger.LogError("LuaGCManager: GCManager is nil.")
    return
  end
  self.GCManager:ForceTriggerYoungGC()
  _SP.Logger.Log("LuaGCManager: ForceTriggerYoungGC end")
end

function LuaGCManager:CollectGarbage()
  _SP.Logger.Log("LuaGCManager: CollectGarbage. TriggerFullGC start")
  self.GCManager = UE.USPGCManager.Get(_SP.GetWorld())
  if self.GCManager == nil then
    _SP.Logger.LogError("LuaGCManager: GCManager is nil.")
    return
  end
  self.GCManager:TriggerFullGC()
  _SP.Logger.Log("LuaGCManager: CollectGarbage. TriggerFullGC end")
end

function LuaGCManager:SetActive(IsActive)
  _SP.Logger.Log("LuaGCManager: SetActive: start ", tostring(IsActive))
  self.GCManager = UE.USPGCManager.Get(_SP.GetWorld())
  if self.GCManager == nil then
    _SP.Logger.LogError("LuaGCManager: GCManager is nil.")
    return
  end
  self.GCManager:SetActive(IsActive)
  _SP.Logger.Log("LuaGCManager: SetActive: end ", tostring(IsActive))
end

return LuaGCManager
