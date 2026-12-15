local BW_FG_FightGuideConditionBeAttack = _SP.MakeClass("Util/RichTextUtil/BW_FG_FightGuideConditionBase")

function BW_FG_FightGuideConditionBeAttack:OnChildConstruct(FightGuideSystem, GuideID, ConditionType)
  self.PreSimulationHitEventID = nil
  self.RoleManagerSystem = nil
end

function BW_FG_FightGuideConditionBeAttack:OnCondition(Args)
  if self.PreSimulationHitEventID ~= nil then
    return
  end
  self.RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManagerSystem then
    _SP.Logger.LogError("BW_FG_FightGuideConditionBeAttack:OnCondition PreSimulationBeHit Reason=MissingRoleManager GuideID=" .. tostring(self.GuideID))
  end
  self.PreSimulationHitEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPlayerPreSimulationBeHit, self, self.OnPlayerPreSimulationBeHit)
  _SP.Logger.Log("BW_FG_FightGuideConditionBeAttack:OnCondition PreSimulationBeHit Registered GuideID=" .. tostring(self.GuideID) .. " EventID=" .. tostring(self.PreSimulationHitEventID))
end

function BW_FG_FightGuideConditionBeAttack:OnUnInit()
  if self.PreSimulationHitEventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PreSimulationHitEventID)
    _SP.Logger.Log("BW_FG_FightGuideConditionBeAttack:OnUnInit PreSimulationBeHit Unregistered GuideID=" .. tostring(self.GuideID) .. " EventID=" .. tostring(self.PreSimulationHitEventID))
    self.PreSimulationHitEventID = nil
  end
  self.RoleManagerSystem = nil
end

function BW_FG_FightGuideConditionBeAttack:OnPlayerPreSimulationBeHit(CharacterInstID)
  if self.bTriggered or self.PreSimulationHitEventID == nil or nil == self.RoleManagerSystem then
    return
  end
  if self.RoleManagerSystem:Ca_GetCurrentCharacterInstID() ~= CharacterInstID then
    return
  end
  _SP.Logger.Log("BW_FG_FightGuideConditionBeAttack:OnPlayerPreSimulationBeHit Trigger GuideID=" .. tostring(self.GuideID) .. " CharacterInstID=" .. tostring(CharacterInstID))
  self:Trigger()
end

return _SP.LuaClass(BW_FG_FightGuideConditionBeAttack)
