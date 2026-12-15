local BW_FG_FightGuideConditionPlayerSkill = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionPlayerSkill:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.PlayerSkillIDList = nil
  self.FastCoreTickHandle = nil
  self.CharacterInfo = nil
end

function BW_FG_FightGuideConditionPlayerSkill:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionPlayerSkill:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  _SP.Logger.Log("BW_FG_FightGuideConditionPlayerSkill:OnCondition")
  self.PlayerSkillIDList = {}
  for i, SkillIDStr in pairs(Args) do
    self.PlayerSkillIDList[#self.PlayerSkillIDList + 1] = math.tointeger(SkillIDStr)
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionPlayerSkill:OnUnInit()
  self.PlayerSkillIDList = nil
  self.CharacterInfo = nil
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function BW_FG_FightGuideConditionPlayerSkill:OnFastCoreTick()
  if not self.CharacterInfo then
    return
  end
  for i, SkillID in pairs(self.PlayerSkillIDList) do
    if self.CharacterInfo:IsPlayerCastingSkill(SkillID, false) then
      self:Trigger()
      return
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionPlayerSkill)
