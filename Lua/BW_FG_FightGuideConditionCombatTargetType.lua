local BW_FG_FightGuideConditionCombatTargetType = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")
local COMBAT_TUTORIAL_MODULE_NAME = "CombatTutorial"

function BW_FG_FightGuideConditionCombatTargetType:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.TargetTypeList = nil
  self.BindID = nil
end

function BW_FG_FightGuideConditionCombatTargetType:GetCombatTutorialModule()
  if self.System == nil then
    return nil
  end
  return self.System:GetOtherSubModule(COMBAT_TUTORIAL_MODULE_NAME)
end

function BW_FG_FightGuideConditionCombatTargetType:OnCondition(Args)
  if not Args or 0 == #Args then
    _SP.Logger.LogError("BW_FG_FightGuideConditionCombatTargetType:OnCondition - Args is nil or empty")
    self:Trigger()
    return
  end
  local CombatTutorialModule = self:GetCombatTutorialModule()
  if nil == CombatTutorialModule then
    _SP.Logger.LogError("BW_FG_FightGuideConditionCombatTargetType:OnCondition - CombatTutorial module is nil")
    self:Trigger()
    return
  end
  self.TargetTypeList = {}
  for i, TargetTypeStr in pairs(Args) do
    self.TargetTypeList[#self.TargetTypeList + 1] = math.tointeger(TargetTypeStr)
  end
  _SP.Logger.Log("BW_FG_FightGuideConditionCombatTargetType:OnCondition")
  self.BindID = CombatTutorialModule:RegisterOnCombatTargetTypeEvent(self, self.OnCombatTargetType)
  if nil == self.BindID then
    _SP.Logger.LogError("BW_FG_FightGuideConditionCombatTargetType:OnCondition - RegisterOnCombatTargetTypeEvent failed")
    self:Trigger()
    return
  end
end

function BW_FG_FightGuideConditionCombatTargetType:OnUnInit()
  if self.BindID ~= nil then
    local CombatTutorialModule = self:GetCombatTutorialModule()
    if nil ~= CombatTutorialModule then
      CombatTutorialModule:UnregisterOnCombatTargetTypeEvent(self.BindID)
    end
    self.BindID = nil
  end
  self.TargetTypeList = nil
end

function BW_FG_FightGuideConditionCombatTargetType:OnCombatTargetType(TargetType)
  if self.bTriggered or self.BindID == nil then
    return
  end
  for i, ValidType in pairs(self.TargetTypeList) do
    if ValidType == TargetType then
      _SP.Logger.LogFormat("BW_FG_FightGuideConditionCombatTargetType:OnCombatTargetType - GuideID: %s, TargetType: %s", tostring(self.GuideID), tostring(TargetType))
      self:Trigger()
      return
    end
  end
end

return _SP.LuaClass(BW_FG_FightGuideConditionCombatTargetType)
