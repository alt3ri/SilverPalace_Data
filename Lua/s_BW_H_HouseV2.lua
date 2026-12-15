local s_BW_H_HouseV2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global.GlobalSystem.NetWorkManager.ConnectInfo.TypeConfig")

function s_BW_H_HouseV2:OnConstruct()
  self._ReconnectingHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self._OnReconnecting)
  self._EstablishedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  self.Delegate_HouseIncome = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_CLAIM_HOUSE_INCOME.cmd, self, self.OnRecv_HouseIncome)
  self.Delegate_ClaimIntelIncome = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CLAIM_INTEL_INCOME_RSP.cmd, self, self.OnRecv_ClaimIntelIncome)
end

function s_BW_H_HouseV2:OnInitializeNetworkData(WaitingList)
end

function s_BW_H_HouseV2:OnInitialize()
  self.HasIncome = false
  self.TotalIncomePerMinute = 0
  self.TotalIncomePerSecond = 0
  self.LastClaimTime = 0
  self.AccIncome = 0
  self.HouseData = {}
  self.HouseSumMoney = _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins)
  self.HousePriceMoneyDelegateID = {}
  self.HousePriceMoneySnapshot = {}
  local houseTblInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTable)
  local centralHouseList = {}
  for _, houseInfo in pairs(houseTblInfo) do
    local houseBaseInfo = {
      ID = houseInfo.ID,
      State = UE.ESPHouseItemState.Lock,
      Level = 1,
      InCome = 0,
      IncomePerMinute = 0,
      IncomePerSecond = 0,
      LastSettleTime = 0
    }
    if houseInfo.HouseType ~= _SP.CommonEnumType.EnmHouseType.Surround then
      table.insert(centralHouseList, houseInfo.ID)
    end
    local houseData = self:CreateHouseObject(houseBaseInfo)
    self:RegisterHousePriceMoneyDelegate(houseData.PriceMoneyType)
  end
  self:OnInitSurroundHouse(centralHouseList)
  self:GetHouseSystemInfo()
end

function s_BW_H_HouseV2:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._ReconnectingHandle)
  _SP.NetWork:UnRegisterNetHandler(self._EstablishedHandle)
  self._ReconnectingHandle = nil
  self._EstablishedHandle = nil
  self.HasIncome = false
  self.HouseData = {}
  self.HouseSumMoney = 0
  if self.Delegate_HouseIncome then
    _SP.NetWork:UnRegisterNetHandler(self.Delegate_HouseIncome)
    self.Delegate_HouseIncome = nil
  end
  for MoneyType, DelegateID in pairs(self.HousePriceMoneyDelegateID or {}) do
    local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(MoneyType)
    if MoneyDelegate then
      MoneyDelegate:UnRegister(DelegateID)
    end
  end
  self.HousePriceMoneyDelegateID = {}
  self.HousePriceMoneySnapshot = {}
  if self.Delegate_ClaimIntelIncome then
    _SP.NetWork:UnRegisterNetHandler(self.Delegate_ClaimIntelIncome)
    self.Delegate_ClaimIntelIncome = nil
  end
end

function s_BW_H_HouseV2:_OnReconnecting()
  self:GetHouseSystemInfo()
end

function s_BW_H_HouseV2:_OnEstablished()
  self:GetHouseSystemInfo()
end

function s_BW_H_HouseV2:CreateHouseObject(houseBaseInfo)
  self.HouseData[houseBaseInfo.ID] = _SP.MakeClass(self.SubModuleConfig.HouseV2ClassPath).New(houseBaseInfo)
  return self.HouseData[houseBaseInfo.ID]
end

function s_BW_H_HouseV2:_BuildHouseBaseInfoFromServerMsg(houseInfo, stateOverride)
  return {
    ID = houseInfo.house_id,
    State = nil ~= stateOverride and stateOverride or self:GetClientHouseState(houseInfo.state),
    Level = houseInfo.level,
    InCome = houseInfo.income,
    IncomePerMinute = houseInfo.income_per_minute or 0,
    IncomePerSecond = (houseInfo.income_per_minute or 0) / 60,
    LastSettleTime = houseInfo.last_settle_time,
    IntelIncomePerMinute = houseInfo.intel_income_per_minute or houseInfo.intel_income_per_hour or 0,
    IntelPendingIncome = houseInfo.intel_pending_income or 0,
    IntelLastSettleTime = houseInfo.intel_last_settle_time or 0
  }
end

function s_BW_H_HouseV2:Req_ChangeHouseState(houseID, state)
  if type(houseID) ~= "number" or houseID <= 0 or 0 ~= houseID % 1 or houseID ~= houseID or houseID == math.huge or houseID == -math.huge then
    _SP.Logger.LogWarn("s_BW_H_HouseV2:Req_ChangeHouseState invalid HouseID=%s", tostring(houseID))
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_BUY_HOUSE, {house_id = houseID}, false)
end

function s_BW_H_HouseV2:Req_HouseLevelUp(houseID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_UPGRADE_HOUSE, {house_id = houseID}, false)
end

function s_BW_H_HouseV2:Req_HouseIncome()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CLAIM_HOUSE_INCOME, {}, false)
end

function s_BW_H_HouseV2:Req_ClaimIntelIncome()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CLAIM_INTEL_INCOME_REQ, {}, false)
end

function s_BW_H_HouseV2:GetHouseSystemInfo()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_HOUSE_INFO, {}, false)
end

function s_BW_H_HouseV2:OnRecv_HouseInfo(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_BW_H_HouseV2:OnRecv_HouseInfo result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  self.TotalIncomePerMinute = 0
  self.TotalIncomePerSecond = 0
  self.LastClaimTime = msg.house_sys_info.last_claim_time
  self.AccIncome = msg.house_sys_info.acc_income
  for _, houseInfo in pairs(msg.house_list) do
    local houseBaseInfo = self:_BuildHouseBaseInfoFromServerMsg(houseInfo)
    local house = self:GetHouseData(houseBaseInfo.ID)
    if house then
      house:UpdateHouseInfo(houseBaseInfo)
    else
      house = self:CreateHouseObject(houseBaseInfo)
      if house:IsPrimaryHouse() then
        self.OnInitSurroundHouse({
          house.HouseID
        })
      end
    end
    if houseInfo.income > 0 then
      self.HasIncome = true
    end
    if house:IsPrimaryHouse() then
      self.ParentSubModule.Delegate_HouseV2ChangeState:Broadcast(house.HouseID, house.State)
      if house.State >= UE.ESPHouseItemState.Opening then
        self:UnLockSurroundHouse(house.SurroundList)
      end
    end
    local incomePerMinute = houseInfo.income_per_minute or 0
    self.TotalIncomePerMinute = self.TotalIncomePerMinute + incomePerMinute
    self.TotalIncomePerSecond = self.TotalIncomePerSecond + incomePerMinute / 60
  end
end

function s_BW_H_HouseV2:GetTotalIncomePerSecond()
  return self.TotalIncomePerSecond
end

function s_BW_H_HouseV2:GetTotalIncomePerMinute()
  return self.TotalIncomePerMinute
end

function s_BW_H_HouseV2:GetIncomeAccLimitTime()
  local CommonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseCommTable)
  local LimitKey = _SP.DataManager.DataEnumTypeConfig.HouseCommType.HouseIncomeAccLimitTime
  return CommonTable[LimitKey] and CommonTable[LimitKey].Value or 86400
end

function s_BW_H_HouseV2:GetTotalCurrentIncome()
  local totalIncome = 0
  local IncomeAccLimitTime = self:GetIncomeAccLimitTime()
  local LastClaimTime = self.LastClaimTime or 0
  local CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local FinalLimitTime = LastClaimTime + IncomeAccLimitTime
  for _, house in pairs(self.HouseData) do
    totalIncome = totalIncome + house:GetCurrentTotalIncome(CurrentTime, FinalLimitTime)
  end
  return totalIncome
end

function s_BW_H_HouseV2:GetTotalIntelIncome()
  local totalIntelIncome = 0
  local CurrentTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  for _, house in pairs(self.HouseData) do
    totalIntelIncome = totalIntelIncome + house:GetCurrentIntelIncome(CurrentTime)
  end
  return totalIntelIncome
end

function s_BW_H_HouseV2:HasIntelIncome()
  return self:GetTotalIntelIncome() > 0
end

function s_BW_H_HouseV2:GetHouseCoinsToIntelCoinRate()
  local intelCenterModule = self:GetOtherSubModule("IntelCenter")
  if not intelCenterModule or not intelCenterModule.GetHouseCoinsConsumeRatePerMinute then
    return 0
  end
  return intelCenterModule:GetHouseCoinsConsumeRatePerMinute()
end

function s_BW_H_HouseV2:OnRecv_UnlockHouse(msg)
  if 0 ~= msg.result then
    return
  end
  local houseBaseInfo = self:_BuildHouseBaseInfoFromServerMsg(msg.house_info, UE.ESPHouseItemState.ToBePurchased)
  local houseObj = self:CreateHouseObject(houseBaseInfo)
  if houseObj:IsPrimaryHouse() then
    self:OnInitSurroundHouse({
      houseObj.HouseID
    })
  end
  self.ParentSubModule.Delegate_HouseV2ChangeState:Broadcast(msg.house_info.house_id, houseBaseInfo.State)
end

function s_BW_H_HouseV2:OnOtherHouseListInfoChange(HouseList)
  for _, EachHouseInfo in pairs(HouseList) do
    local house = self:GetHouseData(EachHouseInfo.house_id)
    if not house or EachHouseInfo.state == ProtoCommMacroEnum.EnmHouseState.ENM_HOUSE_STATE_UNLOCKED and house.State == UE.ESPHouseItemState.Lock then
      local houseBaseInfo = self:_BuildHouseBaseInfoFromServerMsg(EachHouseInfo, UE.ESPHouseItemState.ToBePurchased)
      local houseObj = self:CreateHouseObject(houseBaseInfo)
      if houseObj:IsPrimaryHouse() then
        self:OnInitSurroundHouse({
          houseObj.HouseID
        })
      end
      self.ParentSubModule.Delegate_HouseV2ChangeState:Broadcast(EachHouseInfo.house_id, houseBaseInfo.State)
    elseif house then
      local houseBaseInfo = self:_BuildHouseBaseInfoFromServerMsg(EachHouseInfo)
      house:UpdateHouseInfo(houseBaseInfo)
    end
  end
end

function s_BW_H_HouseV2:OnRecv_HouseBuy(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_BW_H_HouseV2:OnRecv_HouseBuy result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  local house = self:GetHouseData(msg.house_info.house_id)
  local houseBaseInfo = self:_BuildHouseBaseInfoFromServerMsg(msg.house_info)
  local houseState = houseBaseInfo.State
  if house then
    house:UpdateHouseInfo(houseBaseInfo)
  else
    local houseObj = self:CreateHouseObject(houseBaseInfo)
    if houseObj:IsPrimaryHouse() then
      self.OnInitSurroundHouse({
        houseObj.HouseID
      })
    end
  end
  if 0 == self.LastClaimTime then
    self.LastClaimTime = msg.house_info.last_settle_time
  end
  self:RefreshHouseIncomePerSecond()
  if houseState == UE.ESPHouseItemState.ToBeOpened then
    self.ParentSubModule:BroadcastHouseV2Event(self.SubModuleConfig.HouseEvent.CanOpening, msg.house_info.house_id)
  end
  self.ParentSubModule.Delegate_HouseV2ChangeState:Broadcast(msg.house_info.house_id, houseState)
end

function s_BW_H_HouseV2:OnRecv_HouseOpen(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_BW_H_HouseV2:OnRecv_HouseOpen result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    self:PopErrorCode(msg.result)
    return
  end
  local house = self:GetHouseData(msg.house_info.house_id)
  local newState = self:GetClientHouseState(msg.house_info.state)
  if house then
    house:OnStateChange(newState)
  end
  if house:IsPrimaryHouse() then
    self:UnLockSurroundHouse(house.SurroundList)
  end
  self.ParentSubModule.Delegate_HouseV2ChangeState:Broadcast(msg.house_info.house_id, newState)
end

function s_BW_H_HouseV2:OnRecv_HouseUpgrade(msg)
  _SP.Logger.LogFormat("s_BW_H_HouseV2:OnRecv_HouseUpgrade Received")
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseV2:OnRecv_HouseUpgrade", msg.result)
    return
  end
  local house = self:GetHouseData(msg.house_info.house_id)
  if house then
    house:UpdateHouseInfo(self:_BuildHouseBaseInfoFromServerMsg(msg.house_info))
  end
  self:RefreshHouseIncomePerSecond()
  _SP.Logger.LogFormat("s_BW_H_HouseV2:OnRecv_HouseUpgrade Broadcast")
  self.ParentSubModule.Delegate_HouseV2LevelUp:Broadcast(msg.house_info.house_id, msg.house_info.level)
end

function s_BW_H_HouseV2:OnRecv_HouseIncome(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_BW_H_HouseV2:OnRecv_HouseIncome", msg.result)
    self.ParentSubModule.Delegate_ClaimIncomeResponse:Broadcast(_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins, msg.result)
    return
  end
  if self.ParentSubModule.HouseSystemInfoSys then
    self.ParentSubModule.HouseSystemInfoSys:SyncLatestServerHouseSnapshot(msg.house_sys_info, nil, msg.house_info_list)
  end
  if msg.house_sys_info then
    self.LastClaimTime = msg.house_sys_info.last_claim_time
    self.AccIncome = msg.house_sys_info.acc_income
    if self.ParentSubModule.HouseTargetSys then
      self.ParentSubModule.HouseTargetSys:OnOtherHouseSysInfoChange(msg.house_sys_info)
    end
  else
    self.LastClaimTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    self.AccIncome = 0
  end
  self:_RefreshHouseIncomeFromMsg(msg)
  self.ParentSubModule.Delegate_ClaimIncomeResponse:Broadcast(_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins, msg.result)
end

function s_BW_H_HouseV2:OnRecv_ClaimIntelIncome(msg)
  if 0 ~= msg.result then
    self:PopErrorCode(msg.result)
    self.ParentSubModule.Delegate_ClaimIncomeResponse:Broadcast(_SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, msg.result)
    return
  end
  for _, detail in ipairs(msg.details or {}) do
    local house = self:GetHouseData(detail.house_id)
    if house then
      house:OnIntelIncome({
        IntelPendingIncome = 0,
        IntelIncomePerMinute = detail.income_per_minute or 0
      })
    else
      _SP.Logger.LogError("s_BW_H_HouseV2:OnRecv_ClaimIntelIncome house_id %d not found in HouseData", detail.house_id)
    end
  end
  self.ParentSubModule.Delegate_IntelIncomeChanged:Broadcast(msg)
  self.ParentSubModule.Delegate_ClaimIncomeResponse:Broadcast(_SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, msg.result)
end

function s_BW_H_HouseV2:_RefreshHouseIncomeFromMsg(msg)
  local houseList = {}
  for _, EachHouseInfo in pairs(msg.house_info_list) do
    table.insert(houseList, EachHouseInfo.house_id)
    local house = self:GetHouseData(EachHouseInfo.house_id)
    if house then
      house:UpdateHouseInfo(self:_BuildHouseBaseInfoFromServerMsg(EachHouseInfo))
    end
  end
  self:RefreshHouseIncomePerSecond()
  self.ParentSubModule.Delegate_HouseV2ClaimIncome:Broadcast(houseList, true)
end

function s_BW_H_HouseV2:OnDispatchInfoChange(HouseInfo)
  local HouseID = HouseInfo.house_id
  local house = self:GetHouseData(HouseID)
  if house then
    house:UpdateHouseInfo(self:_BuildHouseBaseInfoFromServerMsg(HouseInfo))
  end
  self:RefreshHouseIncomePerSecond()
  self.ParentSubModule.Delegate_HouseV2ClaimIncome:Broadcast({HouseID})
end

function s_BW_H_HouseV2:OnMultiDispatchInfoChange(HouseInfoList)
  local houseList = {}
  for _, EachHouseInfo in pairs(HouseInfoList) do
    table.insert(houseList, EachHouseInfo.house_id)
    local house = self:GetHouseData(EachHouseInfo.house_id)
    if house then
      house:UpdateHouseInfo(self:_BuildHouseBaseInfoFromServerMsg(EachHouseInfo))
    end
  end
  self:RefreshHouseIncomePerSecond()
  self.ParentSubModule.Delegate_HouseV2ClaimIncome:Broadcast(houseList)
end

function s_BW_H_HouseV2:UnLockSurroundHouse(SurroundList)
  if SurroundList and next(SurroundList) then
    for _, surroundHouseID in pairs(SurroundList) do
      local surrHouse = self:GetHouseData(surroundHouseID)
      if surrHouse then
        surrHouse:OnStateChange(UE.ESPHouseItemState.ToBePurchased)
        self.ParentSubModule.Delegate_HouseV2ChangeState:Broadcast(surroundHouseID, surrHouse.State)
      else
        _SP.Logger.LogWarn("HouseV2: Surround House [%d] Not Found.", surroundHouseID)
      end
    end
  end
end

function s_BW_H_HouseV2:RegisterHousePriceMoneyDelegate(MoneyType)
  if self.HousePriceMoneyDelegateID[MoneyType] then
    return
  end
  local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(MoneyType)
  if not MoneyDelegate then
    _SP.Logger.LogWarn("[s_BW_H_HouseV2:RegisterHousePriceMoneyDelegate] MoneyDelegate is nil, MoneyType: %s", tostring(MoneyType))
    return
  end
  self.HousePriceMoneySnapshot[MoneyType] = _SP.NetWork:GetMoneyAmount(MoneyType) or 0
  self.HousePriceMoneyDelegateID[MoneyType] = MoneyDelegate:Register(self, self.OnHousePriceMoneyChange)
end

function s_BW_H_HouseV2:OnHousePriceMoneyChange()
  self:RefreshHousePriceEvent()
end

function s_BW_H_HouseV2:CheckBuyHouseMoney(houseID)
  local houseObj = self:GetHouseData(houseID)
  if not houseObj then
    return false
  end
  local CurMoney = _SP.NetWork:GetMoneyAmount(houseObj.PriceMoneyType) or 0
  return CurMoney >= houseObj.Price
end

function s_BW_H_HouseV2:CheckBuyHouseAttribute(HouseID)
  local HouseData = self:GetHouseData(HouseID)
  if not HouseData then
    return false
  end
  local Properties = HouseData.AttrRequired
  if Properties and next(Properties) then
    for PropertyID, NeedValue in pairs(Properties) do
      local CurrentValue = self.ParentSubModule:GetPropertyValue(PropertyID)
      if NeedValue > CurrentValue then
        return false
      end
    end
  end
  return true
end

function s_BW_H_HouseV2:RefreshHousePriceEvent(ByGM)
  self.HouseSumMoney = _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins)
  local bMoneyIncreased = false
  for MoneyType in pairs(self.HousePriceMoneyDelegateID or {}) do
    local CurMoney = _SP.NetWork:GetMoneyAmount(MoneyType) or 0
    if CurMoney > (self.HousePriceMoneySnapshot[MoneyType] or 0) then
      bMoneyIncreased = true
    end
    self.HousePriceMoneySnapshot[MoneyType] = CurMoney
  end
  local house_canLevelUp = {}
  local house_CanBuy = {}
  for _, house in pairs(self.HouseData) do
    if house:IsPrimaryHouse() then
      if self.ParentSubModule:CanHouseLevelUp(house.HouseID) then
        table.insert(house_canLevelUp, house.HouseID)
      end
      if house.State == UE.ESPHouseItemState.ToBePurchased and self:CheckBuyHouseMoney(house.HouseID) then
        table.insert(house_CanBuy, house.HouseID)
      end
    elseif 0 ~= house.CentralHouseID then
      local centralHouseObj = self:GetHouseData(house.CentralHouseID)
      if centralHouseObj:IsOpening() and house.State < UE.ESPHouseItemState.Opening and self:CheckBuyHouseMoney(house.HouseID) then
        table.insert(house_CanBuy, house.HouseID)
      end
    end
  end
  self.ParentSubModule:BroadcastHouseV2Event(self.SubModuleConfig.HouseEvent.CanLevelUp, house_canLevelUp)
  self.ParentSubModule:BroadcastHouseV2Event(self.SubModuleConfig.HouseEvent.CanBuy, house_CanBuy)
  if ByGM or bMoneyIncreased then
    self.ParentSubModule.Delegate_HouseV2CoinChanged:Broadcast()
  end
end

function s_BW_H_HouseV2:CheckNeedOpenHouse()
  local house_needOpen = {}
  for _, house in pairs(self.HouseData) do
    if house.State == UE.ESPHouseItemState.ToBeOpened then
      table.insert(house_needOpen, house.HouseID)
    end
  end
  local houseCanOpeningEvent = self.ParentSubModule:GetHouseV2Event(self.SubModuleConfig.HouseEvent.CanOpening)
  if #house_needOpen > 0 and nil ~= houseCanOpeningEvent then
    houseCanOpeningEvent:Broadcast(house_needOpen)
  end
end

function s_BW_H_HouseV2:GetHouseData(HouseID)
  return self.HouseData[HouseID]
end

function s_BW_H_HouseV2:OnInitSurroundHouse(centralHouseList)
  if not centralHouseList then
    return
  end
  for _, centralHouseID in pairs(centralHouseList) do
    local centralHouseObj = self:GetHouseData(centralHouseID)
    if centralHouseObj.SurroundList then
      for _, surroundHouseID in pairs(centralHouseObj.SurroundList) do
        local surroundHouseObj = self:GetHouseData(surroundHouseID)
        if surroundHouseObj then
          surroundHouseObj:SetCentralHouseID(centralHouseObj.HouseID)
          if centralHouseObj.State > UE.ESPHouseItemState.ToBePurchased then
            surroundHouseObj:OnStateChange(UE.ESPHouseItemState.ToBePurchased)
          end
        end
      end
    end
  end
end

function s_BW_H_HouseV2:GetHouseState(HouseID)
  local house = self:GetHouseData(HouseID)
  if house then
    return house.State
  end
  return UE.ESPHouseItemState.ToBePurchased
end

function s_BW_H_HouseV2:RefreshHouseIncomePerSecond()
  self.TotalIncomePerMinute = 0
  self.TotalIncomePerSecond = 0
  for _, House in pairs(self.HouseData) do
    self.TotalIncomePerMinute = self.TotalIncomePerMinute + (House.IncomePerMinute or 0)
    self.TotalIncomePerSecond = self.TotalIncomePerSecond + (House.IncomePerSecond or 0)
  end
end

function s_BW_H_HouseV2:GetClientHouseState(serverState)
  if serverState == ProtoCommMacroEnum.EnmHouseState.ENM_HOUSE_STATE_INVALID then
    return UE.ESPHouseItemState.Lock
  elseif serverState == ProtoCommMacroEnum.EnmHouseState.ENM_HOUSE_STATE_UNLOCKED then
    return UE.ESPHouseItemState.ToBePurchased
  elseif serverState == ProtoCommMacroEnum.EnmHouseState.ENM_HOUSE_STATE_PURCHASED then
    return UE.ESPHouseItemState.ToBeOpened
  elseif serverState == ProtoCommMacroEnum.EnmHouseState.ENM_HOUSE_STATE_OPEN then
    return UE.ESPHouseItemState.Opening
  end
  return UE.ESPHouseItemState.ToBePurchased
end

function s_BW_H_HouseV2:ForceSetHouseState(HouseID, State)
  local house = self:GetHouseData(HouseID)
  if house then
    house:ForceSetState(State)
  end
end

function s_BW_H_HouseV2:PopErrorCode(errorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(errorCode)
  end
end

return s_BW_H_HouseV2
