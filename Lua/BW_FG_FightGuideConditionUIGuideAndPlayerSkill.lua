local BW_FG_FightGuideConditionUIGuideAndPlayerSkill = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.UIGuideID = nil
  self.OnUIGuideStopBindID = nil
  self.PlayerSkillIDList = nil
  self.FastCoreTickHandle = nil
  self.CharacterInfo = nil
  self.AlreadyTriggered = false
end

function BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnUnInit()
  local GuideModule = self.System:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnUnInit - GuideModule is nil")
    return
  end
  if self.OnUIGuideStopBindID then
    GuideModule:UnRegisterGuideGroupStopDelegate(self.OnUIGuideStopBindID)
    self.OnUIGuideStopBindID = nil
  end
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  self.CharacterInfo = nil
  self.PlayerSkillIDList = nil
  self.UIGuideID = nil
end

function BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnCondition(Args)
  self.UIGuideID = math.tointeger(Args[1])
  self.PlayerSkillIDList = table.move(Args, 2, #Args, 1, {})
  self.AlreadyTriggered = false
  for k, v in pairs(self.PlayerSkillIDList) do
    self.PlayerSkillIDList[k] = math.tointeger(v)
  end
  local GuideModule = self.System:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnCondition - GuideModule is nil")
    self:Trigger()
    return
  end
  _SP.Logger.Log("BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnCondition")
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not self.OnUIGuideStopBindID then
    self.OnUIGuideStopBindID = GuideModule:RegisterGuideGroupStopDelegate(self, self.OnUIGuideStop)
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnUIGuideStop(guide_id, reason, reason_param)
  if self.AlreadyTriggered then
    return
  end
  if self.UIGuideID ~= guide_id then
    return
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnUIGuideStop - %s reason - %s", guide_id, tostring(reason))
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnUIGuideStop - %s", self.UIGuideID)
  if not self.AlreadyTriggered then
    self.AlreadyTriggered = true
    self:Trigger()
  end
end

function BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnFastCoreTick()
  if not self.CharacterInfo then
    return
  end
  if self.AlreadyTriggered then
    return
  end
  if self.AlreadyTriggered ~= true then
    local GuideModule = self.System:GetOtherSubModule("Guide")
    if not GuideModule then
      _SP.Logger.LogError("BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnFastCoreTick - GuideModule is nil")
      self:Trigger()
      return
    end
    if GuideModule:IsFinished(self.UIGuideID) then
      self.AlreadyTriggered = true
      self:Trigger()
      _SP.Logger.LogFormat("[Fight][Guide]BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnFastCoreTick - IsFinished GuideId: %s", self.UIGuideID)
      return
    end
  end
  for i, SkillID in pairs(self.PlayerSkillIDList) do
    if self.CharacterInfo:IsPlayerCastingSkill(SkillID, false) then
      local GuideModule = self.System:GetOtherSubModule("Guide")
      if not GuideModule then
        _SP.Logger.LogError("BW_FG_FightGuideConditionUIGuideAndPlayerSkill:OnCondition - GuideModule is nil")
      else
        GuideModule:StopGuide(self.UIGuideID, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
      end
      if not self.AlreadyTriggered then
        self.AlreadyTriggered = true
        self:Trigger()
      end
      return
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionUIGuideAndPlayerSkill)
