local lt_StatusBarDelayV2 = {}

function lt_StatusBarDelayV2:OnConstruct(WeaponIndex, DepotID, NeedDelayTime, ChaseMultiplier, needDepletionDelay)
  self.WeaponIndex = WeaponIndex or nil
  self.DepotID = DepotID or nil
  self.NeedDelayTime = NeedDelayTime or 0.1
  self.ChaseMultiplier = ChaseMultiplier or 30
  self.needDepletionDelay = needDepletionDelay or false
  self.AutoRecoverSpeed = nil
  self.CurDelayTime = -1
  self.CurPercent = 0
  self.DelayPercent = 0
  self.CheckEnergyDeltaOffset = 0
end

function lt_StatusBarDelayV2:OnDestruct()
  self.AutoRecoverSpeed = nil
  self.CurDelayTime = -1
  self.CurPercent = 0
  self.DelayPercent = 0
  self.CheckEnergyDeltaOffset = 0
end

function lt_StatusBarDelayV2:SetCheckEnergyDeltaOffset(offset)
  self.CheckEnergyDeltaOffset = offset or 0
end

function lt_StatusBarDelayV2:_getAutoRecoverSpeed()
  if not self.WeaponIndex or not self.DepotID then
    _SP.Logger.LogFormat("lt_StatusBarDelayV2:GetAutoRecoverSpeed WeaponIndex or DepotID is nil")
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

function lt_StatusBarDelayV2:IsSimilarSpeed(CurDeltaSpeed)
  if 0 == CurDeltaSpeed then
    return true
  end
  return math.abs(CurDeltaSpeed - self.AutoRecoverSpeed) < 0.01
end

function lt_StatusBarDelayV2:UpdatePercent(Percent, DeltaTime)
  if not self.AutoRecoverSpeed then
    self.AutoRecoverSpeed = self:_getAutoRecoverSpeed()
    _SP.Logger.LogFormat("lt_StatusBarDelayV2:UpdatePercent lazy init AutoRecoverSpeed %s", self.AutoRecoverSpeed)
  end
  if not DeltaTime then
    self.DelayPercent = Percent
    self.CurPercent = Percent
    return self.CurPercent, self.DelayPercent
  end
  if Percent > self.DelayPercent then
    local DeltaPercent = Percent - self.CurPercent
    if not self:IsSimilarSpeed(math.abs(DeltaPercent / DeltaTime)) then
      if DeltaPercent / DeltaTime < self.AutoRecoverSpeed or self.CheckEnergyDeltaOffset and self.CheckEnergyDeltaOffset > 0 and math.abs(DeltaPercent / DeltaTime - self.AutoRecoverSpeed) < self.CheckEnergyDeltaOffset then
        self.CurPercent = Percent
        self.DelayPercent = Percent
        self.CurDelayTime = -1
        return self.CurPercent, self.DelayPercent
      end
      self.CurPercent = Percent
      self.CurDelayTime = 0
      return self.CurPercent, self.DelayPercent
    end
    if -1 == self.CurDelayTime then
      local ChaseSpeed = 0.05
      if self.AutoRecoverSpeed and 0 ~= self.AutoRecoverSpeed then
        ChaseSpeed = self.AutoRecoverSpeed
      end
      self.DelayPercent = self.DelayPercent + ChaseSpeed * DeltaTime * self.ChaseMultiplier
      self.DelayPercent = math.min(self.DelayPercent, Percent)
      self.CurPercent = Percent
      return self.CurPercent, self.DelayPercent
    end
    self.CurDelayTime = self.CurDelayTime + DeltaTime
    if self.CurDelayTime >= self.NeedDelayTime then
      self.DelayPercent = self.DelayPercent + self.AutoRecoverSpeed * DeltaTime
      self.DelayPercent = math.min(self.DelayPercent, Percent)
      self.CurPercent = Percent
      self.CurDelayTime = -1
      return self.CurPercent, self.DelayPercent
    else
      self.CurPercent = Percent
      return self.CurPercent, self.DelayPercent
    end
  elseif Percent < self.DelayPercent then
    if self.needDepletionDelay then
      if -1 == self.CurDelayTime then
        local ChaseSpeed = 0.05
        if self.AutoRecoverSpeed and 0 ~= self.AutoRecoverSpeed then
          ChaseSpeed = self.AutoRecoverSpeed
        end
        self.DelayPercent = self.DelayPercent - ChaseSpeed * DeltaTime * self.ChaseMultiplier
        self.DelayPercent = math.max(self.DelayPercent, Percent)
        self.CurPercent = Percent
        return self.CurPercent, self.DelayPercent
      end
      self.CurDelayTime = self.CurDelayTime + DeltaTime
      if self.CurDelayTime >= self.NeedDelayTime then
        self.CurPercent = Percent
        self.CurDelayTime = -1
        return self.CurPercent, self.DelayPercent
      else
        self.CurPercent = Percent
        return self.CurPercent, self.DelayPercent
      end
    else
      self.DelayPercent = Percent
      self.CurPercent = Percent
      self.CurDelayTime = -1
      return self.CurPercent, self.DelayPercent
    end
  end
  return self.CurPercent, self.DelayPercent
end

return lt_StatusBarDelayV2
