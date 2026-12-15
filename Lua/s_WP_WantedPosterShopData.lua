local s_WP_WantedPosterShopData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WantedPosterShopData:OnConstruct(waitingList)
  self.ShopModule = self:GetOtherSubModule("WantedPosterShop")
end

function s_WP_WantedPosterShopData:OnSystemFunctionConstruct(params, WaitingList)
  local Params = {}
  _SP.SystemFunctionController:GetSystemFunctionActiveParams(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterGemShopUI, Params)
  if Params.ActiveParams.SystemJump then
    self.CurShopId = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    self.CurShopId = Params.ActiveParams.OpenShop.ShopID
  else
    self:TryExitSystem()
  end
  if self.ShopModule then
    self.OnShopCommodityListHandle = self.ShopModule:RegisterShopCommodityListResult(self, self.OpenShipUseCommodityList)
    self.OnBuyCommodityReturnHandle = self.ShopModule:RegisterBuyShopCommodityResult(self, self.OnBuyCommodityReturn)
    self.ShopModule:RequestShopCommodityList(self.CurShopId)
  end
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("RequestShopCommodityList ShopData")
  end
end

function s_WP_WantedPosterShopData:OnInitialize(waitingList)
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterGemShopUI,
    WidgetName = "UMG_WP_WantedPosterGemShop"
  })
end

function s_WP_WantedPosterShopData:OnInitializeNetworkData(waitingList)
end

function s_WP_WantedPosterShopData:OnActive()
  self.WantedPosterUIDispatcherModule = self:GetOtherSubModule("WantedPosterUIDispatcher")
  self.GemDataSys = self:GetOtherSubModule("WantedPosterGemSystem")
  self.OnUpdateNowDisplay = _SP.DeclarationUtil.LuaDelegate()
end

function s_WP_WantedPosterShopData:OnClear(waitingList)
  if self.OnShopCommodityListHandle then
    self.ShopModule:UnregisterShopCommodityListResult(self.OnShopCommodityListHandle)
    self.OnShopCommodityListHandle = nil
  end
  if self.OnBuyCommodityReturnHandle then
    self.ShopModule:UnregisterBuyShopCommodityResult(self.OnBuyCommodityReturnHandle)
    self.OnBuyCommodityReturnHandle = nil
  end
end

function s_WP_WantedPosterShopData:OnUnInitialize()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.ProxyHandle then
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterGemShopUI)
    self.ProxyHandle = nil
  end
end

function s_WP_WantedPosterShopData:BindOnUpdateNowDisplay(LuaObject, CallBack, index, Widget)
  if not self.OnUpdateNowDisplay then
    self.OnUpdateNowDisplay = _SP.DeclarationUtil.LuaDelegate()
  end
  self.OnUpdateNowDisplay:Bind(LuaObject, CallBack, index, Widget)
end

function s_WP_WantedPosterShopData:UnBindOnUpdateNowDisplay()
  self.OnUpdateNowDisplay:UnBind()
end

function s_WP_WantedPosterShopData:OnSystemFunctionActive(Params, SystemFunctionType)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local UMG_WP_WantedPosterGemShop = ViewModel:GetWidgetLuaObject("UMG_WP_WantedPosterGemShop")
  UMG_WP_WantedPosterGemShop:SetUniFallViewList(self.CommodityList)
  self.ViewModel:OpenWidget("UMG_WP_WantedPosterGemShop")
end

function s_WP_WantedPosterShopData:OpenGemShopUI()
  self.CurShopId = 1001
  self.ShopModule:RequestShopCommodityList(self.CurShopId)
end

function s_WP_WantedPosterShopData:OpenShipUseCommodityList(ShopID, InCommodityList)
  if ShopID ~= self.CurShopId then
    return
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.CommodityList = {}
  for Key, Commodity in pairs(InCommodityList) do
    local CommodityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPShop, Commodity.ID)
    if CommodityData then
      local CommodityData = {
        CommodityID = CommodityData.ID,
        Type = CommodityData.ShopType,
        ItemID = CommodityData.ResourceID,
        ItemData = self:GetCommodityDataUse(CommodityData.ShopType, CommodityData.ResourceID),
        Price = Commodity.Price,
        RemainingCount = CommodityData.LimitNum - Commodity.BuyCount
      }
      if CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless then
        local P_WPBlessData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, CommodityData.ItemID)
        CommodityData.Bond = self:FilterBond(P_WPBlessData.Bond)
        CommodityData.Rare = P_WPBlessData.BlessType
      elseif CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic then
        local P_RelicInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, CommodityData.ItemID)
        CommodityData.Rare = P_RelicInfo.Quality
      elseif CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem then
        CommodityData.Rare = CommodityData.ItemData.SortID
      end
      table.insert(self.CommodityList, CommodityData)
    end
  end
end

function s_WP_WantedPosterShopData:GetCommodityDataUse(ShopType, ResourceID)
  if ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, ResourceID)
  elseif ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Creature then
  elseif ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, ResourceID)
  elseif ShopType == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, ResourceID)
  end
  return nil
end

function s_WP_WantedPosterShopData:ReqBuyCommodity(CommodityID)
  _SP.UIManager:DisableInput("s_WP_WantedPosterShopData")
  self.CommodityID = CommodityID
  self.ShopModule:RequestBuyShopItem(self.CurShopId, CommodityID, 1)
end

function s_WP_WantedPosterShopData:GetCommodityDataByID(CommodityID)
  local CommodityData = {}
  for index, value in pairs(self.CommodityList) do
    if value.CommodityID == CommodityID then
      CommodityData = value
    end
  end
  return CommodityData
end

function s_WP_WantedPosterShopData:OnBuyCommodityReturn(ResultTab)
  if ResultTab.ShopID == self.CurShopId then
    _SP.UIManager:EnableInput("s_WP_WantedPosterShopData")
    if ResultTab.Result then
      local CommodityData = self:GetCommodityDataByID(self.CommodityID)
      CommodityData.RemainingCount = CommodityData.RemainingCount - 1
      self.OnUpdateNowDisplay:ExecuteIfBind(self.CommodityList)
    else
    end
  end
end

function s_WP_WantedPosterShopData:GetGemDesc(GemID, NeedAddLevel)
  if nil == GemID then
    return ""
  end
  local Level = NeedAddLevel or 1
  if Level <= 0 then
    Level = 1
  end
  local GemData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  local HeroIndex = self.GemDataSys:GetGemInBag(GemID)
  local DescPrefixID
  if HeroIndex and 0 ~= HeroIndex then
    if 1 == HeroIndex then
      DescPrefixID = GemData.MainGemEffectPrefix
    else
      DescPrefixID = GemData.AssistGemEffectPrefix
    end
  else
    DescPrefixID = GemData.AllGemEffectPrefix
  end
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(GemData.GemEffectDesc))
  local ParamList = self.GemDataSys:GetGemLevelParamByLevel(GemID, Level)
  if ParamList then
    for index, value in pairs(ParamList) do
      local valueText = self:FormatValue(value.paramValue, value.format)
      valueText = string.gsub(valueText, "%%", "%%%%")
      Text = string.gsub(Text, "{" .. index - 1 .. "}", valueText)
    end
  end
  if DescPrefixID then
    Text = self:GetTextUseID(DescPrefixID) .. Text
  end
  return Text
end

function s_WP_WantedPosterShopData:GetShopCostItemIconPath()
  local CostTypePath = ""
  local ItemID = self:GetShopCostID()
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, ItemID)
  if MoneyData and MoneyData.IconPath then
    CostTypePath = MoneyData.IconPath
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if "" == CostTypePath and PlayerDetailDataModule then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local itemData = ItemTableReader:GetItemInfoById(ItemID)
    if itemData and itemData.Icon then
      CostTypePath = itemData.Icon
    end
  end
  return CostTypePath
end

function s_WP_WantedPosterShopData:GetShopCostItemNameID()
  local NameID = 0
  local ItemID = self:GetShopCostID()
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, ItemID)
  if MoneyData and MoneyData.NameID then
    NameID = MoneyData.NameID
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if 0 == NameID and PlayerDetailDataModule then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local itemData = ItemTableReader:GetItemInfoById(ItemID)
    if itemData and itemData.Name then
      NameID = itemData.Name
    end
  end
  return NameID
end

function s_WP_WantedPosterShopData:GetShopCostID()
  if self.WantedPosterGamePlay == nil then
    self.WantedPosterGamePlay = self:GetOtherSubModule("WantedPosterGameplay")
    if self.WantedPosterGamePlay == nil then
      _SP.Logger:LogError("s_WP_WantedPosterShopData:GetShopCostID WantedPosterGameplay is nil")
      return 0
    end
  end
  return self.WantedPosterGamePlay:GetWPCurrencyID()
end

function s_WP_WantedPosterShopData:GetCurrencyCount()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if self.PlayerDetailDataModule == nil then
      _SP.Logger:LogError("s_WP_WantedPosterShopData:GetCurrencyCount PlayerDetailDataModule is nil")
      return 0
    end
  end
  return self.PlayerDetailDataModule:GetItemCount(self:GetShopCostID()) or 0
end

function s_WP_WantedPosterShopData:TryExitSystem()
  _SP.UIManager:EnableInput("s_WP_WantedPosterShopData")
  if self.ProxyHandle == nil then
    return
  end
  self.ProxyHandle:TryExitSystem()
end

function s_WP_WantedPosterShopData:FormatValue(value, type)
  if nil == value then
    return ""
  end
  local v = math.abs(value)
  if 3 == type then
    v = v * 100
  elseif 4 == type then
    v = v / 100
  end
  v = math.floor(v * 100 + 0.5) / 100
  local str = string.format("%.2f", v)
  str = str:gsub("%.?0+$", "")
  if 2 == type or 3 == type or 4 == type then
    return str .. "%"
  end
  return str
end

function s_WP_WantedPosterShopData:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function s_WP_WantedPosterShopData:FilterBond(Bond)
  local BondInfo = {}
  if not Bond then
    return BondInfo
  end
  for i = 1, #Bond do
    local SplitResult = _SP.SPUtil.split(Bond[i], "=")
    local BondID, BondPoint = SplitResult[1], SplitResult[2]
    BondInfo[i] = {
      BondID = tonumber(BondID),
      BondPoint = tonumber(BondPoint)
    }
  end
  return BondInfo
end

return s_WP_WantedPosterShopData
