local BW_FG_FightGuideConditionPlayerReactorEnergyFull = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.FastCoreTickHandle = nil
  self.CharacterInfo = nil
  self.CharacterID = 0
end

function BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnCondition(Args)
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnCondition GuideID=%s", tostring(self.GuideID))
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  local CharacterID = math.tointeger(Args[1])
  if nil == CharacterID or CharacterID < 0 then
    _SP.Logger.LogError("BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnCondition - Invalid CharacterID: ", Args[1])
    self:Trigger()
    return
  end
  self.CharacterID = CharacterID
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnCondition CharacterID=%s", tostring(self.CharacterID))
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnUnInit()
  self.CharacterInfo = nil
  self.CharacterID = 0
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnFastCoreTick()
  if not self.CharacterInfo then
    return
  end
  if self.CharacterInfo and self.CharacterInfo:IsReactorEnergyFull(self.CharacterID) then
    _SP.Logger.LogFormat("BW_FG_FightGuideConditionPlayerReactorEnergyFull:OnFastCoreTick - ReactorEnergy is Full, CharacterID=%s", tostring(self.CharacterID))
    self:Trigger()
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionPlayerReactorEnergyFull)
