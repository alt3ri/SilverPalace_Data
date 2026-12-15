local s_CSM_WPC_Credit = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProgressRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedCreditReward
local RefreshRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedCreditRefresh

function s_CSM_WPC_Credit:OnConstruct()
  self.OnWeeklyCreditDataChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WeeklyCreditDele = {}
  self.P_WPCreditAwardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPCreditAwardTable)
  self:RegisterWantedCreditMsgHandler()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
end

function s_CSM_WPC_Credit:OnInitialize()
end

function s_CSM_WPC_Credit:OnUnInitialize()
  self:UnRegisterWantedCreditMsgHandler()
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
end

function s_CSM_WPC_Credit:OnInitializeNetworkData(WaitingList)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    self:RequestWantedCreditInfo()
  end
end

function s_CSM_WPC_Credit:onEstablished()
  _SP.Logger.LogWithGFrameNumber("s_CSM_WPC_Credit:onEstablished")
  self:RequestWantedCreditInfo()
end

function s_CSM_WPC_Credit:onDisConnected()
end

function s_CSM_WPC_Credit:RequestWantedCreditInfo(WaitingList)
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. "RequestWantedCreditInfo")
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CREDIT_DATA, {}, false)
end

function s_CSM_WPC_Credit:RegisterOnWeeklyCreditDataChanged(luaobject, callback)
  local BindID = self.OnWeeklyCreditDataChanged:Register(luaobject, callback)
  return BindID
end

function s_CSM_WPC_Credit:UnRegisterOnWeeklyCreditDataChanged(BindID)
  self.OnWeeklyCreditDataChanged:UnRegister(BindID)
end

function s_CSM_WPC_Credit:UnRegisterAllOnWeeklyCreditDataChanged()
  for i, v in ipairs(self.WeeklyCreditDele) do
    self.OnWeeklyCreditDataChanged:UnRegister(v)
  end
  self.WeeklyCreditDele = nil
  self.OnWeeklyCreditDataChanged = nil
end

function s_CSM_WPC_Credit:GetPlayerWeeklyCredit()
  return self.WeeklyCredit
end

function s_CSM_WPC_Credit:GetPlayerWeeklyCreditMax()
  return self.WeeklyCreditMax
end

function s_CSM_WPC_Credit:InitDisplayableWeeklyCreditRewards()
  local P_WPCreditAwardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPCreditAwardTable)
  self.DisplayCreditReward = {}
  for index, value in pairs(P_WPCreditAwardTable) do
    if value.GroupID == self.CurCreditGroup then
      local CurCredit = value.Target
      if not self.DisplayCreditReward[CurCredit] then
        self.DisplayCreditReward[CurCredit] = {}
        self.DisplayCreditReward[CurCredit].AwardId = index
      end
      if not self.DisplayCreditReward[CurCredit].ItemInfo then
        self.DisplayCreditReward[CurCredit].ItemInfo = {}
      end
      for _, AwardInfo in pairs(value.Award) do
        local Array = _SP.SPUtil.split(AwardInfo, "=")
        local AwardInfo = {}
        AwardInfo.ItemID = tonumber(Array[1]) or 1
        AwardInfo.Num = tonumber(Array[2]) or 1
        self.DisplayCreditReward[CurCredit].ItemInfo[#self.DisplayCreditReward[CurCredit].ItemInfo + 1] = AwardInfo
      end
    end
  end
end

function s_CSM_WPC_Credit:GetWeeklyCreditRewards()
  local SafeCreditReward = {}
  for credit, info in pairs(self.DisplayCreditReward) do
    SafeCreditReward[credit] = {}
    SafeCreditReward[credit].AwardId = info.AwardId
    SafeCreditReward[credit].ItemInfo = {}
    for i, item in pairs(info.ItemInfo) do
      local newItem = {}
      newItem.ItemID = item.ItemID
      newItem.Num = item.Num
      SafeCreditReward[credit].ItemInfo[i] = newItem
    end
  end
  return SafeCreditReward
end

function s_CSM_WPC_Credit:GetCurrentWeeklyObtainableCredit()
  if not self.WeeklyCredit or not self.WeeklyCreditMax then
    return 0
  end
  return self.WeeklyCredit >= self.WeeklyCreditMax and 0 or self.WeeklyCreditMax - self.WeeklyCredit
end

function s_CSM_WPC_Credit:ResetWeeklyCreditData()
  self.LevelCreditMap = {}
  self.WeeklyCredit = 0
  self.WeeklyCreditDelta = 0
  self.WeeklyCreditMax = 0
  self.OnWeeklyCreditDataChanged:Broadcast()
end

function s_CSM_WPC_Credit:RegisterWantedCreditMsgHandler()
  if self.RecvWantedCreditClaimAll == nil then
    self.RecvWantedCreditClaimAll = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CREDIT_CLAIM_ALL.cmd, self, self.OnRecvWantedCreditClaimAll)
  end
  if nil == self.RecvWantedCreditData then
    self.RecvWantedCreditData = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CREDIT_DATA.cmd, self, self.OnRecvWantedCreditData)
  end
  if nil == self.RecvWantedCreditUpdateNtf then
    self.RecvWantedCreditUpdateNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_CREDIT_UPDATE_NTF.cmd, self, self.OnRecvWantedCreditUpdateNtf)
  end
end

function s_CSM_WPC_Credit:UnRegisterWantedCreditMsgHandler()
  if self.RecvWantedCreditClaimAll then
    _SP.NetWork:UnRegisterNetHandler(self.RecvWantedCreditClaimAll)
    self.RecvWantedCreditClaimAll = nil
  end
  if self.RecvWantedCreditData then
    _SP.NetWork:UnRegisterNetHandler(self.RecvWantedCreditData)
    self.RecvWantedCreditData = nil
  end
  if self.RecvWantedCreditUpdateNtf then
    _SP.NetWork:UnRegisterNetHandler(self.RecvWantedCreditUpdateNtf)
    self.RecvWantedCreditUpdateNtf = nil
  end
end

function s_CSM_WPC_Credit:OnRecvWantedCreditUpdateNtf(msgInfo)
  self.WeeklyCreditDelta = msgInfo.weekly_credit - (self.WeeklyCredit or 0)
  self.WeeklyCredit = msgInfo.weekly_credit
  self.WeeklyCreditMax = msgInfo.credit_max_week
  self.WeeeklyCriditAwardIds = {}
  if msgInfo.credit_claimed then
    for i, v in ipairs(msgInfo.credit_claimed) do
      self.WeeeklyCriditAwardIds[i] = v
    end
  end
  if msgInfo.credit_group_id and msgInfo.credit_group_id ~= self.CurCreditGroup then
    self.CurCreditGroup = msgInfo.credit_group_id
    self:InitDisplayableWeeklyCreditRewards()
  end
  self.OnWeeklyCreditDataChanged:Broadcast()
end

function s_CSM_WPC_Credit:OnRecvWantedCreditData(msgInfo)
  if 0 == msgInfo.result then
    self.WeeklyCredit = msgInfo.weekly_credit
    self.WeeklyCreditDelta = 0
    self.CurCreditGroup = msgInfo.credit_group_id
    self.WeeklyCreditMax = msgInfo.credit_max_week
    if not self.WeeeklyCriditAwardIds then
      self.WeeeklyCriditAwardIds = {}
    end
    self:InitDisplayableWeeklyCreditRewards()
    for i, v in ipairs(msgInfo.credit_claimed) do
      self.WeeeklyCriditAwardIds[i] = v
    end
    self.OnWeeklyCreditDataChanged:Broadcast()
  else
    _SP.Logger.LogError("s_CSM_WPC_Credit:OnRecvWantedCreditData msgInfo.result  = %q", _SP.NetWork:GetErrorMessage(msgInfo.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(msgInfo.result)
    end
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_WPC_Credit:GetWeeeklyCriditAwardIds()
  return self.WeeeklyCriditAwardIds
end

function s_CSM_WPC_Credit:OnReceiveAwardRedDotChange()
  if self:GetOtherSubModule("RedDotUI") then
    self:GetOtherSubModule("RedDotUI"):MarkStaticRedDotRead(ProgressRedDotType)
  end
end

function s_CSM_WPC_Credit:OnCreditRefreshRedDotChange()
  if self:GetOtherSubModule("RedDotUI") then
    self:GetOtherSubModule("RedDotUI"):MarkStaticRedDotRead(RefreshRedDotType)
  end
end

function s_CSM_WPC_Credit:OnRecvWantedCreditClaimAll(msgInfo)
  if 0 == msgInfo.result then
    if not self.WeeeklyCriditAwardIds then
      self.WeeeklyCriditAwardIds = {}
    end
    local IfHaveSame = false
    for i, v in ipairs(msgInfo.credit_claimed) do
      for i, Value in ipairs(self.WeeeklyCriditAwardIds) do
        if v == Value then
          IfHaveSame = true
          break
        end
      end
      if not IfHaveSame then
        self.WeeeklyCriditAwardIds[#self.WeeeklyCriditAwardIds + 1] = v
      end
    end
    self:OnReceiveAwardRedDotChange()
  else
    _SP.Logger.LogError("s_CSM_WPC_Credit:OnRecvWantedCreditClaimAll msgInfo.result  = %q", _SP.NetWork:GetErrorMessage(msgInfo.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(msgInfo.result)
    end
  end
  self.OnWeeklyCreditDataChanged:Broadcast()
end

function s_CSM_WPC_Credit:RequestAllWantedCreditReward()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_CREDIT_CLAIM_ALL, {}, false)
end

function s_CSM_WPC_Credit:GetWeeklyCreditItemId()
  if not self.P_WantedPosterConfig then
    self.P_WantedPosterConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterConfig)
    if not self.P_WantedPosterConfig then
      _SP.Logger.LogCfgError("P_WantedPosterConfig", nil, nil, "s_CSM_WPC_Credit:GetWeeklyCreditItemId P_WantedPosterConfig not found")
      return
    end
    if not self.P_WantedPosterConfig.CreditItemId then
      _SP.Logger.LogError("s_CSM_WPC_Credit:GetWeeklyCreditItemId  CreditItemId not found in P_WantedPosterConfig")
      return
    end
  end
  return self.P_WantedPosterConfig.CreditItemId
end

function s_CSM_WPC_Credit:IsWeeklyCreditReachMax()
  return self.WeeklyCredit < self.WeeklyCreditMax
end

function s_CSM_WPC_Credit:ShowClearRewardCredit(WantedPosterLevelId)
  local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, WantedPosterLevelId)
  if not EntryData then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", WantedPosterLevelId, nil, "s_CSM_WPC_Credit:ShowClearRewardCredit  WantedPosterLevelId: %d not found in P_WantedPosterConfig", WantedPosterLevelId)
    return
  end
  return EntryData.ScoreDisplay
end

function s_CSM_WPC_Credit:GetWeeklyRefreshCountdownText()
  local remain = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType(_SP.GameTimeClockSystem.RefreshType.Week, nil, 1910000247)
  return remain
end

function s_CSM_WPC_Credit:IsWeeklyCreditUnLock()
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterCredit)
end

return s_CSM_WPC_Credit
