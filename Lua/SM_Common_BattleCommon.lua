local SM_Common_BattleCommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleCommon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleCommon/SMC_Common_BattleCommon"):New()
SM_Common_BattleCommon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleCommon/SL_Common_BattleCommon"):New()

function SM_Common_BattleCommon:OnConstruct(MainModuleConfig)
end

function SM_Common_BattleCommon:OnInitialize(MainModuleConfig)
  if _SP.BattleGenericIDSystem then
    self._battleRoot = _SP.BattleGenericIDSystem:LoadModule("Battle")
  end
end

function SM_Common_BattleCommon:OnUnInitialize()
  if _SP.BattleGenericIDSystem then
    _SP.BattleGenericIDSystem:UnLoadModule(self._battleRoot)
  end
end

function SM_Common_BattleCommon:OnCoreTick(deltaTime)
  if self.bReadyToSetCharacter and self.isOpenWidget then
    self:GetSubModuleSystem("TeamUISystem"):RefreshShowTeam()
    self.bReadyToSetCharacter = false
    self.isOpenWidget = false
  end
end

function SM_Common_BattleCommon:NeedAutoTickSubModule()
  return true
end

function SM_Common_BattleCommon:NeedAutoTickSystem()
  return true
end

function SM_Common_BattleCommon:GetAdaptiveDifficultySystem()
  return self:GetSubModuleSystem("AdaptiveDifficultySystem")
end

function SM_Common_BattleCommon:GetBattleVerifyReportSystem()
  return self:GetSubModuleSystem("BattleVerifyReport")
end

function SM_Common_BattleCommon:GetBattleStatsSystem()
  return self:GetSubModuleSystem("BattleStats")
end

function SM_Common_BattleCommon:GetPlayerTakenMonsterDamageHitCount()
  local battleStats = self:GetBattleStatsSystem()
  if nil == battleStats then
    return 0
  end
  return battleStats:GetPlayerTakenMonsterDamageHitCount()
end

function SM_Common_BattleCommon:CacheLeaveBattleReqForVerify(body)
  local verifyReport = self:GetBattleVerifyReportSystem()
  if nil ~= verifyReport then
    verifyReport:CacheLeaveBattleReq(body)
  end
end

function SM_Common_BattleCommon:SendLeaveBattleAfterVerifyLogFlush(body)
  local verifyReport = self:GetBattleVerifyReportSystem()
  if nil ~= verifyReport then
    return verifyReport:SendLeaveBattleAfterLogFlush(body)
  end
  return false
end

function SM_Common_BattleCommon:WillRetryLeaveBattleForVerify(msg)
  local verifyReport = self:GetBattleVerifyReportSystem()
  if nil ~= verifyReport then
    return verifyReport:WillRetryLeaveBattleForVerify(msg)
  end
  return false
end

return SM_Common_BattleCommon
