local s_WP_B_Blessing = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_B_Blessing:OnConstruct()
  self.BlessingTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable)
  self.BlessingTable_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable)
  self.BlessBondTable_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable)
  self.BattleEffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBattleEffect)
  self.CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.BlessDetailData = {}
  self.BondDetailData = {}
  self.CurSelectedBlessID = {}
  self.IsDisConnected = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
  self.Handler_BlessBondInfoLock = false
  self.Handler_BlessRewardLock = false
  self.Handler_BlessBondInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BLESS_BOND_RES.cmd, self, self.recv_WP_BlessBondInfo)
  self.Handler_BlessReward = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CHOOSE_AWARD.cmd, self, self.recv_WP_BlessReward)
  self.Handler_BlessDataNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BLESS_NTF.cmd, self, self.recv_WP_BlessDataNtf)
  self.Handler_BondDataNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BOND_NTF.cmd, self, self.recv_WP_BondDataNtf)
end

function s_WP_B_Blessing:OnInitializeNetworkData()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_BLESS_BOND_REQ, {}, false)
end

function s_WP_B_Blessing:OnInitialize()
  self.CurBlessRewardInfo = {}
end

function s_WP_B_Blessing:OnUnInitialize()
  self.Handler_BlessBondInfoLock = false
  self.Handler_BlessRewardLock = false
  if self.Handler_BlessBondInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_BlessBondInfo)
    self.Handler_BlessBondInfo = nil
  end
  if self.Handler_BlessReward then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_BlessReward)
    self.Handler_BlessReward = nil
  end
  if self.Handler_BlessDataNtf then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_BlessDataNtf)
    self.Handler_BlessDataNtf = nil
  end
  if self.Handler_BondDataNtf then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_BondDataNtf)
    self.Handler_BondDataNtf = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.ReqBlessingInfo = nil
  self.ReqBlessBondInfo = nil
  self.CurBlessRewardInfo = nil
end

function s_WP_B_Blessing:GetBlessInfo()
  return self.BlessDetailData
end

function s_WP_B_Blessing:GetBondInfo()
  return self.BondDetailData
end

function s_WP_B_Blessing:Event_NewBlessing(EventBlessInfo)
  if nil == EventBlessInfo then
    return
  end
  self.CurBlessRewardInfo = {}
  for _, blessInfo in pairs(EventBlessInfo) do
    self.CurBlessRewardInfo[blessInfo.ID] = blessInfo
    _SP.Logger.Log("s_WP_B_Blessing:Event_NewBlessing ID = %s", tostring(blessInfo.ID))
  end
  if nil ~= EventBlessInfo[1] then
    self.ParentSubModule.Delegate_ChooseBlessing:Broadcast(EventBlessInfo[1])
  else
    _SP.Logger.LogError("s_WP_B_Blessing:Event_NewBlessing EventBlessInfo Error.")
  end
end

function s_WP_B_Blessing:GetCurBlessRewardInfo()
  return self.CurBlessRewardInfo
end

function s_WP_B_Blessing:Req_ConfirmBlessingSelect(rewardID, blessID)
  if self.Handler_BlessRewardLock then
    return false
  end
  _SP.Logger.Log("s_WP_B_Blessing:Req_ConfirmBlessingSelect ID = %s", tostring(blessID))
  local curBlessInfo = self.CurBlessRewardInfo[rewardID]
  if nil == curBlessInfo then
    _SP.Logger.Log("s_WP_B_Blessing:Req_ConfirmBlessingSelect ID not find.")
    return false
  end
  local findID = false
  for _, value in pairs(curBlessInfo.AwardIDList) do
    if value == blessID then
      findID = true
      break
    end
  end
  if not findID then
    _SP.Logger.Log("s_WP_B_Blessing:Req_ConfirmBlessingSelect bless not find.")
    return false
  end
  local reqBody = {step_award_id = rewardID, award = blessID}
  self.Handler_BlessRewardLock = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CHOOSE_AWARD, reqBody, false)
  _SP.Logger.Log("s_WP_B_Blessing:Req_ConfirmBlessingSelect send success.")
  return true
end

function s_WP_B_Blessing:recv_WP_BlessBondInfo(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_B_Blessing:recv_WP_BlessBondInfo result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  self.BlessDetailData = msg.bless_ids
  _SP.Logger.Log("[WantedPosterBlessing] recv Bless Info = " .. self:TableToStringOneLine(self.BlessDetailData))
  self.BondDetailData = {}
  for _, bondInfo in pairs(msg.bonds) do
    if bondInfo then
      local curLevel = self:GetBondLevel(bondInfo)
      self.BondDetailData[bondInfo.id] = {
        BondID = bondInfo.id,
        BondPoint = bondInfo.point,
        BondLevel = curLevel
      }
      _SP.Logger.Log("[WantedPosterBlessing] recv BondInfo[" .. bondInfo.id .. "] = " .. self:TableToStringOneLine(self.BondDetailData[bondInfo.id]))
    end
  end
end

function s_WP_B_Blessing:recv_WP_BlessReward(msg)
  self.Handler_BlessRewardLock = false
  _SP.Logger.Log("s_WP_B_Blessing:recv_WP_BlessReward .")
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_B_Blessing:recv_WP_BlessReward result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  local dataChange = false
  if 0 == msg.result then
    for id, _ in pairs(self.CurBlessRewardInfo) do
      if id == msg.step_award_id then
        self.CurBlessRewardInfo[id] = nil
        dataChange = true
        _SP.Logger.Log("s_WP_B_Blessing:recv_WP_BlessReward ID = %s", tostring(id))
      end
    end
  end
  if dataChange then
    _SP.Logger.Log("s_WP_B_Blessing:recv_WP_BlessReward dataChange")
    self.ParentSubModule.Delegate_BlessSelectedSuccessed:Broadcast(msg.finish)
  end
end

function s_WP_B_Blessing:recv_WP_BlessDataNtf(msg)
  local wantedPostAwardEnum = _SP.DataManager.DataEnumTypeConfig.EWantedAwardType
  if msg.type == wantedPostAwardEnum.AddBlessSelect or msg.type == wantedPostAwardEnum.AddBlessRandom then
    for _, blessID in pairs(msg.bless_ids) do
      table.insert(self.BlessDetailData, blessID)
    end
    if msg.type == wantedPostAwardEnum.AddBlessRandom then
      self.ParentSubModule.Delegate_BlessDataUpdated:Broadcast(msg.bless_ids)
    end
    _SP.Logger.Log("[WantedPosterBlessing] recv Bless Ntf = " .. self:TableToStringOneLine(self.BlessDetailData))
  end
end

function s_WP_B_Blessing:recv_WP_BondDataNtf(msg)
  local levelupBondMap = {}
  for _, bondInfo in pairs(msg.bonds) do
    local newBondLevel = self:GetBondLevel(bondInfo)
    local curBondInfo = self.BondDetailData[bondInfo.id]
    if curBondInfo then
      if newBondLevel > curBondInfo.BondLevel then
        curBondInfo.BondLevel = newBondLevel
        levelupBondMap[bondInfo.id] = newBondLevel
      end
      curBondInfo.BondPoint = bondInfo.point
    else
      self.BondDetailData[bondInfo.id] = {
        BondID = bondInfo.id,
        BondPoint = bondInfo.point,
        BondLevel = newBondLevel
      }
      if newBondLevel >= 1 then
        levelupBondMap[bondInfo.id] = newBondLevel
      end
    end
    _SP.Logger.Log("[WantedPosterBlessing] recv Bond Ntf = " .. self:TableToStringOneLine(self.BondDetailData))
  end
  local levelupBond = {}
  for bondID, level in pairs(levelupBondMap) do
    table.insert(levelupBond, {Level = level, BondID = bondID})
  end
  table.sort(levelupBond, function(a, b)
    if a.Level == b.Level then
      return a.BondID < b.BondID
    else
      return a.Level > b.Level
    end
  end)
  for _, bondInfo in ipairs(levelupBond) do
    self.ParentSubModule.Delegate_BondLevelUp:Broadcast(bondInfo.BondID, bondInfo.Level)
  end
end

function s_WP_B_Blessing:GetBondLevel(bondData)
  local curLevel = 0
  if self.BlessBondTable_P[bondData.id] == nil then
    return curLevel
  end
  for level, Point in pairs(self.BlessBondTable_P[bondData.id].Bond or {}) do
    curLevel = Point <= bondData.point and level or curLevel
  end
  return curLevel
end

function s_WP_B_Blessing:onDisConnected()
  self.IsDisConnected = true
end

function s_WP_B_Blessing:onEstablished()
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule and WantedPosterGameplayModule:HasSettlementFinished() == true then
    _SP.Logger.Log("s_WP_B_Blessing: s_WP_B_Blessing:onEstablished: WantedPosterGameplay settlement finished, return.")
    return
  end
  if self.IsDisConnected then
    self.IsDisConnected = false
    self.Handler_BlessBondInfoLock = false
    self.Handler_BlessRewardLock = false
    self:OnInitializeNetworkData()
  end
end

function s_WP_B_Blessing:TableToStringOneLine(t, maxDepth, depth, visited)
  maxDepth = maxDepth or 5
  depth = depth or 1
  visited = visited or {}
  if visited[t] then
    return "[CyclicRef]"
  end
  visited[t] = true
  local keys = {}
  for k in pairs(t) do
    table.insert(keys, k)
  end
  table.sort(keys, function(a, b)
    return tostring(a) < tostring(b)
  end)
  local parts = {}
  for _, k in ipairs(keys) do
    local v = t[k]
    if "table" == type(v) then
      if maxDepth < depth then
        table.insert(parts, string.format("%s: [MaxDepth]", tostring(k)))
      else
        table.insert(parts, string.format("%s: {%s}", tostring(k), self:TableToStringOneLine(v, maxDepth, depth + 1, visited)))
      end
    else
      table.insert(parts, string.format("%s: %s", tostring(k), tostring(v)))
    end
  end
  return table.concat(parts, ", ")
end

function s_WP_B_Blessing:PopErrorCode(errorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(errorCode)
  end
end

return s_WP_B_Blessing
