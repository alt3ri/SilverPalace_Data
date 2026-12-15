local s_CSM_G_Gacha = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_G_Gacha:OnConstruct()
  self.bFirstGacha = false
  self.bFirstMultiGacha = false
  self.bSendDoGacha = false
  self.LastDrawCount = 0
  self.PoolList = {}
  self.PoolMap = {}
  self.PendingRebateClaim = nil
  self.PendingSelfSelectClaim = nil
  self.OnRecvPoolListDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRecvDoGachaResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPoolDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGachaInterruptedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGachaRebateClaimDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGachaSelfSelectClaimDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NetHandlerGetPoolList = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_Get_Pool_Info_Ack.cmd, self, self._OnRecvPoolList)
  self.NetHandlerDoGachaResult = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_Gacha_Result.cmd, self, self._OnRecvDoGachaResult)
  self.NetHandlerBagFullNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_BAG_FULL_NTF.cmd, self, self._OnRecvBagFullNtf)
  self.NetHandlerRebateClaimRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GACHA_REBATE_CLAIM_RSP.cmd, self, self._OnRecvRebateClaimRsp)
  self.NetHandlerSelfSelectClaimRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GACHA_SELF_SELECT_CLAIM_RSP.cmd, self, self._OnRecvSelfSelectClaimRsp)
end

function s_CSM_G_Gacha:OnInitialize()
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:OnInitialize PlayerDetailDataModule is nil")
  end
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:OnInitialize ItemTableReader is nil")
  end
end

function s_CSM_G_Gacha:OnUnInitialize()
  self:_ClearData()
  if self.NetHandlerGetPoolList then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerGetPoolList)
    self.NetHandlerGetPoolList = nil
  end
  if self.NetHandlerDoGachaResult then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerDoGachaResult)
    self.NetHandlerDoGachaResult = nil
  end
  if self.NetHandlerBagFullNtf then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerBagFullNtf)
    self.NetHandlerBagFullNtf = nil
  end
  if self.NetHandlerRebateClaimRsp then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerRebateClaimRsp)
    self.NetHandlerRebateClaimRsp = nil
  end
  if self.NetHandlerSelfSelectClaimRsp then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerSelfSelectClaimRsp)
    self.NetHandlerSelfSelectClaimRsp = nil
  end
  if self.OnRecvPoolListDelegate then
    self.OnRecvPoolListDelegate:RemoveAll()
  end
  if self.OnRecvDoGachaResultDelegate then
    self.OnRecvDoGachaResultDelegate:RemoveAll()
  end
  if self.OnPoolDataUpdateDelegate then
    self.OnPoolDataUpdateDelegate:RemoveAll()
  end
  if self.OnGachaInterruptedDelegate then
    self.OnGachaInterruptedDelegate:RemoveAll()
  end
  if self.OnGachaRebateClaimDelegate then
    self.OnGachaRebateClaimDelegate:RemoveAll()
  end
  if self.OnGachaSelfSelectClaimDelegate then
    self.OnGachaSelfSelectClaimDelegate:RemoveAll()
  end
end

function s_CSM_G_Gacha:_ReqGetPoolList()
  local MsgBody = {}
  local bLocalMode = false
  local MsgResp
  _SP.Logger.Log("[Gacha] s_CSM_G_Gacha:_ReqGetPoolList C->S")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_Get_Pool_Info_Req, MsgBody, false, bLocalMode, MsgResp)
  return true
end

function s_CSM_G_Gacha:_OnRecvPoolList(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvPoolList result = %d , error = %s", Msg.result, _SP.NetWork:GetErrorMessage(Msg.result))
    self:_ShowErrorCodeToast(Msg.result)
    return
  end
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:_OnRecvPoolList S->C result = %d", Msg.result)
  self:_HandlePoolList(Msg)
end

function s_CSM_G_Gacha:_ReqDoGacha(PoolID, DrawCount)
  PoolID = tonumber(PoolID) or 0
  DrawCount = tonumber(DrawCount) or 0
  if PoolID <= 0 or DrawCount <= 0 then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_ReqDoGacha PoolID:%d or DrawCount:%d is invalid", PoolID, DrawCount)
    return false
  end
  local GachaPoolData = self:_GetGachaPoolDataRef(PoolID)
  if not GachaPoolData then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_ReqDoGacha cant find PoolData PoolID: %d", PoolID)
    return false
  end
  if self.bSendDoGacha then
    _SP.Logger.LogWarn("[Gacha] s_CSM_G_Gacha:_ReqDoGacha C->S already send do gacha request, continue with network send lock")
  end
  local ActionID = _SP.TrackSystem:GetActionID("Gacha") or 0
  local MsgBody = {
    pool_id = PoolID,
    is_mult = DrawCount > 1,
    action_id = ActionID
  }
  local bLocalMode = false
  local MsgResp
  self.LastDrawCount = DrawCount
  self.bSendDoGacha = true
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:_ReqDoGacha C->S PoolID:%d, Count:%d, ActionID:%d", PoolID, DrawCount, ActionID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_Do_Gacha_Req, MsgBody, true, bLocalMode, MsgResp)
  return true
end

function s_CSM_G_Gacha:_OnRecvDoGachaResult(Msg)
  self.bSendDoGacha = false
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvDoGachaResult result = %d , error = %s", Msg.result, _SP.NetWork:GetErrorMessage(Msg.result))
    self.LastDrawCount = 0
    self:_ShowErrorCodeToast(Msg.result)
    self.OnGachaInterruptedDelegate:Broadcast()
    return
  end
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:_OnRecvDoGachaResult S->C result = %d", Msg.result)
  self:_HandleDoGachaResult(Msg)
end

function s_CSM_G_Gacha:_OnRecvBagFullNtf(Msg)
  if not Msg then
    return
  end
  if not self.bSendDoGacha then
    return
  end
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:_OnRecvBagFullNtf bag full interrupt, result=%d, item_id=%d", Msg.result or -1, Msg.item_id or -1)
  self.bSendDoGacha = false
  self.LastDrawCount = 0
  self.OnGachaInterruptedDelegate:Broadcast()
end

function s_CSM_G_Gacha:_OnRecvStartPerformGacha()
  _SP.Logger.Log("[Gacha] s_CSM_G_Gacha:_OnStartPerformGacha")
end

function s_CSM_G_Gacha:_OnRecvEndPerformGacha()
  _SP.Logger.Log("[Gacha] s_CSM_G_Gacha:_OnEndPerformGacha")
end

function s_CSM_G_Gacha:_ClearData()
  self.bFirstGacha = false
  self.bFirstMultiGacha = false
  self.bSendDoGacha = false
  self.LastDrawCount = 0
  self.PoolList = {}
  self.PoolMap = {}
  self.PendingRebateClaim = nil
  self.PendingSelfSelectClaim = nil
end

function s_CSM_G_Gacha:_OnRecvRebateClaimRsp(Msg)
  if not Msg then
    return
  end
  local Pending = self.PendingRebateClaim
  self.PendingRebateClaim = nil
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvRebateClaimRsp result = %d , error = %s", Msg.result, _SP.NetWork:GetErrorMessage(Msg.result))
    self:_ShowErrorCodeToast(Msg.result)
    self.OnGachaRebateClaimDelegate:Broadcast(nil, false)
    return
  end
  if not Pending or not Pending.PoolID then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvRebateClaimRsp success but Pending lost, ignore and no guess PoolID")
    return
  end
  local PoolData = self:_GetGachaPoolDataRef(Pending.PoolID)
  if not PoolData then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvRebateClaimRsp PoolData is nil PoolID: %d", Pending.PoolID)
    return
  end
  PoolData.TakeRebateMaxDraws = math.max(PoolData.TakeRebateMaxDraws or 0, Pending.CountTrigger)
  self.OnPoolDataUpdateDelegate:Broadcast(PoolData.PoolID)
  self.OnGachaRebateClaimDelegate:Broadcast(PoolData.PoolID, true, Pending.CountTrigger)
end

function s_CSM_G_Gacha:_OnRecvSelfSelectClaimRsp(Msg)
  if not Msg then
    return
  end
  local Pending = self.PendingSelfSelectClaim
  self.PendingSelfSelectClaim = nil
  if 0 ~= Msg.result then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvSelfSelectClaimRsp result = %d , error = %s", Msg.result, _SP.NetWork:GetErrorMessage(Msg.result))
    self:_ShowErrorCodeToast(Msg.result)
    self.OnGachaSelfSelectClaimDelegate:Broadcast(nil, false)
    return
  end
  if not Pending or not Pending.PoolID then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvSelfSelectClaimRsp success but Pending lost, ignore and no guess PoolID")
    return
  end
  local PoolData = self:_GetGachaPoolDataRef(Pending.PoolID)
  if not PoolData then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_OnRecvSelfSelectClaimRsp PoolData is nil PoolID: %d", Pending.PoolID)
    return
  end
  PoolData.IsTakeSelfSelectReward = true
  self.OnPoolDataUpdateDelegate:Broadcast(PoolData.PoolID)
  self.OnGachaSelfSelectClaimDelegate:Broadcast(PoolData.PoolID, true, Pending.SelectedItemID)
end

function s_CSM_G_Gacha:_ShowErrorCodeToast(ErrorCode, ...)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(ErrorCode, ...)
  end
end

function s_CSM_G_Gacha:_GetGachaPoolDataRef(PoolID)
  return self.PoolMap[PoolID]
end

function s_CSM_G_Gacha:_HasEnoughCurrencyCost(GachaPoolData, CurrencyCost)
  local CurrencyIDs = GachaPoolData.CurrencyIDs
  if type(CurrencyIDs) ~= "table" or 0 == #CurrencyIDs then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_HasEnoughCurrencyCost currency list is empty PoolID:%d", GachaPoolData.PoolID)
    return false
  end
  local RemainingCost = CurrencyCost
  local CheckedItemIDs = {}
  local bHasValidItemID = false
  for _, CurrencyID in ipairs(CurrencyIDs) do
    CurrencyID = tonumber(CurrencyID) or 0
    if CurrencyID <= 0 then
      _SP.Logger.LogWarn("[Gacha] s_CSM_G_Gacha:_HasEnoughCurrencyCost invalid CurrencyID PoolID:%d, CurrencyID:%d", GachaPoolData.PoolID, CurrencyID)
    elseif CheckedItemIDs[CurrencyID] then
      _SP.Logger.LogWarn("[Gacha] s_CSM_G_Gacha:_HasEnoughCurrencyCost duplicate CurrencyID PoolID:%d, CurrencyID:%d", GachaPoolData.PoolID, CurrencyID)
    else
      bHasValidItemID = true
      CheckedItemIDs[CurrencyID] = true
      local ItemCount = math.max(tonumber(self.PlayerDetailDataModule:GetItemCount(CurrencyID)) or 0, 0)
      RemainingCost = math.max(RemainingCost - ItemCount, 0)
      if 0 == RemainingCost then
        return true
      end
    end
  end
  if not bHasValidItemID then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_HasEnoughCurrencyCost has no valid CurrencyID PoolID:%d", GachaPoolData.PoolID)
  end
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:_HasEnoughCurrencyCost cost NOT enough PoolID:%d, CurrencyCost:%d, RemainingCost:%d", GachaPoolData.PoolID, CurrencyCost, RemainingCost)
  return false
end

function s_CSM_G_Gacha:_UpdatePoolData(MsgGachaPoolInfo, GachaPoolData, bTriggerDelegate, bPrintLog)
  if not MsgGachaPoolInfo or type(MsgGachaPoolInfo) ~= "table" then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:UpdatePoolData MsgGachaPoolInfo is nil or not a table")
    return
  end
  if not GachaPoolData or type(GachaPoolData) ~= "table" then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:UpdatePoolData GachaPoolData is nil or not a table")
    return
  end
  GachaPoolData:UpdateByProto(MsgGachaPoolInfo, self.ItemTableReader)
  local C_GachaTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, GachaPoolData.PoolID)
  GachaPoolData:UpdateRebateConfigByConfig(C_GachaTableRow)
  if bTriggerDelegate then
    self.OnPoolDataUpdateDelegate:Broadcast(GachaPoolData.PoolID)
  end
  if bPrintLog then
    self:_PrintPoolData(GachaPoolData)
  end
end

function s_CSM_G_Gacha:_PrintPoolData(GachaPoolData)
  if not GachaPoolData or type(GachaPoolData) ~= "table" then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_PrintPoolData PoolData is nil or not a table")
    return
  end
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:_PrintPoolData PoolID:%d, bValid:%s, CurrencyID:%d, MoneyType:%d, SingleCost:%d, MultiCost:%d, StartTime:%d, EndTime:%d, DailyDrawLimit:%d, SSRDrawLeft:%d, SSRGuaranteedDrawLeft:%d, DisplaySSRDrawLeft:%d, AccumulateDrawCount:%d, TakeRebateMaxDraws:%d, MaxDrawCount:%d, TakeSelfSelectDraws:%d", GachaPoolData.PoolID, tostring(GachaPoolData.bValid), GachaPoolData.CurrencyID, GachaPoolData.MoneyType, GachaPoolData.SingleCost, GachaPoolData.MultiCost, GachaPoolData.StartTime, GachaPoolData.EndTime, GachaPoolData.DailyDrawLimit, GachaPoolData.SSRDrawLeft, GachaPoolData.SSRGuaranteedDrawLeft, GachaPoolData.DisplaySSRDrawLeft, GachaPoolData.AccumulateDrawCount, GachaPoolData.TakeRebateMaxDraws, GachaPoolData.MaxDrawCount, GachaPoolData.TakeSelfSelectDraws)
end

function s_CSM_G_Gacha:_HandlePoolList(Msg)
  if not Msg or type(Msg) ~= "table" then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_HandlePoolList Msg is nil or not a table")
    return
  end
  local NewPoolList = {}
  local NewPoolMap = {}
  for _, GachaPoolInfo in pairs(Msg.pool_info) do
    local GachaPoolData = self.ParentSubModule.SubModuleConfig.GachaPoolDataClass:New()
    self:_UpdatePoolData(GachaPoolInfo, GachaPoolData, false, true)
    NewPoolList[#NewPoolList + 1] = GachaPoolData
    NewPoolMap[GachaPoolData.PoolID] = GachaPoolData
  end
  self.PoolList = NewPoolList
  self.PoolMap = NewPoolMap
  self.bFirstGacha = Msg.is_first_gacha
  self.bFirstMultiGacha = Msg.is_first_mult
  self.OnRecvPoolListDelegate:Broadcast()
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:_HandlePoolList PoolList: %d isFirstGacha:%s bFirstMultiGacha:%s", _SP.SPUtil.CountTableNum(self.PoolList), tostring(self.bFirstGacha), tostring(self.bFirstMultiGacha))
end

function s_CSM_G_Gacha:_HandleDoGachaResult(Msg)
  if not Msg or type(Msg) ~= "table" then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_HandleDoGachaResult Msg is nil or not a table")
    return
  end
  local bRequestedCalibration = false
  for _, GachaPoolInfo in pairs(Msg.pool_info) do
    local PoolData = self:_GetGachaPoolDataRef(GachaPoolInfo.pool_id)
    if PoolData then
      self:_UpdatePoolData(GachaPoolInfo, PoolData, true, true)
    else
      _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:_HandleDoGachaResult PoolData is nil PoolID: %d", GachaPoolInfo.pool_id)
      if not bRequestedCalibration then
        bRequestedCalibration = true
        self:_ReqGetPoolList()
      end
    end
  end
  self.OnRecvDoGachaResultDelegate:Broadcast()
end

function s_CSM_G_Gacha:RegisterOnRecvPoolListDelegate(LuaObject, Callback, ...)
  return self.OnRecvPoolListDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_G_Gacha:UnRegisterOnRecvPoolListDelegate(BindID)
  return self.OnRecvPoolListDelegate:UnRegister(BindID)
end

function s_CSM_G_Gacha:RegisterOnRecvDoGachaResultDelegate(LuaObject, Callback, ...)
  return self.OnRecvDoGachaResultDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_G_Gacha:UnRegisterOnRecvDoGachaResultDelegate(BindID)
  return self.OnRecvDoGachaResultDelegate:UnRegister(BindID)
end

function s_CSM_G_Gacha:RegisterOnPoolDataUpdateDelegate(LuaObject, Callback, ...)
  return self.OnPoolDataUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_G_Gacha:UnRegisterOnPoolDataUpdateDelegate(BindID)
  return self.OnPoolDataUpdateDelegate:UnRegister(BindID)
end

function s_CSM_G_Gacha:RegisterOnGachaInterruptedDelegate(LuaObject, Callback, ...)
  return self.OnGachaInterruptedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_G_Gacha:UnRegisterOnGachaInterruptedDelegate(BindID)
  return self.OnGachaInterruptedDelegate:UnRegister(BindID)
end

function s_CSM_G_Gacha:RegisterOnGachaRebateClaimDelegate(LuaObject, Callback, ...)
  return self.OnGachaRebateClaimDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_G_Gacha:UnRegisterOnGachaRebateClaimDelegate(BindID)
  return self.OnGachaRebateClaimDelegate:UnRegister(BindID)
end

function s_CSM_G_Gacha:RegisterOnGachaSelfSelectClaimDelegate(LuaObject, Callback, ...)
  return self.OnGachaSelfSelectClaimDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_G_Gacha:UnRegisterOnGachaSelfSelectClaimDelegate(BindID)
  return self.OnGachaSelfSelectClaimDelegate:UnRegister(BindID)
end

function s_CSM_G_Gacha:TryReqPoollist()
  return self:_ReqGetPoolList()
end

function s_CSM_G_Gacha:TryReqDoGacha(PoolID, DrawCount)
  local bCanDoGacha, GachaCheckResult = self:CanDoGacha(PoolID, DrawCount)
  if not bCanDoGacha then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqDoGacha can't do gacha PoolID:%d, DrawCount:%d", PoolID, DrawCount)
    return false
  end
  return self:_ReqDoGacha(PoolID, DrawCount)
end

function s_CSM_G_Gacha:CanDoGacha(PoolID, DrawCount)
  PoolID = tonumber(PoolID) or 0
  DrawCount = tonumber(DrawCount) or 0
  local GachaPoolData = self:_GetGachaPoolDataRef(PoolID)
  if not GachaPoolData then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:CanDoGacha cant find PoolData PoolID: %d", PoolID)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.PoolNotExist
  end
  if not GachaPoolData.bValid then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:CanDoGacha PoolData is not valid PoolID: %d", PoolID)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.PoolInvalid
  end
  if not GachaPoolData:IsUnlocked() then
    _SP.Logger.LogWarn("[Gacha] s_CSM_G_Gacha:CanDoGacha pool is locked PoolID:%d", PoolID)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.PoolInvalid
  end
  if 1 ~= DrawCount and 10 ~= DrawCount then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:CanDoGacha DrawCount is not valid PoolID: %d, DrawCount:%d, only 1 or 10 allowed", PoolID, DrawCount)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.InvalidDrawCount
  end
  local C_GachaTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  local GachaType = C_GachaTableRow and tonumber(C_GachaTableRow.GachaTypeShare) or 0
  local GachaTypeConfig = _SP.DataManager.DataEnumTypeConfig.GachaType
  if GachaType == GachaTypeConfig.Newbie and 1 == DrawCount then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:CanDoGacha new player pool does not support single draw PoolID:%d, DrawCount:%d, GachaType:%d", PoolID, DrawCount, GachaType)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.InvalidDrawCount
  end
  local ActualDrawCount = DrawCount
  local CurrencyCost = DrawCount > 1 and GachaPoolData.MultiCost or GachaPoolData.SingleCost
  if CurrencyCost <= 0 then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:CanDoGacha cost is invalid PoolID: %d, DrawCount:%d, CurrencyCost:%d", PoolID, DrawCount, CurrencyCost)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.InvalidDrawCount
  end
  if GachaPoolData.EndTime > 0 then
    local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
    if bServerTimeValid then
      local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
      if CurrentServerTime > GachaPoolData.EndTime then
        _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:CanDoGacha PoolData is not in range PoolID: %d, StartTime:%d, EndTime:%d, CurrentServerTime:%d", PoolID, GachaPoolData.StartTime, GachaPoolData.EndTime, CurrentServerTime)
        return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.PoolExpired
      end
    end
  end
  if GachaPoolData:HasMaxDrawCount() and GachaPoolData.AccumulateDrawCount + ActualDrawCount > GachaPoolData.MaxDrawCount then
    _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:CanDoGacha max draw count exceeded PoolID:%d, Accumulate:%d, Actual:%d, Max:%d", PoolID, GachaPoolData.AccumulateDrawCount, ActualDrawCount, GachaPoolData.MaxDrawCount)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.MaxDrawCountExceeded
  end
  if not self:_HasEnoughCurrencyCost(GachaPoolData, CurrencyCost) then
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.CostNotEnough
  end
  local RemainSlot = self.PlayerDetailDataModule:GetMotiveBagRemainSlot()
  if ActualDrawCount > RemainSlot then
    _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:CanDoGacha bag slot NOT enough PoolID:%d, ActualDrawCount:%d, RemainSlot:%d", PoolID, ActualDrawCount, RemainSlot)
    return false, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.BagSlotNotEnough
  end
  return true, _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.Success
end

function s_CSM_G_Gacha:GetPoolList()
  local PoolList = {}
  for _, PoolData in ipairs(self.PoolList) do
    PoolList[#PoolList + 1] = PoolData:Clone()
  end
  return PoolList
end

function s_CSM_G_Gacha:IsFirstGacha()
  return self.bFirstGacha
end

function s_CSM_G_Gacha:IsFirstMultiGacha()
  return self.bFirstMultiGacha
end

function s_CSM_G_Gacha:GetGachaPoolData(PoolID)
  local PoolData = self:_GetGachaPoolDataRef(PoolID)
  if PoolData then
    return PoolData:Clone()
  end
  return nil
end

function s_CSM_G_Gacha:TryReqRebateClaim(PoolID, CountTrigger)
  PoolID = tonumber(PoolID) or 0
  CountTrigger = tonumber(CountTrigger) or 0
  local GachaPoolData = self:_GetGachaPoolDataRef(PoolID)
  if not GachaPoolData then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqRebateClaim PoolData is nil PoolID:%d", PoolID)
    return false
  end
  if self.PendingRebateClaim then
    _SP.Logger.LogWarn("[Gacha] s_CSM_G_Gacha:TryReqRebateClaim already in flight PoolID:%d", PoolID)
    return false
  end
  local bTierExists = false
  for _, Tier in ipairs(GachaPoolData.RebateTierList) do
    if Tier.CountTrigger == CountTrigger then
      bTierExists = true
      break
    end
  end
  if not bTierExists then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqRebateClaim CountTrigger not in config PoolID:%d, CountTrigger:%d", PoolID, CountTrigger)
    return false
  end
  if not GachaPoolData:IsRebateTierReached(CountTrigger) then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqRebateClaim draw count not enough PoolID:%d, CurrentDrawCount:%d, RequiredDrawCount:%d", PoolID, GachaPoolData.AccumulateDrawCount, CountTrigger)
    return false
  end
  if GachaPoolData:IsRebateTierClaimed(CountTrigger) then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqRebateClaim rebate tier already claimed PoolID:%d, CountTrigger:%d, TakeRebateMaxDraws:%d", PoolID, CountTrigger, GachaPoolData.TakeRebateMaxDraws)
    return false
  end
  local MsgBody = {pool_id = PoolID, count_trigger = CountTrigger}
  self.PendingRebateClaim = {PoolID = PoolID, CountTrigger = CountTrigger}
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:TryReqRebateClaim C->S PoolID:%d, CountTrigger:%d", PoolID, CountTrigger)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GACHA_REBATE_CLAIM_REQ, MsgBody, true, false, nil)
  return true
end

function s_CSM_G_Gacha:TryReqSelfSelectClaim(PoolID, SelectedItemID)
  PoolID = tonumber(PoolID) or 0
  SelectedItemID = tonumber(SelectedItemID) or 0
  local GachaPoolData = self:_GetGachaPoolDataRef(PoolID)
  if not GachaPoolData then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqSelfSelectClaim PoolData is nil PoolID:%d", PoolID)
    return false
  end
  if self.PendingSelfSelectClaim then
    _SP.Logger.LogWarn("[Gacha] s_CSM_G_Gacha:TryReqSelfSelectClaim already in flight PoolID:%d", PoolID)
    return false
  end
  if not GachaPoolData:IsSelfSelectClaimable() then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqSelfSelectClaim not claimable PoolID:%d", PoolID)
    return false
  end
  local bInList = false
  for _, ItemID in ipairs(GachaPoolData.SelfSelectItemList) do
    if ItemID == SelectedItemID then
      bInList = true
      break
    end
  end
  if not bInList then
    _SP.Logger.LogError("[Gacha] s_CSM_G_Gacha:TryReqSelfSelectClaim SelectedItemID not in list PoolID:%d, ItemID:%d", PoolID, SelectedItemID)
    return false
  end
  local MsgBody = {pool_id = PoolID, selected_item_id = SelectedItemID}
  self.PendingSelfSelectClaim = {PoolID = PoolID, SelectedItemID = SelectedItemID}
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:TryReqSelfSelectClaim C->S PoolID:%d, SelectedItemID:%d", PoolID, SelectedItemID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GACHA_SELF_SELECT_CLAIM_REQ, MsgBody, true, false, nil)
  return true
end

function s_CSM_G_Gacha:RefreshFirstGachaFlag()
  if self.LastDrawCount > 1 then
    self.bFirstMultiGacha = false
  elseif 1 == self.LastDrawCount then
    self.bFirstGacha = false
  else
    _SP.Logger.LogWarn("[Gacha] s_CSM_G_Gacha:RefreshFirstGachaFlag LastDrawCount:%d is not valid, ", self.LastDrawCount)
  end
  _SP.Logger.LogFormat("[Gacha] s_CSM_G_Gacha:RefreshFirstGachaFlag bFirstGacha:%s, bFirstMultiGacha:%s, LastDrawCount:%d", tostring(self.bFirstGacha), tostring(self.bFirstMultiGacha), self.LastDrawCount)
  self.LastDrawCount = 0
end

return s_CSM_G_Gacha
