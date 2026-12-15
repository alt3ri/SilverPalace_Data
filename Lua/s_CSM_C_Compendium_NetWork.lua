local s_CSM_C_Compendium_NetWork = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_C_Compendium_NetWork:OnConstruct()
  self.CompendiumDataGetHandler = nil
  self.CompendiumDataUpdateHandler = nil
  self.CompendiumAwardClaimHandler = nil
  self.CompendiumAwardClaimAllHandler = nil
  self.NetDisconnectedHandler = nil
  self.NetEstablishedHandler = nil
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    _SP.Logger.Log("s_CSM_C_Compendium_NetWork:OnConstruct skipped outside network lifecycle")
    return
  end
  self.CompendiumDataGetHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_GET_DATA.cmd, self, self.OnCompendiumDataGetRsp)
  self.CompendiumDataUpdateHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_DATA_UPDATE_NOTIFY.cmd, self, self.OnCompendiumDataUpdateNtf)
  self.CompendiumAwardClaimHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM.cmd, self, self.OnCompendiumAwardClaimRsp)
  self.CompendiumAwardClaimAllHandler = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COMPENDIUM_AWARD_CLAIM_ALL.cmd, self, self.OnCompendiumAwardClaimAllRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisconnectedHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisconnected)
  self.NetEstablishedHandler = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_CSM_C_Compendium_NetWork:OnInitializeNetworkData()
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    return
  end
  self.CompendiumManager = self.ParentSubModule:GetSubModuleSystem("Compendium_Manager")
  if not self.CompendiumManager then
    _SP.Logger.LogError("s_CSM_C_Compendium_NetWork:OnInitializeNetworkData:Compendium_Manager is nil")
    return
  end
  self.CompendiumAwardManager = self.ParentSubModule:GetSubModuleSystem("Compendium_AwardManager")
  if not self.CompendiumAwardManager then
    _SP.Logger.LogError("s_CSM_C_Compendium_NetWork:OnInitializeNetworkData Compendium_AwardManager is nil")
    return
  end
end

function s_CSM_C_Compendium_NetWork:OnInitialize()
end

function s_CSM_C_Compendium_NetWork:OnUnInitialize()
  local HandlerNames = {
    "CompendiumDataGetHandler",
    "CompendiumDataUpdateHandler",
    "CompendiumAwardClaimHandler",
    "CompendiumAwardClaimAllHandler",
    "NetDisconnectedHandler",
    "NetEstablishedHandler"
  }
  for _, HandlerName in ipairs(HandlerNames) do
    local Handler = self[HandlerName]
    if Handler then
      _SP.NetWork:UnRegisterNetHandler(Handler)
      self[HandlerName] = nil
    end
  end
  self.CompendiumManager = nil
  self.CompendiumAwardManager = nil
end

function s_CSM_C_Compendium_NetWork:OnCompendiumDataGetRsp(MsgInfo)
  if type(MsgInfo) ~= "table" then
    _SP.Logger.Log("s_CSM_C_Compendium_NetWork:OnCompendiumDataGetRsp MsgInfo is invalid")
    return
  end
  if not self.CompendiumManager then
    _SP.Logger.LogError("s_CSM_C_Compendium_NetWork:OnCompendiumDataGetRsp CompendiumManager is nil")
    return
  end
  if not self.CompendiumManager:IsWaitingForFullResponse() then
    _SP.Logger.Log("s_CSM_C_Compendium_NetWork:OnCompendiumDataGetRsp ignored without pending request")
    return
  end
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogFormat("s_CSM_C_Compendium_NetWork:OnCompendiumDataGetRsp:Fail, result = %s, resultMessage = %s", tostring(MsgInfo.result), _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self.CompendiumManager:HandleFullRequestFailure(MsgInfo.result)
    if self.CompendiumAwardManager then
      self.CompendiumAwardManager:HandleFullRequestFailure(MsgInfo.result)
    end
    return
  end
  _SP.Logger.LogFormat("s_CSM_C_Compendium_NetWork:OnCompendiumDataGetRsp:Success")
  self.CompendiumManager:ReplaceCompendiumDataByNetWork(MsgInfo.compendium_list or {})
  if self.CompendiumAwardManager then
    self.CompendiumAwardManager:ReplaceClaimedAwardsByNetwork(MsgInfo.award_claimed or {})
  end
end

function s_CSM_C_Compendium_NetWork:OnCompendiumDataUpdateNtf(MsgInfo)
  if type(MsgInfo) ~= "table" or "table" ~= type(MsgInfo.compendium_list) then
    _SP.Logger.Log("s_CSM_C_Compendium_NetWork:OnCompendiumDataUpdateNtf MsgInfo.compendium_list is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_C_Compendium_NetWork:OnCompendiumDataUpdateNtf:Success")
  self:NotifyManagerUpdateCompendiumData(MsgInfo.compendium_list or {})
end

function s_CSM_C_Compendium_NetWork:RequestGetCompendiumData()
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    _SP.Logger.Log("s_CSM_C_Compendium_NetWork:RequestGetCompendiumData skipped outside network lifecycle")
    return false
  end
  if not self.CompendiumManager then
    _SP.Logger.LogError("s_CSM_C_Compendium_NetWork:RequestGetCompendiumData CompendiumManager is nil")
    return false
  end
  if not self.CompendiumAwardManager then
    _SP.Logger.LogError("s_CSM_C_Compendium_NetWork:RequestGetCompendiumData CompendiumAwardManager is nil")
    return false
  end
  _SP.Logger.Log("s_CSM_C_Compendium_NetWork:RequestGetCompendiumData")
  self.CompendiumManager:BeginFullRequest()
  self.CompendiumAwardManager:BeginFullRequest()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_COMPENDIUM_GET_DATA, {}, false)
  return true
end

function s_CSM_C_Compendium_NetWork:NotifyManagerUpdateCompendiumData(CompendiumList)
  if not self.CompendiumManager then
    _SP.Logger.LogError("s_CSM_C_Compendium_NetWork:NotifyManagerUpdateCompendiumData:CompendiumManager is nil")
    return
  end
  self.CompendiumManager:UpdateCompendiumDataByNetWork(CompendiumList or {})
end

function s_CSM_C_Compendium_NetWork:RequestClaimCompendiumAward(AwardID)
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    _SP.Logger.Log("s_CSM_C_Compendium_NetWork:RequestClaimCompendiumAward skipped outside network lifecycle")
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_COMPENDIUM_AWARD_CLAIM, {award_id = AwardID}, false)
  return true
end

function s_CSM_C_Compendium_NetWork:RequestClaimAllCompendiumAwards(CompendiumTypeId)
  if not self.ParentSubModule:IsCompendiumNetworkLifecycleEnabled() then
    _SP.Logger.Log("s_CSM_C_Compendium_NetWork:RequestClaimAllCompendiumAwards skipped outside network lifecycle")
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_COMPENDIUM_AWARD_CLAIM_ALL, {compendium_id = CompendiumTypeId}, false)
  return true
end

function s_CSM_C_Compendium_NetWork:OnCompendiumAwardClaimRsp(MsgInfo)
  if not self.CompendiumAwardManager or type(MsgInfo) ~= "table" then
    return
  end
  self.CompendiumAwardManager:HandleClaimAwardResponse(MsgInfo)
end

function s_CSM_C_Compendium_NetWork:OnCompendiumAwardClaimAllRsp(MsgInfo)
  if not self.CompendiumAwardManager or type(MsgInfo) ~= "table" then
    return
  end
  self.CompendiumAwardManager:HandleClaimAllAwardsResponse(MsgInfo)
end

function s_CSM_C_Compendium_NetWork:OnDisconnected()
  if self.CompendiumManager then
    self.CompendiumManager:OnDisconnected()
  end
  if self.CompendiumAwardManager then
    self.CompendiumAwardManager:OnDisconnected()
  end
end

function s_CSM_C_Compendium_NetWork:OnEstablished()
  if self.CompendiumManager then
    self.CompendiumManager:OnEstablished()
  end
end

return s_CSM_C_Compendium_NetWork
