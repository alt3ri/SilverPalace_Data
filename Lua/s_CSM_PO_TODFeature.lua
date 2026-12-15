local s_CSM_PO_TODFeature = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PO_TODFeature:OnConstruct()
  self.GameTimeBindID = nil
  self.LastBroadcastTime = -1
  self.CurrentFeatureType = _SP.DataManager.DataEnumTypeConfig.PassiveObjectType.TOD
end

function s_CSM_PO_TODFeature:GetTimeSystem()
  local GameBigWorldTimeModule = self.ParentSubModule.MainModule:GetSubModule("GameBigWorldTime")
  if nil == GameBigWorldTimeModule then
    return nil
  end
  return GameBigWorldTimeModule:GetSubModuleSystem("GameBigWorldTime")
end

function s_CSM_PO_TODFeature:OnInitialize()
  local TimeSystem = self:GetTimeSystem()
  if nil ~= TimeSystem then
    self.GameTimeBindID = TimeSystem.OnGameTimeChangeDelegate:Register(self, self.OnGameTimeChanged)
    self.LastBroadcastTime = TimeSystem:GetCurrentGameTime()
  else
    _SP.Logger.LogWarn("s_CSM_PO_TODFeature:OnInitialize, TimeSystem is nil, TOD feature disabled")
  end
  _SP.Logger.Log("s_CSM_PO_TODFeature:OnInitialize, CurrentTime is " .. tostring(self.LastBroadcastTime))
end

function s_CSM_PO_TODFeature:OnUnInitialize()
  if self.GameTimeBindID ~= nil then
    local TimeSystem = self:GetTimeSystem()
    if nil ~= TimeSystem then
      TimeSystem.OnGameTimeChangeDelegate:UnRegister(self.GameTimeBindID)
    end
    self.GameTimeBindID = nil
  end
  self.LastBroadcastTime = -1
end

function s_CSM_PO_TODFeature:OnGameTimeChanged(NewTime, OldTime)
  local CurrentMinutes = NewTime % 1440
  self.LastBroadcastTime = CurrentMinutes
  self:BroadcastTODEvent(CurrentMinutes)
end

function s_CSM_PO_TODFeature:BroadcastTODEvent(GameTimeMinutes)
  local Hour = math.tointeger(math.floor(GameTimeMinutes / 60))
  local Minute = math.tointeger(GameTimeMinutes % 60)
  local CoreSystem = self:GetSubModuleOtherSystem("PassiveObject")
  if nil == CoreSystem then
    return
  end
  local TODInstances = CoreSystem:GetReadyInstancesByFeatureType(self.CurrentFeatureType)
  local Count = 0
  for _, inst in pairs(TODInstances) do
    if nil ~= inst.Actor then
      inst:NotifyTimeChange(Hour, Minute)
      Count = Count + 1
    end
  end
  _SP.Logger.Log(string.format("s_CSM_PO_TODFeature:BroadcastTODEvent, Hour=%d, Minute=%d, Count=%d", Hour, Minute, Count))
end

function s_CSM_PO_TODFeature:OnInstanceReady(InstanceID, InstanceInfo)
  if InstanceInfo.FeatureType ~= self.CurrentFeatureType then
    return
  end
  if -1 == self.LastBroadcastTime then
    return
  end
  if InstanceInfo.Actor == nil or not InstanceInfo.Actor:IsValid() then
    return
  end
  local Hour = math.tointeger(math.floor(self.LastBroadcastTime / 60))
  local Minute = math.tointeger(self.LastBroadcastTime % 60)
  InstanceInfo:NotifyTimeChange(Hour, Minute)
end

return s_CSM_PO_TODFeature
