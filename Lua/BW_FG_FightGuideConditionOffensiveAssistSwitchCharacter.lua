local BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.EventID = nil
end

function BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter:OnCondition(Args)
  if self.EventID ~= nil then
    return
  end
  self.EventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAdaptiveDifficultySystemOffensiveAssistSwitchCharacter, self, self.OnOffensiveAssistSwitchCharacter)
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter:OnCondition Registered GuideID=%s EventID=%s", tostring(self.GuideID), tostring(self.EventID))
end

function BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter:OnUnInit()
  if self.EventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.EventID)
    _SP.Logger.LogFormat("BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter:OnUnInit Unregistered GuideID=%s EventID=%s", tostring(self.GuideID), tostring(self.EventID))
    self.EventID = nil
  end
end

function BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter:OnOffensiveAssistSwitchCharacter()
  if self.bTriggered or self.EventID == nil then
    return
  end
  _SP.Logger.LogFormat("BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter:OnOffensiveAssistSwitchCharacter Trigger GuideID=%s", tostring(self.GuideID))
  self:Trigger()
end

return _SP.LuaClass(BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter)
