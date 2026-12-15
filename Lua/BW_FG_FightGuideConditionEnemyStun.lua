local BW_FG_FightGuideConditionEnemyStun = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionEnemyStun:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.EnemyConfigID = nil
  self.FastCoreTickHandle = nil
  self.CharacterInfo = nil
end

function BW_FG_FightGuideConditionEnemyStun:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionEnemyStun:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  self.MonsterInsID = math.tointeger(Args[1])
  self.BattleMonsterSubModule = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  _SP.Logger.Log("BW_FG_FightGuideConditionEnemyStun:OnCondition")
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionEnemyStun:OnUnInit()
  self.EnemyConfigID = nil
  self.CharacterInfo = nil
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionEnemyStun:OnFastCoreTick()
  if not self.CharacterInfo then
    return
  end
  if self.BattleMonsterSubModule ~= nil and self.BattleMonsterSubModule:GetIsMonsterStunByInstanceID(self.MonsterInsID) then
    self:Trigger()
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionEnemyStun)
