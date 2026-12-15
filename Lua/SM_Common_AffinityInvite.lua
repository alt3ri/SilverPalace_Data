local SM_Common_AffinityInvite = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AffinityInvite.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityInvite/SMC_Common_AffinityInvite"):New()
SM_Common_AffinityInvite.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityInvite/SL_Common_AffinityInvite"):New()

function SM_Common_AffinityInvite:OnConstruct(MainModuleConfig)
  self.InviteSystem = self:GetSubModuleSystem("AffinityInvite")
  self.SendGiftSystem = self:GetSubModuleSystem("AffinityInviteSendGift")
end

function SM_Common_AffinityInvite:OnInitialize(MainModuleConfig)
end

function SM_Common_AffinityInvite:OnUnInitialize()
end

function SM_Common_AffinityInvite:NeedAutoTickSystem()
  return true
end

function SM_Common_AffinityInvite:GetDailyInviteRemainingCount()
  return self.InviteSystem:GetDailyInviteRemainingCount()
end

function SM_Common_AffinityInvite:GetInviteDailyCount()
  return self.InviteSystem:GetInviteDailyCount()
end

function SM_Common_AffinityInvite:GetInviteCount(CharacterUID, LocationID)
  return self.InviteSystem:GetInviteCount(CharacterUID, LocationID)
end

function SM_Common_AffinityInvite:GetInviteLocationList(CharacterID)
  return self.InviteSystem:GetInviteLocationList(CharacterID)
end

function SM_Common_AffinityInvite:GetInviteRedDotScenarioIDs(CharacterID, LocationID)
  return self.InviteSystem:GetInviteRedDotScenarioIDs(CharacterID, LocationID)
end

function SM_Common_AffinityInvite:IsInviteLocationRead(CharacterID, LocationID)
  return self.InviteSystem:IsInviteLocationRead(CharacterID, LocationID)
end

function SM_Common_AffinityInvite:MarkInviteLocationRead(CharacterID, LocationID)
  return self.InviteSystem:MarkInviteLocationRead(CharacterID, LocationID)
end

function SM_Common_AffinityInvite:ClearAllInviteLocationRead()
  return self.InviteSystem:ClearAllInviteLocationRead()
end

function SM_Common_AffinityInvite:GetInviteLocationRedDotDynamicID(CharacterID, LocationID)
  return self.InviteSystem:GetInviteLocationRedDotDynamicID(CharacterID, LocationID)
end

function SM_Common_AffinityInvite:CanStartInvite(CharacterUID, LocationID)
  return self.InviteSystem:CanStartInvite(CharacterUID, LocationID)
end

function SM_Common_AffinityInvite:ReqStartInvite(CharacterUID, LocationID)
  return self.InviteSystem:ReqStartInvite(CharacterUID, LocationID)
end

function SM_Common_AffinityInvite:GM_ReqStartInvite(CharacterUID, LocationID, ScenarioID)
  return self.InviteSystem:GM_ReqStartInvite(CharacterUID, LocationID, ScenarioID)
end

function SM_Common_AffinityInvite:GM_StartInviteTransmission(CharacterUID, LocationID, ScenarioID)
  return self.InviteSystem:GM_StartInviteTransmission(CharacterUID, LocationID, ScenarioID)
end

function SM_Common_AffinityInvite:IsInInvite()
  return self.InviteSystem:IsInInvite()
end

function SM_Common_AffinityInvite:GetCurrentInviteContext()
  return self.InviteSystem:GetCurrentInviteContext()
end

function SM_Common_AffinityInvite:RegisterGiftController(Controller, SessionID)
  return self.InviteSystem:RegisterGiftController(Controller, SessionID)
end

function SM_Common_AffinityInvite:UnregisterGiftController(Controller, SessionID)
  self.InviteSystem:UnregisterGiftController(Controller, SessionID)
end

function SM_Common_AffinityInvite:OnInviteSendGiftUIOpen(Controller, SessionID)
  return self.InviteSystem:OnInviteSendGiftUIOpen(Controller, SessionID)
end

function SM_Common_AffinityInvite:OnInviteSendGiftUIClose(Controller, SessionID)
  return self.InviteSystem:OnInviteSendGiftUIClose(Controller, SessionID)
end

function SM_Common_AffinityInvite:GM_AdvanceGiftBranch(BranchName)
  return self.InviteSystem:GM_AdvanceGiftBranch(BranchName)
end

function SM_Common_AffinityInvite:GetInviteGiftState()
  return self.InviteSystem:GetInviteGiftState()
end

function SM_Common_AffinityInvite:ReqSendInviteGift(GiftItemList)
  return self.InviteSystem:ReqSendInviteGift(GiftItemList)
end

function SM_Common_AffinityInvite:ExitInvite(Reason)
  return self.InviteSystem:ExitInvite(Reason)
end

function SM_Common_AffinityInvite:RegisterOnInviteInfoChanged(LuaObject, Callback, ...)
  return self.InviteSystem:RegisterOnInviteInfoChanged(LuaObject, Callback, ...)
end

function SM_Common_AffinityInvite:UnRegisterOnInviteInfoChanged(BindID)
  self.InviteSystem:UnRegisterOnInviteInfoChanged(BindID)
end

function SM_Common_AffinityInvite:RegisterOnInviteGiftResultNotified(LuaObject, Callback, ...)
  return self.InviteSystem:RegisterOnInviteGiftResultNotified(LuaObject, Callback, ...)
end

function SM_Common_AffinityInvite:UnRegisterOnInviteGiftResultNotified(BindID)
  self.InviteSystem:UnRegisterOnInviteGiftResultNotified(BindID)
end

function SM_Common_AffinityInvite:GetSendGiftSystem()
  return self.SendGiftSystem
end

return SM_Common_AffinityInvite
