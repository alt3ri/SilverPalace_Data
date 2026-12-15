local BW_FG_FightGuideConditionEnemyWeak = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionEnemyWeak:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.FastCoreTickHandle = nil
end

function BW_FG_FightGuideConditionEnemyWeak:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionEnemyWeak:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  self.MonsterInsID = math.tointeger(Args[1])
  self.BattleMonsterSubModule = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  _SP.Logger.Log("BW_FG_FightGuideConditionEnemyWeak:OnCondition")
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionEnemyWeak:OnUnInit()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionEnemyWeak:OnFastCoreTick()
  if self.BattleMonsterSubModule ~= nil and self.BattleMonsterSubModule:GetIsMonsterWeakByInstanceID(self.MonsterInsID) then
    self:Trigger()
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionEnemyWeak)
