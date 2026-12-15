local c_UMG_WP_WantedPosterShop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local FakeRareSet = {
  [1] = 3,
  [2] = 4,
  [3] = 2
}
local WantedPosterQualityTypeToItemQuality = {
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative] = 6,
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = 3,
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = 4,
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = 5
}
local TipType = {
  [0] = 0,
  [1] = 1,
  [2] = 2
}
local ENTRY_TYPE = {
  GEM = 0,
  BLESS = 1,
  RELIC = 2
}
local ShopType = {
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem] = ENTRY_TYPE.GEM,
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic] = ENTRY_TYPE.RELIC,
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless] = ENTRY_TYPE.BLESS
}
local Label = {
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem] = 1910000203,
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic] = 1910000120,
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless] = 1910000114
}
local SHOP_TOP_SETUP_CONFIG = {
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem] = {
    IconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Catalyst.T_RogueCheck_Icon_Catalyst",
    TransID = 1910000193
  },
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic] = {
    IconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Souvenir.T_RogueCheck_Icon_Souvenir",
    TransID = 1910000014
  },
  [_SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless] = {
    IconPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueCheck/T_RogueCheck_Icon_Reception.T_RogueCheck_Icon_Reception",
    TransID = 1910000008
  }
}
local SHOP_TITLE_ENTRY_CLASS = 0
local SHOP_LIST_ENTRY_CLASS = 1
local ITEM_LIST_CONFIG = {
  [ENTRY_TYPE.GEM] = {
    WidgetName = "UniFallView_Item",
    SwitcherIndex = 0
  },
  [ENTRY_TYPE.RELIC] = {
    WidgetName = "UniFallView_RelicItem",
    SwitcherIndex = 1
  },
  [ENTRY_TYPE.BLESS] = {
    WidgetName = "UniFallView_BlessItem",
    SwitcherIndex = 2
  }
}
local ENABLE_TOP_NAV_CONTEXT = true

function c_UMG_WP_WantedPosterShop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ItemTooltip_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_CostNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Purchase_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ShopDataSys = self:GetSubModuleSystem("ShopDataSystem")
  self:SetWidgetLuaBindingValue("Btn_GemRoute_UMG_InputPrompt_WBPText", "<img id=\"Gamepad_RightThumbstick\"/>")
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1010700015)
  self:SetWidgetLuaBindingLocalizedText("Btn_Purchase_Text_Info_Text", 1010700106)
  self.BindHandler = {}
  self.ItemListByShopType = {}
  self.ShopListEntryByType = {}
  self.ShopModule = self:GetOtherSubModule("WantedPosterShop")
  self.GemDataSys = self:GetOtherSubModule("WantedPosterGemSystem")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.HeroGemSlotGroupController = PlatformUIModule:GetWidgetController("WantedPoster_HeroGemGroup", self.WidgetBP.UMG_WP_HilbertSlotGroup)
  end
  self.Remodel_CombinationController = {}
  self.Merge_CombinationController = {}
  self.Tips = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_WP_WantedPosterShop:OnUnInitialize()
  self:UnRegisterShopTypeEntryList()
  self:UnRegisterShopCommodityList()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.HeroGemSlotGroupController then
    self.HeroGemSlotGroupController:Release()
    self.HeroGemSlotGroupController = nil
  end
  if self.HyperLinkHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HyperLinkHandle)
    self.HyperLinkHandle = nil
  end
  if self.ItemTooltipInfo then
    self.ItemTooltipInfo:OnDestroy()
    self.ItemTooltipInfo = nil
  end
  if self.bindLink then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLink)
    self.bindLink = nil
  end
end

function c_UMG_WP_WantedPosterShop:OnShow()
  self.ChoiceIndex = 1
  self.ChoiceType = _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem
  self:RegisterShopTypeEntryList()
  self:InitTop()
end

function c_UMG_WP_WantedPosterShop:OnHidden()
  if self.ShopDataSys then
    self.ShopDataSys:UnBindOnUpdateNowDisplay()
  end
  self:UnRegisterShopTypeEntryList()
end

function c_UMG_WP_WantedPosterShop:InitTop()
  if not self.WidgetBP or not self.WidgetBP.UMG_Common_Top then
    _SP.Logger.LogError("c_UMG_WP_WantedPosterShop:InitTop UMG_Common_Top is nil pls check")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1010700015)
  local TopInfoWidget = self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group
  if not TopInfoWidget then
    _SP.Logger.LogError("c_UMG_WP_WantedPosterShop:InitTop UMG_Common_TopInfo_Group is nil pls check")
    return
  end
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(TopInfoWidget)
  if not TopInfoController then
    _SP.Logger.LogError("c_UMG_WP_WantedPosterShop:InitTop TopInfoController is nil pls check")
    return
  end
  self.TopInfoController = TopInfoController
  local TopController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if TopController then
    TopController:BindCloseBtnClick(self, self.OnTopCloseClicked)
  else
    _SP.Logger.LogError("c_UMG_WP_WantedPosterShop:InitTop UMG_Common_Top \230\142\167\229\136\182\229\153\168\228\184\186 nil\239\188\140\229\133\179\233\151\173\233\148\174\229\143\175\232\131\189\229\164\177\230\149\136")
  end
  self.CurTopSetUpType = nil
  self:RefreshTopSetUpButton(self.ChoiceType)
  TopInfoController:SetTag_SPNamedSlot_Custom3(nil)
  local CurrencyID = self.ShopDataSys and self.ShopDataSys:GetShopCostID()
  if CurrencyID then
    TopInfoController:SetCurrencyInfoList({
      {ItemID = CurrencyID, bShowAddButton = true}
    })
  else
    TopInfoController:SetCurrencyInfoList(nil)
  end
  self:ApplyTopSetUpNavigationContext()
end

function c_UMG_WP_WantedPosterShop:ApplyTopSetUpNavigationContext()
  if not self.TopInfoController then
    return
  end
  if not ENABLE_TOP_NAV_CONTEXT then
    return
  end
  self.TopInfoController:SetNavigationContextId(2)
  local SetUpWidget = self.TopInfoController:GetNameSlotActiveWidget("SPNamedSlot_Custom2")
  if SetUpWidget then
    _SP.UIManager:SetNavigationContextId(SetUpWidget, 1, false, false)
  end
end

function c_UMG_WP_WantedPosterShop:RefreshTopSetUpButton(ShopTypeEnum)
  if not self.TopInfoController then
    return
  end
  ShopTypeEnum = ShopTypeEnum or self.ChoiceType
  if self.CurTopSetUpType == ShopTypeEnum then
    return
  end
  local Config = SHOP_TOP_SETUP_CONFIG[ShopTypeEnum]
  if not Config then
    return
  end
  self.CurTopSetUpType = ShopTypeEnum
  self.TopInfoController:SetTag_SPNamedSlot_Custom2("SetUp", Config.IconPath, Config.TransID, self, self.OnTopSetUpClicked)
  self:ApplyTopSetUpNavigationContext()
end

function c_UMG_WP_WantedPosterShop:OnTopSetUpClicked()
  _SP.SystemFunctionController:SwitchDependentGroup("HilbertActivatorBagDependent", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {
    BagType = 2,
    OpenTabType = ShopType[self.ChoiceType]
  }, false)
end

function c_UMG_WP_WantedPosterShop:SetUniFallViewList(InCommodityList)
  self.CommodityList = {}
  local ShopLabelByType = {}
  for key, value in pairs(InCommodityList) do
    local Type = ShopType[value.Type]
    if not self.CommodityList[Type] then
      self.CommodityList[Type] = {}
    end
    self.CommodityList[Type][#self.CommodityList[Type] + 1] = value
    ShopLabelByType[Type] = Label[value.Type]
  end
  self.ShopLabelByType = ShopLabelByType
  self:UnRegisterShopCommodityList()
  local ListNum = 0
  local SortedTypes = {}
  for k, v in pairs(self.CommodityList) do
    table.sort(v, function(a, b)
      local rareA = a and a.Rare or 0
      local rareB = b and b.Rare or 0
      if rareA ~= rareB then
        return rareA > rareB
      end
    end)
    ListNum = ListNum + 1
    SortedTypes[#SortedTypes + 1] = k
  end
  table.sort(SortedTypes)
  self.SortedShopTypes = SortedTypes
  self.ItemListByShopType = {}
  self.bShopItemSelected = false
  local EntryList = {}
  for _ = 1, ListNum do
    EntryList[#EntryList + 1] = SHOP_TITLE_ENTRY_CLASS
    EntryList[#EntryList + 1] = SHOP_LIST_ENTRY_CLASS
  end
  self.WidgetBP.CustomView_List:SetEntryList(EntryList)
end

function c_UMG_WP_WantedPosterShop:SetShopCommodityList(CommodityList, ShopTypeIndex, ItemList)
  if not ItemList then
    return
  end
  ItemList:BP_ResetItems(#(self.CommodityList[ShopTypeIndex] or {}))
end

function c_UMG_WP_WantedPosterShop:OnCommodityTagInitialized(deleID, index, Widget)
  Widget.Txt_Type:SetText(self:GetTextUseID(self.LabelList[index + 1]))
  if 0 == self.LabelList[index + 1] then
    _SP.Logger.Log("c_UMG_WP_WantedPosterShop:OnCommodityTagInitialized \229\189\147\229\137\141\230\149\176\230\141\174\233\148\153\232\175\175")
  end
end

function c_UMG_WP_WantedPosterShop:RegisterShopTypeEntryList()
  local CustomView = self.WidgetBP.CustomView_List
  if not CustomView then
    return
  end
  self:UnRegisterShopTypeEntryList()
  if CustomView.BP_OnEntryInitialized then
    self.ShopTypeEntryBind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomView.BP_OnEntryInitialized, self, self.OnShopTypeEntryInitialized)
  end
  if CustomView.BP_OnEntryReleased then
    self.ShopTypeEntryUnBind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomView.BP_OnEntryReleased, self, self.OnShopTypeEntryReleased)
  end
  if CustomView.BP_OnListRefreshed then
    self.ShopTypeListRefreshed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(CustomView.BP_OnListRefreshed, self, self.OnShopTypeListRefreshed)
  end
  if CustomView.BP_OnListInitFinished then
    self.ShopTypeInitFinishedBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(CustomView.BP_OnListInitFinished, self, self.OnShopTypeEntryInitFinished)
  end
  self:InitShopTypeEntries()
end

function c_UMG_WP_WantedPosterShop:InitShopTypeEntries()
  local CustomView = self.WidgetBP.CustomView_List
  if not CustomView then
    return
  end
  self.InitedShopTypeEntry = self.InitedShopTypeEntry or {}
  local Num = CustomView:GetEntryListNum() or 0
  for Index = 0, Num - 1 do
    local EntryWidget = CustomView:GetEntryWidgetFromItem(Index)
    if EntryWidget then
      self:OnShopTypeEntryInitialized(nil, Index, EntryWidget)
    end
  end
end

function c_UMG_WP_WantedPosterShop:UnRegisterShopTypeEntryList()
  for _, Key in ipairs({
    "ShopTypeEntryBind",
    "ShopTypeEntryUnBind",
    "ShopTypeListRefreshed",
    "ShopTypeInitFinishedBind"
  }) do
    if self[Key] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self[Key])
      self[Key] = nil
    end
  end
  self.InitedShopTypeEntry = nil
end

function c_UMG_WP_WantedPosterShop:GetShopTypeByEntryIndex(EntryIndex)
  local ShopTypes = self.SortedShopTypes
  local ShopTypeIndex = ShopTypes and ShopTypes[math.floor(EntryIndex / 2) + 1]
  if not ShopTypeIndex then
    return nil, false
  end
  return ShopTypeIndex, 0 == EntryIndex % 2
end

function c_UMG_WP_WantedPosterShop:OnShopTypeEntryInitFinished()
  self.WidgetBP.CustomView_List:BP_SetSelectedItem(1)
end

function c_UMG_WP_WantedPosterShop:OnShopTypeEntryInitialized(deleID, EntryIndex, EntryWidget)
  local ShopTypeIndex, IsTitle = self:GetShopTypeByEntryIndex(EntryIndex)
  if not ShopTypeIndex then
    return
  end
  self.InitedShopTypeEntry = self.InitedShopTypeEntry or {}
  if self.InitedShopTypeEntry[EntryIndex] == EntryWidget then
    return
  end
  self.InitedShopTypeEntry[EntryIndex] = EntryWidget
  if IsTitle then
    if ENABLE_TOP_NAV_CONTEXT then
      _SP.UIManager:SetNavigationContextId(EntryWidget, 1, false, false)
    end
    local LabelID = self.ShopLabelByType and self.ShopLabelByType[ShopTypeIndex]
    if LabelID then
      EntryWidget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(LabelID))
    end
    return
  end
  self:SetupShopItemList(ShopTypeIndex, EntryWidget)
end

function c_UMG_WP_WantedPosterShop:OnShopTypeEntryReleased(deleID, EntryIndex, EntryWidget)
  self.InitedShopTypeEntry = self.InitedShopTypeEntry or {}
  self.InitedShopTypeEntry[EntryIndex] = nil
  local ShopTypeIndex, IsTitle = self:GetShopTypeByEntryIndex(EntryIndex)
  if not ShopTypeIndex or IsTitle then
    return
  end
  self:UnRegisterShopCommodityListByType(ShopTypeIndex)
  if self.ItemListByShopType then
    self.ItemListByShopType[ShopTypeIndex] = nil
  end
end

function c_UMG_WP_WantedPosterShop:OnShopTypeListRefreshed(deleID)
  self:InitShopTypeEntries()
  local ShopTypeIndex = ShopType[self.ChoiceType]
  local ItemList = self.ItemListByShopType and self.ItemListByShopType[ShopTypeIndex]
  if not ItemList then
    return
  end
  self.ChoiceIndex = self.ChoiceIndex or 1
  if not ItemList:GetEntryWidgetFromItem(self.ChoiceIndex - 1) then
    return
  end
  self.bShopItemSelected = true
  self:OnClickedShopCommodityItem(nil, self.ChoiceIndex, ShopTypeIndex, ItemList)
end

function c_UMG_WP_WantedPosterShop:SetupShopItemList(ShopTypeIndex, EntryWidget)
  local Config = ITEM_LIST_CONFIG[ShopTypeIndex]
  if not Config then
    return
  end
  if EntryWidget.WidgetSwitcher_State then
    EntryWidget.WidgetSwitcher_State:SetActiveWidgetIndex(Config.SwitcherIndex)
  end
  local ItemList = EntryWidget[Config.WidgetName]
  if not ItemList then
    _SP.Logger.LogWarn(string.format("c_UMG_WP_WantedPosterShop:SetupShopItemList \230\156\170\230\137\190\229\136\176\230\142\167\228\187\182 %s", tostring(Config.WidgetName)))
    return
  end
  self.ItemListByShopType = self.ItemListByShopType or {}
  self.ItemListByShopType[ShopTypeIndex] = ItemList
  self.ShopListEntryByType = self.ShopListEntryByType or {}
  self.ShopListEntryByType[ShopTypeIndex] = EntryWidget
  self.ChoiceIndex = self.ChoiceIndex or 1
  self.ChoiceType = self.ChoiceType or 1
  if self.ShopDataSys then
    self.ShopDataSys:BindOnUpdateNowDisplay(self, self.SetShopCommodityList, ShopTypeIndex, ItemList)
  end
  self:RegisterShopCommodityList(ShopTypeIndex, ItemList)
  ItemList:BP_ResetItems(#(self.CommodityList[ShopTypeIndex] or {}))
  self:ApplyShopListNavigation(EntryWidget, ItemList)
end

function c_UMG_WP_WantedPosterShop:OnInputDeviceChanged(InputDeviceType)
  if 2 ~= InputDeviceType then
    return
  end
  local ShopTypeIndex = ShopType[self.ChoiceType]
  local EntryWidget = self.ShopListEntryByType and self.ShopListEntryByType[ShopTypeIndex]
  local ItemList = self.ItemListByShopType and self.ItemListByShopType[ShopTypeIndex]
  if not EntryWidget or not ItemList then
    return
  end
  self:ApplyShopListNavigation(EntryWidget, ItemList)
  self.ChoiceIndex = self.ChoiceIndex or 1
end

function c_UMG_WP_WantedPosterShop:ApplyShopListNavigation(EntryWidget, ItemList)
end

function c_UMG_WP_WantedPosterShop:RegisterShopCommodityList(ShopTypeIndex, ItemList)
  local Handler = self.BindHandler[ShopTypeIndex] or {}
  self.BindHandler[ShopTypeIndex] = Handler
  Handler.Item = Handler.Item or {}
  if Handler.Bind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handler.Bind)
  end
  if Handler.UnBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handler.UnBind)
  end
  Handler.Bind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ItemList.BP_OnEntryInitialized, self, self.OnShopCommodityInitialized, ShopTypeIndex, ItemList)
  Handler.UnBind = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ItemList.BP_OnEntryReleased, self, self.OnShopCommodityReleased, ShopTypeIndex)
end

function c_UMG_WP_WantedPosterShop:UnRegisterShopCommodityList()
  for ShopTypeIndex in pairs(self.BindHandler) do
    self:UnRegisterShopCommodityListByType(ShopTypeIndex)
  end
end

function c_UMG_WP_WantedPosterShop:UnRegisterShopCommodityListByType(ShopTypeIndex)
  local Handler = self.BindHandler[ShopTypeIndex]
  if not Handler then
    return
  end
  for _, DelegateKey in ipairs({"Bind", "UnBind"}) do
    if Handler[DelegateKey] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handler[DelegateKey])
      Handler[DelegateKey] = nil
    end
  end
  for _, Handle in pairs(Handler.Item or {}) do
    if Handle then
      _SP.UIUtil.UnbindButtonClickWithTolerance(Handle)
    end
  end
  Handler.Item = {}
end

function c_UMG_WP_WantedPosterShop:OnShopCommodityInitialized(deleID, index, Widget, ShopTypeIndex, ItemList)
  self:OnShopCommodityReleased(deleID, index, Widget, ShopTypeIndex)
  index = index + 1
  local Handler = self.BindHandler[ShopTypeIndex]
  if not Handler then
    return
  end
  Handler.Item = Handler.Item or {}
  if Handler.Item[index] then
    _SP.UIUtil.UnbindButtonClickWithTolerance(Handler.Item[index])
    Handler.Item[index] = nil
  end
  Handler.Item[index] = _SP.UIUtil.BindButtonClickWithTolerance(Widget.Btn_Click, self, self.OnClickedShopCommodityItem, nil, ItemList, index, ShopTypeIndex, ItemList)
  self:UpdataShopCommodity(index, Widget, ShopTypeIndex, ItemList)
  self:TrySelectDefaultCommodity(index, ShopTypeIndex, ItemList)
end

function c_UMG_WP_WantedPosterShop:TrySelectDefaultCommodity(index, ShopTypeIndex, ItemList)
  if self.bShopItemSelected or 1 ~= index then
    return
  end
  if ShopTypeIndex ~= self.SortedShopTypes[1] then
    return
  end
  self.bShopItemSelected = true
  self.ChoiceIndex = 1
  self:OnClickedShopCommodityItem(nil, 1, ShopTypeIndex, ItemList)
end

function c_UMG_WP_WantedPosterShop:OnShopCommodityReleased(deleID, index, Widget, ShopTypeIndex)
  local Handler = self.BindHandler[ShopTypeIndex]
  local Handle = Handler and Handler.Item and Handler.Item[index + 1]
  if Handle then
    _SP.UIUtil.UnbindButtonClickWithTolerance(Handle)
    Handler.Item[index + 1] = nil
  end
end

function c_UMG_WP_WantedPosterShop:OnClickedShopCommodityItem(deleID, index, UniFallViewindex, UniFallViewWidget)
  self:SwitchChoiceIndex(index, UniFallViewindex, UniFallViewWidget)
  self.bCanBuy = false
  local CommodityData = self.CommodityList[UniFallViewindex][index]
  if CommodityData then
    self:RefreshRightItemDetail(CommodityData)
    local Purchasable = true
    local CostTypePath = ""
    local MyCoinNum = 0
    local Name = CommodityData.ItemData.Name
    if CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem then
      Name = CommodityData.ItemData.GemName
      self:UpdateGemListShow(CommodityData)
    end
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", Name)
    Purchasable = CommodityData.RemainingCount > 0
    if self.ShopDataSys then
      CostTypePath = self.ShopDataSys:GetShopCostItemIconPath()
      MyCoinNum = self.ShopDataSys:GetCurrencyCount()
    end
    self.WidgetBinding.Btn_Confirm_ActiveWidgetIndex = Purchasable and 1 or 0
    self.IconLoader:LoadIcon(CostTypePath, self, self.OnLoadCoinIcon)
    local CostStr = tostring(CommodityData.Price)
    if Purchasable then
      if MyCoinNum < CommodityData.Price then
        local LackStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000101)
        CostStr = UE.USPFunctionLibrary.FormatText_CPP(LackStr, CostStr)
      else
        self.bCanBuy = true
      end
      self.HeroGemSlotGroupController:SetGemPreviewByGemID(CommodityData.ItemID)
    else
      self.HeroGemSlotGroupController:SetGemPreviewByGemID(CommodityData.ItemID)
      self.WidgetBinding.Btn_Confirm_ActiveWidgetIndex = 1
      CostStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700023)
      self.HeroGemSlotGroupController:RemoveAllGemPreview()
    end
    self.WidgetBinding.Text_CostNum_Text = CostStr
  end
  self:UpdateBtnPurchaseState()
end

function c_UMG_WP_WantedPosterShop:UpdateBtnPurchaseState()
  self.WidgetBP.Btn_Purchase:WBPSetDisable(not self.bCanBuy)
end

function c_UMG_WP_WantedPosterShop:UpdataShopCommodity(index, Widget, UniFallViewindex, UniFallViewWidget)
  if not Widget then
    Widget = UniFallViewWidget:GetEntryWidgetFromItem(index - 1)
    if not Widget then
      return
    end
  end
  local CommodityData = self.CommodityList[UniFallViewindex][index]
  if not CommodityData then
    return
  end
  local BGPath = ""
  local Name = CommodityData.ItemData.Name
  local Purchasable = CommodityData.RemainingCount > 0
  if CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem then
    Name = CommodityData.ItemData.GemName
    self.IconLoader:LoadIcon(CommodityData.ItemData.GemIcon, self, self.OnLoadItemIcon, index, Widget)
    local GemLevel = self.GemDataSys:GetGemLevel(CommodityData.ItemID) or 0
    if CommodityData.RemainingCount > 0 then
      GemLevel = GemLevel + 1
    end
    if 0 == GemLevel then
      GemLevel = 1
    end
    Widget.Text_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_Num:SetText(self:GetFormattedTransText(1910000149, GemLevel))
    BGPath = "/Game/UI/Common/Atlas/Icon/Rogue/RogueQualityBg/T_RogueQualityBg_07.T_RogueQualityBg_07"
  elseif CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic then
    Widget.Text_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.IconLoader:LoadIcon(CommodityData.ItemData.IconPath, self, self.OnListLoadIcon, UniFallViewWidget, index, "Img_ItemIcon")
    local RareType = WantedPosterQualityTypeToItemQuality[CommodityData.Rare]
    BGPath = string.format("/Game/UI/Common/Atlas/Icon/Rogue/RogueQualityBg/T_RogueQualityBg_0%s.T_RogueQualityBg_0%s", RareType, RareType)
  elseif CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless then
    _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(Widget.Img_ItemIcon, CommodityData.ItemData.MainIconId)
    Widget.HB_BondIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    if CommodityData.Bond[1] then
      Widget.HB_BondIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Img_BondIcon, CommodityData.Bond[1].BondID, true)
    end
    _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(Widget.Img_ItemIcon_1, CommodityData.ItemData.SubIconId)
    local RareType = WantedPosterQualityTypeToItemQuality[CommodityData.Rare]
    BGPath = string.format("/Game/UI/Common/Atlas/Icon/Rogue/RogueQualityBg/T_RogueQualityBg_0%s.T_RogueQualityBg_0%s", RareType, RareType)
  end
  Widget.Txt_ProductName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Name))
  Widget.Txt_ItemNum:SetText(CommodityData.Price)
  local LinearColor
  local SlateColor = UE.FSlateColor()
  if self.ShopDataSys then
    local MyCoinNum = self.ShopDataSys:GetCurrencyCount()
    if MyCoinNum < CommodityData.Price then
      LinearColor = self.WidgetBP.ItemNumColor1
    else
      LinearColor = self.WidgetBP.ItemNumColor2
    end
    local CostTypePath = self.ShopDataSys:GetShopCostItemIconPath()
    self.IconLoader:LoadIcon(CostTypePath, self, self.OnLoadCoinIcon, index, UniFallViewWidget)
  end
  if LinearColor then
    SlateColor.SpecifiedColor = LinearColor
    Widget.Txt_ItemNum:SetColorAndOpacity(SlateColor)
  end
  local SelectNode = Widget.Select or Widget.SelectPanel
  if self.ChoiceIndex == index and ShopType[self.ChoiceType] == UniFallViewindex then
    SelectNode:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    SelectNode:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Purchasable then
    Widget.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local Txt_SellOut = Widget.Tet_SellOut or Widget.Txt_SellOut
    Txt_SellOut:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010700016))
    Widget.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if "" ~= BGPath then
    self.IconLoader:LoadIcon(BGPath, self, self.OnListLoadIcon, UniFallViewWidget, index, "Img_ItemBg")
  end
end

function c_UMG_WP_WantedPosterShop:SwitchChoiceIndex(Index, UniFallViewindex, UniFallViewWidget)
  if self.ChoiceType and self.ChoiceIndex then
    local PreItemList = self.ItemListByShopType and self.ItemListByShopType[ShopType[self.ChoiceType]]
    if PreItemList then
      local PreWidget = PreItemList:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
      if PreWidget then
        local SelectNode = PreWidget.Select or PreWidget.SelectPanel
        SelectNode:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  local CommodityData = self.CommodityList[UniFallViewindex][Index]
  self.ChoiceType = CommodityData.Type
  self.ChoiceIndex = Index
  if UniFallViewWidget then
    local Widget = UniFallViewWidget:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    if Widget then
      local SelectNode = Widget.Select or Widget.SelectPanel
      SelectNode:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_WP_WantedPosterShop:OnTopCloseClicked()
  local Now = os.clock()
  if self.LastTopCloseClickTime and Now - self.LastTopCloseClickTime < 0.2 then
    return
  end
  self.LastTopCloseClickTime = Now
  if not self.ShopDataSys then
    _SP.Logger.LogError("c_UMG_WP_WantedPosterShop:OnTopCloseClicked ShopDataSys is nil")
    return
  end
  self.ShopDataSys:TryExitSystem()
end

function c_UMG_WP_WantedPosterShop:BindEvent_Btn_Purchase_ButtonClickedEvent()
  local Type = ShopType[self.ChoiceType]
  local CommodityData = self.CommodityList[Type][self.ChoiceIndex]
  local Purchasable = CommodityData.RemainingCount > 0
  local MyCoinNum = self.ShopDataSys:GetCurrencyCount()
  if not Purchasable then
    self:ShowTipNoRemainingCount()
    return
  end
  if MyCoinNum < CommodityData.Price then
    self:ShowTipNoCoinForBuy()
    return
  end
  self.ShopDataSys:ReqBuyCommodity(CommodityData.CommodityID)
end

function c_UMG_WP_WantedPosterShop:ShowTipNoCoinForBuy()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local PopupSys = PopupModule:GetSubModuleSystem("PopupSystem")
    if PopupSys then
      local NameID = self.ShopDataSys:GetShopCostItemNameID()
      if NameID then
        local Name = _SP.MultiLanguageManager:GetLanguageTransData(NameID)
        PopupSys:ShowToastWidgetByID(1010700026, nil, Name)
      end
    end
  end
end

function c_UMG_WP_WantedPosterShop:ShowTipNoRemainingCount()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local PopupSys = PopupModule:GetSubModuleSystem("PopupSystem")
    if PopupSys then
      PopupSys:ShowToastWidgetByID(1910000125)
    end
  end
end

function c_UMG_WP_WantedPosterShop:IsWidgetAlive(Widget)
  if nil == Widget or false == Widget then
    return false
  end
  if type(Widget.IsValid) ~= "function" then
    return true
  end
  return Widget:IsValid() == true
end

function c_UMG_WP_WantedPosterShop:OnLoadItemIcon(Image, index, Widget)
  if not Image or not self:IsWidgetAlive(Widget) then
    return
  end
  Widget.Img_ItemIcon:SetBrushFromTexture(Image, true)
end

function c_UMG_WP_WantedPosterShop:OnLoadCoinIcon(Image, index, UniFallViewWidget)
  if not Image then
    return
  end
  if index then
    if not self:IsWidgetAlive(UniFallViewWidget) then
      return
    end
    local Widget = UniFallViewWidget:GetEntryWidgetFromItem(index - 1)
    if not self:IsWidgetAlive(Widget) then
      return
    end
    local ImgNode = Widget.Img_Currency or Widget.IconCost
    if ImgNode then
      ImgNode:SetBrushFromTexture(Image, true)
    end
  else
    if not self:IsWidgetAlive(self.WidgetBP) then
      return
    end
    self.WidgetBP.Icon_Cost:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_WP_WantedPosterShop:OnClickedHyperLink(DelegateID, HyperLinkContent)
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local Params = {}
    Params[#Params + 1] = {ID = AnnotationId}
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false)
  end
end

function c_UMG_WP_WantedPosterShop:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_WP_WantedPosterShop:RefreshRightItemDetail(CommodityData)
  local Type = ShopType[CommodityData.Type]
  local ItemTooltipInfo = {
    [ENTRY_TYPE.GEM] = self.WidgetBP.ItemTooltip_Catalyst,
    [ENTRY_TYPE.RELIC] = self.WidgetBP.ItemTooltip_Souvenir,
    [ENTRY_TYPE.BLESS] = self.WidgetBP.ItemTooltip_Reception
  }
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ItemTooltip_ActiveWidgetIndex", TipType[Type])
  self.Tips = ItemTooltipInfo[Type]
  self:RefreshTopSetUpButton(CommodityData.Type)
  local Desc = ""
  local Name = CommodityData.ItemData.Name
  local BGPath = ""
  if CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem then
    local ItemData = CommodityData.ItemData
    if nil == ItemData then
      _SP.Logger.LogWarn("c_UMG_WP_WantedPosterShop:RefreshRightItemDetail: ItemData is nil")
      return
    end
    local GemLevel = self.GemDataSys:GetGemLevel(CommodityData.ItemID) or 0
    if CommodityData.RemainingCount > 0 then
      GemLevel = GemLevel + 1
    end
    if 0 == GemLevel then
      GemLevel = 1
    end
    Desc = self:GetDesc(CommodityData.ItemID, GemLevel)
    self.Tips.Text_Num:SetText(self:GetTextUseID(1910000191, GemLevel))
    Name = CommodityData.ItemData.GemName
    self.IconLoader:LoadIcon(ItemData.GemIcon, self, self.OnLoadTipIcon)
    BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, FakeRareSet[ItemData.ModeType] or 1)
    local Cost = 0
    if ItemData.Cost then
      for index, value in ipairs(ItemData.Cost) do
        Cost = value
        if index == ItemData.GemLevelDefault then
          break
        end
      end
    end
    if 0 == Cost then
      self.Tips.Overlay_Cost:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.Tips.Overlay_Cost:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.Tips.Text_Cost:SetText(self:GetTextUseID(1910000208, Cost))
    end
    self.WidgetBP.UMG_WP_HilbertSlotGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic then
    local DescValueTbl = CommodityData.ItemData.DescValue
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(CommodityData.ItemData.Desc)
    if DescValueTbl and #DescValueTbl > 0 then
      DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValueTbl))
    end
    Desc = DescText
    self.IconLoader:LoadIcon(CommodityData.ItemData.IconPath, self, self.OnLoadTipIcon)
    BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, WantedPosterQualityTypeToItemQuality[CommodityData.Rare] or 3)
    self.WidgetBP.UMG_WP_HilbertSlotGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless then
    local DescValueTbl = CommodityData.ItemData.DescValue
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(CommodityData.ItemData.Desc)
    if DescValueTbl and #DescValueTbl > 0 then
      DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValueTbl))
    end
    Desc = DescText
    self.Tips.UMG_BW_WPUI_ItemTooltip_Panel.Image_ItemIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Tips.Overlay_Bond:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(self.Tips.Img_Icon, CommodityData.ItemData.MainIconId)
    if CommodityData.Bond[1] then
      self.Tips.Overlay_Bond:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      _SP.UIManager.UIIconManager:SetImageByBondID(self.Tips.Img_BondIcon, CommodityData.Bond[1].BondID)
    end
    _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(self.Tips.Img_Effect, CommodityData.ItemData.SubIconId)
    BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, WantedPosterQualityTypeToItemQuality[CommodityData.Rare] or 3)
    self.WidgetBP.UMG_WP_HilbertSlotGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.Tips.UMG_BW_WPUI_ItemTooltip_Panel.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Name))
  Desc = _SP.UIUtil.FormatAnnotation_PopupLink(Desc)
  local PopupLinkText = _SP.RichTextUtil.TryRichTextConversation(Desc)
  self.Tips.ItemInfo.Txt_Details:SetText(PopupLinkText)
  if BGPath then
    self.IconLoader:LoadIcon(BGPath, self, self.OnLoadItemBG)
  end
end

function c_UMG_WP_WantedPosterShop:OnLoadTipIcon(Image)
  if not Image or not self:IsWidgetAlive(self.Tips) then
    return
  end
  self.Tips.UMG_BW_WPUI_ItemTooltip_Panel.Image_ItemIcon:SetBrushFromTexture(Image)
end

function c_UMG_WP_WantedPosterShop:OnLoadItemBG(Image)
  if not Image or not self:IsWidgetAlive(self.Tips) then
    return
  end
  self.Tips.UMG_BW_WPUI_ItemTooltip_Panel.Image_Quality:SetBrushFromTexture(Image)
end

function c_UMG_WP_WantedPosterShop:GetDesc(GemID, Level)
  if nil == GemID or nil == Level then
    return ""
  end
  local GemData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if nil == GemData then
    _SP.Logger.LogWarn("c_UMG_WP_WantedPosterShop:GetDesc: Gem data not found for id = %s", tostring(GemID))
    return ""
  end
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

function c_UMG_WP_WantedPosterShop:GetFormattedTransText(TransID, ...)
  local SourceStr = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if type(SourceStr) ~= "string" then
    return tostring(TransID)
  end
  local Args = {
    ...
  }
  if 0 == #Args then
    return SourceStr
  end
  return (string.gsub(SourceStr, "{(%d+)}", function(Key)
    local Val = Args[tonumber(Key) + 1]
    return nil ~= Val and tostring(Val) or "{" .. Key .. "}"
  end))
end

function c_UMG_WP_WantedPosterShop:FormatValue(value, type)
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

function c_UMG_WP_WantedPosterShop:BindEvent_Btn_SetPurchaseDisable_OnClicked()
  self.WidgetBP.Btn_Purchase:WBPSetDisable(true)
end

function c_UMG_WP_WantedPosterShop:BindEvent_Btn_SetPurchaseEnable_OnClicked()
  self:UpdateBtnPurchaseState()
end

function c_UMG_WP_WantedPosterShop:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  if not Texture or not self:IsWidgetAlive(ListWidget) then
    return
  end
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not self:IsWidgetAlive(ImgWidget) then
    return
  end
  local ImgNode = ImgWidget[WidgetName]
  if ImgNode then
    ImgNode:SetBrushFromTexture(Texture)
  end
end

function c_UMG_WP_WantedPosterShop:BindEvent_Btn_GemRoute_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterGemRouteUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
end

function c_UMG_WP_WantedPosterShop:UpdateGemListShow(CommodityData)
  local GemChainViewData = self.GemDataSys:GetGemChainViewData(CommodityData.ItemID)
  local UnlockChains = GemChainViewData.OrderedEdges
  local GemDatas = {}
  local ReModelGemDatas = {}
  local MergeGemDatas = {}
  self.Tips.GemCombination_Remodel:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.Tips.GemCombination_Smelting:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.Tips.GemLink_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  for _, GemChainEdgeViewData in pairs(UnlockChains) do
    if GemChainEdgeViewData.EdgeType == "Evolve" then
      ReModelGemDatas[#ReModelGemDatas + 1] = GemChainEdgeViewData
    elseif GemChainEdgeViewData.EdgeType == "Merge" then
      MergeGemDatas[#MergeGemDatas + 1] = GemChainEdgeViewData
    end
  end
  self.ReModelGemDatas = ReModelGemDatas
  self.MergeGemDatas = MergeGemDatas
  self.bFirstGemSelected = false
  local RemodelGemNum = #ReModelGemDatas
  local MergeGemNum = #MergeGemDatas
  if 0 == RemodelGemNum and 0 == MergeGemNum then
    self.Tips.GemLink_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Tips.GemLink_Tips.Text_Tips:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1910000319, nil, "x" .. tostring(GemChainViewData.UndiscoveredCount)))
    return
  end
  if RemodelGemNum > 0 then
    GemDatas[#GemDatas + 1] = ReModelGemDatas
    self.Tips.GemCombination_Remodel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Tips.GemCombination_Remodel.UniFallView_List:BP_SetListItems(#self.ReModelGemDatas)
  end
  if MergeGemNum > 0 then
    GemDatas[#GemDatas + 1] = MergeGemDatas
    self.Tips.GemCombination_Smelting:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Tips.GemCombination_Smelting.UniFallView_List:BP_SetListItems(#self.MergeGemDatas)
  end
  self.Tips.GemCombination_Remodel.Text_Link:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000315))
  self.Tips.GemCombination_Remodel.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000317))
  self.Tips.GemCombination_Remodel.Text_Link:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000315))
  self.Tips.GemCombination_Smelting.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000318))
  self.Tips.GemLink_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.GemLinkList = GemDatas
end

function c_UMG_WP_WantedPosterShop:BindEvent_ItemTooltip_Catalyst_GemCombination_Remodel_UniFallView_List_BP_OnEntryInitialized(Index, Widget)
  local CombinationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  local LuaIndex = Index + 1
  local GemCombinationData = self.ReModelGemDatas[LuaIndex]
  CombinationController:SetGemByCombinationData(GemCombinationData)
  CombinationController:RegisterClickHandle(self, self.OnClickGemItem)
  self.Remodel_CombinationController[LuaIndex] = CombinationController
  if not self.bFirstGemSelected then
    self.bFirstGemSelected = true
    CombinationController:SelectFirstGem()
  end
end

function c_UMG_WP_WantedPosterShop:BindEvent_ItemTooltip_Catalyst_GemCombination_Smelting_UniFallView_List_BP_OnEntryInitialized(Index, Widget)
  local CombinationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  local LuaIndex = Index + 1
  local GemCombinationData = self.MergeGemDatas[LuaIndex]
  CombinationController:SetGemByCombinationData(GemCombinationData)
  CombinationController:RegisterClickHandle(self, self.OnClickGemItem)
  self.Merge_CombinationController[LuaIndex] = CombinationController
  if not self.bFirstGemSelected then
    self.bFirstGemSelected = true
    CombinationController:SelectFirstGem()
  end
end

function c_UMG_WP_WantedPosterShop:BindEvent_ItemTooltip_Catalyst_GemCombination_Remodel_UniFallView_List_BP_OnEntryReleased(Index)
  local LuaIndex = Index + 1
  local CombinationController = self.Remodel_CombinationController[LuaIndex]
  if CombinationController then
    CombinationController:ClearClickHandle()
  end
end

function c_UMG_WP_WantedPosterShop:BindEvent_ItemTooltip_Catalyst_GemCombination_Smelting_UniFallView_List_BP_OnEntryReleased(Index)
  local LuaIndex = Index + 1
  local CombinationController = self.Merge_CombinationController[LuaIndex]
  if CombinationController then
    CombinationController:ClearClickHandle()
  end
end

function c_UMG_WP_WantedPosterShop:OnClickGemItem(GemItemObj)
  if self.CurrentSelectGemItemObj then
    self.CurrentSelectGemItemObj:SetSelected(false)
  end
  self.CurrentSelectGemItemObj = GemItemObj
  GemItemObj:SetSelected(true)
end

return c_UMG_WP_WantedPosterShop
