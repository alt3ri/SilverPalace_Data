local ReporterUtil = require("Util.ReporterUtil")
local SM_Common_Affinity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Affinity.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Affinity/SMC_Common_Affinity"):New()
SM_Common_Affinity.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Affinity/SL_Common_Affinity"):New()

function SM_Common_Affinity:OnConstruct(MainModuleConfig)
  self.AffinitySystem = self:GetAffinitySystem()
  self.AffinityRedDotSystem = self:GetAffinityRedDotSystem()
  self.AssistantNPCSystem = self:GetAssistantNPCSystem()
  self.InteractionSystem = self:GetInteractionSystem()
  self.MemoirSystem = self:GetMemoirSystem()
  self.AffinityTrackDataSystem = self:GetAffinityTrackDataSystem()
end

function SM_Common_Affinity:OnInitialize(MainModuleConfig)
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(SystemFunctionType.AffinityMainUI, self, self.CheckAffinityMainUISystemParam)
end

function SM_Common_Affinity:OnUnInitialize()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(SystemFunctionType.AffinityMainUI)
end

function SM_Common_Affinity:NeedAutoTickSystem()
  return true
end

function SM_Common_Affinity:RegisterOnAllAffinityChanged(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnAllAffinityChanged(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnAllAffinityChanged(BindID)
  self.AffinitySystem:UnRegisterOnAllAffinityChanged(BindID)
end

function SM_Common_Affinity:RegisterOnAffinityChanged(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnAffinityChanged(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnAffinityChanged(BindID)
  self.AffinitySystem:UnRegisterOnAffinityChanged(BindID)
end

function SM_Common_Affinity:RegisterOnRecvSendGiftResult(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnRecvSendGiftResult(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnRecvSendGiftResult(BindID)
  self.AffinitySystem:UnRegisterOnRecvSendGiftResult(BindID)
end

function SM_Common_Affinity:RegisterOnRecvClaimRewardResult(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnRecvClaimRewardResult(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnRecvClaimRewardResult(BindID)
  self.AffinitySystem:UnRegisterOnRecvClaimRewardResult(BindID)
end

function SM_Common_Affinity:RegisterOnRecvAllAssistants(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnRecvAllAssistants(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnRecvAllAssistants(BindID)
  self.AffinitySystem:UnRegisterOnRecvAllAssistants(BindID)
end

function SM_Common_Affinity:RegisterOnRecvAssignAssistantResult(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnRecvAssignAssistantResult(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnRecvAssignAssistantResult(BindID)
  self.AffinitySystem:UnRegisterOnRecvAssignAssistantResult(BindID)
end

function SM_Common_Affinity:RegisterOnCreateAssistantNPC(LuaObject, Callback, ...)
  return self.AssistantNPCSystem:RegisterOnCreateAssistantNPC(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnCreateAssistantNPC(BindID)
  self.AssistantNPCSystem:UnRegisterOnCreateAssistantNPC(BindID)
end

function SM_Common_Affinity:RegisterOnRemoveAssistantNPC(LuaObject, Callback, ...)
  return self.AssistantNPCSystem:RegisterOnRemoveAssistantNPC(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnRemoveAssistantNPC(BindID)
  self.AssistantNPCSystem:UnRegisterOnRemoveAssistantNPC(BindID)
end

function SM_Common_Affinity:RegisterOnChangeAssistantNPCState(LuaObject, Callback, ...)
  return self.AssistantNPCSystem:RegisterOnChangeAssistantNPCState(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnChangeAssistantNPCState(BindID)
  self.AssistantNPCSystem:UnRegisterOnChangeAssistantNPCState(BindID)
end

function SM_Common_Affinity:RegisterOnPostRecvAssignAssistantResult(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnPostRecvAssignAssistantResult(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnPostRecvAssignAssistantResult(BindID)
  self.AffinitySystem:UnRegisterOnPostRecvAssignAssistantResult(BindID)
end

function SM_Common_Affinity:RegisterOnAssistantNPCStateChanged(LuaObject, Callback, ...)
  return self.AssistantNPCSystem:RegisterOnAssistantNPCStateChanged(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnAssistantNPCStateChanged(BindID)
  self.AssistantNPCSystem:UnRegisterOnAssistantNPCStateChanged(BindID)
end

function SM_Common_Affinity:OpenAffinityGiftUI(InteractID, InteractingObjectInstanceID)
  self.AffinitySystem:OpenAffinityGiftUI(InteractID, InteractingObjectInstanceID)
end

function SM_Common_Affinity:GiftTransmitFromMainUI(CharacterID)
  self.AffinitySystem:GiftTransmitFromMainUI(CharacterID)
end

function SM_Common_Affinity:RegisterOnRecvCoupleActionResult(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnRecvCoupleActionResult(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnRecvCoupleActionResult(BindID)
  self.AffinitySystem:UnRegisterOnRecvCoupleActionResult(BindID)
end

function SM_Common_Affinity:RegisterOnAnimationStart(LuaObject, Callback, ...)
  return self.InteractionSystem:RegisterOnAnimationStart(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnAnimationStart(BindID)
  self.InteractionSystem:UnRegisterOnAnimationStart(BindID)
end

function SM_Common_Affinity:RegisterOnAnimationStop(LuaObject, Callback, ...)
  return self.InteractionSystem:RegisterOnAnimationStop(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnAnimationStop(BindID)
  self.InteractionSystem:UnRegisterOnAnimationStop(BindID)
end

function SM_Common_Affinity:RegisterOnEnterRomanticDate(LuaObject, Callback, ...)
  return self.InteractionSystem:RegisterOnEnterRomanticDate(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnEnterRomanticDate(BindID)
  self.InteractionSystem:UnRegisterOnEnterRomanticDate(BindID)
end

function SM_Common_Affinity:RegisterOnExitRomanticDate(LuaObject, Callback, ...)
  return self.InteractionSystem:RegisterOnExitRomanticDate(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnExitRomanticDate(BindID)
  self.InteractionSystem:UnRegisterOnExitRomanticDate(BindID)
end

function SM_Common_Affinity:RegisterOnEnterAppointment(LuaObject, Callback, ...)
  return self.InteractionSystem:RegisterOnEnterAppointment(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnEnterAppointment(BindID)
  self.InteractionSystem:UnRegisterOnEnterAppointment(BindID)
end

function SM_Common_Affinity:RegisterOnExitAppointment(LuaObject, Callback, ...)
  return self.InteractionSystem:RegisterOnExitAppointment(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnExitAppointment(BindID)
  self.InteractionSystem:UnRegisterOnExitAppointment(BindID)
end

function SM_Common_Affinity:ReqAllAffinityInfo()
  return self.AffinitySystem:ReqAllAffinityInfo()
end

function SM_Common_Affinity:ReqSendGift(UniqueID, GiftItemList, bInvite, InviteSessionID)
  return self.AffinitySystem:ReqSendGift(UniqueID, GiftItemList, bInvite, InviteSessionID)
end

function SM_Common_Affinity:RegisterOnRecvInviteGiftResult(LuaObject, Callback, ...)
  return self.AffinitySystem:RegisterOnRecvInviteGiftResult(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnRecvInviteGiftResult(BindID)
  self.AffinitySystem:UnRegisterOnRecvInviteGiftResult(BindID)
end

function SM_Common_Affinity:GetDailyInviteRemainingCount()
  return self.AffinitySystem:GetDailyInviteRemainingCount()
end

function SM_Common_Affinity:GetRemainingSendGiftTimes()
  return self.AffinitySystem:GetRemainingSendGiftTimes()
end

function SM_Common_Affinity:GetInviteCount(UniqueID, LocationID)
  return self.AffinitySystem:GetInviteCount(UniqueID, LocationID)
end

function SM_Common_Affinity:GetInviteScenarioIDs(UniqueID, LocationID)
  return self.AffinitySystem:GetInviteScenarioIDs(UniqueID, LocationID)
end

function SM_Common_Affinity:UpdateInviteCount(UniqueID, LocationID, InviteCount, RemainingCount, ScenarioID)
  self.AffinitySystem:UpdateInviteCount(UniqueID, LocationID, InviteCount, RemainingCount, ScenarioID)
end

function SM_Common_Affinity:ReqClaimAffinityReward(UniqueID)
  return self.AffinitySystem:ReqClaimAffinityReward(UniqueID)
end

function SM_Common_Affinity:ReqAssignAssistant(UniqueID, PositionID)
  return self.AffinitySystem:ReqAssignAssistant(UniqueID, PositionID)
end

function SM_Common_Affinity:ReqCoupleAction(CharacterUID, AnimationID)
  return self.AffinitySystem:ReqCoupleAction(CharacterUID, AnimationID)
end

function SM_Common_Affinity:ReqReadStage(UniqueID, ReadStage)
  return self.AffinitySystem:ReqReadStage(UniqueID, ReadStage)
end

function SM_Common_Affinity:ReqReadIntel(UniqueID, IntelIDs)
  return self.AffinitySystem:ReqReadIntel(UniqueID, IntelIDs)
end

function SM_Common_Affinity:ReqReadVoice(UniqueID, VoiceIDs)
  return self.AffinitySystem:ReqReadVoice(UniqueID, VoiceIDs)
end

function SM_Common_Affinity:ReqReadMemoirPhoto(UniqueID, MemoirPhotoIDs)
  return self.AffinitySystem:ReqReadMemoirPhoto(UniqueID, MemoirPhotoIDs)
end

function SM_Common_Affinity:ReqSetCoverPhoto(CharacterUID, MemoirPhotoID)
  return self.AffinitySystem:ReqSetCoverPhoto(CharacterUID, MemoirPhotoID)
end

function SM_Common_Affinity:GetAffinitySystem()
  return self:GetSubModuleSystem("Affinity")
end

function SM_Common_Affinity:GetAffinityRedDotSystem()
  return self:GetSubModuleSystem("AffinityRedDot")
end

function SM_Common_Affinity:GetAssistantNPCSystem()
  return self:GetSubModuleSystem("AssistantNPC")
end

function SM_Common_Affinity:GetInteractionSystem()
  return self:GetSubModuleSystem("Interaction")
end

function SM_Common_Affinity:GetMemoirSystem()
  return self:GetSubModuleSystem("Memoir")
end

function SM_Common_Affinity:GetAffinityTrackDataSystem()
  return self:GetSubModuleSystem("AffinityTrackData")
end

function SM_Common_Affinity:CanSendGiftToCharacter(CharacterID, ItemID)
  return self.AffinitySystem:CanSendGiftToCharacter(CharacterID, ItemID)
end

function SM_Common_Affinity:GetAffinityRedPointInfo(UniqueID)
  return self.AffinitySystem:GetAffinityRedPointInfo(UniqueID)
end

function SM_Common_Affinity:GetMaxSendGiftTimes()
  return self.AffinitySystem:GetMaxSendGiftTimes()
end

function SM_Common_Affinity:GetCharacterMaxSendGiftTimes()
  return self.AffinitySystem:GetCharacterMaxSendGiftTimes()
end

function SM_Common_Affinity:GetCurSendGiftTimes()
  return self.AffinitySystem:GetCurSendGiftTimes()
end

function SM_Common_Affinity:GetTaskGiftQuota(CharacterID)
  return self.AffinitySystem:GetTaskGiftQuota(CharacterID)
end

function SM_Common_Affinity:GetMaxAffinityLevel()
  return self.AffinitySystem:GetMaxAffinityLevel()
end

function SM_Common_Affinity:GetAllAffinityDataMap()
  return self.AffinitySystem:GetAllAffinityDataMap()
end

function SM_Common_Affinity:GetAffinityData(UniqueID)
  return self.AffinitySystem:GetAffinityData(UniqueID)
end

function SM_Common_Affinity:GetAffinityDataByCharacterID(CharacterID)
  return self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
end

function SM_Common_Affinity:GetRevealIDByCharacterID(CharacterID)
  return self.AffinitySystem:GetRevealIDByCharacterID(CharacterID)
end

function SM_Common_Affinity:GetAffinityCharacterName(CharacterID)
  return self.AffinitySystem:GetAffinityCharacterName(CharacterID)
end

function SM_Common_Affinity:GetNextUnlockFunctionDescID(CharacterID)
  return self.AffinitySystem:GetNextUnlockFunctionDescID(CharacterID)
end

function SM_Common_Affinity:IsAffinitySupported(CharacterID)
  return self.AffinitySystem:IsAffinitySupported(CharacterID)
end

function SM_Common_Affinity:IsCharacterAffinityUnlocked(CharacterID)
  return self.AffinitySystem:IsCharacterAffinityUnlocked(CharacterID)
end

function SM_Common_Affinity:GetAffinityLockedDisplayType()
  return self.AffinitySystem:GetAffinityLockedDisplayType()
end

function SM_Common_Affinity:IsCharacterAffinityRevealable(CharacterID)
  return self.AffinitySystem:IsCharacterAffinityRevealable(CharacterID)
end

function SM_Common_Affinity:IsCharacterAffinityRevealed(CharacterID)
  return self.AffinitySystem:IsCharacterAffinityRevealed(CharacterID)
end

function SM_Common_Affinity:IsCharacterAffinityRevealRedDotRead(CharacterID, TextMaskID)
  return self.AffinityRedDotSystem ~= nil and self.AffinityRedDotSystem:IsCharacterAffinityRevealRedDotRead(CharacterID, TextMaskID) or false
end

function SM_Common_Affinity:MarkCharacterAffinityRevealRedDotRead(CharacterID, TextMaskID)
  return self.AffinityRedDotSystem ~= nil and self.AffinityRedDotSystem:MarkCharacterAffinityRevealRedDotRead(CharacterID, TextMaskID) or false
end

function SM_Common_Affinity:CheckAffinityMainUISystemParam(Params)
  if nil == Params then
    return true, "success"
  end
  if type(Params) ~= "table" then
    return false, "Params must be a table"
  end
  local ActiveParams = Params.ActiveParams
  if nil == ActiveParams then
    return true, "success"
  end
  if type(ActiveParams) ~= "table" then
    return false, "ActiveParams must be a table"
  end
  local CharacterUID = ActiveParams.CharacterUID or 0
  if 0 ~= CharacterUID then
    local AffinityData = self:GetAffinityData(CharacterUID)
    if not AffinityData then
      return false, "affinity data not found"
    end
    local bIsSupported = self:IsAffinitySupported(AffinityData.CharacterID)
    return bIsSupported, bIsSupported and "success" or "character affinity not supported"
  end
  local SystemJump = ActiveParams.SystemJump
  if nil == SystemJump then
    return true, "success"
  end
  if type(SystemJump) ~= "table" then
    return false, "SystemJump must be a table"
  end
  local IntArgs = SystemJump.IntArgs
  if nil == IntArgs then
    return true, "success"
  end
  if type(IntArgs) ~= "table" then
    return false, "IntArgs must be a table"
  end
  local CharacterID = tonumber(IntArgs[1])
  if nil == CharacterID then
    return false, "IntArgs[1] is invalid"
  end
  local bIsSupported = self:IsAffinitySupported(CharacterID)
  return bIsSupported, bIsSupported and "success" or "character affinity not supported"
end

function SM_Common_Affinity:IsLeadCharacter(CharacterID)
  return self.AffinitySystem:IsLeadCharacter(CharacterID)
end

function SM_Common_Affinity:GetSortedCharacterAffinityDataList()
  return self.AffinitySystem:GetSortedCharacterAffinityDataList()
end

function SM_Common_Affinity:IsValidPosition(PositionID)
  return self.AssistantNPCSystem:IsValidPosition(PositionID)
end

function SM_Common_Affinity:GetCharacterInteractID(CharacterID)
  return self.AssistantNPCSystem:GetCharacterInteractID(CharacterID)
end

function SM_Common_Affinity:GetCharacterFollowAssistantID(CharacterID)
  return self.AssistantNPCSystem:GetCharacterFollowAssistantID(CharacterID)
end

function SM_Common_Affinity:GetCharacterIDByFollowAssistantID(FollowAssistantID)
  return self.AssistantNPCSystem:GetCharacterIDByFollowAssistantID(FollowAssistantID)
end

function SM_Common_Affinity:GetAssistantNPCDataMap()
  return self.AssistantNPCSystem:GetAssistantNPCDataMap()
end

function SM_Common_Affinity:ReqStartPerformSendGiftResult(UniqueID, bHasPreferGift, bHasReturnGift)
  self.AssistantNPCSystem:ReqStartPerformSendGiftResult(UniqueID, bHasPreferGift, bHasReturnGift)
end

function SM_Common_Affinity:ReqStopPerformSendGiftResult(UniqueID)
  self.AssistantNPCSystem:ReqStopPerformSendGiftResult(UniqueID)
end

function SM_Common_Affinity:ReqCreateTempAssistantNPC(UniqueID)
  self.AssistantNPCSystem:ReqCreateTempAssistantNPC(UniqueID)
end

function SM_Common_Affinity:ReqRemoveTempAssistantNPC()
  self.AssistantNPCSystem:ReqRemoveTempAssistantNPC()
end

function SM_Common_Affinity:IsTempPosition(PositionID)
  return self.AssistantNPCSystem:IsTempPosition(PositionID)
end

function SM_Common_Affinity:IsTempAssistantNPC(InteractID)
  return self.AssistantNPCSystem:IsTempAssistantNPC(InteractID)
end

function SM_Common_Affinity:GetUIAffinityProgressData(UniqueID)
  return self.AffinitySystem:GetUIAffinityProgressData(UniqueID)
end

function SM_Common_Affinity:SetSendGiftCharacterUID(CharacterUID)
  self.AssistantNPCSystem:SetSendGiftCharacterUID(CharacterUID)
end

function SM_Common_Affinity:OnExitSendGiftUI()
  self.AssistantNPCSystem:OnExitSendGiftUI()
end

function SM_Common_Affinity:TryTransmitToAssistantNPC(CharacterID)
  self.AssistantNPCSystem:TryTransmitToAssistantNPC(CharacterID)
end

function SM_Common_Affinity:TryTransmitToPosition(PositionID)
  self.AssistantNPCSystem:TryTransmitToPosition(PositionID)
end

function SM_Common_Affinity:ReqTriggerAffinityEvent(UniqueID, EventType, EventCount, EventParam)
  self.AffinitySystem:ReqTriggerAffinityEvent(UniqueID, EventType, EventCount, EventParam)
end

function SM_Common_Affinity:GetCharacterAffinityStageInfo(CharacterID, Level)
  return self.AffinitySystem:GetCharacterAffinityStageInfo(CharacterID, Level)
end

function SM_Common_Affinity:CanAssistantNPCGreet(InteractID)
  return self.AffinitySystem:CanAssistantNPCGreet(InteractID)
end

function SM_Common_Affinity:MarkAssistantNPCGreeted(InteractID)
  self.AffinitySystem:MarkAssistantNPCGreeted(InteractID)
end

function SM_Common_Affinity:GetAssistantNPCGreetCooldown()
  return self.AffinitySystem:GetAssistantNPCGreetCooldown()
end

function SM_Common_Affinity:GetAnimationListByCharacterID(CharacterID)
  return self.InteractionSystem:GetAnimationListByCharacterID(CharacterID)
end

function SM_Common_Affinity:GetUnlockedAnimationListByInteractID(InteractID)
  return self.InteractionSystem:GetUnlockedAnimationListByInteractID(InteractID)
end

function SM_Common_Affinity:GetAnimationListByInteractID(InteractID)
  return self.InteractionSystem:GetAnimationListByInteractID(InteractID)
end

function SM_Common_Affinity:GetAppointmentListByCharacterID(CharacterID)
  return self.InteractionSystem:GetAppointmentListByCharacterID(CharacterID)
end

function SM_Common_Affinity:GetAppointmentData(CharacterID, AppointmentID)
  return self.InteractionSystem:GetAppointmentData(CharacterID, AppointmentID)
end

function SM_Common_Affinity:ReqPlayAnimation(CharacterUID, AnimationID)
  self.InteractionSystem:ReqPlayAnimation(CharacterUID, AnimationID)
end

function SM_Common_Affinity:ReqStopAnimation(CharacterUID)
  self.InteractionSystem:ReqStopAnimation(CharacterUID)
end

function SM_Common_Affinity:ReqEnterRomanticDate(CharacterUID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
  self.InteractionSystem:ReqEnterRomanticDate(CharacterUID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
end

function SM_Common_Affinity:ReqEnterRomanticDateByInteractID(InteractID, NpcInstanceID, InitActionID)
  self.InteractionSystem:ReqEnterRomanticDateByInteractID(InteractID, NpcInstanceID, InitActionID)
end

function SM_Common_Affinity:CanEnterRelyOn(InteractID)
  return self.InteractionSystem:CanEnterRelyOn(InteractID)
end

function SM_Common_Affinity:IsRelyOnUnlocked(InteractID)
  return self.InteractionSystem:IsRelyOnUnlocked(InteractID)
end

function SM_Common_Affinity:ReqEnterRelyOn(InteractID)
  return self.InteractionSystem:ReqEnterRelyOn(InteractID)
end

function SM_Common_Affinity:ReqExitRomanticDate()
  self.InteractionSystem:ReqExitRomanticDate()
end

function SM_Common_Affinity:UnlockFollowAssistantInteraction()
  self.InteractionSystem:UnlockFollowAssistantInteraction()
end

function SM_Common_Affinity:StopInteractScenario()
  self.AssistantNPCSystem:StopInteractScenario()
end

function SM_Common_Affinity:ShowRomanticDateConflictToast(CharacterID)
  if not CharacterID or CharacterID <= 0 then
    return false
  end
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule or not RomanticDateModule:IsInRomanticDateState() then
    return false
  end
  local CurrentDateCharacterID = RomanticDateModule:GetCharacterID()
  local config = self.SubModuleConfig
  local ToastID = CurrentDateCharacterID == CharacterID and config.RomanticDateWithSameCharacter or config.RomanticDateWithOtherCharacter
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:ShowToastWidgetByID(ToastID)
    end
  end
  return true
end

function SM_Common_Affinity:CheckAndShowNpcOccupied(CharacterID)
  if not CharacterID or CharacterID <= 0 then
    return false
  end
  local FollowAssistantID = self.AssistantNPCSystem:GetCharacterFollowAssistantID(CharacterID)
  if FollowAssistantID <= 0 then
    return false
  end
  local InstanceConflict = self:GetOtherSubModule("InstanceConflict")
  if not InstanceConflict then
    _SP.Logger.LogWarn("[Affinity] SM_Common_Affinity:CheckAndShowNpcOccupied InstanceConflict module is nil, skip occupied check")
    return false
  end
  local result = InstanceConflict:QueryOccupancyWithPriority(FollowAssistantID, "FollowAssistant")
  _SP.Logger.LogFormat("[Affinity] SM_Common_Affinity:CheckAndShowNpcOccupied result: CharacterID:%d FollowAssistantID:%d occupied:%s selfOccupied:%s canPreempt:%s occupierSystemName:%s occupierPriority:%d ", CharacterID, FollowAssistantID, tostring(result.occupied), tostring(result.selfOccupied), tostring(result.canPreempt), tostring(result.occupierSystemName), result.occupierPriority)
  if not result.occupied then
    return false
  end
  if result.selfOccupied then
    return false
  end
  if result.canPreempt then
    return false
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    local CharacterName
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      CharacterName = PlayerDetailDataModule:GetCharacterName(CharacterID)
    end
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:ShowToastWidgetByID(self.SubModuleConfig.NpcOccupiedToastID, nil, CharacterName)
    end
  end
  return true
end

function SM_Common_Affinity:GetAppointmentInProgressTaskID(CharacterID)
  self.AreaList = self:GetAppointmentListByCharacterID(CharacterID)
  for i, v in ipairs(self.AreaList) do
    if nil ~= v and v.ID then
      local bInProgress = self:IsAppointmentInProgress(CharacterID, v.ID)
      if bInProgress then
        local task_id = self.InteractionSystem:GetAppointmentInProgressTaskID(v.ID)
        if task_id and task_id > 0 then
          return task_id
        end
      end
    end
  end
  return 0
end

function SM_Common_Affinity:EnterAppointment(CharacterUID, AppointmentID)
  return self.InteractionSystem:EnterAppointment(CharacterUID, AppointmentID)
end

function SM_Common_Affinity:IsAppointmentCompleted(CharacterUID, AppointmentID)
  return self.InteractionSystem:IsAppointmentCompleted(CharacterUID, AppointmentID)
end

function SM_Common_Affinity:IsAppointmentInProgress(CharacterUID, AppointmentID)
  return self.InteractionSystem:IsAppointmentInProgress(CharacterUID, AppointmentID)
end

function SM_Common_Affinity:IsInAppointment(CharacterUID)
  return self.InteractionSystem:IsInAppointment(CharacterUID)
end

function SM_Common_Affinity:IsAppointmentRead(CharacterID, AppointmentID)
  return self.InteractionSystem:IsAppointmentRead(CharacterID, AppointmentID)
end

function SM_Common_Affinity:MarkAppointmentRead(CharacterID, AppointmentID)
  return self.InteractionSystem:MarkAppointmentRead(CharacterID, AppointmentID)
end

function SM_Common_Affinity:ClearAllAppointmentRead()
  return self.InteractionSystem:ClearAllAppointmentRead()
end

function SM_Common_Affinity:OpenAffinityAnimationListUI(FollowAssistantID, NpcInstanceID)
  self.AffinitySystem:OpenAffinityAnimationListUI(FollowAssistantID, NpcInstanceID)
end

function SM_Common_Affinity:OpenAffinityAnimationListUIByInteractID(InteractID, NpcInstanceID)
  self.AffinitySystem:OpenAffinityAnimationListUIByInteractID(InteractID, NpcInstanceID)
end

function SM_Common_Affinity:GetMemoirListByCharacterID(CharacterID)
  return self.MemoirSystem:GetMemoirListByCharacterID(CharacterID)
end

function SM_Common_Affinity:GetMemoirEventsByCharacterUID(CharacterUID)
  return self.MemoirSystem:GetMemoirEventsByCharacterUID(CharacterUID)
end

function SM_Common_Affinity:GetMemoirEvent(CharacterUID, RecordID)
  return self.MemoirSystem:GetMemoirEvent(CharacterUID, RecordID)
end

function SM_Common_Affinity:HasUnreadMemoirEvent(CharacterUID)
  return self.MemoirSystem:HasUnreadMemoirEvent(CharacterUID)
end

function SM_Common_Affinity:GetMemoirEventRedDotDynamicId(CharacterUID, RecordID)
  local RedDotSystem = self:GetAffinityRedDotSystem()
  return RedDotSystem and RedDotSystem:GetMemoirEventRedDotDynamicId(CharacterUID, RecordID) or nil
end

function SM_Common_Affinity:ReqMemoirEventList()
  return self.MemoirSystem:ReqMemoirEventList()
end

function SM_Common_Affinity:ReqReadMemoirEvent(CharacterUID, RecordIDs)
  return self.MemoirSystem:ReqReadMemoirEvent(CharacterUID, RecordIDs)
end

function SM_Common_Affinity:ReqMemoirFavorite(CharacterUID, RecordID, bFavorite)
  return self.MemoirSystem:ReqMemoirFavorite(CharacterUID, RecordID, bFavorite)
end

function SM_Common_Affinity:RegisterOnMemoirEventsChanged(LuaObject, Callback, ...)
  return self.MemoirSystem:RegisterOnMemoirEventsChanged(LuaObject, Callback, ...)
end

function SM_Common_Affinity:UnRegisterOnMemoirEventsChanged(BindID)
  return self.MemoirSystem:UnRegisterOnMemoirEventsChanged(BindID)
end

function SM_Common_Affinity:SetTrackSource(Source)
  self.AffinityTrackDataSystem:SetTrackSource(Source)
end

function SM_Common_Affinity:UpdateTrackActionID()
  return self.AffinityTrackDataSystem:UpdateActionID()
end

function SM_Common_Affinity:TrackDataReport_Affinity_Main(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Main(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_Set(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Set(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_Memoir(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Memoir(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_Mail(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Mail(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_Engagement(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Engagement(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_AssistantShow(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_AssistantShow(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_Mutual(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Mutual(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_Idle(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Idle(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_IdleChange(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_IdleChange(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_Together(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_Together(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_TogetherClick(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_TogetherClick(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_TogetherMotion(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_TogetherMotion(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_TogetherRemove(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_TogetherRemove(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_TogetherExit(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_TogetherExit(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_EngagementLocation(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_EngagementLocation(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_EngagementStart(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_EngagementStart(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_EngagementEnd(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_EngagementEnd(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_SendGiftExposure(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_SendGiftExposure(Params)
end

function SM_Common_Affinity:TrackDataReport_Affinity_GiftReturn(Params)
  self.AffinityTrackDataSystem:TrackDataReport_Affinity_GiftReturn(Params)
end

function SM_Common_Affinity:GetUnlockAppointmentLevelMap(CharacterUID)
  return self.InteractionSystem:_GetUnlockAppointmentLevelMap(CharacterUID)
end

function SM_Common_Affinity:IsAffinityUnlocked()
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.AffinityMainUI)
end

return SM_Common_Affinity
