local s_BW_CDA_CharacterDealSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_CDA_CharacterDealSystem:OnConstruct()
  self:_Init()
  self:RegiserNetworkEvent()
end

function s_BW_CDA_CharacterDealSystem:OnInitialize()
  self.ShopModule = self:GetOtherSubModule("ShopModule")
  self:OnRequestShopData()
end

function s_BW_CDA_CharacterDealSystem:_Init()
  self.ShopID = 0
  self.ItemID = 0
  self.ActivityData = {StartTime = 0, EndTime = 0}
  self.ActivePoint = {TabPageRedPint = 0, RoleRedPoint = 0}
  self.ActSystemEnable = false
  self.Handler_ActivityData = nil
  self.ServerRedPoint = 0
  self.OnUpdateActiveRedPoint = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_CDA_CharacterDealSystem:OnUnInitialize()
  if self.Handler_ActivityData then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_ActivityData)
    self.Handler_ActivityData = nil
  end
  self:_Init()
end

function s_BW_CDA_CharacterDealSystem:OnInitializeNetworkData()
  local id = self.SubModuleConfig.ActivityID
end

function s_BW_CDA_CharacterDealSystem:RegiserNetworkEvent()
  self.Handler_ActivityData = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SIGNIN_ACTIVITY_DATA.cmd, self, self.recv_ActivityData)
end

function s_BW_CDA_CharacterDealSystem:OnRequestShopData(ShopID, ItemID)
  local ActivityTable = self:GetCharacterDealActivityTableData_C()
  if not ActivityTable then
    return
  end
  local Param = ActivityTable.Param
  self.ShopID = Param[1] or 0
  self.ItemID = Param[2] or 0
  self.ShopModule:InitShopNetData(self.ShopID)
end

function s_BW_CDA_CharacterDealSystem:GetItemLimitInfo()
  local retItem = {
    hasItem = false,
    constNum = 0,
    moneyType = 0
  }
  local shopItemLimit = self.ShopModule:GetShopInfoByID(self.ShopID)
  if not shopItemLimit or not shopItemLimit.CommodityInfos then
    return retItem
  end
  local item = shopItemLimit.CommodityInfos[self.ItemID] or nil
  if not item then
    return retItem
  end
  retItem.hasItem = item.StoreNum <= 0
  retItem.constNum = item.CostNum
  retItem.moneyType = item.MoneyType
  return retItem
end

function s_BW_CDA_CharacterDealSystem:GetCharacterDealActivityTableData_C()
  local ActivityType = _SP.DataManager.DataEnumTypeConfig.ActivityType.CharacterExchange
  local ActivityDataTbl_P = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ActivityTable, ActivityType)
  return ActivityDataTbl_P or nil
end

function s_BW_CDA_CharacterDealSystem:GetCharacterDealActivityTableData_P()
  local ActivityType = _SP.DataManager.DataEnumTypeConfig.ActivityType.CharacterExchange
  local ActivityDataTbl_P = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ActivityTable, ActivityType)
  return ActivityDataTbl_P or nil
end

function s_BW_CDA_CharacterDealSystem:recv_ActivityData(msg)
  _SP.Logger.Log("s_BW_CDA_CharacterDealSystem:recv_ActivityData: res: %s", tostring(msg.result))
  if 0 == msg.result and msg.activity_data then
    local actData = msg.activity_data
    if _SP.DataManager.DataEnumTypeConfig.ActivityType.CharacterExchange == actData.activity_id then
      self.ActivityData.StartTime = actData.start_time
      self.ActivityData.EndTime = actData.end_time
    end
  end
end

function s_BW_CDA_CharacterDealSystem:OnUpdateRedPoint(redPoint)
  local ActivePoint = 1
  if 1 == redPoint then
    ActivePoint = 0
  end
  self.ActivePoint.TabPageRedPint = ActivePoint
  self.ServerRedPoint = ActivePoint
  self:CheckRedPoint()
  self.OnUpdateActiveRedPoint:Broadcast(self.ActivePoint)
  _SP.Logger.Log("s_BW_CDA_CharacterDealSystem:OnUpdateActiveRedPoint: ActivePoint: %s", tostring(self.ActivePoint))
end

function s_BW_CDA_CharacterDealSystem:GetServerRedPoint()
  return self.ServerRedPoint
end

function s_BW_CDA_CharacterDealSystem:SendUpdateActiveRedPoint()
  _SP.Logger.Log("s_BW_CDA_CharacterDealSystem:SendUpdateRedPoint: SendUpdateRedPoint")
end

function s_BW_CDA_CharacterDealSystem:CheckRedPoint()
  local itemLimitInfo = self:GetItemLimitInfo()
  if itemLimitInfo.hasItem then
    self.ActivePoint.RoleRedPoint = 0
    if 0 == self.ServerRedPoint then
      self.ActivePoint.TabPageRedPint = 0
    end
  else
    local curMoney = _SP.NetWork:GetMoneyAmount(itemLimitInfo.moneyType)
    self.ActivePoint.RoleRedPoint = curMoney >= itemLimitInfo.constNum and 1 or 0
    if 0 == self.ServerRedPoint then
      self.ActivePoint.TabPageRedPint = self.ActivePoint.RoleRedPoint
    end
  end
end

function s_BW_CDA_CharacterDealSystem:GetActiveRedPoint()
  self:CheckRedPoint()
  return self.ActivePoint
end

function s_BW_CDA_CharacterDealSystem:GetActiveEnable()
  return self.ActSystemEnable
end

function s_BW_CDA_CharacterDealSystem:GetCharacterDealActivityTimeInfo()
  local ActivityDataTbl_P = self:GetCharacterDealActivityTableData_P()
  if not ActivityDataTbl_P then
    return nil
  end
  local ActivityTimeData = {}
  ActivityTimeData.StartTime = ActivityDataTbl_P.TimeOffsetStart
  ActivityTimeData.EndTime = ActivityDataTbl_P.TimeOffsetStop
  return ActivityTimeData
end

function s_BW_CDA_CharacterDealSystem:BindUpdateActiveRedPointDelegate(luaobject, callback, ...)
  if self.OnUpdateActiveRedPoint ~= nil then
    return self.OnUpdateActiveRedPoint:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_BW_CDA_CharacterDealSystem:UnBindUpdateActiveRedPointDelegate(bind_id)
  if self.OnUpdateActiveRedPoint ~= nil then
    self.OnUpdateActiveRedPoint:UnRegister(bind_id)
  end
end

return s_BW_CDA_CharacterDealSystem
