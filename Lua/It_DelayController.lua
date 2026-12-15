local It_DelayController = {}
It_DelayController.DelayMode = {FixedValue = 1, Scheduled = 2}

function It_DelayController:OnConstruct()
  self.DelayDatas = {}
  self.OutValue = {}
  self.RemoveKeys = {}
  self.DataLen = 0
  self.NeedRemove = false
  self.DelayFun = {
    [It_DelayController.DelayMode.FixedValue] = self.UpdataFixedValue,
    [It_DelayController.DelayMode.Scheduled] = self.UpdataScheduled
  }
end

function It_DelayController:OnDestruct()
end

function It_DelayController:RegisterDelay(Key, DelayData)
  if not DelayData then
    _SP.Logger.Log("It_DelayController:RegisterDelay DelayData \228\184\186\231\169\186 Key = " .. tostring(Key))
    return
  end
  if type(DelayData.CurValue) ~= "number" or "number" ~= type(DelayData.TargetValue) or "number" ~= type(DelayData.DelayMode) or "number" ~= type(DelayData.DelayValue) then
    _SP.Logger.Log("It_DelayController:RegisterDelay Key \229\143\130\230\149\176\231\177\187\229\158\139\230\151\160\230\149\136")
    return
  end
  if 0 == DelayData.DelayValue then
    _SP.Logger.Log("It_DelayController:RegisterDelay Key \229\143\130\230\149\176\230\151\160\230\149\136")
    return
  end
  if DelayData.DelayMode < It_DelayController.DelayMode.FixedValue then
    DelayData.DelayMode = It_DelayController.DelayMode.FixedValue
  elseif DelayData.DelayMode > It_DelayController.DelayMode.Scheduled then
    DelayData.DelayMode = It_DelayController.DelayMode.Scheduled
  end
  if DelayData.CurValue == DelayData.TargetValue then
    return
  end
  if DelayData.DelayValue < 0 then
    DelayData.DelayValue = math.abs(DelayData.DelayValue)
  end
  if self.DelayDatas[Key] then
    _SP.Logger.Log("It_DelayController:RegisterDelay Key\229\183\178\229\173\152\229\156\168")
    if not DelayData.ForcedReset then
      return
    end
    _SP.Logger.Log("It_DelayController:RegisterDelay Key\233\135\141\231\189\174\229\174\140\230\136\144")
    self.DataLen = self.DataLen - 1
    self.RemoveKeys[Key] = nil
  end
  DelayData.Direction = DelayData.TargetValue > DelayData.CurValue and 1 or -1
  self.OutValue[Key] = {
    Value = DelayData.CurValue,
    Time = 0
  }
  self.DelayDatas[Key] = DelayData
  self.DataLen = self.DataLen + 1
end

function It_DelayController:UnRegisterDelay(Key)
  if self.DelayDatas[Key] == nil or self.RemoveKeys[Key] then
    return
  end
  _SP.Logger.Log("It_DelayController:UnRegisterDelay Key\229\183\178\230\179\168\233\148\128")
  self.RemoveKeys[Key] = true
  self.NeedRemove = true
end

function It_DelayController:ClearDelayByKey(Key)
  if self.DelayDatas[Key] == nil then
    return
  end
  self.DelayDatas[Key] = nil
  self.OutValue[Key] = nil
  self.DataLen = self.DataLen - 1
end

function It_DelayController:OnUpdate(dt)
  if self.NeedRemove then
    self.NeedRemove = false
    for Key, _ in pairs(self.RemoveKeys) do
      self:ClearDelayByKey(Key)
    end
    self.RemoveKeys = {}
  end
  if self.DataLen <= 0 then
    return self.OutValue
  end
  for Key, DelayData in pairs(self.DelayDatas) do
    local OutValue = self.OutValue[Key]
    if self.DelayFun[DelayData.DelayMode](self, dt, DelayData, OutValue) then
      _SP.Logger.Log("It_DelayController:OnUpdate Key = " .. Key .. " \230\137\167\232\161\140\229\174\140\230\136\144")
      self:UnRegisterDelay(Key)
    end
  end
  return self.OutValue
end

function It_DelayController:TryGetDelayValueByKey(Key)
  if self.OutValue[Key] == nil then
    return nil
  end
  return self.OutValue[Key].Value
end

function It_DelayController:UpdataFixedValue(dt, DelayData, OutValue)
  OutValue.Time = OutValue.Time + dt
  local Value = DelayData.CurValue + OutValue.Time * DelayData.DelayValue * DelayData.Direction
  if 1 == DelayData.Direction then
    OutValue.Value = math.min(Value, DelayData.TargetValue)
  else
    OutValue.Value = math.max(Value, DelayData.TargetValue)
  end
  return OutValue.Value == DelayData.TargetValue
end

function It_DelayController:UpdataScheduled(dt, DelayData, OutValue)
  OutValue.Time = math.min(OutValue.Time + dt, DelayData.DelayValue)
  OutValue.Value = DelayData.CurValue + OutValue.Time / DelayData.DelayValue * (DelayData.TargetValue - DelayData.CurValue)
  return OutValue.Time == DelayData.DelayValue
end

return It_DelayController
