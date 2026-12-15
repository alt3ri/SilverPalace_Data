local s_CSM_GE_EventTrigger = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GE_EventTrigger:OnConstruct()
  self.Triggers = {}
  local Type = _SP.DataManager.DataEnumTypeConfig.GlobalEventSub
  self.lt_Triggers = {
    [Type.GES_EnterFlyState] = "Module/CommonSubModule/SubModule_GlobalEvent/Triggers/lt_GlobalEvent_EnterFlyStateTrigger"
  }
end

function s_CSM_GE_EventTrigger:OnInitialize()
  for SubType, _ in pairs(self.lt_Triggers) do
    self:InitializeTrigger(SubType)
  end
  self:UpdateCoreTickRegistration()
end

function s_CSM_GE_EventTrigger:OnUnInitialize()
  if self.TickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
  for _, Trigger in pairs(self.Triggers) do
    if Trigger then
      Trigger:OnUnInitialize()
    end
  end
  self.Triggers = nil
end

function s_CSM_GE_EventTrigger:OnCoreTick(DeltaTime)
  for SubType in pairs(self.lt_Triggers or {}) do
    local Trigger = self.Triggers[SubType]
    if Trigger then
      Trigger:OnCoreTick(DeltaTime)
    end
  end
end

function s_CSM_GE_EventTrigger:UpdateCoreTickRegistration()
  local bNeedTick = false
  for _, Trigger in pairs(self.Triggers or {}) do
    if Trigger and Trigger.bNeedCoreTick == true then
      bNeedTick = true
      break
    end
  end
  if bNeedTick and self.TickHandle == nil then
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  elseif not bNeedTick and self.TickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
  _SP.Logger.LogFormat("[GlobalEvent] s_CSM_GE_EventTrigger:UpdateCoreTickRegistration Tick enabled: %s", self.TickHandle ~= nil and "true" or "false")
end

function s_CSM_GE_EventTrigger:InitializeTrigger(SubType)
  local TriggerPath = self.lt_Triggers[SubType]
  if not TriggerPath then
    _SP.Logger.LogWarn("[GlobalEvent] s_CSM_GE_EventTrigger:InitializeTrigger SubType:%s TriggerPath not found", SubType)
    return false
  end
  local Trigger = _SP.MakeClass(TriggerPath).New(self, SubType)
  if nil == Trigger then
    _SP.Logger.LogError("[GlobalEvent] s_CSM_GE_EventTrigger:InitializeTrigger SubType:%s create failed", tostring(SubType))
    return false
  end
  self.Triggers[SubType] = Trigger
  if nil ~= Trigger.OnInitialize and Trigger:OnInitialize() ~= true then
    Trigger:OnUnInitialize()
    self.Triggers[SubType] = nil
    return false
  end
  return true
end

function s_CSM_GE_EventTrigger:DestroyTrigger(SubType)
  local Trigger = self.Triggers[SubType]
  if nil == Trigger then
    return
  end
  Trigger:OnUnInitialize()
  self.Triggers[SubType] = nil
  self:UpdateCoreTickRegistration()
end

return s_CSM_GE_EventTrigger
