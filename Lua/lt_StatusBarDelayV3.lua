local lt_StatusBarDelayV3 = {}
local DelayStateList = {
  NotDelay = 0,
  RecoverDelay = 1,
  DepletionDelay = 2,
  BothDelay = 3
}
local AutoStateList = {
  None = 0,
  AutoRecover = 1,
  AutoDepletion = 2
}
local RecoverStateList = {
  Normal = 0,
  Recover = 1,
  Depletion = 2
}

function lt_StatusBarDelayV3:OnConstruct(WeaponIndex, DepotID, NeedDelayTime, ChaseMultiplier, DelayState, AutoState, MinDelayDeltas, ChaseTime, ChaseCurve)
  self.WeaponIndex = WeaponIndex or nil
  self.DepotID = DepotID or nil
  self.NeedDelayTime = NeedDelayTime or 0.1
  self.ChaseMultiplier = ChaseMultiplier or 10
  self.DelayState = DelayState or DelayStateList.NotDelay
  self.AutoState = AutoState or AutoStateList.AutoRecover
  self.MinDelayDeltas = MinDelayDeltas or {0, 0}
  self.ChaseTime = ChaseTime or 0.15
  self.ChaseCurve = ChaseCurve or nil
  self.AutoRecoverSpeed = nil
  self.CurDelayTime = -1
  self.CurPercent = 0
  self.DelayPercent = 0
  self.ChaseDeltaPercent = 0
  self.ChaseDeltaMultiplier = 0
  self.CurRecoverState = RecoverStateList.Normal
end

function lt_StatusBarDelayV3:OnDestruct()
  self.AutoRecoverSpeed = nil
  self.CurDelayTime = -1
  self.CurPercent = 0
  self.DelayPercent = 0
end

function lt_StatusBarDelayV3:_getAutoRecoverSpeed()
  if not self.WeaponIndex or not self.DepotID then
    _SP.Logger.LogFormat("lt_StatusBarDelayV3:_getAutoRecoverSpeed WeaponIndex or DepotID is nil")
    return 0
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return 0
  end
  local WeaponDepotInfos = CharacterInfo:GetWeaponDepotInfo_CPP(tonumber(self.WeaponIndex))
  if not WeaponDepotInfos then
    return 0
  end
  WeaponDepotInfos = _SP.TypeConversion.toLuaTArray(WeaponDepotInfos)
  for i = 1, WeaponDepotInfos:Length() do
    local WeaponDepotInfo = WeaponDepotInfos:Get(i)
    if WeaponDepotInfo.ID == self.DepotID then
      return WeaponDepotInfo.AutoRecoverSpeed / WeaponDepotInfo.BulletMaxEnergy / WeaponDepotInfo.Capacitylimit
    end
  end
  return 0
end

function lt_StatusBarDelayV3:IsSimilarSpeed(CurDeltaSpeed)
  if 0 == CurDeltaSpeed then
    return true
  elseif CurDeltaSpeed > 0 then
    if self.DelayState == DelayStateList.RecoverDelay or self.DelayState == DelayStateList.BothDelay then
      return math.abs(CurDeltaSpeed - self.AutoRecoverSpeed) < 0.01
    end
  elseif CurDeltaSpeed < 0 and (self.DelayState == DelayStateList.DepletionDelay or self.DelayState == DelayStateList.BothDelay) then
    return math.abs(CurDeltaSpeed - self.AutoRecoverSpeed) < 0.01
  end
  return true
end

function lt_StatusBarDelayV3:UpdatePercent(Percent, DeltaTime)
  if not self.AutoRecoverSpeed then
    if self.AutoState == AutoStateList.None then
      self.AutoRecoverSpeed = 0
    elseif self.AutoState == AutoStateList.AutoRecover then
      self.AutoRecoverSpeed = self:_getAutoRecoverSpeed()
    elseif self.AutoState == AutoStateList.AutoDepletion then
      self.AutoRecoverSpeed = self:_getAutoRecoverSpeed()
      self.AutoRecoverSpeed = -self.AutoRecoverSpeed
    end
    _SP.Logger.LogFormat("lt_StatusBarDelayV3:UpdatePercent lazy init AutoRecoverSpeed %s", self.AutoRecoverSpeed)
  end
  if not DeltaTime then
    self.DelayPercent = Percent
    self.CurPercent = Percent
    return self.CurPercent, self.DelayPercent
  end
  if Percent > self.DelayPercent then
    if self.DelayState ~= DelayStateList.RecoverDelay and self.DelayState ~= DelayStateList.BothDelay then
      self.DelayPercent = Percent
      self.CurPercent = Percent
      return self.DelayPercent, self.CurPercent
    end
    local DeltaPercent = Percent - self.CurPercent
    if self.CurRecoverState ~= RecoverStateList.Recover then
      self.DelayPercent = self.CurPercent
      self.CurPercent = Percent
      self.CurRecoverState = RecoverStateList.Recover
      DeltaPercent = Percent - self.DelayPercent
    end
    if not self:IsSimilarSpeed(DeltaPercent / DeltaTime) and DeltaPercent / DeltaTime > self.AutoRecoverSpeed and DeltaPercent > self.MinDelayDeltas[1] then
      self.CurPercent = Percent
      self.CurDelayTime = 0
      return self.DelayPercent, self.CurPercent
    end
    if -1 == self.CurDelayTime then
      local AutoRecoverPercent = 0
      if self.AutoRecoverSpeed and self.AutoRecoverSpeed > 0 then
        AutoRecoverPercent = self.AutoRecoverSpeed * DeltaTime
      end
      local DeltaMultiplier = DeltaTime / self.ChaseTime
      if self.ChaseCurve then
        self.ChaseDeltaMultiplier = self.ChaseDeltaMultiplier + DeltaMultiplier
        DeltaMultiplier = self.ChaseCurve:GetFloatValue(self.ChaseDeltaMultiplier) - self.ChaseCurve:GetFloatValue(self.ChaseDeltaMultiplier - DeltaMultiplier)
      end
      self.DelayPercent = self.DelayPercent + DeltaMultiplier * self.ChaseDeltaPercent + AutoRecoverPercent
      self.DelayPercent = math.min(self.DelayPercent, Percent)
      self.CurPercent = Percent
      return self.DelayPercent, self.CurPercent
    end
    self.CurDelayTime = self.CurDelayTime + DeltaTime
    if self.CurDelayTime >= self.NeedDelayTime then
      self.DelayPercent = self.DelayPercent + self.AutoRecoverSpeed * DeltaTime
      self.DelayPercent = math.min(self.DelayPercent, Percent)
      self.CurPercent = Percent
      self.CurDelayTime = -1
      self.ChaseDeltaPercent = self.CurPercent - self.DelayPercent
      self.ChaseDeltaMultiplier = 0
      return self.DelayPercent, self.CurPercent
    else
      self.CurPercent = Percent
      return self.DelayPercent, self.CurPercent
    end
  elseif Percent < self.DelayPercent then
    if self.DelayState ~= DelayStateList.DepletionDelay and self.DelayState ~= DelayStateList.BothDelay then
      self.DelayPercent = Percent
      self.CurPercent = Percent
      return self.CurPercent, self.DelayPercent
    end
    local DeltaPercent = Percent - self.CurPercent
    if self.CurRecoverState ~= RecoverStateList.Depletion then
      self.DelayPercent = self.CurPercent
      self.CurPercent = Percent
      self.CurRecoverState = RecoverStateList.Depletion
      DeltaPercent = Percent - self.DelayPercent
    end
    if not self:IsSimilarSpeed(DeltaPercent / DeltaTime) and DeltaPercent / DeltaTime < self.AutoRecoverSpeed and DeltaPercent < self.MinDelayDeltas[2] then
      self.CurPercent = Percent
      self.CurDelayTime = 0
      return self.CurPercent, self.DelayPercent
    end
    if -1 == self.CurDelayTime then
      local AutoRecoverPercent = 0
      if self.AutoRecoverSpeed and self.AutoRecoverSpeed < 0 then
        AutoRecoverPercent = self.AutoRecoverSpeed * DeltaTime
      end
      local DeltaMultiplier = DeltaTime / self.ChaseTime
      if self.ChaseCurve then
        self.ChaseDeltaMultiplier = self.ChaseDeltaMultiplier + DeltaMultiplier
        DeltaMultiplier = self.ChaseCurve:GetFloatValue(self.ChaseDeltaMultiplier) - self.ChaseCurve:GetFloatValue(self.ChaseDeltaMultiplier - DeltaMultiplier)
      end
      self.DelayPercent = self.DelayPercent - DeltaMultiplier * self.ChaseDeltaPercent + AutoRecoverPercent
      self.DelayPercent = math.max(self.DelayPercent, Percent)
      self.CurPercent = Percent
      return self.CurPercent, self.DelayPercent
    end
    self.CurDelayTime = self.CurDelayTime + DeltaTime
    if self.CurDelayTime >= self.NeedDelayTime then
      self.CurPercent = Percent
      self.CurDelayTime = -1
      self.ChaseDeltaPercent = self.DelayPercent - self.CurPercent
      self.ChaseDeltaMultiplier = 0
      return self.CurPercent, self.DelayPercent
    else
      self.CurPercent = Percent
      return self.CurPercent, self.DelayPercent
    end
  else
    self.DelayPercent = Percent
    self.CurPercent = Percent
    return self.CurPercent, self.DelayPercent
  end
  return self.CurPercent, self.DelayPercent
end

return lt_StatusBarDelayV3
