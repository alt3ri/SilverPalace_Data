local BW_FG_FightGuideConditionEnemyTag = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionEnemyTag:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.FastCoreTickHandle = nil
  self.CharacterInfo = nil
end

function BW_FG_FightGuideConditionEnemyTag:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionEnemyTag:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  _SP.Logger.Log("BW_FG_FightGuideConditionEnemyTag:OnCondition")
  self.Tag = math.tointeger(Args[1])
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionEnemyTag:OnUnInit()
  self.CharacterInfo = nil
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionEnemyTag:OnFastCoreTick()
  if not self.CharacterInfo then
    return
  end
  if self.CharacterInfo and self.CharacterInfo:GetIsGuideTagActive(self.Tag) then
    self:Trigger()
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionEnemyTag)
