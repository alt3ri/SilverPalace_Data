local SPUtil = require("Util.SPUtil")
local s_WP_WPBSUI_BlessingShopUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPBSUI_BlessingShopUISystem:OnConstruct(waitingList)
  self.AudioIdTab = {14070, 14060}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.BlessingDataModule = self:GetOtherSubModule("Blessing")
  self.WantedPosterShopModule = self:GetOtherSubModule("WantedPosterShop")
  self.UpdateShopCommodityListDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ShopID = 1001
  self.ShopInfo = nil
  self.PreSelectedBlessingIndex = -2
  self.CurrSelectedBlessingIndex = -1
  self.PreBlessingListInfo = {}
  self.BlessingListInfo = {}
  self.BondChangePreviewInfos = {}
  self.CostType = _SP.DataManager.DataEnumTypeConfig.MoneyType.ThoughtSand
  self.CostTypePath = ""
  local MoneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MoneyTable)
  if MoneyTable and MoneyTable[self.CostType] then
    self.CostTypePath = MoneyTable[self.CostType].IconPath
  end
end

function s_WP_WPBSUI_BlessingShopUISystem:OnInitialize(waitingList)
end

function s_WP_WPBSUI_BlessingShopUISystem:OnInitializeNetworkData(waitingList)
end

function s_WP_WPBSUI_BlessingShopUISystem:GetShopCostTypeAndPath()
  return self.CostType, self.CostTypePath
end

function s_WP_WPBSUI_BlessingShopUISystem:OnActive()
end

function s_WP_WPBSUI_BlessingShopUISystem:OnClear(waitingList)
end

function s_WP_WPBSUI_BlessingShopUISystem:OnUnInitialize()
  if self.UpdateShopCommodityListDelegate then
    self.UpdateShopCommodityListDelegate = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_WP_WPBSUI_BlessingShopUISystem:RequestBlessingShopData()
  self.WantedPosterShopModule:RequestShopCommodityList(self.ShopID)
end

function s_WP_WPBSUI_BlessingShopUISystem:BroadcastBlessingShopData()
  self.UpdateShopCommodityListDelegate:Broadcast()
end

function s_WP_WPBSUI_BlessingShopUISystem:RegisterUpdateShopCommodityListDelegate(Object, Callback)
  self.UpdateShopCommodityListDelegate:Register(Object, Callback)
end

function s_WP_WPBSUI_BlessingShopUISystem:BuildShopBasicInfo(Params)
  if not Params then
    return
  end
  local ParamTable = Params.ActiveParams or Params.LoadParams
  if ParamTable.SystemJump then
    self.ShopID = ParamTable.SystemJump.IntArgs[1]
  elseif ParamTable.OpenShop then
    self.ShopID = ParamTable.OpenShop.ShopID
  end
end

function s_WP_WPBSUI_BlessingShopUISystem:GetShopID()
  return self.ShopID
end

function s_WP_WPBSUI_BlessingShopUISystem:SetSelectedBlessingIndex(PreIndex, CurrIndex)
  self.PreSelectedBlessingIndex = PreIndex
  self.CurrSelectedBlessingIndex = CurrIndex
end

function s_WP_WPBSUI_BlessingShopUISystem:GetSelectedBlessingIndex()
  return self.PreSelectedBlessingIndex, self.CurrSelectedBlessingIndex
end

function s_WP_WPBSUI_BlessingShopUISystem:CloseShop()
  self.WantedPosterShopModule:CloseShop()
end

function s_WP_WPBSUI_BlessingShopUISystem:Switch2BlessingBuild()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 1}, false)
end

function s_WP_WPBSUI_BlessingShopUISystem:BuildBlessingListInfo()
  local BlessingList = {}
  local ShopInfo = _SP.SPUtil.clone(self.WantedPosterShopModule:GetShopInfoByID(self.ShopID)).GoodsList
  self.ShopInfo = ShopInfo
  for i = 1, #ShopInfo do
    local ShopConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPShop, ShopInfo[i].ID)
    local BlessingID = ShopConfig.ResourceID
    local P_WPBlessData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessingID)
    local C_WPBlessData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, BlessingID)
    local MainIconID = C_WPBlessData.MainIconId
    local MainIconPath = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessMainIconTable, MainIconID).IconPath
    local SubIconID = C_WPBlessData.SubIconId
    local SubIconPath = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessSubIconTable, SubIconID).IconPath
    local BGPath = self:GetBlessingBGPath(P_WPBlessData.BlessType)
    local DescValueTbl = C_WPBlessData.DescValue
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(C_WPBlessData.Desc)
    if DescValueTbl and #DescValueTbl > 0 then
      DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValueTbl))
    end
    local BlessingInfo = {
      CommodityID = ShopInfo[i].ID,
      BlessingID = BlessingID,
      MainIconID = MainIconID,
      MainIconPath = MainIconPath,
      SubIconID = SubIconID,
      SubIconPath = SubIconPath,
      Bond = self:FilterBond(P_WPBlessData.Bond),
      BlessType = P_WPBlessData.BlessType,
      Name = C_WPBlessData.Name,
      Desc = C_WPBlessData.Desc,
      DescTextFinal = DescText,
      GoodsID = ShopInfo[i].goods_id,
      BuyCount = ShopInfo[i].BuyCount,
      Price = ShopInfo[i].Price,
      BGPath = BGPath,
      BuyLimit = ShopConfig.LimitNum
    }
    BlessingInfo.Purchasable = BlessingInfo.BuyLimit - BlessingInfo.BuyCount > 0
    BlessingList[#BlessingList + 1] = BlessingInfo
  end
  self.PreBlessingListInfo = self.BlessingListInfo
  self.BlessingListInfo = BlessingList
end

function s_WP_WPBSUI_BlessingShopUISystem:GetBlessingListInfo()
  return self.PreBlessingListInfo, self.BlessingListInfo
end

function s_WP_WPBSUI_BlessingShopUISystem:GetShopInfo()
  return self.ShopInfo
end

function s_WP_WPBSUI_BlessingShopUISystem:GetBlessingBGPath(BlessingType)
  local BGPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_01.bg_com_store_commoditybg_01"
  if BlessingType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
    BGPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_03.bg_com_store_commoditybg_03"
  elseif BlessingType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
    BGPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_04.bg_com_store_commoditybg_04"
  elseif BlessingType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
    BGPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_05.bg_com_store_commoditybg_05"
  end
  return BGPath
end

function s_WP_WPBSUI_BlessingShopUISystem:FilterBond(Bond)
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

function s_WP_WPBSUI_BlessingShopUISystem:CheckBondUpgradeAvailable(Index)
  local BondChangePreviewInfo = self.BondChangePreviewInfos[Index]
  local UpgradeAnimFlag = false
  for i = 1, #BondChangePreviewInfo do
    if BondChangePreviewInfo[i].UpgradeAnimFlag == true then
      UpgradeAnimFlag = BondChangePreviewInfo[i].UpgradeAnimFlag
    end
  end
  return UpgradeAnimFlag
end

function s_WP_WPBSUI_BlessingShopUISystem:GetFullBondDetails()
  local BondDetails = {}
  local OwnedBondInfos = self.BlessingDataModule:GetWPBondInfo()
  _SP.Logger.LogFormat("s_WP_WPBSUI_BlessingShopUISystem>>>GetFullBondDetails>>>OwnedBondInfos:%s", _SP.SPUtil.print_r_dump(OwnedBondInfos))
  local P_WPBlessBond = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable)
  for _, data in pairs(P_WPBlessBond) do
    local BondDetail, OwnedBondInfo = {}, OwnedBondInfos[data.ID] or {}
    BondDetail = {
      BondID = data.ID,
      BondPoint = OwnedBondInfo.BondPoint or 0,
      BondLevel = OwnedBondInfo.BondLevel or 0,
      BondStage = data.Bond or {}
    }
    BondDetails[data.ID] = BondDetail
  end
  _SP.Logger.LogFormat("s_WP_WPBSUI_BlessingShopUISystem>>>GetFullBondDetails>>>BondDetails:%s", _SP.SPUtil.print_r_dump(BondDetails))
  return BondDetails
end

function s_WP_WPBSUI_BlessingShopUISystem:BuildPreviewBondDetails()
  local BondDetails = self:GetFullBondDetails()
  local BondChangePreviewInfos = {}
  local BlessingListInfo = self.BlessingListInfo
  for index = 1, #BlessingListInfo do
    BondChangePreviewInfos[index] = {}
    local BlessingInfo = BlessingListInfo[index]
    local Blessing2BondInfo = BlessingInfo.Bond
    if Blessing2BondInfo then
      for i = 1, #Blessing2BondInfo do
        local BondID, BlessingBondPoint = Blessing2BondInfo[i].BondID, Blessing2BondInfo[i].BondPoint
        local CurrBondPoint, CurrBondLevel = BondDetails[BondID].BondPoint, BondDetails[BondID].BondLevel
        local ExpectedBondPoint, ExpectedBondLevel = CurrBondPoint + BlessingBondPoint, 0
        for j = 1, #BondDetails[BondID].BondStage do
          if ExpectedBondPoint >= BondDetails[BondID].BondStage[j] then
            ExpectedBondLevel = j
          end
        end
        local UpgradeAnimFlag = CurrBondLevel < ExpectedBondLevel
        local BondConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable, BondID)
        BondChangePreviewInfos[index][i] = {
          BondID = BondID,
          BondName = BondConfig.Name,
          CurrBondPoint = CurrBondPoint,
          CurrBondLevel = CurrBondLevel,
          ExpectedBondPoint = ExpectedBondPoint,
          ExpectedBondLevel = ExpectedBondLevel,
          UpgradeAnimFlag = UpgradeAnimFlag and BlessingInfo.Purchasable,
          BondStage = BondDetails[BondID].BondStage,
          TxtLevelVisible = BlessingInfo.Purchasable,
          BondColor = self:GetBondColor(CurrBondLevel)
        }
      end
    end
  end
  self.BondChangePreviewInfos = BondChangePreviewInfos
  _SP.Logger.LogFormat(string.format("s_WP_WPBSUI_BlessingShopUISystem>>>BuildPreviewBondDetails>>>BondChangePreviewInfos:%s", _SP.SPUtil.print_r_dump(BondChangePreviewInfos)))
end

function s_WP_WPBSUI_BlessingShopUISystem:GetModifiedElementsInList()
  local ModifiedElements
  local PreList, CurrList = self.PreBlessingListInfo, self.BlessingListInfo
  if _SP.SPUtil.CountTableNum(PreList) ~= _SP.SPUtil.CountTableNum(CurrList) then
    return ModifiedElements
  else
    ModifiedElements = {}
    for i = 1, #CurrList do
      local IsSame = _SP.SPUtil.TableIsSame(PreList[i], CurrList[i])
      if false == IsSame then
        ModifiedElements[#ModifiedElements + 1] = i
      end
    end
    return ModifiedElements
  end
end

function s_WP_WPBSUI_BlessingShopUISystem:GetPreviewBondDetails()
  return self.BondChangePreviewInfos
end

function s_WP_WPBSUI_BlessingShopUISystem:GetBondColor(Level)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local ColorInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, Level) or {}
  local BondColor = ColorInfo.BondColor
  if BondColor then
    LinearColor = _SP.UIUtil.HexToFLinearColor(BondColor .. "FF")
  end
  return LinearColor
end

function s_WP_WPBSUI_BlessingShopUISystem:BuyShopItem(ItemAmount)
  local CommodityID = self.BlessingListInfo[self.CurrSelectedBlessingIndex] and self.BlessingListInfo[self.CurrSelectedBlessingIndex].CommodityID or nil
  if CommodityID then
    self.WantedPosterShopModule:RequestBuyShopItem(self.ShopID, CommodityID, ItemAmount)
  end
end

function s_WP_WPBSUI_BlessingShopUISystem:GetShopCostItemIconPath()
  local CostTypePath = ""
  local ItemID = self:GetShopCostID()
  local PDD = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PDD then
    local itemInfo = PDD:GetOtherSubModule("ItemTableReader"):GetItemInfoById(ItemID)
    if nil ~= itemInfo then
      CostTypePath = itemInfo.Icon
    end
  end
  return CostTypePath
end

function s_WP_WPBSUI_BlessingShopUISystem:GetShopCostID()
  if self.WantedPosterGamePlay == nil then
    self.WantedPosterGamePlay = self:GetOtherSubModule("WantedPosterGameplay")
    if self.WantedPosterGamePlay == nil then
      _SP.Logger:LogError("s_WP_WPBSUI_BlessingShopUISystem:GetShopCostID WantedPosterGameplay is nil")
      return 0
    end
  end
  return self.WantedPosterGamePlay:GetWPCurrencyID()
end

function s_WP_WPBSUI_BlessingShopUISystem:GetCurrencyCount()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if self.PlayerDetailDataModule == nil then
      _SP.Logger:LogError("s_WP_WPBSUI_BlessingShopUISystem:GetCurrencyCount PlayerDetailDataModule is nil")
      return 0
    end
  end
  return self.PlayerDetailDataModule:GetItemCount(self:GetShopCostID()) or 0
end

return s_WP_WPBSUI_BlessingShopUISystem
