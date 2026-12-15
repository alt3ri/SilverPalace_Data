local s_CSM_GCL_ConditionPlayerSkill = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide_CheckList/ModuleSystem/s_CSM_GCL_ConditionBase")

function s_CSM_GCL_ConditionPlayerSkill:OnChildConstruct(CLGuideSystem, GuideID, ConditionType)
  self.PlayerSkillIDList = nil
  self.FastCoreTickHandle = nil
  self.CharacterInfo = nil
  self.ActivedSkill = {}
end

function s_CSM_GCL_ConditionPlayerSkill:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("s_CSM_GCL_System s_CSM_GCL_ConditionPlayerSkill:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  self.PlayerSkillIDList = {}
  for i, SkillIDStr in pairs(Args) do
    self.PlayerSkillIDList[#self.PlayerSkillIDList + 1] = math.tointeger(SkillIDStr)
    _SP.Logger.LogWithGFrameNumber("s_CSM_GCL_System s_CSM_GCL_ConditionPlayerSkill:OnCondition, SkillID: %d", math.tointeger(SkillIDStr))
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_GCL_ConditionPlayerSkill:OnUnInit()
  self.PlayerSkillIDList = nil
  self.CharacterInfo = nil
  self.ActivedSkill = {}
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function s_CSM_GCL_ConditionPlayerSkill:Reset()
end

function s_CSM_GCL_ConditionPlayerSkill:OnFastCoreTick()
  if not self.CharacterInfo then
    return
  end
  local ShouldTick = false
  for _, SkillID in pairs(self.PlayerSkillIDList) do
    if self.CharacterInfo:IsPlayerCastingSkill(SkillID, false) then
      ShouldTick = true
      self.ActivedSkill[SkillID] = true
    elseif self.ActivedSkill[SkillID] then
      self.ActivedSkill[SkillID] = false
      self.bTriggered = false
    end
  end
  if ShouldTick then
    self:Trigger()
  end
end

return _SP.LuaClass(s_CSM_GCL_ConditionPlayerSkill)
