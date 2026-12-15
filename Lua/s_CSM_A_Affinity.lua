local SPUtil = require("Util.SPUtil")
local UIItemBPManager = require("Global.GlobalSystem.UIManager.UIItemBPManager")
local s_CSM_A_Affinity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_Affinity:OnConstruct()
  self.AffinityDataMap = {}
  self.AssistantNPCUIDMap = {}
  self.MaxSendGiftTimes = 10
  self.CurSendGiftTimes = 0
  self.RemainingSendGiftTimes = 0
  self.DailyInviteRemainingCount = 0
  self.TaskGiftQuotaMap = {}
  self.PendingInviteGiftUID = nil
  self.PendingInviteGiftSessionID = nil
  self.PendingInviteGiftHasPrefer = nil
  self.CharacterMaxSendGiftTimes = 5
  self.ExtraExpRate = 1
  self.MaxAffinityLevel = 15
  self.LeadCharacterIDs = {}
  self.bSentPreferGift = false
  self.AssistantNPCGreetCooldown = 86400
  self.NetHandlerAllAffinity = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_INFO.cmd, self, self.OnRecvAllAffinityInfo)
  self.NetHandlerAllAffinityNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_AFFINITY_INFO_UPDATE_NTF.cmd, self, self.OnRecvAllAffinityInfoNtf)
  self.NetHandlerAffinityNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_AFFINITY_UPDATE_NTF.cmd, self, self.OnRecvAffinityInfoNtf)
  self.NetHandlerSendGift = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_GIFT.cmd, self, self.OnRecvSendGift)
  self.NetHandlerClaimReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_REWARD.cmd, self, self.OnRecvClaimAffinityReward)
  self.NetHandlerAssignAssistant = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_ASSISTANT.cmd, self, self.OnRecvAssignAssistant)
  self.NetHandlerAffinityEvent = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_EVENT.cmd, self, self.OnRecvTriggerAffinityEvent)
  self.NetHandlerCoupleAction = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_COUPLE_ACTION.cmd, self, self.OnRecvCoupleAction)
  self.NetHandlerAcceptDateTask = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_ACCEPT_DATE_TASK.cmd, self, self.OnRecvAcceptDateTask)
  self.NetHandlerReadStage = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_READ_STAGE.cmd, self, self.OnRecvReadStage)
  self.NetHandlerReadIntel = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_READ_INTEL.cmd, self, self.OnRecvReadIntel)
  self.NetHandlerReadVoice = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_READ_VOICE.cmd, self, self.OnRecvReadVoice)
  self.NetHandlerReadMemoirPhoto = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_READ_MEMOIR_PHOTO.cmd, self, self.OnRecvReadMemoirPhoto)
  self.NetHandlerSetCoverPhoto = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_SET_COVER_PHOTO.cmd, self, self.OnRecvSetCoverPhoto)
  self.OnAllAffinityChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAffinityChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvSendGiftResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvInviteGiftResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvClaimRewardResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvAllAssistants = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvAssignAssistantResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPostRecvAssignAssistantResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvCoupleActionResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlayerDetailDataModule = nil
  self._HUDCollectBuffer = {}
end

function s_CSM_A_Affinity:OnInitialize()
  self:InitAffinityConfigs()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:OnInitialize PlayerDetailDataModule is nil")
  end
  self.BagDataSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:OnInitialize BagDataSystem is nil")
  end
end

function s_CSM_A_Affinity:OnUnInitialize()
  if self.NetHandlerAllAffinity then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAllAffinity)
    self.NetHandlerAllAffinity = nil
  end
  if self.NetHandlerAllAffinityNtf then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAllAffinityNtf)
    self.NetHandlerAllAffinityNtf = nil
  end
  if self.NetHandlerAffinityNtf then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAffinityNtf)
    self.NetHandlerAffinityNtf = nil
  end
  if self.NetHandlerSendGift then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerSendGift)
    self.NetHandlerSendGift = nil
  end
  if self.NetHandlerClaimReward then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerClaimReward)
    self.NetHandlerClaimReward = nil
  end
  if self.NetHandlerAssignAssistant then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAssignAssistant)
    self.NetHandlerAssignAssistant = nil
  end
  if self.NetHandlerAffinityEvent then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAffinityEvent)
    self.NetHandlerAffinityEvent = nil
  end
  if self.NetHandlerCoupleAction then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerCoupleAction)
    self.NetHandlerCoupleAction = nil
  end
  if self.NetHandlerAcceptDateTask then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAcceptDateTask)
    self.NetHandlerAcceptDateTask = nil
  end
  if self.NetHandlerReadStage then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerReadStage)
    self.NetHandlerReadStage = nil
  end
  if self.NetHandlerReadIntel then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerReadIntel)
    self.NetHandlerReadIntel = nil
  end
  if self.NetHandlerReadVoice then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerReadVoice)
    self.NetHandlerReadVoice = nil
  end
  if self.NetHandlerReadMemoirPhoto then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerReadMemoirPhoto)
    self.NetHandlerReadMemoirPhoto = nil
  end
  if self.NetHandlerSetCoverPhoto then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerSetCoverPhoto)
    self.NetHandlerSetCoverPhoto = nil
  end
  if self.OnAllAffinityChanged then
    self.OnAllAffinityChanged:RemoveAll()
  end
  if self.OnAffinityChanged then
    self.OnAffinityChanged:RemoveAll()
  end
  if self.OnRecvSendGiftResult then
    self.OnRecvSendGiftResult:RemoveAll()
  end
  if self.OnRecvInviteGiftResult then
    self.OnRecvInviteGiftResult:RemoveAll()
  end
  if self.OnRecvClaimRewardResult then
    self.OnRecvClaimRewardResult:RemoveAll()
  end
  if self.OnRecvAllAssistants then
    self.OnRecvAllAssistants:RemoveAll()
  end
  if self.OnRecvAssignAssistantResult then
    self.OnRecvAssignAssistantResult:RemoveAll()
  end
  if self.OnPostRecvAssignAssistantResult then
    self.OnPostRecvAssignAssistantResult:RemoveAll()
  end
  if self.OnRecvCoupleActionResult then
    self.OnRecvCoupleActionResult:RemoveAll()
  end
end

function s_CSM_A_Affinity:RegisterOnAllAffinityChanged(LuaObject, Callback, ...)
  return self.OnAllAffinityChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnAllAffinityChanged(BindID)
  self.OnAllAffinityChanged:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnAffinityChanged(LuaObject, Callback, ...)
  return self.OnAffinityChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnAffinityChanged(BindID)
  self.OnAffinityChanged:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnRecvSendGiftResult(LuaObject, Callback, ...)
  return self.OnRecvSendGiftResult:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnRecvSendGiftResult(BindID)
  self.OnRecvSendGiftResult:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnRecvInviteGiftResult(LuaObject, Callback, ...)
  return self.OnRecvInviteGiftResult:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnRecvInviteGiftResult(BindID)
  self.OnRecvInviteGiftResult:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnRecvClaimRewardResult(LuaObject, Callback, ...)
  return self.OnRecvClaimRewardResult:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnRecvClaimRewardResult(BindID)
  self.OnRecvClaimRewardResult:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnRecvAllAssistants(LuaObject, Callback, ...)
  return self.OnRecvAllAssistants:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnRecvAllAssistants(BindID)
  self.OnRecvAllAssistants:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnRecvAssignAssistantResult(LuaObject, Callback, ...)
  return self.OnRecvAssignAssistantResult:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnRecvAssignAssistantResult(BindID)
  self.OnRecvAssignAssistantResult:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnPostRecvAssignAssistantResult(LuaObject, Callback, ...)
  return self.OnPostRecvAssignAssistantResult:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnPostRecvAssignAssistantResult(BindID)
  self.OnPostRecvAssignAssistantResult:UnRegister(BindID)
end

function s_CSM_A_Affinity:RegisterOnRecvCoupleActionResult(LuaObject, Callback, ...)
  return self.OnRecvCoupleActionResult:Register(LuaObject, Callback, ...)
end

function s_CSM_A_Affinity:UnRegisterOnRecvCoupleActionResult(BindID)
  self.OnRecvCoupleActionResult:UnRegister(BindID)
end

function s_CSM_A_Affinity:ShowErrorCodeToast(ErrorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(ErrorCode)
  end
end

function s_CSM_A_Affinity:ReqAllAffinityInfo()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  local MsgBody = {}
  local bLocalMode = false
  local MsgResp
  _SP.Logger.Log("s_CSM_A_Affinity:ReqAllAffinityInfo")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_INFO, MsgBody, false, bLocalMode, MsgResp)
  return true
end

function s_CSM_A_Affinity:OnRecvAllAffinityInfo(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("s_CSM_A_Affinity:OnRecvAllAffinityInfo result = %q", _SP.NetWork:GetErrorMessage(Msg.result))
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  _SP.Logger.LogFormat("s_CSM_A_Affinity:OnRecvAllAffinityInfo msg.result:%d, total_remaining_day_gift_cnt:%d", Msg.result, Msg.total_remaining_day_gift_cnt)
  self:HandleAllAffinityChanged(Msg, _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_NULL)
end

function s_CSM_A_Affinity:OnRecvAllAffinityInfoNtf(Msg)
  _SP.Logger.LogFormat("s_CSM_A_Affinity:OnRecvAllAffinityInfoNtf total_remaining_day_gift_cnt:%d", Msg.total_remaining_day_gift_cnt)
  self:HandleAllAffinityChanged(Msg, _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_CHARACTER)
end

function s_CSM_A_Affinity:OnRecvAffinityInfoNtf(Msg)
  _SP.Logger.LogFormat("s_CSM_A_Affinity:OnRecvAffinityInfoNtf update_type:%d", Msg.update_type)
  self:ClearHUDTips()
  self:UpdateAllAffinityDataByMsg(Msg.affinity_list, Msg.update_type)
  self.OnAllAffinityChanged:Broadcast()
  if Msg.update_type == _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_TEAM then
    local TeamExpAddition = Msg.team_delta_exp or 0
    local bHasUnlockedCharacter = false
    for _, MsgAffinityInfo in pairs(Msg.affinity_list or {}) do
      local AffinityData = self:GetAffinityDataRef(MsgAffinityInfo.char_uid)
      if AffinityData and self:IsCharacterAffinityUnlocked(AffinityData.CharacterID) then
        bHasUnlockedCharacter = true
        break
      end
    end
    if TeamExpAddition > 0 and bHasUnlockedCharacter then
      local NotifyUIData = {
        CharacterID = 0,
        OldLevel = 0,
        OldExp = 0,
        NewLevel = 0,
        NewExp = 0,
        UpdateType = Msg.update_type,
        bLevelChanged = false,
        bTeamTipsStyle = true,
        TeamExpAddition = TeamExpAddition,
        bMaxLevel = false
      }
      self:AddHUDContent(4, "NormalItem", NotifyUIData, 2)
    end
  end
  self:PushHUDTips()
end

function s_CSM_A_Affinity:ReqSendGift(UniqueID, GiftItemList, bInvite, InviteSessionID)
  if bInvite and self.PendingInviteGiftUID then
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not GiftItemList then
    _SP.Logger.LogWarn(" s_CSM_A_Affinity:ReqSendGift GiftItemList is nil ")
    return
  end
  UniqueID = UniqueID or 0
  local AffinityData = self:GetAffinityDataRef(UniqueID)
  if not AffinityData then
    _SP.Logger.LogError(" s_CSM_A_Affinity:ReqSendGift cant find character affinity data, UniqueID:%d", UniqueID)
    return
  end
  if not self:IsCharacterAffinityUnlocked(AffinityData.CharacterID) then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqSendGift blocked by affinity reveal condition, UniqueID:%d, CharacterID:%d", UniqueID, AffinityData.CharacterID)
    return
  end
  if 0 == AffinityData.Exp and AffinityData.BreakTaskID > 0 and not self:IsBreakTaskFinished(AffinityData.BreakTaskID) then
    _SP.Logger.LogError("s_CSM_A_Affinity:ReqSendGift Exp is 0 and BreakTaskID is not finished, UniqueID:%d, CharacterID:%d, BreakTaskID:%d", UniqueID, AffinityData.CharacterID, AffinityData.BreakTaskID)
    return
  end
  if not self.BagDataSystem then
    _SP.Logger.LogError("s_CSM_A_Affinity:ReqSendGift BagDataSystem is nil")
    return
  end
  for _, GiftItem in pairs(GiftItemList) do
    local AffinityCommonItem = GiftItem
    if not self:CanSendGiftToCharacter(AffinityData.CharacterID, AffinityCommonItem.ItemID) then
      _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqSendGift gift is limited for character, UniqueID:%d, CharacterID:%d, ItemID:%d", UniqueID, AffinityData.CharacterID, AffinityCommonItem.ItemID)
      return
    end
  end
  self.bSentPreferGift = false
  local PreferGiftsData = self:GetCharacterPreferGiftsData(AffinityData.CharacterID)
  local MsgBody = {}
  MsgBody.char_uid = UniqueID or 0
  MsgBody.items = {}
  if bInvite then
    MsgBody.is_invite = true
  end
  local ActualSendTimes = 0
  local StrGiftItems = "ActualGiftItemList:"
  for _, v in pairs(GiftItemList) do
    local AffinityCommonItem = v
    local BagItemData = self.BagDataSystem:GetItemDataByID(AffinityCommonItem.ItemID)
    if not BagItemData then
      _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqSendGift cant find gift item in BagData, ItemID:%d ", AffinityCommonItem.ItemID)
    else
      local ItemIdCount = {}
      ItemIdCount.item_id = AffinityCommonItem.ItemID or 0
      if AffinityCommonItem.ItemCount > BagItemData.item_num then
        _SP.Logger.LogFormat("s_CSM_A_Affinity:ReqSendGift gift item count > item_num in bag, ItemID:%d, ItemCount:%d, item_num:%d", AffinityCommonItem.ItemID, AffinityCommonItem.ItemCount, BagItemData.item_num)
        ItemIdCount.count = BagItemData.item_num
      else
        ItemIdCount.count = AffinityCommonItem.ItemCount or 0
      end
      MsgBody.items[#MsgBody.items + 1] = ItemIdCount
      if PreferGiftsData and PreferGiftsData[AffinityCommonItem.ItemID] then
        self.bSentPreferGift = true
      end
      ActualSendTimes = ActualSendTimes + ItemIdCount.count
      StrGiftItems = StrGiftItems .. tostring(ItemIdCount.item_id) .. "-" .. tostring(ItemIdCount.count) .. ";"
    end
  end
  local RemainingGiftTimes = math.max(0, math.min(self.RemainingSendGiftTimes, AffinityData.RemainingGiftTimes + (AffinityData.RemainingExtraGiftTimes or 0)))
  local TaskGiftQuota = self:GetTaskGiftQuota(AffinityData.CharacterID)
  local CharacterActualRemainingTimes = bInvite and RemainingGiftTimes or RemainingGiftTimes + TaskGiftQuota
  local bWithinGiftQuota = ActualSendTimes <= CharacterActualRemainingTimes and (not bInvite or ActualSendTimes > 0)
  _SP.Logger.LogFormat("s_CSM_A_Affinity:ReqSendGiftQuotaCheck UniqueID:%d, CharacterID:%d, bInvite:%s, DailyRemaining:%d, CharacterRemaining:%d, CharacterExtraRemaining:%d, NormalRemaining:%d, TaskGiftQuota:%d, EffectiveRemaining:%d, ActualSendTimes:%d, bWithinGiftQuota:%s", UniqueID, AffinityData.CharacterID, tostring(bInvite), self.RemainingSendGiftTimes, AffinityData.RemainingGiftTimes, AffinityData.RemainingExtraGiftTimes or 0, RemainingGiftTimes, TaskGiftQuota, CharacterActualRemainingTimes, ActualSendTimes, tostring(bWithinGiftQuota))
  if bInvite and ActualSendTimes <= 0 or ActualSendTimes > CharacterActualRemainingTimes then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqSendGift ActualSendTimes > CharacterActualRemainingTimes, UniqueID:%d, ActualSendTimes:%d, CharacterActualRemainingTimes:%d", UniqueID, ActualSendTimes, CharacterActualRemainingTimes)
    return
  end
  local bLocalMode = false
  local MsgResp
  _SP.Logger.LogFormat("s_CSM_A_Affinity:ReqSendGift UniqueID:%d, CharacterID:%d, ActualSendTimes:%d, StrGiftItems:%s", UniqueID, AffinityData.CharacterID, ActualSendTimes, StrGiftItems)
  if bInvite then
    self.PendingInviteGiftUID = UniqueID
    self.PendingInviteGiftSessionID = InviteSessionID
    self.PendingInviteGiftHasPrefer = self.bSentPreferGift
    _SP.Logger.LogFormat("[AffinityInvite] s_CSM_A_Affinity:ReqSendGift sent uid:%s characterID:%s session:%s actualSendTimes:%s hasPreferGift:%s items:%s", tostring(UniqueID), tostring(AffinityData.CharacterID), tostring(InviteSessionID), tostring(ActualSendTimes), tostring(self.PendingInviteGiftHasPrefer), StrGiftItems)
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_GIFT, MsgBody, true, bLocalMode, MsgResp)
  return true
end

function s_CSM_A_Affinity:OnRecvSendGift(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("s_CSM_A_Affinity:OnRecvSendGift result = %q", _SP.NetWork:GetErrorMessage(Msg.result))
    self:ShowErrorCodeToast(Msg.result)
    if self.PendingInviteGiftUID then
      local InviteGiftUID = self.PendingInviteGiftUID
      local InviteSessionID = self.PendingInviteGiftSessionID
      local bHasPreferGift = self.PendingInviteGiftHasPrefer
      _SP.Logger.LogError("[AffinityInvite] s_CSM_A_Affinity:OnRecvSendGift failed uid:%s session:%s result:%s", tostring(InviteGiftUID), tostring(InviteSessionID), tostring(Msg.result))
      self.PendingInviteGiftUID = nil
      self.PendingInviteGiftSessionID = nil
      self.PendingInviteGiftHasPrefer = nil
      self.OnRecvInviteGiftResult:Broadcast(false, InviteGiftUID, Msg, InviteSessionID, bHasPreferGift)
    end
    return
  end
  self.RemainingSendGiftTimes = math.max(0, Msg.total_remaining_day_gift_cnt)
  self.CurSendGiftTimes = math.max(0, self.MaxSendGiftTimes - Msg.total_remaining_day_gift_cnt)
  local AffinityData = self:GetAffinityDataRef(Msg.affinity_info.char_uid)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:OnRecvSendGift GetAffinityDataRef failed UniqueID:%d", Msg.affinity_info.char_uid)
    return
  end
  local TaskGiftQuota = math.max(0, Msg.task_gift_cnt or 0)
  self.TaskGiftQuotaMap[AffinityData.CharacterID] = TaskGiftQuota
  local UpdateType = _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_GIFT
  local ItemsLength = _SP.SPUtil.CountTableNum(Msg.items)
  _SP.Logger.LogFormat("s_CSM_A_Affinity:OnRecvSendGift msg.result:%d, UniqueID:%d, CharacterID:%d, total_remaining_day_gift_cnt:%d, task_gift_cnt:%d, TaskGiftQuota:%d, ItemsLength:%d, update_type:%d", Msg.result, Msg.affinity_info.char_uid, AffinityData.CharacterID, Msg.total_remaining_day_gift_cnt, Msg.task_gift_cnt or 0, TaskGiftQuota, ItemsLength, UpdateType)
  self:ClearHUDTips()
  self:UpdateAffinityDataByMsg(AffinityData, Msg.affinity_info, UpdateType)
  self:PushHUDTips()
  self.OnAffinityChanged:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, UpdateType)
  local AffinityCommonItemList = {}
  for _, ItemIdCount in ipairs(Msg.items) do
    local CommonItem = {}
    CommonItem.ItemID = ItemIdCount.item_id or 0
    CommonItem.ItemCount = ItemIdCount.count or 0
    AffinityCommonItemList[#AffinityCommonItemList + 1] = CommonItem
  end
  local bInviteResponse = self.PendingInviteGiftUID == AffinityData.UniqueID
  if bInviteResponse then
    _SP.Logger.LogFormat("[AffinityInvite] s_CSM_A_Affinity:OnRecvSendGift succeeded uid:%s characterID:%s session:%s itemKinds:%d", tostring(AffinityData.UniqueID), tostring(AffinityData.CharacterID), tostring(self.PendingInviteGiftSessionID), ItemsLength)
  end
  if not bInviteResponse then
    self.OnRecvSendGiftResult:Broadcast(AffinityData.UniqueID, self.bSentPreferGift, AffinityCommonItemList)
  end
  if bInviteResponse then
    local InviteGiftUID = self.PendingInviteGiftUID
    local InviteSessionID = self.PendingInviteGiftSessionID
    local bHasPreferGift = self.PendingInviteGiftHasPrefer
    self.PendingInviteGiftUID = nil
    self.PendingInviteGiftSessionID = nil
    self.PendingInviteGiftHasPrefer = nil
    self.OnRecvInviteGiftResult:Broadcast(true, InviteGiftUID, Msg, InviteSessionID, bHasPreferGift)
  end
end

function s_CSM_A_Affinity:ReqClaimAffinityReward(UniqueID)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local AffinityData = self:GetAffinityDataRef(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqClaimAffinityReward GetAffinityDataRef failed UniqueID:%d", UniqueID)
    return
  end
  local MsgBody = {}
  MsgBody.char_uid = UniqueID or 0
  local bLocalMode = false
  local MsgResp
  _SP.Logger.Log("s_CSM_A_Affinity:ReqClaimAffinityReward UniqueID:%d, CharacterID:%d", UniqueID, AffinityData.CharacterID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_REWARD, MsgBody, true, bLocalMode, MsgResp)
end

function s_CSM_A_Affinity:OnRecvClaimAffinityReward(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("s_CSM_A_Affinity:OnRecvClaimAffinityReward result = %q", _SP.NetWork:GetErrorMessage(Msg.result))
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local AffinityData = self:GetAffinityDataRef(Msg.affinity_info.char_uid)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:OnRecvClaimAffinityReward GetAffinityDataRef failed UniqueID:%d", Msg.affinity_info.char_uid)
    return
  end
  local UpdateType = _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_NULL
  self:ClearHUDTips()
  self:UpdateAffinityDataByMsg(AffinityData, Msg.affinity_info, UpdateType)
  self:PushHUDTips()
  self.OnAffinityChanged:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, UpdateType)
  local AffinityCommonItemList = {}
  for _, ItemIdCount in ipairs(Msg.items) do
    local CommonItem = {}
    CommonItem.ItemID = ItemIdCount.item_id or 0
    CommonItem.ItemCount = ItemIdCount.count or 0
    AffinityCommonItemList[#AffinityCommonItemList + 1] = CommonItem
  end
  self.OnRecvClaimRewardResult:Broadcast(AffinityData.UniqueID, AffinityCommonItemList)
end

function s_CSM_A_Affinity:ReqAssignAssistant(UniqueID, PositionID)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local AffinityData = self:GetAffinityDataRef(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqAssignAssistant GetAffinityDataRef failed UniqueID:%d", UniqueID)
    return
  end
  if PositionID > 0 and not self.ParentSubModule:IsValidPosition(PositionID) then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqAssignAssistant position is not valid UniqueID:%d, PositionID:%d", UniqueID, PositionID)
    return
  end
  if PositionID > 0 and self.ParentSubModule:CheckAndShowNpcOccupied(AffinityData.CharacterID) then
    return
  end
  local MsgBody = {}
  MsgBody.char_uid = UniqueID or 0
  MsgBody.assistant_pos = PositionID or 0
  local bLocalMode = false
  local MsgResp
  _SP.Logger.Log("s_CSM_A_Affinity:ReqAssignAssistant UniqueID:%d, CharacterID:%d, PositionID:%d", UniqueID, AffinityData.CharacterID, PositionID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_ASSISTANT, MsgBody, true, bLocalMode, MsgResp)
end

function s_CSM_A_Affinity:OnRecvAssignAssistant(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("s_CSM_A_Affinity:OnRecvAssignAssistant result = %q", _SP.NetWork:GetErrorMessage(Msg.result))
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local MsgAffinitylist = _SP.DeepCopyTable(Msg.affinity_list, {})
  table.sort(MsgAffinitylist, self.SortMsgAffinityInfoByPosition)
  local OldPositions = {}
  for _, AssistantInfo in ipairs(MsgAffinitylist) do
    for PositionID, UniqueID in pairs(self.AssistantNPCUIDMap) do
      if UniqueID == AssistantInfo.char_uid then
        OldPositions[AssistantInfo.char_uid] = PositionID
        break
      end
    end
  end
  for _, AssistantInfo in ipairs(MsgAffinitylist) do
    local AffinityData = self:GetAffinityDataRef(AssistantInfo.char_uid)
    if not AffinityData then
      _SP.Logger.LogWarn("s_CSM_A_Affinity:OnRecvAssignAssistant GetAffinityDataRef failed UniqueID:%d", AssistantInfo.char_uid)
    else
      local UpdateType = _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_ASSISTANT
      self:UpdateAffinityDataByMsg(AffinityData, AssistantInfo, UpdateType)
      self.OnAffinityChanged:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, UpdateType)
      local LastPositionID = OldPositions[AssistantInfo.char_uid] or 0
      local NewPositionID = AssistantInfo.assistant_pos
      if LastPositionID > 0 and LastPositionID ~= NewPositionID then
        self.AssistantNPCUIDMap[LastPositionID] = nil
        self.OnRecvAssignAssistantResult:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, 0)
      end
      if NewPositionID > 0 and NewPositionID ~= LastPositionID then
        self.AssistantNPCUIDMap[NewPositionID] = AssistantInfo.char_uid
        self.OnRecvAssignAssistantResult:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, AffinityData.AssistantPos)
      end
    end
  end
  self.OnPostRecvAssignAssistantResult:Broadcast(self.AssistantNPCUIDMap)
end

function s_CSM_A_Affinity:ReqTriggerAffinityEvent(UniqueID, EventType, EventCount, EventParam)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local AffinityData = self:GetAffinityDataRef(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqTriggerAffinityEvent GetAffinityDataRef failed UniqueID:%d", UniqueID)
    return
  end
  if not self:IsCharacterAffinityUnlocked(AffinityData.CharacterID) then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:ReqTriggerAffinityEvent blocked by affinity reveal condition, UniqueID:%d, CharacterID:%d", UniqueID, AffinityData.CharacterID)
    return
  end
  local MsgBody = {
    char_uid = UniqueID or 0,
    event_type = EventType or 0,
    count = EventCount or 0,
    param = EventParam or 0
  }
  local bLocalMode = false
  local MsgResp
  _SP.Logger.LogFormat("s_CSM_A_Affinity:ReqTriggerAffinityEvent UniqueID:%d, CharacterID:%d, EventType:%d, EventCount:%d, EventParam:%d", UniqueID, AffinityData.CharacterID, EventType, EventCount, EventParam)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_EVENT, MsgBody, true, bLocalMode, MsgResp)
end

function s_CSM_A_Affinity:OnRecvTriggerAffinityEvent(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("s_CSM_A_Affinity:OnRecvTriggerAffinityEvent result = %q", _SP.NetWork:GetErrorMessage(Msg.result))
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  _SP.Logger.LogFormat("s_CSM_A_Affinity:OnRecvTriggerAffinityEvent result:%d", Msg.result)
end

function s_CSM_A_Affinity:ReqCoupleAction(CharacterUID, AnimationID)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not CharacterUID or CharacterUID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqCoupleAction invalid CharacterUID:%s", tostring(CharacterUID))
    return
  end
  if not AnimationID or AnimationID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqCoupleAction invalid AnimationID:%s", tostring(AnimationID))
    return
  end
  local MsgBody = {char_uid = CharacterUID, couple_action_id = AnimationID}
  local bLocalMode = false
  local MsgResp
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:ReqCoupleAction CharacterUID:%d, AnimationID:%d", CharacterUID, AnimationID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_COUPLE_ACTION, MsgBody, true, bLocalMode, MsgResp)
end

function s_CSM_A_Affinity:OnRecvCoupleAction(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OnRecvCoupleAction result = %q", _SP.NetWork:GetErrorMessage(Msg.result))
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local CharacterUID = Msg.char_uid or 0
  local AnimationID = Msg.couple_action_id or 0
  local MemoirPhotoID = Msg.memoir_photo_id or 0
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OnRecvCoupleAction CharacterUID:%d, AnimationID:%d, MemoirPhotoID:%d", CharacterUID, AnimationID, MemoirPhotoID)
  if MemoirPhotoID > 0 then
    local AffinityData = self.AffinityDataMap and self.AffinityDataMap[CharacterUID]
    if AffinityData then
      AffinityData.UnlockedMemoirPhotos = AffinityData.UnlockedMemoirPhotos or {}
      local bAlreadyUnlocked = false
      for _, ExistID in ipairs(AffinityData.UnlockedMemoirPhotos) do
        if ExistID == MemoirPhotoID then
          bAlreadyUnlocked = true
          break
        end
      end
      if not bAlreadyUnlocked then
        AffinityData.UnlockedMemoirPhotos[#AffinityData.UnlockedMemoirPhotos + 1] = MemoirPhotoID
      end
    else
      _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvCoupleAction cant find AffinityData for CharacterUID:%d, skip local UnlockedMemoirPhotos append", CharacterUID)
    end
  end
  self.OnRecvCoupleActionResult:Broadcast(CharacterUID, AnimationID, MemoirPhotoID)
end

function s_CSM_A_Affinity:ReqAcceptDateTask(AppointmentID)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not AppointmentID or AppointmentID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqAcceptDateTask invalid AppointmentID:%s", tostring(AppointmentID))
    return
  end
  local MsgBody = {id = AppointmentID}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:ReqAcceptDateTask AppointmentID:%d", AppointmentID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_ACCEPT_DATE_TASK, MsgBody, true, false, nil)
end

function s_CSM_A_Affinity:GetFirstDateTaskIDByAppointmentID(AppointmentID)
  if not AppointmentID or AppointmentID <= 0 then
    return 0
  end
  local RewardRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AffinityInteractionReward, AppointmentID)
  if not RewardRow then
    return 0
  end
  local RawTaskIDs = RewardRow.DateTaskID
  local RawList = RawTaskIDs
  if type(RawList) ~= "table" then
    RawList = {RawTaskIDs}
  end
  for _, RawValue in ipairs(RawList) do
    local TaskID = tonumber(RawValue) or 0
    if TaskID > 0 then
      return TaskID
    end
  end
  return 0
end

function s_CSM_A_Affinity:OnRecvAcceptDateTask(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OnRecvAcceptDateTask result:%d", Msg.result)
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local AppointmentID = Msg.id or 0
  local FirstDateTaskID = self:GetFirstDateTaskIDByAppointmentID(AppointmentID)
  if FirstDateTaskID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvAcceptDateTask no valid DateTaskID AppointmentID:%d date_task_id:%d", AppointmentID, Msg.date_task_id or 0)
    return
  end
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OnRecvAcceptDateTask id:%d first_date_task_id:%d date_task_id:%d", AppointmentID, FirstDateTaskID, Msg.date_task_id or 0)
  local TaskNav = self:GetOtherSubModule("TaskNavModule")
  if TaskNav then
    TaskNav:SetCurTrackTask(FirstDateTaskID)
  else
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvAcceptDateTask TaskNavModule is nil")
  end
end

function s_CSM_A_Affinity:ReqReadStage(UniqueID, ReadStage)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not UniqueID or UniqueID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqReadStage invalid UniqueID:%s", tostring(UniqueID))
    return
  end
  local MsgBody = {
    char_uid = UniqueID,
    read_stage = ReadStage or 0
  }
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:ReqReadStage UniqueID:%d ReadStage:%d", UniqueID, ReadStage or 0)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_READ_STAGE, MsgBody, false, false, nil)
end

function s_CSM_A_Affinity:ReqReadIntel(UniqueID, IntelIDs)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not UniqueID or UniqueID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqReadIntel invalid UniqueID:%s", tostring(UniqueID))
    return
  end
  if not IntelIDs or 0 == #IntelIDs then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqReadIntel empty IntelIDs UniqueID:%d", UniqueID)
    return
  end
  local MsgBody = {char_uid = UniqueID, intel_ids = IntelIDs}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:ReqReadIntel UniqueID:%d count:%d", UniqueID, #IntelIDs)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_READ_INTEL, MsgBody, false, false, nil)
end

function s_CSM_A_Affinity:ReqReadVoice(UniqueID, VoiceIDs)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not UniqueID or UniqueID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqReadVoice invalid UniqueID:%s", tostring(UniqueID))
    return
  end
  if not VoiceIDs or 0 == #VoiceIDs then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqReadVoice empty VoiceIDs UniqueID:%d", UniqueID)
    return
  end
  local MsgBody = {char_uid = UniqueID, voice_ids = VoiceIDs}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:ReqReadVoice UniqueID:%d count:%d", UniqueID, #VoiceIDs)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_READ_VOICE, MsgBody, false, false, nil)
end

function s_CSM_A_Affinity:ReqReadMemoirPhoto(UniqueID, MemoirPhotoIDs)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not UniqueID or UniqueID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqReadMemoirPhoto invalid UniqueID:%s", tostring(UniqueID))
    return
  end
  if not MemoirPhotoIDs or 0 == #MemoirPhotoIDs then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqReadMemoirPhoto empty MemoirPhotoIDs UniqueID:%d", UniqueID)
    return
  end
  local MsgBody = {char_uid = UniqueID, memoir_photo_ids = MemoirPhotoIDs}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:ReqReadMemoirPhoto UniqueID:%d count:%d", UniqueID, #MemoirPhotoIDs)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_READ_MEMOIR_PHOTO, MsgBody, false, false, nil)
end

function s_CSM_A_Affinity:ReqSetCoverPhoto(CharacterUID, MemoirPhotoID)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  CharacterUID = tonumber(CharacterUID) or 0
  MemoirPhotoID = tonumber(MemoirPhotoID)
  if CharacterUID <= 0 or nil == MemoirPhotoID or MemoirPhotoID < 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqSetCoverPhoto invalid params CharacterUID:%s MemoirPhotoID:%s", tostring(CharacterUID), tostring(MemoirPhotoID))
    return false
  end
  local AffinityData = self:GetAffinityDataRef(CharacterUID)
  if not AffinityData then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqSetCoverPhoto cant find AffinityData CharacterUID:%d", CharacterUID)
    return false
  end
  if MemoirPhotoID > 0 and not _SP.SPUtil.TableContains(AffinityData.UnlockedMemoirPhotos or {}, MemoirPhotoID) then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:ReqSetCoverPhoto photo is not unlocked CharacterUID:%d MemoirPhotoID:%d", CharacterUID, MemoirPhotoID)
    return false
  end
  local MsgBody = {char_uid = CharacterUID, memoir_photo_id = MemoirPhotoID}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:ReqSetCoverPhoto CharacterUID:%d MemoirPhotoID:%d", CharacterUID, MemoirPhotoID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_SET_COVER_PHOTO, MsgBody, false, false, nil)
  return true
end

function s_CSM_A_Affinity:OnRecvReadStage(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OnRecvReadStage result:%d", Msg.result)
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local AffinityData = self:GetAffinityDataRef(Msg.char_uid)
  if not AffinityData or not AffinityData.RedPointInfo then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvReadStage cant find AffinityData char_uid:%s", tostring(Msg.char_uid))
    return
  end
  AffinityData.RedPointInfo.ReadStage = Msg.read_stage or 0
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OnRecvReadStage char_uid:%d read_stage:%d", Msg.char_uid, Msg.read_stage or 0)
  self:_NotifyRedDotRefresh(Msg.char_uid)
end

function s_CSM_A_Affinity:OnRecvReadIntel(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OnRecvReadIntel result:%d", Msg.result)
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local AffinityData = self:GetAffinityDataRef(Msg.char_uid)
  if not AffinityData or not AffinityData.RedPointInfo then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvReadIntel cant find AffinityData char_uid:%s", tostring(Msg.char_uid))
    return
  end
  AffinityData.RedPointInfo.ReadIntelIDs = Msg.read_intel_ids or {}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OnRecvReadIntel char_uid:%d count:%d", Msg.char_uid, #AffinityData.RedPointInfo.ReadIntelIDs)
  self:_NotifyRedDotRefresh(Msg.char_uid)
end

function s_CSM_A_Affinity:OnRecvReadVoice(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OnRecvReadVoice result:%d", Msg.result)
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local AffinityData = self:GetAffinityDataRef(Msg.char_uid)
  if not AffinityData or not AffinityData.RedPointInfo then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvReadVoice cant find AffinityData char_uid:%s", tostring(Msg.char_uid))
    return
  end
  AffinityData.RedPointInfo.ReadVoiceIDs = Msg.read_voice_ids or {}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OnRecvReadVoice char_uid:%d count:%d", Msg.char_uid, #AffinityData.RedPointInfo.ReadVoiceIDs)
  self:_NotifyRedDotRefresh(Msg.char_uid)
end

function s_CSM_A_Affinity:OnRecvReadMemoirPhoto(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OnRecvReadMemoirPhoto result:%d", Msg.result)
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local AffinityData = self:GetAffinityDataRef(Msg.char_uid)
  if not AffinityData or not AffinityData.RedPointInfo then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvReadMemoirPhoto cant find AffinityData char_uid:%s", tostring(Msg.char_uid))
    return
  end
  AffinityData.RedPointInfo.ReadMemoirPhotos = Msg.read_memoir_photos or {}
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OnRecvReadMemoirPhoto char_uid:%d count:%d", Msg.char_uid, #AffinityData.RedPointInfo.ReadMemoirPhotos)
  self:_NotifyRedDotRefresh(Msg.char_uid)
end

function s_CSM_A_Affinity:UpdateReadMemoirEvents(CharacterUID, ReadIDs)
  local AffinityData = self:GetAffinityDataRef(CharacterUID)
  if not (AffinityData and AffinityData.RedPointInfo) or type(ReadIDs) ~= "table" then
    _SP.Logger.LogWarn("[AffinityData][Memoir] UpdateReadMemoirEvents invalid data char_uid:%s", tostring(CharacterUID))
    return false
  end
  AffinityData.RedPointInfo.ReadMemoirEvents = ReadIDs
  self.OnAffinityChanged:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_NULL)
  return true
end

function s_CSM_A_Affinity:OnRecvSetCoverPhoto(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OnRecvSetCoverPhoto result:%d", Msg.result)
    self:ShowErrorCodeToast(Msg.result)
    return
  end
  local AffinityData = self:GetAffinityDataRef(Msg.char_uid)
  if not AffinityData then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OnRecvSetCoverPhoto cant find AffinityData char_uid:%s", tostring(Msg.char_uid))
    return
  end
  AffinityData.CoverPhotoID = Msg.memoir_photo_id or 0
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OnRecvSetCoverPhoto char_uid:%d memoir_photo_id:%d", Msg.char_uid, AffinityData.CoverPhotoID)
  self.OnAffinityChanged:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_NULL)
end

function s_CSM_A_Affinity:_NotifyRedDotRefresh(CharUID)
  if not CharUID or CharUID <= 0 then
    return
  end
  local RedDotSys = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("AffinityRedDot")
  if RedDotSys then
    RedDotSys:RefreshCharacterRedDot(CharUID)
  end
end

function s_CSM_A_Affinity:InitAffinityConfigs()
  self:InitAffinityCommonConfig()
  self:InitCharacterAffinityStageInfoCache()
end

function s_CSM_A_Affinity:InitAffinityCommonConfig()
  local P_AffinityCommon = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityCommon)
  if not P_AffinityCommon then
    _SP.Logger.LogCfgError("P_AffinityCommon", nil, nil, "s_CSM_A_Affinity:InitAffinityConfig P_AffinityCommon is nil")
  else
    for _, ConfigRow in pairs(P_AffinityCommon) do
      if ConfigRow.Key == _SP.DataManager.DataEnumTypeConfig.AffinityCommConfType.MaxGiftLimitPerCharacter then
        self.CharacterMaxSendGiftTimes = math.max(0, tonumber(ConfigRow.Value) or 0)
      elseif ConfigRow.Key == _SP.DataManager.DataEnumTypeConfig.AffinityCommConfType.MaxGiftLimitAllCharacter then
        self.MaxSendGiftTimes = math.max(0, tonumber(ConfigRow.Value) or 0)
      elseif ConfigRow.Key == _SP.DataManager.DataEnumTypeConfig.AffinityCommConfType.EfficiencyExtraGainRate then
        self.ExtraExpRate = math.max(1, tonumber(ConfigRow.Value) or 0) / 100
      elseif ConfigRow.Key == _SP.DataManager.DataEnumTypeConfig.AffinityCommConfType.EfficiencyExtraGiftCount then
        self.CfgExtraSendGiftTimes = math.max(0, tonumber(ConfigRow.Value) or 0)
      elseif ConfigRow.Key == _SP.DataManager.DataEnumTypeConfig.AffinityCommConfType.MaxLevelLimit then
        self.MaxAffinityLevel = math.max(1, tonumber(ConfigRow.Value) or 0)
      end
    end
  end
  local P_CharacterConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig)
  if not P_CharacterConstConfig then
    _SP.Logger.LogCfgError("P_CharacterConstConfig", nil, nil, "s_CSM_A_Affinity:InitAffinityConfig P_CharacterConstConfig is nil")
  else
    local FemaleLeadID = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig, "FemaleMainCharacterID") or 1001
    local MaleLeadID = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig, "MaleMainCharacterID") or 1002
    self.LeadCharacterIDs[FemaleLeadID] = true
    self.LeadCharacterIDs[MaleLeadID] = true
  end
  local AssistantNPCGreetCooldownStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AffinityConstConfig, "AssistantNPCGreetCooldown")
  if AssistantNPCGreetCooldownStr then
    local CooldownSeconds = tonumber(AssistantNPCGreetCooldownStr)
    if CooldownSeconds and CooldownSeconds >= 0 then
      self.AssistantNPCGreetCooldown = CooldownSeconds
    else
      _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:InitAffinityCommonConfig invalid AssistantNPCGreetCooldown value:%s, keep default %d", tostring(AssistantNPCGreetCooldownStr), self.AssistantNPCGreetCooldown)
    end
  end
end

function s_CSM_A_Affinity:InitCharacterAffinityStageInfoCache()
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "s_CSM_A_Affinity:InitCharacterAffinityStageInfoCache P_AffinityLevel is nil")
  end
  self.CharacterAffinityStageInfo = {}
  for _, ConfigRow in pairs(P_AffinityLevel) do
    local CharacterID = ConfigRow.CharacterID
    local Stage = ConfigRow.Stage or 0
    local Level = ConfigRow.Level or 0
    local BreakTaskID = ConfigRow.BreakTaskId or 0
    local CharacterAffinityStageInfo = self.CharacterAffinityStageInfo[CharacterID]
    if not CharacterAffinityStageInfo then
      local StageInfo = {
        MinLevel = Level,
        MaxLevel = Level,
        Stage = Stage,
        BreakTaskID = BreakTaskID
      }
      CharacterAffinityStageInfo = {
        CharacterID = CharacterID,
        StageInfos = {
          [Stage] = StageInfo
        }
      }
      self.CharacterAffinityStageInfo[CharacterID] = CharacterAffinityStageInfo
    else
      local StageInfo = CharacterAffinityStageInfo.StageInfos[Stage]
      if not StageInfo then
        StageInfo = {
          MinLevel = Level,
          MaxLevel = Level,
          Stage = Stage,
          BreakTaskID = BreakTaskID
        }
        CharacterAffinityStageInfo.StageInfos[Stage] = StageInfo
      else
        if Level < StageInfo.MinLevel then
          StageInfo.MinLevel = Level
        end
        if Level > StageInfo.MaxLevel then
          StageInfo.MaxLevel = Level
        end
        if BreakTaskID > 0 then
          StageInfo.BreakTaskID = BreakTaskID
        end
      end
    end
  end
end

function s_CSM_A_Affinity:GetCharacterAffinityStageRange(CharacterID)
  local CharacterStageInfo = self.CharacterAffinityStageInfo and self.CharacterAffinityStageInfo[CharacterID]
  if not CharacterStageInfo then
    return nil, nil
  end
  local MinStage, MaxStage
  for Stage in pairs(CharacterStageInfo.StageInfos) do
    if Stage > 0 then
      MinStage = MinStage and math.min(MinStage, Stage) or Stage
      MaxStage = MaxStage and math.max(MaxStage, Stage) or Stage
    end
  end
  return MinStage, MaxStage
end

function s_CSM_A_Affinity:GetCharacterAffinityStageInfo(CharacterID, Level)
  local CharacterAffinityStageInfo = self.CharacterAffinityStageInfo[CharacterID]
  if not CharacterAffinityStageInfo then
    return nil
  end
  for _, StageInfo in pairs(CharacterAffinityStageInfo.StageInfos) do
    if Level >= StageInfo.MinLevel and Level <= StageInfo.MaxLevel then
      return StageInfo
    end
  end
  return nil
end

function s_CSM_A_Affinity:GetCharacterPreferGiftsData(CharacterID)
  local PreferGiftsID2Exp = {}
  local P_AffinityGift = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityGift)
  if not P_AffinityGift then
    _SP.Logger.LogCfgError("P_AffinityGift", nil, nil, "s_CSM_A_Affinity:GetCharacterPreferGiftsIDAndExp P_AffinityGift is nil")
  else
    for _, ConfigRow in pairs(P_AffinityGift) do
      if ConfigRow.PreferCharacters then
        for _, PreferCharacterID in pairs(ConfigRow.PreferCharacters) do
          if PreferCharacterID == CharacterID then
            PreferGiftsID2Exp[ConfigRow.ID] = ConfigRow.BasicValue + (ConfigRow.ExtraValue or 0)
            break
          end
        end
      end
    end
  end
  return PreferGiftsID2Exp
end

function s_CSM_A_Affinity:GetCharacterGiftPreferAndAffinityExp(CharacterID, ItemID)
  CharacterID = CharacterID or 0
  ItemID = ItemID or 0
  local P_AffinityGift = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityGift)
  if not P_AffinityGift then
    _SP.Logger.LogCfgError("P_AffinityGift", nil, nil, "s_CSM_A_Affinity:GetCharacterGiftExpValue P_AffinityGift is nil")
    return false, 0
  end
  local ConfigRow = P_AffinityGift[ItemID]
  if not ConfigRow then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:GetCharacterGiftExpValue cant find item in P_AffinityGift ItemID:%d", ItemID)
    return false, 0
  end
  if ConfigRow.PreferCharacters and _SP.SPUtil.TableContains(ConfigRow.PreferCharacters, CharacterID) then
    return true, ConfigRow.BasicValue + ConfigRow.ExtraValue
  end
  return false, ConfigRow.BasicValue
end

function s_CSM_A_Affinity:CanSendGiftToCharacter(CharacterID, ItemID)
  CharacterID = tonumber(CharacterID) or 0
  ItemID = tonumber(ItemID) or 0
  if CharacterID <= 0 or ItemID <= 0 then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:CanSendGiftToCharacter invalid params CharacterID:%s ItemID:%s", tostring(CharacterID), tostring(ItemID))
    return false
  end
  local P_AffinityGift = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityGift)
  if not P_AffinityGift then
    _SP.Logger.LogCfgError("P_AffinityGift", nil, nil, "s_CSM_A_Affinity:CanSendGiftToCharacter P_AffinityGift is nil")
    return true
  end
  local ConfigRow = P_AffinityGift[ItemID]
  if not ConfigRow then
    _SP.Logger.LogCfgError("P_AffinityGift", ItemID, nil, "s_CSM_A_Affinity:CanSendGiftToCharacter cant find item config ItemID:%d", ItemID)
    return true
  end
  local LimitCharacters = ConfigRow.LimitCharacters
  if not LimitCharacters or 0 == #LimitCharacters then
    return true
  end
  return _SP.SPUtil.TableContains(LimitCharacters, CharacterID)
end

function s_CSM_A_Affinity:CreateAffinityData(UniqueID)
  UniqueID = UniqueID or 0
  if UniqueID <= 0 then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:CreateAffinityData UniqueID:%d is invalid", UniqueID)
    return nil
  end
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:CreateAffinityData PlayerDetailDataModule is nil UniqueID:%d", UniqueID)
    return nil
  end
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  local CharacterBaseData = self.PlayerDetailDataModule:GetCharacterData(UniqueID, CharacterDataSource)
  if not CharacterBaseData then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:CreateAffinityData CharacterBaseData is nil UniqueID:%d", UniqueID)
    return nil
  end
  local CharacterAffinityBaseInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterBaseData.character_id)
  if not CharacterAffinityBaseInfo then
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", CharacterBaseData.character_id, nil, "s_CSM_A_Affinity:CreateAffinityData CharacterAffinityBaseInfo is nil CharacterID:%d UniqueID:%d", CharacterBaseData.character_id, UniqueID)
    return nil
  end
  local AffinityData = {}
  AffinityData.UniqueID = CharacterBaseData.inst_id or UniqueID
  AffinityData.CharacterID = CharacterBaseData.character_id
  local RevealID = math.max(0, math.floor(tonumber(CharacterAffinityBaseInfo.RevealID) or 0))
  AffinityData.RevealID = RevealID
  local CharacterClientData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, AffinityData.CharacterID)
  local CharacterNameTransID = tonumber(CharacterClientData and CharacterClientData.Name) or 0
  local CharacterNameRevealed = 0
  if CharacterClientData then
    if RevealID > 0 then
      local TextMaskModule = self:GetOtherSubModule("TextMask")
      if TextMaskModule then
        CharacterNameRevealed = tonumber(TextMaskModule:GetTextMaskRevealedTransID(RevealID)) or 0
      else
        _SP.Logger.LogWarn("s_CSM_A_Affinity:CreateAffinityData TextMaskModule is nil CharacterID:%d RevealID:%d", AffinityData.CharacterID, RevealID)
      end
    else
      CharacterNameRevealed = CharacterNameTransID
    end
  else
    _SP.Logger.LogCfgError("C_CharacterClientTable", AffinityData.CharacterID, nil, "s_CSM_A_Affinity:CreateAffinityData CharacterClientData is nil CharacterID:%d UniqueID:%d", AffinityData.CharacterID, UniqueID)
  end
  if CharacterNameRevealed <= 0 or 0 ~= CharacterNameRevealed % 1 then
    CharacterNameRevealed = 0
  end
  AffinityData.CharacterNameRevealed = CharacterNameRevealed
  AffinityData.RareType = CharacterBaseData.Rare_Type
  AffinityData.bAffinityUnlocked = self:IsCharacterAffinityUnlocked(AffinityData.CharacterID)
  AffinityData.Level = 0
  AffinityData.Exp = 0
  AffinityData.Stage = 0
  AffinityData.StageMaxLevel = 0
  AffinityData.BreakTaskID = 0
  AffinityData.ClaimedRewardLevel = 0
  AffinityData.RemainingGiftTimes = 0
  AffinityData.ConfigGiftTimes = self.CharacterMaxSendGiftTimes
  AffinityData.RemainingExtraGiftTimes = 0
  AffinityData.AssistantPos = 0
  AffinityData.bMaxLevel = false
  AffinityData.TotalCompanionDays = 0
  AffinityData.TotalGiftCount = 0
  AffinityData.CoverPhotoID = 0
  AffinityData.Preference = CharacterAffinityBaseInfo.Preference or 0
  AffinityData.Hate = CharacterAffinityBaseInfo.Hate or 0
  AffinityData.UnlockedMemoirPhotos = {}
  AffinityData.CompletedDateTaskIDs = {}
  AffinityData.RedPointInfo = {
    ReadStage = 0,
    ReadIntelIDs = {},
    ReadVoiceIDs = {},
    CompletedCoupleActionIDs = {},
    ReadMemoirPhotos = {},
    ReadMemoirEvents = {}
  }
  return AffinityData
end

function s_CSM_A_Affinity:HandleAllAffinityChanged(Msg, UpdateType)
  self.RemainingSendGiftTimes = math.max(0, Msg.total_remaining_day_gift_cnt)
  self.DailyInviteRemainingCount = math.max(0, Msg.daily_invite_remaining_cnt or 0)
  self.CurSendGiftTimes = math.max(0, self.MaxSendGiftTimes - Msg.total_remaining_day_gift_cnt)
  self:UpdateTaskGiftQuotaMapByMsg(Msg.task_gift_quota_list)
  self:ClearHUDTips()
  self:UpdateAllAffinityDataByMsg(Msg.affinity_list, UpdateType)
  self:PushHUDTips()
  self:UpdateAllAssistantNPCDataByMsg(Msg.affinity_list, true)
  self.OnAllAffinityChanged:Broadcast()
  self.OnRecvAllAssistants:Broadcast(self.AssistantNPCUIDMap)
  self.OnPostRecvAssignAssistantResult:Broadcast(self.AssistantNPCUIDMap)
end

function s_CSM_A_Affinity:UpdateTaskGiftQuotaMapByMsg(TaskGiftQuotaList)
  local NewTaskGiftQuotaMap = {}
  if TaskGiftQuotaList then
    for _, QuotaEntry in ipairs(TaskGiftQuotaList) do
      local CharacterID = QuotaEntry.char_id or 0
      if CharacterID > 0 then
        local TaskGiftQuota = math.max(0, QuotaEntry.cnt or 0)
        NewTaskGiftQuotaMap[CharacterID] = TaskGiftQuota
      end
    end
  end
  self.TaskGiftQuotaMap = NewTaskGiftQuotaMap
  local QuotaLogEntries = {}
  for CharacterID, TaskGiftQuota in pairs(NewTaskGiftQuotaMap) do
    QuotaLogEntries[#QuotaLogEntries + 1] = string.format("%d:%d", CharacterID, TaskGiftQuota)
  end
  table.sort(QuotaLogEntries)
  _SP.Logger.LogFormat("s_CSM_A_Affinity:UpdateTaskGiftQuotaMapByMsg source_entry_count:%d, map_count:%d, quota_map:%s", TaskGiftQuotaList and #TaskGiftQuotaList or -1, #QuotaLogEntries, #QuotaLogEntries > 0 and table.concat(QuotaLogEntries, ",") or "<empty>")
end

function s_CSM_A_Affinity:UpdateAllAffinityDataByMsg(AffinityList, UpdateType)
  if not AffinityList then
    return
  end
  for _, MsgAffinityInfo in ipairs(AffinityList) do
    local AffinityData = self:GetAffinityDataRef(MsgAffinityInfo.char_uid)
    if not AffinityData then
      AffinityData = self:CreateAffinityData(MsgAffinityInfo.char_uid)
      if not AffinityData then
        _SP.Logger.LogWarn("s_CSM_A_Affinity:UpdateAllAffinityDataByMsg CreateAffinityData failed UniqueID:%s", tostring(MsgAffinityInfo.char_uid))
      else
        self.AffinityDataMap[AffinityData.UniqueID] = AffinityData
      end
    end
    if AffinityData then
      self:UpdateAffinityDataByMsg(AffinityData, MsgAffinityInfo, UpdateType)
    end
  end
end

function s_CSM_A_Affinity:UpdateAffinityDataByMsg(AffinityData, MsgAffinityInfo, UpdateType)
  if not MsgAffinityInfo then
    return
  end
  if not AffinityData then
    return
  end
  if MsgAffinityInfo.char_uid ~= AffinityData.UniqueID then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:UpdateAffinityDataByMsg MsgAffinityInfo.char_uid:%d NOT match AffinityData.UniqueID:%d", MsgAffinityInfo.char_uid, AffinityData.UniqueID)
    return
  end
  self:HandleAffinityChangedUINotify(AffinityData, MsgAffinityInfo, UpdateType)
  AffinityData.Level = MsgAffinityInfo.level or 0
  AffinityData.Exp = MsgAffinityInfo.exp or 0
  AffinityData.AssistantPos = MsgAffinityInfo.assistant_pos or 0
  AffinityData.RemainingGiftTimes = MsgAffinityInfo.remaining_day_gift_cnt or 0
  AffinityData.RemainingExtraGiftTimes = MsgAffinityInfo.remaining_extra_day_gift_cnt or 0
  local InviteLocationCountMap = {}
  local InviteLocationScenarioIDsMap = {}
  for _, InviteLocation in ipairs(MsgAffinityInfo.invite_location_list or {}) do
    local LocationID = InviteLocation.location_id or 0
    if LocationID > 0 then
      InviteLocationCountMap[LocationID] = InviteLocation.invite_cnt or 0
      local ScenarioIDs = {}
      for _, ScenarioID in ipairs(InviteLocation.scenario_ids or {}) do
        ScenarioIDs[#ScenarioIDs + 1] = ScenarioID
      end
      InviteLocationScenarioIDsMap[LocationID] = ScenarioIDs
    end
  end
  AffinityData.InviteLocationCountMap = InviteLocationCountMap
  AffinityData.InviteLocationScenarioIDsMap = InviteLocationScenarioIDsMap
  AffinityData.ClaimedRewardLevel = MsgAffinityInfo.claimed_reward_level or 0
  AffinityData.bMaxLevel = AffinityData.Level >= self.MaxAffinityLevel
  local StageInfo = self:GetCharacterAffinityStageInfo(AffinityData.CharacterID, AffinityData.Level)
  if StageInfo then
    AffinityData.Stage = StageInfo.Stage
    AffinityData.StageMaxLevel = StageInfo.MaxLevel
    AffinityData.BreakTaskID = StageInfo.BreakTaskID
  else
    _SP.Logger.LogWarn("s_CSM_A_Affinity:UpdateAffinityDataByMsg cant find StageInfo CharacterID:%d Level:%d", AffinityData.CharacterID, AffinityData.Level)
  end
  AffinityData.TotalCompanionDays = MsgAffinityInfo.total_companion_days or 0
  AffinityData.TotalGiftCount = MsgAffinityInfo.total_gift_count or 0
  AffinityData.CoverPhotoID = MsgAffinityInfo.cover_photo_id or 0
  AffinityData.UnlockedMemoirPhotos = MsgAffinityInfo.unlocked_memoir_photos or {}
  AffinityData.CompletedDateTaskIDs = MsgAffinityInfo.completed_date_task_ids or {}
  self:_ParseRedPointInfo(AffinityData, MsgAffinityInfo.red_point_info)
  AffinityData.bAffinityUnlocked = self:IsCharacterAffinityUnlocked(AffinityData.CharacterID)
  self:LogAffinityData(AffinityData)
end

function s_CSM_A_Affinity:_ParseRedPointInfo(AffinityData, MsgRedPoint)
  MsgRedPoint = MsgRedPoint or {}
  AffinityData.RedPointInfo = {
    ReadStage = MsgRedPoint.read_stage or 0,
    ReadIntelIDs = MsgRedPoint.read_intel_ids or {},
    ReadVoiceIDs = MsgRedPoint.read_voice_ids or {},
    CompletedCoupleActionIDs = MsgRedPoint.completed_couple_action_ids or {},
    ReadMemoirPhotos = MsgRedPoint.read_memoir_photos or {},
    ReadMemoirEvents = MsgRedPoint.read_memoir_events or {}
  }
end

function s_CSM_A_Affinity:UpdateAllAssistantNPCDataByMsg(MsgAffinityList, bResetMap)
  if not MsgAffinityList then
    return
  end
  bResetMap = bResetMap or false
  if bResetMap then
    self.AssistantNPCUIDMap = {}
  end
  for _, AffinityData in pairs(self.AffinityDataMap) do
    if AffinityData.AssistantPos and AffinityData.AssistantPos > 0 then
      self.AssistantNPCUIDMap[AffinityData.AssistantPos] = AffinityData.UniqueID
    end
  end
end

function s_CSM_A_Affinity:UpdateAffinityDataStageInfoByCache(AffinityData)
  if not AffinityData then
    return
  end
  local StageInfo = self:GetCharacterAffinityStageInfo(AffinityData.CharacterID, AffinityData.Level)
  if not StageInfo then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:UpdateAffinityDataByConfig StageInfo is nil CharacterID:%s Level:%s", tostring(AffinityData.CharacterID), tostring(AffinityData.Level))
    return
  end
  AffinityData.Stage = StageInfo.Stage
  AffinityData.StageMaxLevel = StageInfo.MaxLevel
  AffinityData.BreakTaskID = StageInfo.BreakTaskID
end

function s_CSM_A_Affinity.SortMsgAffinityInfoByPosition(A, B)
  if A.assistant_pos ~= B.assistant_pos then
    return A.assistant_pos < B.assistant_pos
  else
    return A.char_uid < B.char_uid
  end
end

function s_CSM_A_Affinity.SortCharacterAffinityData(A, B)
  if A.Level ~= B.Level then
    return A.Level > B.Level
  elseif A.Exp ~= B.Exp then
    return A.Exp > B.Exp
  elseif A.RareType ~= B.RareType then
    return A.RareType > B.RareType
  else
    return A.CharacterID < B.CharacterID
  end
end

function s_CSM_A_Affinity:CalcAffinityExpAddition(CharacterID, OldLevel, OldExp, NewLevel, NewExp)
  if NewLevel < OldLevel then
    _SP.Logger.LogError("s_CSM_A_Affinity:CalcAffinityExpAddition NewLevel < OldLevel CharacterID:%d OldLevel:%d NewLevel:%d", CharacterID, OldLevel, NewLevel)
    return 0
  end
  if NewLevel == OldLevel then
    return NewExp - OldExp
  end
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "s_CSM_A_Affinity:CalcAffinityExpAddition P_AffinityLevel is nil")
    return NewExp - OldExp
  end
  local LevelMaxExpMap = {}
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == CharacterID then
      LevelMaxExpMap[ConfigRow.Level] = ConfigRow.Exp or 0
    end
  end
  local Addition = 0
  local OldLevelMaxExp = LevelMaxExpMap[OldLevel] or 0
  Addition = Addition + (OldLevelMaxExp - OldExp)
  for Level = OldLevel + 1, NewLevel - 1 do
    Addition = Addition + (LevelMaxExpMap[Level] or 0)
  end
  Addition = Addition + NewExp
  return Addition
end

function s_CSM_A_Affinity:ClearHUDTips()
  self._HUDCollectBuffer = {}
end

function s_CSM_A_Affinity:AddHUDContent(Phase, Action, Data, ItemType)
  local entry = {
    Phase = Phase,
    Action = Action,
    Data = Data
  }
  if ItemType then
    entry.ItemType = ItemType
  end
  self._HUDCollectBuffer[#self._HUDCollectBuffer + 1] = entry
end

function s_CSM_A_Affinity:_CollectUnlockHUDTipTextIDs(CharacterID, OldLevel, NewLevel)
  local Entries = {}
  OldLevel = OldLevel or 0
  NewLevel = NewLevel or 0
  if OldLevel >= NewLevel then
    return Entries
  end
  local C_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityLevel)
  if not C_AffinityLevel then
    return Entries
  end
  local Rows = {}
  for _, ConfigRow in pairs(C_AffinityLevel) do
    if ConfigRow.CharacterID == CharacterID and OldLevel < ConfigRow.Level and NewLevel >= ConfigRow.Level and ConfigRow.UnlockHUDTips and type(ConfigRow.UnlockHUDTips) == "table" then
      Rows[#Rows + 1] = ConfigRow
    end
  end
  table.sort(Rows, function(a, b)
    return a.Level < b.Level
  end)
  for _, Row in ipairs(Rows) do
    local JumpIDs = Row.UnlockHUDTipsJumpID
    for Index, TextID in ipairs(Row.UnlockHUDTips) do
      if TextID and TextID > 0 then
        local JumpID = 0
        if JumpIDs and type(JumpIDs) == "table" then
          JumpID = tonumber(JumpIDs[Index]) or 0
          if JumpID <= 0 then
            JumpID = 0
          end
        end
        Entries[#Entries + 1] = {
          Level = Row.Level,
          TextID = TextID,
          JumpID = JumpID
        }
      end
    end
  end
  return Entries
end

function s_CSM_A_Affinity:HandleAffinityChangedUINotify(AffinityData, MsgAffinityInfo, UpdateType)
  if not AffinityData then
    return
  end
  if not MsgAffinityInfo then
    return
  end
  if not UpdateType then
    return
  end
  if not self:IsCharacterAffinityUnlocked(AffinityData.CharacterID) then
    return
  end
  if UpdateType == _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_CHARACTER or UpdateType == _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_ASSISTANT or UpdateType == _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_TEAM then
    local OldLevel = AffinityData.Level
    local OldExp = AffinityData.Exp
    local NewLevel = MsgAffinityInfo.level or 0
    local NewExp = MsgAffinityInfo.exp or 0
    if NewLevel ~= OldLevel or NewExp ~= OldExp then
      local NotifyUIData = {
        CharacterID = AffinityData.CharacterID,
        OldLevel = OldLevel,
        OldExp = OldExp,
        NewLevel = NewLevel,
        NewExp = NewExp,
        UpdateType = UpdateType,
        bLevelChanged = OldLevel < NewLevel,
        bTeamTipsStyle = false,
        TeamExpAddition = 0,
        ExpAddition = self:CalcAffinityExpAddition(AffinityData.CharacterID, OldLevel, OldExp, NewLevel, NewExp),
        bMaxLevel = NewLevel >= self.MaxAffinityLevel,
        UnlockEntries = {}
      }
      if NotifyUIData.bLevelChanged then
        NotifyUIData.UnlockEntries = self:_CollectUnlockHUDTipTextIDs(AffinityData.CharacterID, OldLevel, NewLevel)
      end
      if UpdateType == _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_TEAM then
        if NotifyUIData.bLevelChanged then
          NotifyUIData.TipType = 7
          self:AddHUDContent(1, "SideTip", NotifyUIData)
          if NotifyUIData.UnlockEntries and #NotifyUIData.UnlockEntries > 0 then
            for _, Entry in ipairs(NotifyUIData.UnlockEntries) do
              self:AddHUDContent(2, "SideTip", {
                CharacterID = NotifyUIData.CharacterID,
                TextID = Entry.TextID,
                JumpID = Entry.JumpID or 0,
                TipType = 10,
                UnlockLevel = Entry.Level
              })
            end
          end
        end
      else
        if NotifyUIData.bLevelChanged then
          NotifyUIData.TipType = 7
          self:AddHUDContent(1, "SideTip", NotifyUIData)
          if NotifyUIData.UnlockEntries and #NotifyUIData.UnlockEntries > 0 then
            for _, Entry in ipairs(NotifyUIData.UnlockEntries) do
              self:AddHUDContent(2, "SideTip", {
                CharacterID = NotifyUIData.CharacterID,
                TextID = Entry.TextID,
                JumpID = Entry.JumpID or 0,
                TipType = 10,
                UnlockLevel = Entry.Level
              })
            end
          end
        end
        self:AddHUDContent(3, "NormalItem", NotifyUIData, 2)
      end
    end
  end
end

function s_CSM_A_Affinity:GetMaxSendGiftTimes()
  return self.MaxSendGiftTimes
end

function s_CSM_A_Affinity:GetCharacterMaxSendGiftTimes()
  return self.CharacterMaxSendGiftTimes
end

function s_CSM_A_Affinity:GetCurSendGiftTimes()
  return self.CurSendGiftTimes
end

function s_CSM_A_Affinity:GetRemainingSendGiftTimes()
  return self.RemainingSendGiftTimes
end

function s_CSM_A_Affinity:GetDailyInviteRemainingCount()
  return self.DailyInviteRemainingCount
end

function s_CSM_A_Affinity:GetInviteCount(UniqueID, LocationID)
  local AffinityData = self:GetAffinityDataRef(UniqueID)
  return AffinityData and AffinityData.InviteLocationCountMap and (AffinityData.InviteLocationCountMap[LocationID] or 0) or 0
end

function s_CSM_A_Affinity:GetInviteScenarioIDs(UniqueID, LocationID)
  local AffinityData = self:GetAffinityDataRef(UniqueID)
  local ScenarioIDs = AffinityData and AffinityData.InviteLocationScenarioIDsMap and AffinityData.InviteLocationScenarioIDsMap[LocationID] or {}
  return _SP.SPUtil.MakeDeepConst(ScenarioIDs)
end

function s_CSM_A_Affinity:UpdateInviteCount(UniqueID, LocationID, InviteCount, RemainingCount, ScenarioID)
  local AffinityData = self:GetAffinityDataRef(UniqueID)
  local bValidLocationID = type(LocationID) == "number" and LocationID > 0
  if AffinityData and bValidLocationID then
    AffinityData.InviteLocationCountMap = AffinityData.InviteLocationCountMap or {}
    AffinityData.InviteLocationCountMap[LocationID] = InviteCount or 0
    if ScenarioID and ScenarioID > 0 then
      AffinityData.InviteLocationScenarioIDsMap = AffinityData.InviteLocationScenarioIDsMap or {}
      local ScenarioIDs = AffinityData.InviteLocationScenarioIDsMap[LocationID] or {}
      local bRecorded = false
      for _, RecordedID in ipairs(ScenarioIDs) do
        if RecordedID == ScenarioID then
          bRecorded = true
          break
        end
      end
      if not bRecorded then
        ScenarioIDs[#ScenarioIDs + 1] = ScenarioID
      end
      AffinityData.InviteLocationScenarioIDsMap[LocationID] = ScenarioIDs
    end
  elseif AffinityData then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:UpdateInviteCount invalid LocationID:%s UniqueID:%s", tostring(LocationID), tostring(UniqueID))
  end
  if nil ~= RemainingCount then
    self.DailyInviteRemainingCount = math.max(0, RemainingCount)
  end
  self.OnAllAffinityChanged:Broadcast()
end

function s_CSM_A_Affinity:GetTaskGiftQuota(CharacterID)
  CharacterID = CharacterID or 0
  return math.max(0, self.TaskGiftQuotaMap and self.TaskGiftQuotaMap[CharacterID] or 0)
end

function s_CSM_A_Affinity:GetExtraExpRate()
  return self.ExtraExpRate
end

function s_CSM_A_Affinity:GetMaxAffinityLevel()
  return self.MaxAffinityLevel
end

function s_CSM_A_Affinity:GetAllAffinityDataMap()
  return _SP.SPUtil.MakeDeepConst(self.AffinityDataMap)
end

function s_CSM_A_Affinity:GetAffinityData(UniqueID)
  local AffinityData = self.AffinityDataMap[UniqueID]
  if AffinityData then
    return _SP.SPUtil.MakeDeepConst(AffinityData)
  end
  return nil
end

function s_CSM_A_Affinity:GetAffinityRedPointInfo(UniqueID)
  local AffinityData = self.AffinityDataMap[UniqueID]
  if AffinityData and AffinityData.RedPointInfo then
    return _SP.SPUtil.MakeDeepConst(AffinityData.RedPointInfo)
  end
  return nil
end

function s_CSM_A_Affinity:GetAffinityDataRef(UniqueID)
  UniqueID = UniqueID or 0
  return self.AffinityDataMap[UniqueID]
end

function s_CSM_A_Affinity:GetAffinityDataByCharacterID(CharacterID)
  CharacterID = CharacterID or 0
  for _, AffinityData in pairs(self.AffinityDataMap) do
    if AffinityData.CharacterID == CharacterID then
      return _SP.SPUtil.MakeDeepConst(AffinityData)
    end
  end
  return nil
end

function s_CSM_A_Affinity:GetRevealIDByCharacterID(CharacterID)
  CharacterID = CharacterID or 0
  for _, AffinityData in pairs(self.AffinityDataMap) do
    if AffinityData.CharacterID == CharacterID then
      return AffinityData.RevealID or 0
    end
  end
  return 0
end

function s_CSM_A_Affinity:GetAffinityCharacterName(CharacterID)
  CharacterID = CharacterID or 0
  if not self.AffinityDataMap then
    return 0
  end
  for _, AffinityData in pairs(self.AffinityDataMap) do
    if AffinityData.CharacterID == CharacterID then
      return AffinityData.CharacterNameRevealed or 0
    end
  end
  return 0
end

function s_CSM_A_Affinity:GetNextUnlockFunctionDescID(CharacterID)
  local AffinityData = self:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData then
    return 0
  end
  local C_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityLevel)
  if not C_AffinityLevel then
    return 0
  end
  local CurrentLevel = AffinityData.Level or 0
  local NextLevel
  local UnlockFunctionDescID = 0
  for _, ConfigRow in pairs(C_AffinityLevel) do
    local DescID = ConfigRow.UnlockFunctionDesc or 0
    if ConfigRow.CharacterID == CharacterID and CurrentLevel < ConfigRow.Level and DescID > 0 and (not NextLevel or NextLevel > ConfigRow.Level) then
      NextLevel = ConfigRow.Level
      UnlockFunctionDescID = DescID
    end
  end
  return UnlockFunctionDescID
end

function s_CSM_A_Affinity:IsAffinitySupported(CharacterID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 then
    return false
  end
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  return nil ~= ConfigRow
end

function s_CSM_A_Affinity:_GetCharacterAffinityRevealState(CharacterID)
  if not self:IsAffinitySupported(CharacterID) then
    return nil, 0, false, false
  end
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  local RawRevealID = ConfigRow and ConfigRow.RevealID
  if nil == RawRevealID or "" == RawRevealID then
    return ConfigRow, 0, false, false
  end
  local RevealID = tonumber(RawRevealID)
  if nil == RevealID then
    _SP.Logger.LogWarn("[Affinity] invalid RevealID for CharacterID:%d, value:%s", CharacterID, tostring(RawRevealID))
    return ConfigRow, -1, false, false
  end
  RevealID = math.floor(RevealID)
  if 0 == RevealID then
    return ConfigRow, 0, false, false
  end
  if RevealID < 0 then
    _SP.Logger.LogWarn("[Affinity] invalid RevealID for CharacterID:%d, value:%s", CharacterID, tostring(RawRevealID))
    return ConfigRow, -1, false, false
  end
  local TextMaskModule = self:GetOtherSubModule("TextMask")
  if not TextMaskModule then
    return ConfigRow, RevealID, false, false
  end
  local bConditionReached = TextMaskModule:IsTextMaskUnlockConditionReached(RevealID) == true
  local bPlayerRevealed = true == TextMaskModule:IsTextMaskPlayerRevealed(RevealID)
  return ConfigRow, RevealID, bConditionReached, bPlayerRevealed
end

function s_CSM_A_Affinity:IsCharacterAffinityUnlocked(CharacterID)
  local ConfigRow, RevealID, bConditionReached, bPlayerRevealed = self:_GetCharacterAffinityRevealState(CharacterID)
  if not ConfigRow then
    return false
  end
  if 0 == RevealID then
    return true
  end
  return bConditionReached or bPlayerRevealed
end

function s_CSM_A_Affinity:GetAffinityLockedDisplayType()
  local DisplayType = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AffinityConstConfig, "AffinityLockedDisplayType")) or 0
  DisplayType = math.max(DisplayType, 0)
  DisplayType = math.min(DisplayType, 1)
  return DisplayType
end

function s_CSM_A_Affinity:RefreshAffinityUnlockedState(CharacterID)
  if not self.AffinityDataMap then
    return
  end
  local UpdateType = _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_NULL
  for _, AffinityData in pairs(self.AffinityDataMap) do
    if nil == CharacterID or AffinityData.CharacterID == CharacterID then
      local bAffinityUnlocked = self:IsCharacterAffinityUnlocked(AffinityData.CharacterID)
      if AffinityData.bAffinityUnlocked ~= bAffinityUnlocked then
        AffinityData.bAffinityUnlocked = bAffinityUnlocked
        self.OnAffinityChanged:Broadcast(AffinityData.UniqueID, AffinityData.CharacterID, UpdateType)
      end
    end
  end
end

function s_CSM_A_Affinity:IsCharacterAffinityRevealable(CharacterID)
  local ConfigRow, RevealID, bConditionReached, bPlayerRevealed = self:_GetCharacterAffinityRevealState(CharacterID)
  return nil ~= ConfigRow and RevealID > 0 and bConditionReached and not bPlayerRevealed
end

function s_CSM_A_Affinity:IsCharacterAffinityRevealed(CharacterID)
  local ConfigRow, RevealID, _, bPlayerRevealed = self:_GetCharacterAffinityRevealState(CharacterID)
  return nil ~= ConfigRow and RevealID > 0 and bPlayerRevealed
end

function s_CSM_A_Affinity:LogAffinityInfo()
  if not self.AffinityDataMap then
    _SP.Logger.LogError("s_CSM_A_Affinity:LogAffinityInfo AffinityDataMap is nil")
    return
  end
  for UniqueID, AffinityData in pairs(self.AffinityDataMap) do
    self:LogAffinityData(AffinityData)
  end
end

function s_CSM_A_Affinity:LogAffinityData(AffinityData)
  if not AffinityData then
    return
  end
  _SP.Logger.LogFormat("[AffinityData] UniqueID:%d, CharacterID:%d, bAffinityUnlocked:%s, Level:%d, Exp:%d, Stage:%d, bMaxLevel:%s, AssistantPos:%d, StageMaxLevel:%d, BreakTaskID:%d, ClaimedRewardLevel:%d, RemainingGiftTimes:%d, RemainingExtraGiftTimes:%d, ConfigGiftTimes:%d, TotalCompanionDays:%d, TotalGiftCount:%d, UnlockedMemoirPhotos:[%s], CompletedDateTaskIDs:[%s]", AffinityData.UniqueID, AffinityData.CharacterID, tostring(AffinityData.bAffinityUnlocked), AffinityData.Level, AffinityData.Exp, AffinityData.Stage, AffinityData.bMaxLevel, AffinityData.AssistantPos, AffinityData.StageMaxLevel, AffinityData.BreakTaskID, AffinityData.ClaimedRewardLevel, AffinityData.RemainingGiftTimes, AffinityData.RemainingExtraGiftTimes, AffinityData.ConfigGiftTimes, AffinityData.TotalCompanionDays or 0, AffinityData.TotalGiftCount or 0, table.concat(AffinityData.UnlockedMemoirPhotos or {}, ","), table.concat(AffinityData.CompletedDateTaskIDs or {}, ","))
end

function s_CSM_A_Affinity:IsLeadCharacter(CharacterID)
  CharacterID = CharacterID or 0
  return self.LeadCharacterIDs[CharacterID] or false
end

function s_CSM_A_Affinity:GetSortedCharacterAffinityDataList()
  local CharacterAffinityDataList = {}
  for UniqueID, AffinityData in pairs(self.AffinityDataMap) do
    if not self:IsLeadCharacter(AffinityData.CharacterID) then
      CharacterAffinityDataList[#CharacterAffinityDataList + 1] = AffinityData
    end
  end
  table.sort(CharacterAffinityDataList, self.SortCharacterAffinityData)
  return _SP.SPUtil.MakeDeepConst(CharacterAffinityDataList)
end

function s_CSM_A_Affinity:PushHUDTips()
  if 0 == #self._HUDCollectBuffer then
    return
  end
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  if not ItemsidePanelModule then
    _SP.Logger.LogError("s_CSM_A_Affinity:PushHUDTips ItemsidePanelModule is nil.")
    self._HUDCollectBuffer = {}
    return
  end
  table.sort(self._HUDCollectBuffer, function(a, b)
    if a.Phase ~= b.Phase then
      return a.Phase < b.Phase
    end
    local aCharID = a.Data.CharacterID or 0
    local bCharID = b.Data.CharacterID or 0
    if aCharID ~= bCharID then
      return aCharID < bCharID
    end
    if 2 == a.Phase then
      return (a.Data.UnlockLevel or 0) < (b.Data.UnlockLevel or 0)
    end
    return false
  end)
  for _, item in ipairs(self._HUDCollectBuffer) do
    if item.Action == "SideTip" then
      ItemsidePanelModule:PushNewSideTip({
        item.Data
      })
      if 10 == item.Data.TipType then
        _SP.Logger.LogFormat("[Affinity][HUDNotice] PushUnlock CharID:%d TextID:%d JumpID:%d", item.Data.CharacterID or 0, item.Data.TextID or 0, item.Data.JumpID or 0)
      else
        _SP.Logger.LogFormat("[Affinity][HUDNotice] PushLevelUp CharID:%d Lv:%d->%d Exp:%d->%d ExpAdd:%d Max:%s", item.Data.CharacterID or 0, item.Data.OldLevel or 0, item.Data.NewLevel or 0, item.Data.OldExp or 0, item.Data.NewExp or 0, item.Data.ExpAddition or 0, tostring(item.Data.bMaxLevel or false))
      end
    elseif item.Action == "NormalItem" then
      ItemsidePanelModule:PushNewNormalItem(item.Data, item.ItemType)
      if item.Data.bTeamTipsStyle then
        _SP.Logger.LogFormat("[Affinity][HUDNotice] PushTeamExp TeamExpAdd:%d", item.Data.TeamExpAddition or 0)
      else
        _SP.Logger.LogFormat("[Affinity][HUDNotice] PushExp CharID:%d ExpAdd:%d", item.Data.CharacterID or 0, item.Data.ExpAddition or 0)
      end
    end
  end
  self._HUDCollectBuffer = {}
end

function s_CSM_A_Affinity:PushAffinityHUDTips(HUDTipsData)
  if not HUDTipsData then
    return
  end
  if not HUDTipsData.bTeamTipsStyle and HUDTipsData.CharacterID and not self:IsCharacterAffinityUnlocked(HUDTipsData.CharacterID) then
    return
  end
  self:ClearHUDTips()
  if HUDTipsData.bLevelChanged and not HUDTipsData.bTeamTipsStyle then
    HUDTipsData.UnlockEntries = HUDTipsData.UnlockEntries or self:_CollectUnlockHUDTipTextIDs(HUDTipsData.CharacterID, HUDTipsData.OldLevel, HUDTipsData.NewLevel)
  end
  if HUDTipsData.bLevelChanged and not HUDTipsData.bTeamTipsStyle then
    HUDTipsData.TipType = 7
    self:AddHUDContent(1, "SideTip", HUDTipsData)
    if HUDTipsData.UnlockEntries and #HUDTipsData.UnlockEntries > 0 then
      for _, Entry in ipairs(HUDTipsData.UnlockEntries) do
        self:AddHUDContent(2, "SideTip", {
          CharacterID = HUDTipsData.CharacterID,
          TextID = Entry.TextID,
          JumpID = Entry.JumpID or 0,
          TipType = 10,
          UnlockLevel = Entry.Level
        })
      end
    end
  end
  local bSuppressPersonalTip = HUDTipsData.UpdateType == _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_TEAM and HUDTipsData.bLevelChanged and not HUDTipsData.bTeamTipsStyle
  if not bSuppressPersonalTip then
    self:AddHUDContent(3, "NormalItem", HUDTipsData, 2)
  end
  self:PushHUDTips()
end

function s_CSM_A_Affinity:IsBreakTaskFinished(BreakTaskID)
  if not BreakTaskID or BreakTaskID <= 0 then
    return false
  end
  local TaskSubModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskSubModule then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:IsBreakTaskFinished TaskSubModule is nil!")
    return false
  end
  return TaskSubModule:IsTaskFinished(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, BreakTaskID)
end

function s_CSM_A_Affinity:GetUIAffinityProgressData(UniqueID)
  local AffinityData = self:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogError("s_CSM_A_Affinity:GetUIAffinityProgressData cant find AffinityData UniqueID:%d", UniqueID)
    return nil
  end
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "s_CSM_A_Affinity:GetUIAffinityProgressData P_AffinityLevel is nil")
    return nil
  end
  local UIAffinityProgressData = {
    UniqueID = AffinityData.UniqueID,
    CharacterID = AffinityData.CharacterID,
    Level = AffinityData.Level,
    Progress = 0,
    CurrentExp = AffinityData.Exp,
    MaxExp = 0,
    Stage = AffinityData.Stage,
    bMaxLevel = AffinityData.bMaxLevel,
    bNeedFinishTask = false,
    BreakTaskID = 0,
    ExpAddition = 0,
    bLostExp = false,
    bValid = false
  }
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == AffinityData.CharacterID and ConfigRow.Level == AffinityData.Level then
      UIAffinityProgressData.bValid = true
      UIAffinityProgressData.Level = ConfigRow.Level
      UIAffinityProgressData.Stage = ConfigRow.Stage
      if AffinityData.bMaxLevel then
        UIAffinityProgressData.CurrentExp = 0
        UIAffinityProgressData.MaxExp = 0
        UIAffinityProgressData.Progress = 1
        UIAffinityProgressData.BreakTaskID = 0
        UIAffinityProgressData.bNeedFinishTask = false
        UIAffinityProgressData.bMaxLevel = true
        break
      end
      UIAffinityProgressData.CurrentExp = AffinityData.Exp
      UIAffinityProgressData.MaxExp = ConfigRow.Exp
      UIAffinityProgressData.Progress = AffinityData.Exp / ConfigRow.Exp
      UIAffinityProgressData.BreakTaskID = ConfigRow.BreakTaskId or 0
      UIAffinityProgressData.bNeedFinishTask = AffinityData.BreakTaskID > 0 and not self:IsBreakTaskFinished(AffinityData.BreakTaskID)
      break
    end
  end
  _SP.Logger.LogFormat("[UIAffinityProgressData] UniqueID:%d, CharacterID:%d, Level:%d, Progress:%.2f, CurrentExp:%d, MaxExp:%d, Stage:%d, bMaxLevel:%s, bNeedFinishTask:%s, BreakTaskID:%d, ExpAddition:%d, bLostExp:%s, bValid:%s", UIAffinityProgressData.UniqueID, UIAffinityProgressData.CharacterID, UIAffinityProgressData.Level, UIAffinityProgressData.Progress, UIAffinityProgressData.CurrentExp, UIAffinityProgressData.MaxExp, UIAffinityProgressData.Stage, tostring(UIAffinityProgressData.bMaxLevel), tostring(UIAffinityProgressData.bNeedFinishTask), UIAffinityProgressData.BreakTaskID, UIAffinityProgressData.ExpAddition, tostring(UIAffinityProgressData.bLostExp), tostring(UIAffinityProgressData.bValid))
  return _SP.SPUtil.MakeDeepConst(UIAffinityProgressData)
end

function s_CSM_A_Affinity:_BlockOpenAffinityGiftUIWhenRomanticDate(CharacterID)
  local CharacterAffinityData = self:GetAffinityDataByCharacterID(CharacterID)
  if CharacterAffinityData and CharacterAffinityData.UniqueID > 0 and self.ParentSubModule then
    self.ParentSubModule:ReqStopPerformSendGiftResult(CharacterAffinityData.UniqueID)
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.TourNpcOccupiedToastID)
    end
  end
end

function s_CSM_A_Affinity:_OpenAffinityGiftUIImpl(InteractID, NpcInstanceID, CharacterID)
  if self.ParentSubModule:CheckAndShowNpcOccupied(CharacterID) then
    local RomanticDateModule = self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("RomanticDate")
    if RomanticDateModule and RomanticDateModule:IsInRomanticDateState() then
      self:_BlockOpenAffinityGiftUIWhenRomanticDate(CharacterID)
    end
    return
  end
  local CharacterAffinityData = self:GetAffinityDataByCharacterID(CharacterID)
  if not CharacterAffinityData then
    _SP.Logger.LogError("s_CSM_A_Affinity:OpenAffinityGiftUI cant find CharacterAffinityData CharacterID:%d, InteractID:%d", CharacterID, InteractID)
    return
  end
  local CharacterUID = CharacterAffinityData.UniqueID
  local SwtichParams = {
    InteractID = InteractID,
    CharacterUID = CharacterUID,
    CharacterID = CharacterID,
    NpcInstanceID = NpcInstanceID
  }
  _SP.Logger.LogFormat("s_CSM_A_Affinity:OpenAffinityGiftUI InteractID:%d, CharacterUID:%d, CharacterID:%d, NpcInstanceID:%d", InteractID, CharacterUID, CharacterID, NpcInstanceID)
  _SP.SystemFunctionController:SwitchMutexGroup("AffinityGiftUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "CharacterParams", SwtichParams)
end

function s_CSM_A_Affinity:OpenAffinityGiftUI(InteractID, NpcInstanceID)
  InteractID = InteractID or 0
  local C_AffinityCharacterBaseInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not C_AffinityCharacterBaseInfo then
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", nil, nil, "s_CSM_A_Affinity:OpenAffinityGiftUI cant find C_AffinityCharacterBaseInfo InteractID:%d", InteractID)
    return
  end
  local CharacterID = 0
  for ID, ConfigRow in pairs(C_AffinityCharacterBaseInfo) do
    if ConfigRow.InteractID == InteractID then
      CharacterID = ConfigRow.ID
      break
    end
  end
  if CharacterID <= 0 then
    _SP.Logger.LogError("s_CSM_A_Affinity:OpenAffinityGiftUI cant find CharacterID InteractID:%d", InteractID)
    return
  end
  if self.ParentSubModule and self.ParentSubModule:ShowRomanticDateConflictToast(CharacterID) then
    local CharacterAffinityData = self:GetAffinityDataByCharacterID(CharacterID)
    if CharacterAffinityData and CharacterAffinityData.UniqueID > 0 then
      self.ParentSubModule:ReqStopPerformSendGiftResult(CharacterAffinityData.UniqueID)
    end
    return
  end
  self:_OpenAffinityGiftUIImpl(InteractID, NpcInstanceID, CharacterID)
end

function s_CSM_A_Affinity:GiftTransmitFromMainUI(CharacterID)
  if not CharacterID or CharacterID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:GiftTransmitFromMainUI CharacterID is invalid CharacterID:%d", CharacterID or 0)
    return
  end
  self.ParentSubModule:TryTransmitToAssistantNPC(CharacterID)
  local RomanticDateModule = self.ParentSubModule and self.ParentSubModule:GetOtherSubModule("RomanticDate")
  if RomanticDateModule and RomanticDateModule:IsInRomanticDateState() then
    RomanticDateModule:ExitRomanticDate()
  end
end

function s_CSM_A_Affinity:OpenAffinityAnimationListUI(FollowAssistantID, NpcInstanceID)
  FollowAssistantID = FollowAssistantID or 0
  local C_AffinityCharacterBaseInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not C_AffinityCharacterBaseInfo then
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", nil, nil, "[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUI cant find C_AffinityCharacterBaseInfo FollowAssistantID:%d", FollowAssistantID)
    return
  end
  local CharacterUID = 0
  local CharacterID = 0
  for ID, ConfigRow in pairs(C_AffinityCharacterBaseInfo) do
    if ConfigRow.FollowAssistantID == FollowAssistantID then
      CharacterID = ConfigRow.ID
      break
    end
  end
  if CharacterID <= 0 then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUI cant find CharacterID FollowAssistantID:%d", FollowAssistantID)
    return
  end
  local CharacterAffinityData = self:GetAffinityDataByCharacterID(CharacterID)
  if not CharacterAffinityData then
    _SP.Logger.LogError("[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUI cant find CharacterAffinityData CharacterID:%d, FollowAssistantID:%d", CharacterID, FollowAssistantID)
    return
  end
  CharacterUID = CharacterAffinityData.UniqueID
  local SwitchParams = {
    FollowAssistantID = FollowAssistantID,
    CharacterUID = CharacterUID,
    CharacterID = CharacterID,
    NpcInstanceID = NpcInstanceID
  }
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUI FollowAssistantID:%d, CharacterUID:%d, CharacterID:%d, NpcInstanceID:%d", FollowAssistantID, CharacterUID, CharacterID, NpcInstanceID)
  _SP.SystemFunctionController:SwitchMutexGroup("AffinityInteractionUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "CharacterParams", SwitchParams)
end

function s_CSM_A_Affinity:OpenAffinityAnimationListUIByInteractID(InteractID, NpcInstanceID)
  InteractID = InteractID or 0
  NpcInstanceID = NpcInstanceID or 0
  local C_AffinityCharacterBaseInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not C_AffinityCharacterBaseInfo then
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", nil, nil, "[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUIByInteractID table is nil InteractID:%d", InteractID)
    return
  end
  local CharacterID = 0
  for _, ConfigRow in pairs(C_AffinityCharacterBaseInfo) do
    if ConfigRow.InteractID == InteractID then
      CharacterID = ConfigRow.ID or 0
      break
    end
  end
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUIByInteractID cant find CharacterID InteractID:%d", InteractID)
    return
  end
  local CharacterAffinityData = self:GetAffinityDataByCharacterID(CharacterID)
  if not CharacterAffinityData or (CharacterAffinityData.UniqueID or 0) <= 0 then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUIByInteractID cant find CharacterAffinityData CharacterID:%d InteractID:%d", CharacterID, InteractID)
    return
  end
  local SwitchParams = {
    InteractID = InteractID,
    NpcInstanceID = NpcInstanceID,
    CharacterUID = CharacterAffinityData.UniqueID,
    CharacterID = CharacterID,
    bFromAffinityAssistant = true
  }
  _SP.Logger.LogFormat("[Affinity] s_CSM_A_Affinity:OpenAffinityAnimationListUIByInteractID InteractID:%d CharacterUID:%d CharacterID:%d NpcInstanceID:%d", InteractID, CharacterAffinityData.UniqueID, CharacterID, NpcInstanceID)
  _SP.SystemFunctionController:SwitchMutexGroup("AffinityInteractionUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "CharacterParams", SwitchParams)
end

function s_CSM_A_Affinity:CanAssistantNPCGreet(InteractID)
  if not _SP.GameTimeClockSystem or not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return false
  end
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:CanAssistantNPCGreet LocalCacheManager is nil")
    return true
  end
  local CacheValue = LocalCacheManager:GetLCUserSetting(1, "AffinityMainUI", tostring(InteractID))
  if not CacheValue then
    return true
  end
  local LastGreetTime = tonumber(CacheValue)
  if not LastGreetTime then
    return true
  end
  local CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if CurrentTime - LastGreetTime >= self.AssistantNPCGreetCooldown then
    return true
  end
  return false
end

function s_CSM_A_Affinity:MarkAssistantNPCGreeted(InteractID)
  if not _SP.GameTimeClockSystem or not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:MarkAssistantNPCGreeted server time invalid, skip write InteractID:%s", tostring(InteractID))
    return
  end
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager then
    _SP.Logger.LogWarn("[Affinity] s_CSM_A_Affinity:MarkAssistantNPCGreeted LocalCacheManager is nil")
    return
  end
  local CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  LocalCacheManager:SaveUserSetting(1, "AffinityMainUI", tostring(InteractID), tostring(CurrentTime))
  local CharacterID = 0
  local C_AffinityCharacterBaseInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if C_AffinityCharacterBaseInfo then
    for _, ConfigRow in pairs(C_AffinityCharacterBaseInfo) do
      if ConfigRow.InteractID == InteractID then
        CharacterID = ConfigRow.ID
        break
      end
    end
  end
  local PlaceID = 0
  if CharacterID > 0 then
    local AssistantNPCDataMap = self.ParentSubModule:GetAssistantNPCDataMap()
    for PosID, Data in pairs(AssistantNPCDataMap) do
      if Data.CharacterID == CharacterID then
        PlaceID = PosID
        break
      end
    end
  end
  self.ParentSubModule:TrackDataReport_Affinity_AssistantShow({
    fav_character_id = CharacterID,
    place_id = tostring(PlaceID)
  })
end

function s_CSM_A_Affinity:GetAssistantNPCGreetCooldown()
  return self.AssistantNPCGreetCooldown
end

return s_CSM_A_Affinity
