local s_UINT_FNW_Compendium = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_Compendium:OnConstruct()
  self:Reset()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_GET_DATA.cmd, self, self.OnCompendiumDataGet)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_DATA_UPDATE_NOTIFY.cmd, self, self.OnCompendiumDataGet)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM.cmd, self, self.OnCompendiumAwardClaim)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM_ALL.cmd, self, self.OnCompendiumAwardClaimAll)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_COMPENDIUM_GET_DATA.cmd, _SP.MsgInfo.MsgType.SC_COMPENDIUM_GET_DATA.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_COMPENDIUM_AWARD_CLAIM.cmd, _SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_COMPENDIUM_AWARD_CLAIM_ALL.cmd, _SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM_ALL.cmd)
end

function s_UINT_FNW_Compendium:OnInitialize()
end

function s_UINT_FNW_Compendium:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_GET_DATA.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_DATA_UPDATE_NOTIFY.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM_ALL.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_COMPENDIUM_GET_DATA.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_COMPENDIUM_AWARD_CLAIM.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_COMPENDIUM_AWARD_CLAIM_ALL.cmd)
  self.FullResponseCompendiumList = nil
  self.FullResponseAwardClaimed = nil
  self.PendingFullResponseReceiver = nil
  self.PendingFullResponseCallback = nil
  self.PendingClaimAwardReceiver = nil
  self.PendingClaimAwardCallback = nil
  self.PendingClaimAwardRequest = nil
end

function s_UINT_FNW_Compendium:Reset()
  self.FullResponseResult = 0
  self.FullResponseCompendiumList = {
    {compendium_id = 1020002, unlock_state = 2},
    {compendium_id = 1020004, unlock_state = 2},
    {compendium_id = 1030001, unlock_state = 2},
    {compendium_id = 1030002, unlock_state = 1}
  }
  self.FullResponseAwardClaimed = {}
  self.ClaimAwardResult = 0
  self.ClaimAwardResponseAwardID = nil
  self.ClaimAllResult = 0
  self.ClaimAllResponseCompendiumTypeId = nil
  self.bOmitClaimAllResponseGroup = false
  self.bHoldFullResponse = false
  self.PendingFullResponseReceiver = nil
  self.PendingFullResponseCallback = nil
  self.bHoldClaimAwardResponse = false
  self.PendingClaimAwardReceiver = nil
  self.PendingClaimAwardCallback = nil
  self.PendingClaimAwardRequest = nil
end

function s_UINT_FNW_Compendium:SetFullResponse(Result, CompendiumList, AwardClaimedList)
  self.FullResponseResult = tonumber(Result) or 0
  self.FullResponseCompendiumList = _SP.DeepCopyTable(CompendiumList or {}, {})
  self.FullResponseAwardClaimed = _SP.DeepCopyTable(AwardClaimedList or {}, {})
end

function s_UINT_FNW_Compendium:SetHoldFullResponse(bHold)
  self.bHoldFullResponse = true == bHold
end

function s_UINT_FNW_Compendium:BuildFullResponseMessage()
  return {
    result = self.FullResponseResult,
    compendium_list = _SP.DeepCopyTable(self.FullResponseCompendiumList or {}, {}),
    award_claimed = _SP.DeepCopyTable(self.FullResponseAwardClaimed or {}, {})
  }
end

function s_UINT_FNW_Compendium:ReleaseFullResponse()
  local Receiver = self.PendingFullResponseReceiver
  local Callback = self.PendingFullResponseCallback
  if not Receiver or type(Callback) ~= "function" then
    return false
  end
  self.PendingFullResponseReceiver = nil
  self.PendingFullResponseCallback = nil
  self.bHoldFullResponse = false
  self.ParentSubModule:Call(Receiver, Callback, self:BuildFullResponseMessage())
  return true
end

function s_UINT_FNW_Compendium:SetClaimAwardResponse(Result, AwardID)
  self.ClaimAwardResult = tonumber(Result) or 0
  self.ClaimAwardResponseAwardID = tonumber(AwardID)
end

function s_UINT_FNW_Compendium:SetHoldClaimAwardResponse(bHold)
  self.bHoldClaimAwardResponse = true == bHold
end

function s_UINT_FNW_Compendium:BuildClaimAwardResponseMessage(Body)
  return {
    result = self.ClaimAwardResult,
    award_id = self.ClaimAwardResponseAwardID or tonumber(Body and Body.award_id)
  }
end

function s_UINT_FNW_Compendium:ReleaseClaimAwardResponse()
  local Receiver = self.PendingClaimAwardReceiver
  local Callback = self.PendingClaimAwardCallback
  if not Receiver or type(Callback) ~= "function" then
    return false
  end
  local Body = self.PendingClaimAwardRequest
  self.PendingClaimAwardReceiver = nil
  self.PendingClaimAwardCallback = nil
  self.PendingClaimAwardRequest = nil
  self.bHoldClaimAwardResponse = false
  self.ParentSubModule:Call(Receiver, Callback, self:BuildClaimAwardResponseMessage(Body))
  return true
end

function s_UINT_FNW_Compendium:NotifyClaimAwardResponse(Result, AwardID)
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM, {
    result = tonumber(Result) or 0,
    award_id = tonumber(AwardID)
  })
end

function s_UINT_FNW_Compendium:NotifyClaimAllResponse(Result, CompendiumTypeId)
  local Message = {
    result = tonumber(Result) or 0
  }
  if CompendiumTypeId then
    Message.award_claimed = {
      tonumber(CompendiumTypeId)
    }
  end
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM_ALL, Message)
end

function s_UINT_FNW_Compendium:SetClaimAllResponse(Result, CompendiumTypeId, bOmitGroupID)
  self.ClaimAllResult = tonumber(Result) or 0
  self.ClaimAllResponseCompendiumTypeId = tonumber(CompendiumTypeId)
  self.bOmitClaimAllResponseGroup = true == bOmitGroupID
end

function s_UINT_FNW_Compendium:SetCompendiumState(InCompendiumID, InState)
  _SP.Logger.Log("s_UINT_FNW_Compendium:SetCompendiumState CompendiumID=%s, State=%s", tostring(InCompendiumID), tostring(InState))
  local Body = {
    compendium_list = {
      {compendium_id = InCompendiumID, unlock_state = InState}
    }
  }
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_COMPENDIUM_DATA_UPDATE_NOTIFY, Body)
end

function s_UINT_FNW_Compendium:NotifyCompendiumUpdates(CompendiumList)
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_COMPENDIUM_DATA_UPDATE_NOTIFY, {
    compendium_list = _SP.DeepCopyTable(CompendiumList or {}, {})
  })
end

function s_UINT_FNW_Compendium:OnCompendiumDataUpdateNotify(LuaObject, Callback, Body)
end

function s_UINT_FNW_Compendium:OnCompendiumDataGet(LuaObject, Callback, Body)
  _SP.Logger.Log("s_UINT_FNW_Compendium:OnCompendiumDataGet")
  if self.bHoldFullResponse then
    self.PendingFullResponseReceiver = LuaObject
    self.PendingFullResponseCallback = Callback
    return
  end
  self.ParentSubModule:Call(LuaObject, Callback, self:BuildFullResponseMessage())
end

function s_UINT_FNW_Compendium:OnCompendiumAwardClaim(LuaObject, Callback, Body)
  if self.bHoldClaimAwardResponse then
    self.PendingClaimAwardReceiver = LuaObject
    self.PendingClaimAwardCallback = Callback
    self.PendingClaimAwardRequest = _SP.DeepCopyTable(Body or {}, {})
    return
  end
  self.ParentSubModule:Call(LuaObject, Callback, self:BuildClaimAwardResponseMessage(Body))
end

function s_UINT_FNW_Compendium:OnCompendiumAwardClaimAll(LuaObject, Callback, Body)
  local Message = {
    result = self.ClaimAllResult
  }
  if not self.bOmitClaimAllResponseGroup then
    local CompendiumTypeId = self.ClaimAllResponseCompendiumTypeId or tonumber(Body and Body.compendium_id)
    Message.award_claimed = CompendiumTypeId and {CompendiumTypeId} or {}
  end
  self.ParentSubModule:Call(LuaObject, Callback, Message)
end

return s_UINT_FNW_Compendium
