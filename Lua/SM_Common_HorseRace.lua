local SM_Common_HorseRace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_HorseRace.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HorseRace/SMC_Common_HorseRace"):New()
SM_Common_HorseRace.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HorseRace/SL_Common_HorseRace"):New()

function SM_Common_HorseRace:OnConstruct(MainModuleConfig)
end

function SM_Common_HorseRace:OnInitialize(MainModuleConfig)
end

function SM_Common_HorseRace:OnUnInitialize()
end

function SM_Common_HorseRace:RegisterTrackUnlockDelegate(lua_object, callback, ...)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  return HorseRaceData:RegisterTrackUnlockDelegate(lua_object, callback, ...)
end

function SM_Common_HorseRace:UnregisterTrackUnlockDelegate(bind_id)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  HorseRaceData:UnregisterTrackUnlockDelegate(bind_id)
end

function SM_Common_HorseRace:IsTrackUnlocked(TrackID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  return HorseRaceData:IsTrackUnlocked(TrackID)
end

function SM_Common_HorseRace:GetTrackInfoConst(TrackID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  return HorseRaceData:GetTrackInfoConst(TrackID)
end

function SM_Common_HorseRace:GetTrackBestRank(TrackID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  return HorseRaceData:GetTrackBestRank(TrackID)
end

function SM_Common_HorseRace:GetTrackRewardConst(TrackID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  return HorseRaceData:GetTrackRewardConst(TrackID)
end

function SM_Common_HorseRace:IsNormalTrack(TrackID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  return HorseRaceData:IsNormalTrack(TrackID)
end

function SM_Common_HorseRace:RequestJoinHorseTrack(TrackID, CharacterID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  HorseRaceData:RequestJoinHorseTrack(TrackID, CharacterID)
end

function SM_Common_HorseRace:OnProtocolErrorCode(error_text, error_code)
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

function SM_Common_HorseRace:OnTalkToNPCBehaviour(TrackID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  if HorseRaceData:IsNormalTrack(TrackID) and not HorseRaceData:IsTrackUnlocked(TrackID) then
    HorseRaceData:RequestUnlockTrack(TrackID)
    return
  end
  self:OpenTrackPanel(TrackID, false)
end

function SM_Common_HorseRace:OpenTrackPanel(TrackID, Unlocking)
  self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("HorseRaceTrackUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenHorseRaceTrackUI", {trackID = TrackID, isUnlocking = Unlocking}, false)
end

function SM_Common_HorseRace:SaveLastRiderCharacterID(CharacterID)
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  HorseRaceData:SaveLastRiderCharacterID(CharacterID)
end

function SM_Common_HorseRace:GetLastRiderCharacterID()
  local HorseRaceData = self:GetSubModuleSystem("HorseRaceData")
  return HorseRaceData:GetLastRiderCharacterID()
end

function SM_Common_HorseRace:OnPreloadSequences(WaitingList)
  _SP.Logger.Log("SM_Common_HorseRace:OnPreloadSequences")
  local HorseRaceDisplaySystem = self:GetSubModuleSystem("HorseRaceDisplaySystem")
  HorseRaceDisplaySystem:OnPreloadSequences(WaitingList)
end

function SM_Common_HorseRace:OnClearSequences(WaitingList)
  _SP.Logger.Log("SM_Common_HorseRace:OnClearSequences")
  local HorseRaceDisplaySystem = self:GetSubModuleSystem("HorseRaceDisplaySystem")
  self:StopHorseRaceSequence()
  HorseRaceDisplaySystem:OnClearSequences(WaitingList)
end

function SM_Common_HorseRace:PlayHorseRaceSequence()
  local SeqID = self.SubModuleConfig.SequenceID
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  SPSequenceSystem:PlaySPSequence(SeqID)
end

function SM_Common_HorseRace:StopHorseRaceSequence()
  local SeqID = self.SubModuleConfig.SequenceID
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  SPSequenceSystem:StopSPSequence(SeqID)
end

function SM_Common_HorseRace:ChangeDisplayCharacter(CharacterID)
  local HorseRaceDisplaySystem = self:GetSubModuleSystem("HorseRaceDisplaySystem")
  HorseRaceDisplaySystem:ChangeDisplayCharacter(CharacterID)
end

function SM_Common_HorseRace:ChangeDisplayHorse(HorseID)
  local HorseRaceDisplaySystem = self:GetSubModuleSystem("HorseRaceDisplaySystem")
  HorseRaceDisplaySystem:ChangeDisplayHorse(HorseID)
end

function SM_Common_HorseRace:ChangeDisplayTypeToObserve()
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  SPSequenceSystem:HorseTeam_MainToObserve()
end

function SM_Common_HorseRace:ChangeDisplayTypeToMain()
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  SPSequenceSystem:HorseTeam_ObserveToMain()
end

function SM_Common_HorseRace:RegisterSequenceEventCallback(luaobject, callback, ...)
  local HorseRaceDisplaySystem = self:GetSubModuleSystem("HorseRaceDisplaySystem")
  return HorseRaceDisplaySystem.Delegate_HorseRaceDisplayEvent:Register(luaobject, callback, ...)
end

function SM_Common_HorseRace:UnregisterSequenceEventCallback(HandleID)
  local HorseRaceDisplaySystem = self:GetSubModuleSystem("HorseRaceDisplaySystem")
  HorseRaceDisplaySystem.Delegate_HorseRaceDisplayEvent:Unregister(HandleID)
end

return SM_Common_HorseRace
