local BW_FG_FightGuideConditionEnemySkill = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionEnemySkill:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.EnemySkillIDList = nil
  self.FastCoreTickHandle = nil
  self.CharacterInfo = nil
end

function BW_FG_FightGuideConditionEnemySkill:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionEnemySkill:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  _SP.Logger.Log("BW_FG_FightGuideConditionEnemySkill:OnCondition")
  self.EnemySkillIDList = {}
  for i, SkillIDStr in pairs(Args) do
    self.EnemySkillIDList[#self.EnemySkillIDList + 1] = math.tointeger(SkillIDStr)
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionEnemySkill:OnUnInit()
  self.EnemySkillIDList = nil
  self.CharacterInfo = nil
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionEnemySkill:OnFastCoreTick()
  if not self.CharacterInfo then
    return
  end
  for i, SkillID in pairs(self.EnemySkillIDList) do
    if self.CharacterInfo:IsEnemyCastingSkill(SkillID) then
      self:Trigger()
      return
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionEnemySkill)
