local s_WP_A_AwardData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_A_AwardData:OnConstruct()
  self.Handler_Award = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_AWARD_DATA_RSP.cmd, self, self.OnRecv_WantedAward)
  self.Handler_AwardRefresh = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_AWARD_REFRESH_RSP.cmd, self, self.OnRecv_WantedAwardRefresh)
  self.Handler_AwardNTF = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_AWARD_NTF.cmd, self, self.OnRecv_WantedAward_NTF)
  self.IsDisConnected = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.Handler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.Handler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
  self.WPGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  self.TempAward = {}
end

function s_WP_A_AwardData:OnInitialize()
end

function s_WP_A_AwardData:OnActive(WaitingList)
  if self.WPGameplayModule ~= nil then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_AWARD_DATA_REQ, {
      wanted_id = self.WPGameplayModule:GetWPEntryID()
    }, false)
  end
end

function s_WP_A_AwardData:OnUnInitialize()
  if self.Handler_Award then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_Award)
    self.Handler_Award = nil
  end
  if self.Handler_AwardRefresh then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_AwardRefresh)
    self.Handler_AwardRefresh = nil
  end
  if self.Handler_AwardNTF then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_AwardNTF)
    self.Handler_AwardNTF = nil
  end
  if self.Handler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_NetDisConnected)
    self.Handler_NetDisConnected = nil
  end
  if self.Handler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_NetEstablished)
    self.Handler_NetEstablished = nil
  end
end

function s_WP_A_AwardData:onDisConnected()
  self.IsDisConnected = true
  self.ParentSubModule.Delegate_Award_CloseAll:Broadcast()
end

function s_WP_A_AwardData:onEstablished()
  if self.IsDisConnected and self.WPGameplayModule ~= nil then
    self.IsDisConnected = false
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_AWARD_DATA_REQ, {
      wanted_id = self.WPGameplayModule:GetWPEntryID()
    }, false)
  end
end

function s_WP_A_AwardData:Req_WantedAwardRefresh(awardUID, awardID)
  if self.WPGameplayModule ~= nil then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_AWARD_REFRESH_REQ, {
      wanted_id = self.WPGameplayModule:GetWPEntryID(),
      award_id = awardID,
      award_uid = awardUID
    }, true)
  end
end

function s_WP_A_AwardData:OnRecv_WantedAward(msg)
  if 0 ~= msg.result then
    _SP.Logger.Log("s_WP_A_AwardData:OnRecv_WantedAward result %s", tostring(msg.result))
    return
  end
  self:DispatchWPAward(msg.award_list)
end

function s_WP_A_AwardData:OnRecv_WantedAwardRefresh(msg)
  if 0 ~= msg.result then
    _SP.Logger.Log("s_WP_A_AwardData:OnRecv_WantedAwardRefresh result %s", tostring(msg.result))
    return
  end
  self:DispatchWPAward(msg.award_list)
end

function s_WP_A_AwardData:OnRecv_WantedAward_NTF(msg)
  self:DispatchWPAward(msg.award_list)
end

function s_WP_A_AwardData:DispatchWPAward(awardList)
  if nil ~= awardList then
    local WPAwardInfo = {}
    for _, awardData in ipairs(awardList) do
      local AwardInfo = {}
      AwardInfo.UID = awardData.uid
      AwardInfo.ID = awardData.id
      AwardInfo.Type = self:GetClientAwardType(awardData.type)
      AwardInfo.RefreshMax = awardData.refresh_max
      AwardInfo.RefreshNum = awardData.refresh_num
      AwardInfo.RefreshCurrency = awardData.refresh_currency
      AwardInfo.AwardIDList = _SP.SPUtil.clone(awardData.award_id, false)
      if nil == WPAwardInfo[AwardInfo.Type] then
        WPAwardInfo[AwardInfo.Type] = {}
      end
      table.insert(WPAwardInfo[AwardInfo.Type], AwardInfo)
    end
    local AWardClientType = _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType
    for AwardType, AwardInfoList in pairs(WPAwardInfo) do
      if AwardType == AWardClientType.Bless then
        _SP.Logger.Log("s_WP_A_AwardData:RequestGetAwardFor3Choose1, Blessing")
        local BlessingModule = self:GetOtherSubModule("Blessing")
        if BlessingModule then
          BlessingModule:DispatchNewBlessEvent(AwardInfoList)
        end
      elseif AwardType == AWardClientType.Relic then
        _SP.Logger.Log("s_WP_A_AwardData:RequestGetAwardFor3Choose1, Relic")
        local RelicModule = self:GetOtherSubModule("Relic")
        if RelicModule then
          RelicModule:DispatchNewRelicEvent(AwardInfoList)
        end
      elseif AwardType == AWardClientType.Creature then
        _SP.Logger.Log("s_WP_A_AwardData:RequestGetAwardFor3Choose1, Creature")
        local CreatureModule = self:GetOtherSubModule("WantedPosterCreature")
        if CreatureModule then
          CreatureModule:DispatchWPCreatureSelection(AwardInfoList)
        end
      elseif AwardType == AWardClientType.Gem then
        _SP.Logger.Log("s_WP_A_AwardData:RequestGetAwardFor3Choose1, Gem")
        local GemModule = self:GetOtherSubModule("WantedPosterGemSystem")
        if GemModule then
          GemModule:DispatchNewGemSelectEvent(AwardInfoList)
        end
      else
        _SP.Logger.LogWarn("s_WP_A_AwardData:RequestGetAwardFor3Choose1, Invalid award type, type: %d", AwardType)
      end
    end
  end
end

function s_WP_A_AwardData:GetClientAwardType(serverType)
  local E3Choose1AwardType = self.SubModuleConfig.E3Choose1AwardType
  if serverType == E3Choose1AwardType.Blessing then
    return _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless
  elseif serverType == E3Choose1AwardType.Relic then
    return _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Relic
  elseif serverType == E3Choose1AwardType.Creature then
    return _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Creature
  elseif serverType == E3Choose1AwardType.Gem then
    return _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Gem
  end
  return 0
end

return s_WP_A_AwardData
