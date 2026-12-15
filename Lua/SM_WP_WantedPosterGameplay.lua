local SM_WP_WantedPosterGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterGameplay.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/SMC_WP_WantedPosterGameplay"):New()
SM_WP_WantedPosterGameplay.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/SL_WP_WantedPosterGameplay"):New()

function SM_WP_WantedPosterGameplay:OnConstruct(MainModuleConfig)
end

function SM_WP_WantedPosterGameplay:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterGameplay:OnUnInitialize()
end

function SM_WP_WantedPosterGameplay:NeedAutoTickSystem()
  return true
end

function SM_WP_WantedPosterGameplay:GetWPCommonDataSystem()
  return self.SubSystems.WPCommonData
end

function SM_WP_WantedPosterGameplay:GetGameplaySystem()
  return self.SubSystems.WantedPosterGameplaySystem
end

function SM_WP_WantedPosterGameplay:GetRogueSubLevelSystem()
  return self.SubSystems.RogueSubLevelSystem
end

function SM_WP_WantedPosterGameplay:GetInteractiveProcessor()
  return self:GetGameplaySystem():GetInteractiveProcessor()
end

function SM_WP_WantedPosterGameplay:ReChallenge()
  self:GetGameplaySystem():Rechallenge()
end

function SM_WP_WantedPosterGameplay:ForceRechallenge()
  self:GetGameplaySystem():ForceRechallenge()
end

function SM_WP_WantedPosterGameplay:EndGameplay()
  self:GetGameplaySystem():TryRequestSettlementWithConfirm()
end

function SM_WP_WantedPosterGameplay:QuitGameplayHalfway()
  self:GetGameplaySystem():TryEndPlay(false)
end

function SM_WP_WantedPosterGameplay:StartInteractive(Param1, InteractingObjectInstanceID)
  self:GetInteractiveProcessor():StartInteractive(Param1, InteractingObjectInstanceID)
end

function SM_WP_WantedPosterGameplay:StartCommonInteraction(NPCTableID)
  local Processor = self:GetInteractiveProcessor()
  return Processor and Processor:StartCommonInteraction(NPCTableID) or false
end

function SM_WP_WantedPosterGameplay:InteractivePreload(Param1)
  self:GetInteractiveProcessor():InteractivePreload(Param1)
end

function SM_WP_WantedPosterGameplay:InteractiveUnload(Param1)
  self:GetInteractiveProcessor():InteractiveUnload(Param1)
end

function SM_WP_WantedPosterGameplay:GetWantedStepInfo()
  return self:GetGameplaySystem():GetWantedStepInfo()
end

function SM_WP_WantedPosterGameplay:GetWantedPosterID()
  return self:GetGameplaySystem():GetWantedUID()
end

function SM_WP_WantedPosterGameplay:GetWantedPlayID()
  return self:GetGameplaySystem():GetWantedPlayID()
end

function SM_WP_WantedPosterGameplay:GetWantedPosterTypeID()
  return self:GetGameplaySystem():GetWantedTypeID()
end

function SM_WP_WantedPosterGameplay:GetWantedMode()
  return self:GetGameplaySystem():GetWantedMode()
end

function SM_WP_WantedPosterGameplay:GetWPMainControlOrNot()
  return self:GetGameplaySystem():GetWPMainControlOrNot()
end

function SM_WP_WantedPosterGameplay:GetStepType()
  return self:GetGameplaySystem():GetStepType()
end

function SM_WP_WantedPosterGameplay:RegisterStepUpdateEvent(luaObject, luaCallback)
  return self:GetGameplaySystem().OnUpdateWantedStepDelegate:Register(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnregisterStepUpdateEvent(BindHandle)
  self:GetGameplaySystem().OnUpdateWantedStepDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterStateChangedEvent(luaObject, luaCallback)
  return self:GetGameplaySystem().OnStateChangedDelegate:Register(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnregisterStateChangedEvent(BindHandle)
  self:GetGameplaySystem().OnStateChangedDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterStepBattleSuccessEvent(luaObject, luaCallback)
  return self:GetGameplaySystem().OnStepBattleSuccessDelegate:Register(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnRegisterStepBattleSuccessEvent(BindHandle)
  self:GetGameplaySystem().OnStepBattleSuccessDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterStepBattleFailedEvent(luaObject, luaCallback)
  return self:GetGameplaySystem().OnStepBattleFailedDelegate:Register(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnRegisterStepBattleFailedEvent(BindHandle)
  self:GetGameplaySystem().OnStepBattleFailedDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterBattleMonsterDiedEvent(luaObject, luaCallback)
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem.OnBattleMonsterDiedDelegate:Register(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnregisterBattleMonsterDiedEvent(BindHandle)
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  WantedPosterBattleSystem.OnBattleMonsterDiedDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterStepRoleBattleStartEvent(luaObject, luaCallback)
  return self:GetGameplaySystem().OnStepRoleBattleStartDelegate:Register(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnRegisterStepRoleBattleStartEvent(BindHandle)
  self:GetGameplaySystem().OnStepRoleBattleStartDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterStepRoleBattleLeaveEvent(luaObject, luaCallback)
  return self:GetGameplaySystem().OnStepRoleBattleLeaveDelegate:Register(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnRegisterStepRoleBattleLeaveEvent(BindHandle)
  self:GetGameplaySystem().OnStepRoleBattleLeaveDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterGameplayRoomsReadyChangedEvent(luaObject, luaCallback)
  return self:GetRogueSubLevelSystem():RegisterOnGameplayRoomsReadyChanged(luaObject, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnRegisterGameplayRoomsReadyChangedEvent(BindHandle)
  self:GetRogueSubLevelSystem():UnRegisterOnGameplayRoomsReadyChanged(BindHandle)
end

function SM_WP_WantedPosterGameplay:RegisterFreeStaminaRemaining(luaObj, luaCallback)
  return self:GetWPCommonDataSystem().OnFreeStaminaRemainingDelegate:Register(luaObj, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnRegisterFreeStaminaRemaining(BindHandle)
  self:GetWPCommonDataSystem().OnFreeStaminaRemainingDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:GetBattleFiledInfo()
  return self:GetGameplaySystem():GetBattleFiledInfo()
end

function SM_WP_WantedPosterGameplay:GetMonsterNumOfCurrentBattleLevel()
  local MonsterNum = 0
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if BattleFieldModule then
    MonsterNum = BattleFieldModule:GetMonsterNumOfCurrentBattleLevel()
  end
  return MonsterNum
end

function SM_WP_WantedPosterGameplay:GetKilledMonsterNumOfCurrentBattleLevel()
  local MonsterNum = 0
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if BattleFieldModule then
    MonsterNum = BattleFieldModule:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  return MonsterNum
end

function SM_WP_WantedPosterGameplay:IsFirstAndUnselectStep()
  local CurrentStepInfo = self:GetWantedStepInfo().CurrentStepInfo
  if not CurrentStepInfo then
    return false
  end
  return 1 == CurrentStepInfo.Step and CurrentStepInfo.Status == _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_START
end

function SM_WP_WantedPosterGameplay:GetPlayerTakenMonsterDamageHitCount()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:GetPlayerTakenMonsterDamageHitCount()
end

function SM_WP_WantedPosterGameplay:IsUninjuredBattle()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:IsUninjuredBattle()
end

function SM_WP_WantedPosterGameplay:IsZombieBattle()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:IsZombieBattle()
end

function SM_WP_WantedPosterGameplay:GetUninjuredBattleData()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:GetUninjuredBattleData()
end

function SM_WP_WantedPosterGameplay:GetZombieBattleData()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:GetZombieBattleData()
end

function SM_WP_WantedPosterGameplay:IsEndlessBattle()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:IsEndlessBattle()
end

function SM_WP_WantedPosterGameplay:GetEndlessRemainTime()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:GetEndlessRemainTime()
end

function SM_WP_WantedPosterGameplay:GetRemainingTime()
  local WantedPosterBattleSystem = self.SubSystems.WantedPosterBattleSystem
  return WantedPosterBattleSystem:GetRemainingTime()
end

function SM_WP_WantedPosterGameplay:HasSettlementFinished()
  return self:GetGameplaySystem():HasSettlementFinished()
end

function SM_WP_WantedPosterGameplay:IsDisableBattleResonance()
  return self.SubModuleConfig.GameModeDisableBattleResonance[self:GetWantedMode()]
end

function SM_WP_WantedPosterGameplay:IsGemAutoEquip()
  return self:GetWPCommonDataSystem():IsGemAutoEquip()
end

function SM_WP_WantedPosterGameplay:SetGemAutoEquip(bEquip)
  self:GetWPCommonDataSystem():SetGemAutoEquip(bEquip)
end

function SM_WP_WantedPosterGameplay:GetWPEntryID()
  return self:GetWPCommonDataSystem().WP_EntryID
end

function SM_WP_WantedPosterGameplay:GetWantedPosterCfgData()
  return self:GetWPCommonDataSystem():GetWantedPosterCfgData()
end

function SM_WP_WantedPosterGameplay:GetWPEntryCfgData()
  return self:GetWPCommonDataSystem():GetWPEntryCfgData()
end

function SM_WP_WantedPosterGameplay:GetWPGroudCfgData()
  return self:GetWPCommonDataSystem():GetWPGroupCfgData()
end

function SM_WP_WantedPosterGameplay:GetWPTalentID()
  local rowData = self:GetWPGroudCfgData()
  if nil == rowData then
    return nil
  end
  return rowData.Tree
end

function SM_WP_WantedPosterGameplay:GetWPBattlePass()
  local rowData = self:GetWPGroudCfgData()
  if nil == rowData then
    return nil
  end
  return rowData.BP
end

function SM_WP_WantedPosterGameplay:GetWPCurrencyID()
  local rowData = self:GetWantedPosterCfgData()
  if nil == rowData then
    return nil
  end
  return rowData.CurrencyID
end

function SM_WP_WantedPosterGameplay:RegisterDescBriefChange(luaObj, luaCallback)
  return self:GetWPCommonDataSystem().OnDescBriefChangeDelegate:Register(luaObj, luaCallback)
end

function SM_WP_WantedPosterGameplay:UnRegisterDescBriefChange(BindHandle)
  self:GetWPCommonDataSystem().OnDescBriefChangeDelegate:UnRegister(BindHandle)
end

function SM_WP_WantedPosterGameplay:SwitchDescBrief(briefType)
  local dataSys = self:GetWPCommonDataSystem()
  if nil ~= dataSys then
    return dataSys:Req_SwitchDescBrief(briefType)
  end
end

function SM_WP_WantedPosterGameplay:IsDescBriefEnable(briefType)
  local dataSys = self:GetWPCommonDataSystem()
  if nil ~= dataSys then
    if nil == dataSys.WPDescBriefSwitches[briefType] then
      return false
    end
    return 1 == dataSys.WPDescBriefSwitches[briefType]
  end
  return false
end

function SM_WP_WantedPosterGameplay:IsGemDescBriefEnable()
  return self:IsDescBriefEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem)
end

function SM_WP_WantedPosterGameplay:SwitchGemDescBrief()
  self:SwitchDescBrief(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem)
end

function SM_WP_WantedPosterGameplay:IsBlessDescBriefEnable()
  return self:IsDescBriefEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless)
end

function SM_WP_WantedPosterGameplay:SwitchBlessDescBrief()
  self:SwitchDescBrief(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless)
end

function SM_WP_WantedPosterGameplay:IsRelicDescBriefEnable()
  return self:IsDescBriefEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic)
end

function SM_WP_WantedPosterGameplay:SwitchRelicDescBrief()
  self:SwitchDescBrief(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic)
end

function SM_WP_WantedPosterGameplay:GetFreeStaminaRemaining()
  local dataSys = self:GetWPCommonDataSystem()
  local WPCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterConfig)
  if nil == WPCfg or nil == WPCfg.WantedStaminaWeekFreeCnt or nil == dataSys then
    return 0, 0
  end
  return dataSys:GetFreeStaminaRemaining(), WPCfg.WantedStaminaWeekFreeCnt
end

function SM_WP_WantedPosterGameplay:GetBlackboardValue(characterIdx, blackboardKey)
  local dataSys = self:GetWPCommonDataSystem()
  if dataSys then
    return dataSys:GetBlackboardValue(characterIdx, blackboardKey)
  end
  return 0
end

return SM_WP_WantedPosterGameplay
