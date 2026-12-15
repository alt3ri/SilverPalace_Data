local BW_FG_FightGuideConditionEnemyStunPercent = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionEnemyStunPercent:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.FastCoreTickHandle = nil
end

function BW_FG_FightGuideConditionEnemyStunPercent:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionEnemyStunPercent:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  _SP.Logger.Log("BW_FG_FightGuideConditionEnemyStunPercent:OnCondition")
  self.MonsterInsID = math.tointeger(Args[1])
  self.Percent = math.tointeger(Args[2])
  self.BattleMonsterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionEnemyStunPercent:OnUnInit()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionEnemyStunPercent:OnFastCoreTick()
  if self.BattleMonsterSystem ~= nil then
    local percent = self.BattleMonsterSystem:GetMonsterStunPercentByInstanceID(self.MonsterInsID) * 100
    if percent >= self.Percent then
      self:Trigger()
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionEnemyStunPercent)
