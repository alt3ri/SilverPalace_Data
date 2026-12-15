local s_CSM_S_StoreManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local StoreTypeMapping = {
  [_SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney] = "/Module/CommonSubModule/SubModule_Store/ModuleSystem/StoreType/lt_Common_Store_ChargeMoney",
  [_SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard] = "/Module/CommonSubModule/SubModule_Store/ModuleSystem/StoreType/lt_Common_Store_MonthCard",
  [_SP.DataManager.DataEnumTypeConfig.StoreType.Gift] = "/Module/CommonSubModule/SubModule_Store/ModuleSystem/StoreType/lt_Common_Store_Gift"
}
local ChargeItemData = require("Module/CommonSubModule/SubModule_Store/ModuleSystem/Utils/ChargeItemDataClass")
local Client_ErrorCode = {
  PayTimeout = 1010700113,
  PayFail = 1010700113,
  CreateOrderTimeout = 1010700262,
  QueryInfoTimeout = 1010700112,
  PaySuccess = 1010700114
}

function s_CSM_S_StoreManager:OnConstruct(waitingList)
end

function s_CSM_S_StoreManager:OnInitialize(waitingList)
  self.ActiveStoreID = nil
  self.ActiveSubStoreList = {}
  self.SubStoreID = 0
  self.ShopID = 0
  self:ResgisterUMGDelegate()
  self:ResgisterSDKDelegate()
  self:RegisterMonthCardDelegate()
  self:ResgisterTimerOut()
  self:ClearData()
  self.OnActiveStoreOpenDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActiveStoreCloseDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ShopItemTable = {}
end

function s_CSM_S_StoreManager:OnUnInitialize()
  self.ActiveSubStoreList = nil
  self.ChargeItemTable = {}
  self.ShopItemTable = {}
  self:UnResgisterUMGDelegate()
  self:UnResgisterSDKDelegate()
  self:UnResgisterMonthCardDelegate()
  self:UnRegisterTimerOut()
end

function s_CSM_S_StoreManager:ClearData()
  self.ChargeItemTable = {}
  self.ActiveStoreID = 0
  self.ShopID = 0
  self.SubStoreID = 0
  self.ShopItemTable = {}
  self.ActiveSubStoreList = {}
end

function s_CSM_S_StoreManager:OnCoreTick(DeltaTime)
  if self.Timer_Out and self.Timer_Out:IsStart() then
    self.Timer_Out:TickEvent(DeltaTime)
  end
end

function s_CSM_S_StoreManager:OpenStore(StoreID, SubStoreID)
  self:ClearData()
  if not self.ActiveStoreID or self.ActiveStoreID ~= StoreID then
    self:CallRegisterStore(StoreID)
  end
  if SubStoreID then
    self:OpenSubStore(SubStoreID)
  end
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager::OpenStore :  StoreID : %s, SubStoreID : %s", StoreID, SubStoreID))
end

function s_CSM_S_StoreManager:OpenSubStore(SubStoreID)
  self.SubStoreID = SubStoreID
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager::OpenSubStore :  SubStoreID : %s", SubStoreID))
  self:GetGoodsListFromServer(SubStoreID)
end

function s_CSM_S_StoreManager:CloseStore(StoreID)
  if self.ActiveStoreID ~= StoreID then
    _SP.Logger.Log("s_CSM_S_StoreManager:CloseStore: StoreID:%p is not open", StoreID)
  end
  self:ClearData()
end

function s_CSM_S_StoreManager:GetActiveSubStoreList()
  return self.ActiveSubStoreList
end

function s_CSM_S_StoreManager:GetStoreGoodsDataByID(SubStoreID, GoodsID)
  if SubStoreID and GoodsID and self.ActiveSubStoreList[SubStoreID] then
    return self.ActiveSubStoreList[SubStoreID]:GetGoodsDataByID(GoodsID)
  end
  return nil
end

function s_CSM_S_StoreManager:GetAllStoreGoodsDataByID(SubStoreID)
  if SubStoreID and self.ActiveSubStoreList[SubStoreID] then
    return self.ActiveSubStoreList[SubStoreID]:GetGoodsData()
  end
  return nil
end

function s_CSM_S_StoreManager:GetCurActiveStoreGoodsInfo()
  local goodsInfo = self.ActiveSubStoreList[self.SubStoreID]:GetGoodsData()
  return goodsInfo
end

function s_CSM_S_StoreManager:CallRegisterStore(StoreID)
  local StoreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoreTable, StoreID)
  if StoreData and StoreData.SubStoreArray then
    self.ActiveStoreID = StoreID
    local SubStoreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubStoreTable)
    for _, SubStoreID in pairs(StoreData.SubStoreArray) do
      local SubStoreData = SubStoreTable[SubStoreID]
      if SubStoreData then
        self.ActiveSubStoreList[SubStoreID] = {}
        local SubStoreObject = _SP.MakeClass(StoreTypeMapping[SubStoreTable[SubStoreID].StoreType]).New()
        SubStoreObject:InitStoreData(SubStoreID)
        self.ActiveSubStoreList[SubStoreID] = SubStoreObject
      end
    end
  else
    _SP.Logger.LogWarn("Log s_CSM_S_StoreManager::InitStoreData: StoreID:%p not found", StoreID)
  end
end

function s_CSM_S_StoreManager:GetGoodsListFromServer(StoreID)
  self.StoreInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, StoreID)
  if not self.StoreInfo then
    _SP.Logger.LogCfgError("C_SubStoreTable", StoreID, nil, "s_CSM_S_StoreManager:GetGoodsListFromServer StoreInfo not found, StoreID=%s", tostring(StoreID))
    return
  end
  if _SP.DataManager.DataEnumTypeConfig.StoreType.Gift == self.StoreInfo.StoreType then
    self:GetGoodsListFromServer_Gift(self.ShopID)
  elseif _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard == self.StoreInfo.StoreType then
    self:GetGoodsListFromServer_MonthCard(self.ShopID)
  elseif _SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney == self.StoreInfo.StoreType then
    self:GetGoodsListFromServer_ChargeInfo(self.ShopID)
  end
end

function s_CSM_S_StoreManager:GetGoodsListFromServer_Gift(InShopID)
  self:RequestPayProductInfo()
end

function s_CSM_S_StoreManager:OnShopGoodsListRsp_Gift(InMsg)
  if 0 ~= InMsg.result then
    self:OnBroadcastReqServerDate()
  end
  if InMsg.shop_id == self.ShopID then
    local MsgInfo = InMsg.ShopGoodsInfo
    self.ShopItemTable = {}
    for index, value in pairs(MsgInfo) do
      local ShopIte = self:MakeChargeDataTableItem(value)
      self.ShopItemTable[value.id] = ShopIte
      self.ActiveSubStoreList[self.SubStoreID]:UpdateFromServer(self.ShopItemTable, self.ShopID)
      self:OnBroadcastReqServerDate()
    end
  end
end

function s_CSM_S_StoreManager:GetGoodsListFromServer_MonthCard(InShopID)
  self:RequestPayProductInfo()
end

function s_CSM_S_StoreManager:GetGoodsListFromServer_ChargeInfo(InShopID)
  self:RequestPayProductInfo()
end

function s_CSM_S_StoreManager:RequestPayProductInfo()
  if self.ChargeItemTable and _SP.SPUtil.CountTableNum(self.ChargeItemTable) > 0 then
    self:UpdateCurSubShopInfo()
  else
    self:OnQueryPayProductInfo()
  end
end

function s_CSM_S_StoreManager:OnQueryPayProductInfo()
  _SP.PaymentSystem:QueryPayProductInfo()
  _SP.Logger.Log("Log s_CSM_S_StoreManager:OnQueryPayProductInfo() ")
  self:StartTimerOut()
end

function s_CSM_S_StoreManager:UpdateCurSubShopInfo(SubStoreID)
  local SubStoreTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, self.SubStoreID)
  if not SubStoreTable then
    return
  end
  if self:CheckPreUpdate(SubStoreTable.StoreType) == false then
    return
  end
  self:UpdateCurSubShopServerInfo()
end

function s_CSM_S_StoreManager:UpdateCurSubShopServerInfo()
  local SubStoreTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, self.SubStoreID)
  if not SubStoreTable then
    return
  end
  if _SP.SPUtil.CountTableNum(self.ChargeItemTable) > 0 then
    local shopType = SubStoreTable.StoreType
    local chargeTable = self.ChargeItemTable[shopType]
    self.ActiveSubStoreList[self.SubStoreID]:UpdateFromServer(chargeTable)
  end
  self:OnBroadcastReqServerDate()
end

function s_CSM_S_StoreManager:GetIsFirstPreSent(ItemID)
  local IsFirstPreSent = true
  if _SP.SPUtil.CountTableNum(self.ChargeItemTable) > 0 then
    for index, value in pairs(self.ChargeItemTable) do
      if nil ~= value[ItemID] then
        IsFirstPreSent = value[ItemID].IsFirstPresent
        break
      end
    end
  end
  return IsFirstPreSent
end

function s_CSM_S_StoreManager:CheckPreUpdate(shopType)
  local res = true
  if shopType == _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard then
    local MonthCardModule = self:GetOtherSubModule("StoreModule")
    local monthCardInfo = MonthCardModule:GetMonthCardInfo()
    if nil ~= monthCardInfo and _SP.SPUtil.CountTableNum(monthCardInfo) > 0 then
      self:OnMonthCardInfoRsp(monthCardInfo)
      res = false
    end
  end
  return res
end

function s_CSM_S_StoreManager:OnBuyCommodityBtnPressed(SubStoreID, BuyGoods)
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:OnBuyCommodityBtnPressed() SubStoreID:%d,BuyGoods:%s", SubStoreID, _SP.TableToString(BuyGoods)))
  if SubStoreID and self.ActiveSubStoreList[SubStoreID] then
    self.StoreInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, SubStoreID)
    if _SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney == self.StoreInfo.StoreType or _SP.DataManager.DataEnumTypeConfig.StoreType.Gift == self.StoreInfo.StoreType or _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard == self.StoreInfo.StoreType then
      self:ReqBuySDKItem(BuyGoods.ID)
    else
      local ShopGoods_BuyList = {
        shop_id = BuyGoods.ID,
        goods = BuyGoods.Num
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SHOP_BUY, ShopGoods_BuyList, false)
    end
  end
end

function s_CSM_S_StoreManager:ReqBuySDKItem(GoodID)
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:ReqBuySDKItem -- GoodID[%d]", GoodID))
  _SP.PaymentSystem:PayCall(GoodID)
end

function s_CSM_S_StoreManager:OnChargeInfoUpdate(data)
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager::Recive OnQueryPayProductInfo() ,ProductInfo = {%s}", _SP.TableToString(data)))
  self.ChargeItemTable = {}
  self:CleanTimer()
  local dataTable = data
  self:MakeChargeDataTable(dataTable)
  local SubStoreTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, self.SubStoreID)
  if not SubStoreTable then
    return
  end
  self:UpdateCurSubShopInfo()
end

function s_CSM_S_StoreManager:OnPayDone(State, ErrorCode, Message, RemainPaymentAmount, PaymentSingleLimit, PaymentDailyAmount, PaymentMonthAmount)
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:OnPayDone -- State[%d], ErrorCode[%d]", State, ErrorCode))
  local payState = _SP.PaymentSystem.PayState
  local errorCode
  if State == payState.Success then
    errorCode = 0
  elseif State == payState.CreateOrderInterrupted then
    errorCode = Client_ErrorCode.QueryInfoTimeout
  elseif State == payState.CreateOrderTimeout then
    errorCode = Client_ErrorCode.CreateOrderTimeout
  elseif State == payState.Fail or State == payState.ServerOrderFail or State == payState.Cancel then
    errorCode = nil ~= ErrorCode and 0 ~= ErrorCode and ErrorCode or Client_ErrorCode.PayFail
  else
    errorCode = Client_ErrorCode.PayFail
  end
  local PayLimit = {}
  PayLimit.RemainPaymentAmount = RemainPaymentAmount
  PayLimit.PaymentSignleLimit = PaymentSingleLimit
  PayLimit.PaymentDailyimit = PaymentDailyAmount
  PayLimit.PaymentMonthlyLimit = PaymentMonthAmount
  local ret = {ret = errorCode, payLimit = PayLimit}
  self.OnPayDoneDelegate:Broadcast(ret)
end

function s_CSM_S_StoreManager:OnPayShipped(Result, Gooid)
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:OnPayShipped -- Result[%d]", Result))
  if -1 == Result then
    return
  end
  local ID = 0
  if Gooid then
    ID = Gooid
  end
  local FirstPreSent = self:GetIsFirstPreSent(ID)
  local goodsTable = {}
  local goodsData = {
    id = ID,
    num = 1,
    isFirstPreSent = FirstPreSent
  }
  goodsTable[#goodsTable + 1] = goodsData
  local ret = {result = Result, goods = goodsTable}
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:OnPayShipped -- ret = {%s}", _SP.TableToString(ret)))
  self.OnBuySDKCommodityCallBackDelegate:Broadcast(ret)
  if 0 == Result then
    local StoreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, self.SubStoreID)
    if StoreData and StoreData.StoreType == _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard then
      local MonthCardModule = self:GetOtherSubModule("StoreModule")
      if MonthCardModule then
        MonthCardModule:RequestPlayerMonthCardInfo()
        _SP.Logger.Log("Log s_CSM_S_StoreManager:OnPayShipped -- RequestPlayerMonthCardInfo")
        return
      end
    end
  end
end

function s_CSM_S_StoreManager:OnMonthCardInfoRsp(monthCardInfo, timeTable)
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:OnMonthCardInfoRsp -- monthCardInfo = {%s}", _SP.TableToString(monthCardInfo)))
  local MonthCardModule = self:GetOtherSubModule("StoreModule")
  if MonthCardModule then
    local monthTable = MonthCardModule:GetMonthCardInfo()
    local timeTable = {}
    local SubStoreTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, self.SubStoreID)
    if not SubStoreTable then
      return
    end
    local shopType = SubStoreTable.StoreType
    local MonthCardInfo = self.ChargeItemTable[shopType]
    if monthCardInfo and monthTable and _SP.SPUtil.CountTableNum(monthTable) > 0 then
      for index, value in pairs(monthTable) do
        local time = value.overdue_ts
        timeTable[index] = time
        local cardTime = MonthCardModule:GetMonthCardTime(index)
      end
      self.ActiveSubStoreList[self.SubStoreID]:UpdateFromServer(MonthCardInfo, timeTable)
    end
  end
  self:OnBroadcastReqServerDate()
end

function s_CSM_S_StoreManager:OnShopCommodityBuyRsp_Gift(msgInfo, InShopID)
  if 0 ~= msgInfo.result then
    _SP.Logger.LogWarn("Warning s_CSM_S_StoreManager:OnShopCommodityBuyRsp_Gift -- result[%q]  ShopID[%d]", _SP.NetWork:GetErrorMessage(msgInfo.result), msgInfo.shop_id)
    self.OnNormalBuyCommodityCallBackDelegate:Broadcast(msgInfo)
    return
  end
  if msgInfo.shop_id == nil or nil == msgInfo.goods then
    _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:OnShopCommodityBuyRsp_Gift msgInfo Error"))
    return
  end
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:ShopCommodityBuyRsp -- Called with ShopID[%d]", msgInfo.shop_id))
  for _, EachResult in pairs(msgInfo.goods) do
    _SP.Logger.Log(string.format("s_CSM_S_StoreManager:OnShopCommodityBuyRsp_Gift -- goodid[%d] num[%d]", EachResult.id, EachResult.num))
  end
  if msgInfo.shop_id ~= self.ShopID then
    _SP.Logger.LogWarn("Warning s_CSM_S_StoreManager:OnShopCommodityBuyRsp_Gift -- ShopID[%d] is not the active shop", msgInfo.shop_id)
    return
  end
  self.ShopItemTable = {}
  self:GetGoodsListFromServer_Gift(self.ShopID)
  self.OnNormalBuyCommodityCallBackDelegate:Broadcast(msgInfo)
end

function s_CSM_S_StoreManager:OnBroadcastReqServerDate()
  local GoosInfo = self:GetCurActiveStoreGoodsInfo()
  local StoreInfo = {
    StoreID = self.ActiveStoreID,
    SubStoreID = self.SubStoreID,
    GoodsInfo = GoosInfo
  }
  self.OnUpdateGoodsInfoDelegate:Broadcast(StoreInfo)
  _SP.Logger.Log(string.format("Log s_CSM_S_StoreManager:OnBroadcastReqServerDate() StoreInfo:%s", _SP.TableToString(StoreInfo)))
end

function s_CSM_S_StoreManager:MakeChargeDataTable(data)
  self.ChargeItemTable = {}
  if _SP.SPUtil.CountTableNum(data) <= 0 then
    return
  end
  for _, value in pairs(data) do
    local ID = value.ID
    local ChargeAwardTableItem = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ChargeAwardTable, ID)
    if ChargeAwardTableItem then
      local chargeType = ChargeAwardTableItem.ChargeType
      if not self.ChargeItemTable[chargeType] then
        self.ChargeItemTable[chargeType] = {}
      end
      local newItem = self:MakeChargeDataTableItem(value)
      self.ChargeItemTable[chargeType][ID] = newItem
    end
  end
end

function s_CSM_S_StoreManager:MakeChargeDataTableItem(dataItem)
  local dataTable = dataItem
  local chargeItemData = ChargeItemData:new()
  chargeItemData:Update(dataTable)
  return chargeItemData
end

function s_CSM_S_StoreManager:ResgisterTimerOut()
  self.TimCount = 0
  self.TimeOut = 10
  local time = tonumber((_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "StoreTimeOut")))
  if time then
    self.TimeOut = time
  end
  self.Timer_Out = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_Out:Bind(self, self.CheckTimeOut)
end

function s_CSM_S_StoreManager:CheckTimeOut()
  if self.TimCount >= 3 then
    self:CleanTimer()
    if self:GetOtherSubModule("Popup") then
      local errorMsg = Client_ErrorCode.QueryInfoTimeout
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(errorMsg)
    else
      _SP.Logger.Log("s_CSM_PDD_TeamData:OnTeamUpdateRsp: Word check failed, but Popup module not found.")
    end
    self:StartTimerOut()
  end
  self.TimCount = self.TimCount + 1
end

function s_CSM_S_StoreManager:CleanTimer()
  if not self.Timer_Out then
    self.TimCount = 0
    return
  end
  if self.Timer_Out:IsStart() then
    self.Timer_Out:Reset()
  end
  self.TimCount = 0
  _SP.Logger.Log("Log s_CSM_S_StoreManager:CleanTimerOut() ")
end

function s_CSM_S_StoreManager:StartTimerOut()
  if self.Timer_Out then
    self.Timer_Out:Start(true, self.TimeOut)
    _SP.Logger.Log("Log s_CSM_S_StoreManager:Timer_Out Start ")
  end
end

function s_CSM_S_StoreManager:UnRegisterTimerOut()
  if self.Timer_Out then
    self.Timer_Out:UnBind()
    self.Timer_Out = nil
  end
end

function s_CSM_S_StoreManager:ResgisterUMGDelegate()
  self.OnBuyCommodityBtnPressedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBuyCommodityBtnPressedDelegate:Register(self, self.OnBuyCommodityBtnPressed)
  self.OnBuySDKCommodityCallBackDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPayDoneDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUpdateGoodsInfoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_S_StoreManager:UnResgisterUMGDelegate()
  self.OnBuyCommodityBtnPressedDelegate = nil
end

function s_CSM_S_StoreManager:ResgisterSDKDelegate()
  if _SP.PaymentSystem then
    self.OnChargeInfoUpdateID = _SP.PaymentSystem:RegisterQuertProductDelegate(self, self.OnChargeInfoUpdate)
    self.OnPayDoneID = _SP.PaymentSystem:RegisterPayDoneDelegate(self, self.OnPayDone)
    self.OnPayShippedID = _SP.PaymentSystem:RegisterPayShippedDelegate(self, self.OnPayShipped)
  end
end

function s_CSM_S_StoreManager:UnResgisterSDKDelegate()
  if _SP.PaymentSystem then
    if self.OnChargeInfoUpdateID then
      _SP.PaymentSystem:UnRegisterQuertProductDelegate(self.OnChargeInfoUpdateID)
    end
    if self.OnPayDoneID then
      _SP.PaymentSystem:UnRegisterPayDoneDelegate(self.OnPayDoneID)
    end
    if self.OnPayShippedID then
      _SP.PaymentSystem:UnRegisterPayShippedDelegate(self.OnPayShippedID)
    end
  end
end

function s_CSM_S_StoreManager:RegisterMonthCardDelegate()
  local MonthCardModule = self:GetOtherSubModule("StoreModule")
  if nil ~= MonthCardModule then
    self.MonthCardInfoID = MonthCardModule:RegisterOnGetMonthCardInfo(self, self.OnMonthCardInfoRsp)
  end
end

function s_CSM_S_StoreManager:UnResgisterMonthCardDelegate()
  local MonthCardModule = self:GetOtherSubModule("StoreModule")
  if nil ~= MonthCardModule and self.MonthCardInfoID then
    MonthCardModule:UnRegisterOnMonthCardInfo(self.MonthCardInfoID)
    self.MonthCardInfoID = nil
  end
end

function s_CSM_S_StoreManager:RegisterOnGoodsInfoUpdate(luaobject, callback, ...)
  if self.OnUpdateGoodsInfoDelegate then
    return self.OnUpdateGoodsInfoDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_S_StoreManager:UnRegisterOnGoodsInfoUpdate(bindID)
  self.OnUpdateGoodsInfoDelegate:UnRegister(bindID)
end

function s_CSM_S_StoreManager:RegisterSDKBuyCommodityInfo(luaobject, callback, ...)
  if self.OnBuySDKCommodityCallBackDelegate then
    return self.OnBuySDKCommodityCallBackDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_S_StoreManager:UnRegisterSDKBuyCommodityInfo(bindID)
  self.OnBuySDKCommodityCallBackDelegate:UnRegister(bindID)
end

function s_CSM_S_StoreManager:RegisterNormalBuyCommodityInfo(luaobject, callback, ...)
  if self.OnNormalBuyCommodityCallBackDelegate then
    return self.OnNormalBuyCommodityCallBackDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_S_StoreManager:UnRegisterNormalBuyCommodityInfo(bindID)
  if self.OnNormalBuyCommodityCallBackDelegate then
    self.OnNormalBuyCommodityCallBackDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_StoreManager:UnRegisterOnPayDone(bindID)
  self.OnPayDoneDelegate:UnRegister(bindID)
end

function s_CSM_S_StoreManager:RegisterOnPayDone(luaobject, callback, ...)
  if self.OnPayDoneDelegate then
    return self.OnPayDoneDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_S_StoreManager:SetActiveShopGroupID(shopGroupID)
  self.ShopID = shopGroupID
end

function s_CSM_S_StoreManager:Test()
  local chargeItem1 = {
    ID = 1001,
    ChargeType = 0,
    SubID = 0,
    Currency = 0,
    RealPrice = 0,
    ShowPrice = 0,
    AreasID = {},
    StartTime = 0,
    EndTime = 0,
    PeriodType = 1,
    PeriodNum = 1
  }
  local chargeItem2 = {
    ID = 1003,
    ChargeType = 0,
    SubID = 0,
    Currency = 0,
    RealPrice = 0,
    ShowPrice = 0,
    AreasID = {},
    StartTime = 0,
    EndTime = 0,
    PeriodType = 1,
    PeriodNum = 1
  }
  local chargeItem3 = {
    ID = 2001,
    ChargeType = 0,
    SubID = 0,
    Currency = 0,
    RealPrice = 0,
    ShowPrice = 0,
    AreasID = {},
    StartTime = 0,
    EndTime = 0,
    PeriodType = 1,
    PeriodNum = 1
  }
  local chargeItem4 = {
    ID = 3001,
    ChargeType = 0,
    SubID = 0,
    Currency = 0,
    RealPrice = 0,
    ShowPrice = 0,
    AreasID = {},
    StartTime = 0,
    EndTime = 0,
    PeriodType = 1,
    PeriodNum = 1
  }
  local msgTable = {
    chargeItem1,
    chargeItem2,
    chargeItem3,
    chargeItem4
  }
  self:OnChargeInfoUpdate(msgTable)
end

return s_CSM_S_StoreManager
