local s_WP_R_Relic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_R_Relic:OnConstruct()
  self.RelicTable_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable)
  self.WantedPosterEffectTable_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterEffect)
  self.BattleEffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBattleEffect)
  self.RelicList = {}
  self.BattleEffect = {}
  self.Handle_Relic_Ntf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_RELICS_NTF.cmd, self, self.OnRelicData_Ntf)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.Handle_NetEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_WP_R_Relic:OnInitializeNetworkData()
  self.Handle_Relic_Rsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_RELICS_RES.cmd, self, self.OnRelic_Rsp)
  self.Handle_ChooseAward_Rsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CHOOSE_AWARD.cmd, self, self.OnChooseAward_Rsp)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_RELICS_REQ, {}, false)
end

function s_WP_R_Relic:OnInitialize()
  self.CurRelicRewardInfo = {}
end

function s_WP_R_Relic:OnUnInitialize()
  self.CurRelicRewardInfo = nil
  if self.Handle_Relic_Rsp then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_Relic_Rsp)
    self.Handle_Relic_Rsp = nil
  end
  if self.Handle_Relic_Ntf then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_Relic_Ntf)
    self.Handle_Relic_Ntf = nil
  end
  if self.Handle_ChooseAward_Rsp then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_ChooseAward_Rsp)
    self.Handle_ChooseAward_Rsp = nil
  end
  if self.Handle_NetEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_NetEstablish)
    self.Handle_NetEstablish = nil
  end
end

function s_WP_R_Relic:SendRelicSelect_Req(RewardID, RelicID)
  local CurRelicInfo = self.CurRelicRewardInfo[RewardID]
  if nil == CurRelicInfo then
    return false
  end
  local FindID = false
  for _, value in pairs(CurRelicInfo.AwardIDList) do
    if value == RelicID then
      FindID = true
      break
    end
  end
  if not FindID then
    return false
  end
  local ReqBody = {step_award_id = RewardID, award = RelicID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CHOOSE_AWARD, ReqBody, true)
  return true
end

function s_WP_R_Relic:OnRelic_Rsp(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_R_Relic:OnRelic_Rsp result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(msg.result)
    end
    return
  end
  self.RelicList = {}
  for _, RelicID in pairs(msg.relics_ids) do
    local SingleRelicData = {}
    SingleRelicData.RelicID = RelicID
    if self.RelicTable_P then
      local RelicConfigData = self.RelicTable_P[RelicID]
      if RelicConfigData.Quality then
        SingleRelicData.Quality = RelicConfigData.Quality
      end
    end
    table.insert(self.RelicList, SingleRelicData)
  end
  self:SortRelicList()
  self:UpdateBattleEffect()
end

function s_WP_R_Relic:OnRelicData_Ntf(msg)
  if msg.relics_ids then
    for _, RelicID in pairs(msg.relics_ids) do
      local SingleRelicData = {}
      SingleRelicData.RelicID = RelicID
      if self.RelicTable_P then
        local RelicConfigData = self.RelicTable_P[RelicID]
        if RelicConfigData.Quality then
          SingleRelicData.Quality = RelicConfigData.Quality
        end
      end
      table.insert(self.RelicList, SingleRelicData)
    end
    self:SortRelicList()
    if msg.type == _SP.DataManager.DataEnumTypeConfig.EWantedAwardType.AddRelicRandom then
      self.ParentSubModule.Delegate_RelicDataUpdated:Broadcast(msg.relics_ids, msg.type)
    end
    self:UpdateBattleEffect()
  end
end

function s_WP_R_Relic:OnChooseAward_Rsp(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_R_Relic:OnChooseAward_Rsp result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(msg.result)
    end
    return
  end
  local bDataChange = false
  for id, _ in pairs(self.CurRelicRewardInfo) do
    if id == msg.step_award_id then
      self.CurRelicRewardInfo[id] = nil
      bDataChange = true
    end
  end
  if bDataChange then
    self.ParentSubModule.Delegate_RelicSelectedSucceeded:Broadcast(msg.finish)
  end
end

function s_WP_R_Relic:GetRelicList()
  return self.RelicList
end

function s_WP_R_Relic:GetCurRelicRewardInfo()
  return self.CurRelicRewardInfo
end

function s_WP_R_Relic:GetRelicQualityByConfigID(RelicConfigID)
  if self.RelicTable_P then
    local RelicConfigData = self.RelicTable_P[RelicConfigID]
    if RelicConfigData.Quality then
      return RelicConfigData.Quality
    end
  end
  _SP.Logger.LogFormat("s_WP_R_Relic:GetRelicQualityByConfigID --- Invalid ID: %d", RelicConfigID)
  return -1
end

function s_WP_R_Relic:SortRelicList()
  table.sort(self.RelicList, function(a, b)
    if a.Quality ~= b.Quality then
      return a.Quality > b.Quality
    else
      return a.RelicID < b.RelicID
    end
  end)
end

function s_WP_R_Relic:Event_NewRelic(EventRelicInfo)
  if nil == EventRelicInfo then
    return
  end
  self.CurRelicRewardInfo = {}
  for _, RelicInfo in pairs(EventRelicInfo) do
    self.CurRelicRewardInfo[RelicInfo.ID] = RelicInfo
  end
  if nil ~= EventRelicInfo[1] then
    self.ParentSubModule.Delegate_ChooseRelic:Broadcast(EventRelicInfo[1])
  else
    _SP.Logger.LogError("s_WP_R_Relic:Event_NewRelic EventRelicInfo")
  end
end

function s_WP_R_Relic:GetTargetRelicAffix(TargetList)
  local WP_BattleEffectAffix = self:GetOtherSubModule("WantedPosterBattleEffect")
  local AffixList = {}
  if WP_BattleEffectAffix then
    AffixList = WP_BattleEffectAffix:GetBattleEffectAffix(TargetList, self.BattleEffect)
  end
  return AffixList
end

function s_WP_R_Relic:UpdateBattleEffect()
  self.BattleEffect = {}
  for _, SingleRelic in pairs(self.RelicList) do
    local RelicEffectArr = self.RelicTable_P[SingleRelic.RelicID].RelicEffect
    if RelicEffectArr then
      for _, EffectID in pairs(RelicEffectArr) do
        local EffectInfo = self.WantedPosterEffectTable_P[EffectID]
        if EffectInfo and EffectInfo.EffectType == _SP.DataManager.DataEnumTypeConfig.EWantedPosterEffectType.AddBattleEffect then
          local EffectParamArr = _SP.SPUtil.split(EffectInfo.EffectParam, "#")
          if nil ~= EffectParamArr then
            for _, SingleEffect in pairs(EffectParamArr) do
              table.insert(self.BattleEffect, math.tointeger(SingleEffect))
            end
          end
        end
      end
    end
  end
end

function s_WP_R_Relic:OnEstablish()
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule and WantedPosterGameplayModule:HasSettlementFinished() == true then
    _SP.Logger.Log("s_WP_R_Relic:OnEstablish: WantedPosterGameplay settlement finished, return.")
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_RELICS_REQ, {}, false)
end

return s_WP_R_Relic
