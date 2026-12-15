local s_CSM_WPUI_Shop_BioproofingProducts = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPUI_Shop_BioproofingProducts:OnConstruct()
  self.AudioIdTab = {14070, 14060}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.WPCreatureStaticClass = require("Module/MainModule_WantedPoster/SM_WP_WantedPosterCreatureBuild/Utility/WPCreatureReader")
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterBionicsShopUI,
    AudioID = 0
  })
  self.ShopModule = self:GetOtherSubModule("WantedPosterShop")
  self.OnShopCommodityListHandle = self.ShopModule:RegisterShopCommodityListResult(self, self.OnShopCommodityList)
  self.OnBuyCommodityReturnHandle = self.ShopModule:RegisterBuyShopCommodityResult(self, self.OnBuyCommodityReturn)
  self.ItemListData = {}
  self.ItemListDataSort = {}
  self.CurShopId = 0
  self.PopupCurItemId = 0
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnUnInitialize()
  if self.OnShopCommodityListHandle then
    self.ShopModule:UnregisterShopCommodityListResult(self.OnShopCommodityListHandle)
    self.OnShopCommodityListHandle = nil
  end
  if self.OnBuyCommodityReturnHandle then
    self.ShopModule:UnregisterBuyShopCommodityResult(self.OnBuyCommodityReturnHandle)
    self.OnBuyCommodityReturnHandle = nil
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionLoad(Params, WaitingList)
  _SP.Logger.Log("s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionLoad")
  local ParamsVars
  if Params.LoadParams.SystemJump then
    ParamsVars = {}
    self.CurShopId = Params.LoadParams.SystemJump.IntArgs[1]
  elseif Params.LoadParams.OpenShop then
    self.CurShopId = Params.LoadParams.OpenShop.ShopID
  else
    _SP.Logger.LogError("s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionLoad  Get Params error")
    self:ExitSystem()
  end
  self.ItemListData = {}
  self.ItemListDataSort = {}
  self.ShopModule:RequestShopCommodityList(self.CurShopId)
  self:InitLevelData()
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemPath .. tostring("ShopData"))
  end
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionUnLoad(Params, WaitingList)
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionActive(Params)
  _SP.Logger.Log("s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionActive")
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionDeActive(Params)
  _SP.Logger.Log("s_CSM_WPUI_Shop_BioproofingProducts:OnSystemFunctionDeActive")
  self.ParentSubModule:SetShopUIOpen(false)
end

function s_CSM_WPUI_Shop_BioproofingProducts:InitLevelData()
  self.ItemListLevelData = {}
  local CurWantedPosterEntryID = 0
  local GamePlayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if GamePlayModule then
    CurWantedPosterEntryID = GamePlayModule:GetWantedPosterID() or 0
  else
    _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_BioproofingProducts:InitLevelData  Get SubModule:WantedPosterGameplay Failed"))
    return
  end
  local P_WPCreatureLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPCreatureLevelTable)
  if P_WPCreatureLevelTable then
    for _, info in pairs(P_WPCreatureLevelTable) do
      if info.WantedPosterEntryID and info.SilverCreatureID and CurWantedPosterEntryID == info.WantedPosterEntryID then
        self.ItemListLevelData[info.SilverCreatureID] = info.Level
      end
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_BioproofingProducts:InitLevelData  Get P_WPCreatureLevelTable Failed"))
  end
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnShopCommodityList(ShopID, CommodityList)
  if self.CurShopId ~= ShopID or not CommodityList then
    return
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  _SP.Logger.Log(string.format("s_CSM_WPUI_Shop_BioproofingProducts:OnShopCommodityList  ShopID:%d Get CommodityList", ShopID))
  local P_WantedPosterCreatureTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable)
  if not P_WantedPosterCreatureTable then
    _SP.Logger.LogCfgError("P_WantedPosterCreatureTable", nil, nil, "s_CSM_WPUI_Shop_BioproofingProducts:InitUITabData  Get P_WantedPosterCreatureTable Failed")
    return
  end
  local C_WantedPosterCreature = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterCreature)
  if not C_WantedPosterCreature then
    _SP.Logger.LogCfgError("C_WantedPosterCreature", nil, nil, "s_CSM_WPUI_Shop_BioproofingProducts:InitUITabData  Get C_WantedPosterCreature Failed")
    return
  end
  local C_SilverCreatureUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable)
  if not C_SilverCreatureUITable then
    _SP.Logger.LogCfgError("C_SilverCreatureUITable", nil, nil, "s_CSM_WPUI_Shop_BioproofingProducts:InitUITabData  Get C_SilverCreatureUITable Failed")
    return
  end
  self.ItemListDataSort = {}
  local ItemListDataSortLen = 0
  for _, ItemInfo in pairs(CommodityList) do
    local ItemId = ItemInfo.ID
    if not self.ItemListData[ItemId] then
      self.ItemListData[ItemId] = {}
      self.ItemListData[ItemId].Name = ""
      self.ItemListData[ItemId].IsLimitCont = false
      self.ItemListData[ItemId].DescID = 0
      self.ItemListData[ItemId].IconPath = ""
      self.ItemListData[ItemId].IconSmallPath = ""
      self.ItemListData[ItemId].QualityType = 1
      self.ItemListData[ItemId].CreatureEntryID = 0
      self.ItemListData[ItemId].LvStr = "Lv.0"
      self.ItemListData[ItemId].TagIdArr = {}
      self.ItemListData[ItemId].StoreNum = 0
      local ShopConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPShop, ItemId)
      if ShopConfig then
        self.ItemListData[ItemId].IsLimitCont = ShopConfig.LimitNum > 0
        local CreatureEntryID = ShopConfig.ResourceID
        if CreatureEntryID then
          self.ItemListData[ItemId].CreatureEntryID = CreatureEntryID
          local P_WantedPosterCreatureTableInfo = P_WantedPosterCreatureTable[CreatureEntryID]
          if P_WantedPosterCreatureTableInfo then
            local CreatureID = P_WantedPosterCreatureTableInfo.SilverCreatureID
            if self.ItemListLevelData[CreatureID] then
              self.ItemListData[ItemId].LvStr = "Lv." .. tostring(self.ItemListLevelData[CreatureID])
            end
            local C_SilverCreatureUITableInfo = C_SilverCreatureUITable[CreatureID]
            if C_SilverCreatureUITableInfo then
              self.ItemListData[ItemId].Name = _SP.MultiLanguageManager:GetLanguageTransData(C_SilverCreatureUITableInfo.Name)
              self.ItemListData[ItemId].IconPath = C_SilverCreatureUITableInfo.IconPathMiddle
              self.ItemListData[ItemId].IconSmallPath = C_SilverCreatureUITableInfo.IconPath
            else
              _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_BioproofingProducts:OnShopCommodityList  Get C_SilverCreatureUITable-ID:%d Failed", CreatureID))
            end
            self.ItemListData[ItemId].QualityType = P_WantedPosterCreatureTableInfo.Quality
          else
            _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_BioproofingProducts:OnShopCommodityList  Get P_WantedPosterCreatureTable-ID:%d Failed", CreatureEntryID))
          end
          local CreatureInfo = self.WPCreatureStaticClass.GetCreatureConfig(CreatureEntryID)
          if CreatureInfo then
            if CreatureInfo.Label then
              local LenTab = #CreatureInfo.Label
              for i = 1, LenTab do
                self.ItemListData[ItemId].TagIdArr[i] = CreatureInfo.Label[i]
              end
            end
            self.ItemListData[ItemId].DescID = CreatureInfo.SkillDesc or ""
            self.ItemListData[ItemId].DescText = CreatureInfo.SkillDescText or ""
            self.ItemListData[ItemId].HyperLinkTbl = CreatureInfo.Annotation
          else
            _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_BioproofingProducts:OnShopCommodityList  Get C_WantedPosterCreature-ID:%d Failed", CreatureEntryID))
          end
        else
          _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_BioproofingProducts:OnShopCommodityList  Get P_WPShop-ID:%d CreatureEntryID Failed", ItemId))
        end
        self.ItemListData[ItemId].StoreNum = ShopConfig.LimitNum - ItemInfo.BuyCount
      else
        _SP.Logger.LogWarn(string.format("s_CSM_WPUI_Shop_BioproofingProducts:OnShopCommodityList  Get P_WPShop-ID:%d  Failed", ItemId))
      end
    end
    self.ItemListData[ItemId].Cost_Money = ItemInfo.Price
    ItemListDataSortLen = ItemListDataSortLen + 1
    self.ItemListDataSort[ItemListDataSortLen] = ItemId
  end
  table.sort(self.ItemListDataSort)
  self.ParentSubModule:SetShopUIOpen(true)
end

function s_CSM_WPUI_Shop_BioproofingProducts:ReqBuyCommodity(CommodityId)
  _SP.Logger.Log(string.format("s_CSM_WPUI_Shop_BioproofingProducts:ReqBuyCommodity  CommodityId:%d    self.CurShopId:%d", CommodityId, self.CurShopId))
  self.ShopModule:RequestBuyShopItem(self.CurShopId, CommodityId, 1)
end

function s_CSM_WPUI_Shop_BioproofingProducts:OpenPopupWithCurItemId(CommodityId)
  self.PopupCurItemId = CommodityId
  self.ParentSubModule:SetPopUpShow(true)
end

function s_CSM_WPUI_Shop_BioproofingProducts:ReqBuyCommodityReplace(ReplacedCommodityId)
  _SP.Logger.Log(string.format("s_CSM_WPUI_Shop_BioproofingProducts:ReqBuyCommodityReplace  CommodityId:%d    ReplacedCommodityId:%d  self.CurShopId:%d", self.PopupCurItemId, ReplacedCommodityId, self.CurShopId))
end

function s_CSM_WPUI_Shop_BioproofingProducts:OnBuyCommodityReturn(ResultTab)
  _SP.Logger.Log(string.format("s_CSM_WPUI_Shop_BioproofingProducts:OnBuyCommodityReturn  Return-ShopID:%d    self.CurShopId:%d", ResultTab.ShopID, self.CurShopId))
  if ResultTab.ShopID ~= self.CurShopId or ResultTab.Result then
  else
  end
end

function s_CSM_WPUI_Shop_BioproofingProducts:GetShopItemListDataSort()
  return self.ItemListDataSort
end

function s_CSM_WPUI_Shop_BioproofingProducts:GetShopItemListData()
  return self.ItemListData
end

function s_CSM_WPUI_Shop_BioproofingProducts:GetSilverCreatureIdByItemId(ItemId)
  return self.ItemListData[ItemId].CreatureEntryID
end

function s_CSM_WPUI_Shop_BioproofingProducts:GetItemBgPathByQualityType(QualityType)
  local TemBgPath = ""
  if QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Green then
    TemBgPath = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_green.img_bg_shop_gold_green"
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Blue then
    TemBgPath = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_blue.img_bg_shop_blue"
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Purple then
    TemBgPath = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_purple.img_bg_shop_gold_purple"
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White then
    TemBgPath = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_grey.img_bg_shop_gold_grey"
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Gold then
    TemBgPath = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_blue.img_bg_shop_gold_blue"
  end
  return TemBgPath
end

function s_CSM_WPUI_Shop_BioproofingProducts:ExitSystem()
  _SP.Logger.Log("s_CSM_WPUI_Shop_BioproofingProducts:ExitSystem ")
  self.ShopModule:CloseShop()
  self.CurShopId = -1
end

function s_CSM_WPUI_Shop_BioproofingProducts:GetShopCostID()
  if self.WantedPosterGamePlay == nil then
    self.WantedPosterGamePlay = self:GetOtherSubModule("WantedPosterGameplay")
    if self.WantedPosterGamePlay == nil then
      _SP.Logger:LogError("s_WP_WantedPosterShopData:GetShopCostID WantedPosterGameplay is nil")
      return 0
    end
  end
  return self.WantedPosterGamePlay:GetWPCurrencyID()
end

function s_CSM_WPUI_Shop_BioproofingProducts:GetCurrencyCount()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if self.PlayerDetailDataModule == nil then
      _SP.Logger:LogError("s_WP_WantedPosterShopData:GetCurrencyCount PlayerDetailDataModule is nil")
      return 0
    end
  end
  return self.PlayerDetailDataModule:GetItemCount(self:GetShopCostID()) or 0
end

function s_CSM_WPUI_Shop_BioproofingProducts:GetShopCostItemIconPath()
  local CostTypePath = ""
  local ItemID = self:GetShopCostID()
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, ItemID)
  if MoneyData and MoneyData.IconPath then
    CostTypePath = MoneyData.IconPath
  end
  return CostTypePath
end

return s_CSM_WPUI_Shop_BioproofingProducts
