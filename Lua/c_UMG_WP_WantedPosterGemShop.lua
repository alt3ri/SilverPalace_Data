local c_UMG_WP_WantedPosterGemShop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local FakeRareSet = {
  [1] = 3,
  [2] = 4,
  [3] = 2
}

function c_UMG_WP_WantedPosterGemShop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemTooltip_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    R_Txt_CostNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Ct_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Level_Pre_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Details_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_SetUp_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Purchase_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ShopDataSys = self:GetSubModuleSystem("ShopDataSystem")
  self:SetWidgetLuaBindingValue("Btn_GemRoute_UMG_InputPrompt_WBPText", "<img id=\"Gamepad_RightThumbstick\"/>")
  self:SetWidgetLuaBindingValue("UMG_Common_Btn_SetUp_UMG_InputPrompt_WBPText", "")
  self:SetWidgetLuaBindingLocalizedText("Btn_GemRoute_SPTextBlock_Info_Text", 1910000312)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1910000059)
  self:SetWidgetLuaBindingLocalizedText("Btn_Purchase_Text_Info_Text", 1910000197)
  self.BindHandler = {}
  self.BindHandler.List_Shop = {}
  self.BindHandler.List_Shop.Item = {}
  self.BindHandler.List_Tags = {}
  self:RegisterCommodityTagList()
  self:RegisterShopCommodityList()
  self.ShopModule = self:GetOtherSubModule("WantedPosterShop")
  self.GemDataSys = self:GetOtherSubModule("WantedPosterGemSystem")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.HeroGemSlotGroupController = PlatformUIModule:GetWidgetController("WantedPoster_HeroGemGroup", self.WidgetBP.UMG_WP_HilbertSlotGroup)
  end
  self.HyperLinkHandle = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.Text_Details.OnHyperLinkClicked, self, self.OnClickedHyperLink)
end

function c_UMG_WP_WantedPosterGemShop:OnUnInitialize()
  self:UnRegisterCommodityTagList()
  self:UnRegisterShopCommodityList()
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
end

function c_UMG_WP_WantedPosterGemShop:OnShow()
  self.ChoiceIndex = 1
  self:SetWidgetLuaBindingLocalizedText("Btn_OpenBag_Text", 1910000184)
  self:SetWidgetLuaBindingLocalizedText("Disable_Text", 1010700082)
  self:SetWidgetLuaBindingLocalizedText("Btn_Text", 1010700082)
  self:SetWidgetLuaBindingLocalizedText("Txt_SystemName_Text", 1910000192)
  self.WidgetBP.UMG_Common_Btn_SetUp.SPTextBlock_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000193))
  self.ShopDataSys:BindOnUpdateNowDisplay(self, self.SetShopCommodityList)
  self:AddCurrencyList()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Purchase, 1)
end

function c_UMG_WP_WantedPosterGemShop:OnHidden()
  self.ShopDataSys:UnBindOnUpdateNowDisplay()
  self:RemoveCurrencyList()
end

function c_UMG_WP_WantedPosterGemShop:AddCurrencyList()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.CurrencyList_Controller = PlatformUIModule:GetWidgetController("UMG_Common_Currency_Cell", self.WidgetBP.UMG_Common_Currency_Cell_54, self.ShopDataSys:GetShopCostID(), false)
  end
end

function c_UMG_WP_WantedPosterGemShop:RemoveCurrencyList()
  if self.CurrencyList_Controller then
    self.CurrencyList_Controller:Release()
    self.CurrencyList_Controller = nil
  end
end

function c_UMG_WP_WantedPosterGemShop:OnCurrencyListCreated()
  if self.Controller_CurrencyList then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  self.Controller_CurrencyList = PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  if not self.Controller_CurrencyList then
    return
  end
  PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, self.Controller_CurrencyList.WidgetBP, self.Controller_CurrencyList.ControllerID)
  local CurrencyID = self.ShopDataSys:GetShopCostID()
  local Currency = {
    {
      currencyID = CurrencyID,
      isShowAdd = false,
      luaObject = self,
      Callback = self.OnClickCurrency
    }
  }
  self.Controller_CurrencyList:OnShowListCurrencyByItemIDs(Currency)
end

function c_UMG_WP_WantedPosterGemShop:OnClickCurrency()
  local itemID = 0
  itemID = self.ShopDataSys:GetShopCostID()
  local args = {
    ItemListIds = {itemID},
    CurClickIndex = 1
  }
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not self.PopupSystem then
    _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop : PopupSystem is nil")
    return
  end
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_WP_WantedPosterGemShop:SetShopCommodityList(InCommodityList)
  self.CommodityList = InCommodityList
  self.WidgetBP.List_Shop:BP_ResetItems(_SP.SPUtil.CountTableNum(self.CommodityList))
  self:OnClickedShopCommodityItem(nil, self.ChoiceIndex or 1)
end

function c_UMG_WP_WantedPosterGemShop:RegisterCommodityTagList()
  self:UnRegisterCommodityTagList()
  self.BindHandler.List_Tags.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tags.BP_OnEntryInitialized, self, self.OnCommodityTagInitialized)
end

function c_UMG_WP_WantedPosterGemShop:UnRegisterCommodityTagList()
  if self.BindHandler.List_Tags.Bind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.List_Tags.Bind)
    self.BindHandler.List_Tags.Bind = nil
  end
  self.BindHandler.List_Tags = {}
end

function c_UMG_WP_WantedPosterGemShop:OnCommodityTagInitialized(deleID, index, Widget)
  Widget.Txt_Type:SetText(self:GetTextUseID(self.LabelList[index + 1]))
  if 0 == self.LabelList[index + 1] then
    _SP.Logger.Log("c_UMG_WP_WantedPosterGemShop:OnCommodityTagInitialized \229\189\147\229\137\141\230\149\176\230\141\174\233\148\153\232\175\175")
  end
end

function c_UMG_WP_WantedPosterGemShop:RegisterShopCommodityList()
  self:UnRegisterShopCommodityList()
  self.BindHandler.List_Shop.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Shop.BP_OnEntryInitialized, self, self.OnShopCommodityInitialized)
  self.BindHandler.List_Shop.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Shop.BP_OnEntryReleased, self, self.OnShopCommodityReleased)
end

function c_UMG_WP_WantedPosterGemShop:UnRegisterShopCommodityList()
  if self.BindHandler.List_Shop.Bind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.List_Shop.Bind)
    self.BindHandler.List_Shop.Bind = nil
  end
  if self.BindHandler.List_Shop.UnBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.List_Shop.UnBind)
    self.BindHandler.List_Shop.UnBind = nil
  end
  for key, value in pairs(self.BindHandler.List_Shop.Item) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.BindHandler.List_Shop = {}
  self.BindHandler.List_Shop.Item = {}
end

function c_UMG_WP_WantedPosterGemShop:OnShopCommodityInitialized(deleID, index, Widget)
  self:OnShopCommodityReleased(deleID, index, Widget)
  index = index + 1
  self.BindHandler.List_Shop.Item[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClickedShopCommodityItem, index)
  self:UpdataShopCommodity(index, Widget)
end

function c_UMG_WP_WantedPosterGemShop:OnShopCommodityReleased(deleID, index, Widget)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandler.List_Shop.Item[index + 1])
end

function c_UMG_WP_WantedPosterGemShop:OnClickedShopCommodityItem(deleID, index)
  self:SwitchChoiceIndex(index)
  self.bCanBuy = false
  local CommodityData = self.CommodityList[index]
  if CommodityData then
    self:RefreshRightItemDetail(CommodityData)
    self.IconLoader:LoadIcon(CommodityData.ItemData.GemIcon, self, self.OnLoadGemItemIcon)
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", CommodityData.ItemData.GemName)
    self.WidgetBinding.Btn_Confirm_ActiveWidgetIndex = CommodityData.RemainingCount > 0 and 1 or 0
    local CostTypePath = self.ShopDataSys:GetShopCostItemIconPath()
    self.IconLoader:LoadIcon(CostTypePath, self, self.OnLoadCoinIcon)
    local MyCoinNum = self.ShopDataSys:GetCurrencyCount()
    local CostStr = tostring(CommodityData.Price)
    local GemLevel = self.GemDataSys:GetGemLevel(CommodityData.ItemID) or 0
    if CommodityData.RemainingCount > 0 then
      if MyCoinNum < CommodityData.Price then
        local LackStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000101)
        CostStr = UE.USPFunctionLibrary.FormatText_CPP(LackStr, CostStr)
      else
        self.bCanBuy = true
      end
      if 0 == GemLevel then
        self.WidgetBinding.Text_Level_Ct_Visibility = UE.ESlateVisibility.Collapsed
        self.WidgetBinding.Img_Arrow_Visibility = UE.ESlateVisibility.Collapsed
      else
        self.WidgetBinding.Text_Level_Ct_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
        self.WidgetBinding.Img_Arrow_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      end
      self.WidgetBinding.Text_Level_Pre_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.HeroGemSlotGroupController:SetGemPreviewByGemID(CommodityData.ItemID)
      self.WidgetBinding.Text_Details_Text = self.ShopDataSys:GetGemDesc(CommodityData.ItemID, GemLevel + 1)
    else
      self.HeroGemSlotGroupController:SetGemPreviewByGemID(CommodityData.ItemID)
      self.WidgetBinding.Text_Details_Text = self.ShopDataSys:GetGemDesc(CommodityData.ItemID, GemLevel)
      self.WidgetBinding.Text_Level_Ct_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Img_Arrow_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Text_Level_Pre_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Btn_Confirm_ActiveWidgetIndex = 1
      CostStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700023)
      self.HeroGemSlotGroupController:RemoveAllGemPreview()
    end
    self.WidgetBinding.R_Txt_CostNum_Text = CostStr
    self.LabelList = {}
    if CommodityData.ItemData and CommodityData.ItemData.GemTag then
      for i = 1, #CommodityData.ItemData.GemTag do
        local GemTag = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPGemTag, CommodityData.ItemData.GemTag[i])
        if GemTag then
          table.insert(self.LabelList, GemTag.GemTypeName or 0)
        end
      end
    end
    self.WidgetBP.List_Tags:BP_ResetItems(#self.LabelList)
  end
  self:UpdateBtnPurchaseState()
end

function c_UMG_WP_WantedPosterGemShop:UpdateBtnPurchaseState()
  self.WidgetBP.Btn_Purchase:WBPSetDisable(not self.bCanBuy)
end

function c_UMG_WP_WantedPosterGemShop:UpdataShopCommodity(index, Widget)
  if not Widget then
    Widget = self.WidgetBP.List_Shop:GetEntryWidgetFromItem(index - 1)
    if not Widget then
      return
    end
  end
  local CommodityData = self.CommodityList[index]
  if not CommodityData then
    return
  end
  if CommodityData.Type == _SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem then
    Widget.Txt_ProductName:SetText(self:GetTextUseID(CommodityData.ItemData.GemName))
    self.IconLoader:LoadIcon(CommodityData.ItemData.GemIcon, self, self.OnLoadGemItemIcon, index)
    local CostTypePath = self.ShopDataSys:GetShopCostItemIconPath()
    self.IconLoader:LoadIcon(CostTypePath, self, self.OnLoadCoinIcon, index)
    Widget.Txt_ItemNum:SetText(CommodityData.Price)
    local GemLevel = self.GemDataSys:GetGemLevel(CommodityData.ItemID) or 0
    if CommodityData.RemainingCount > 0 then
      GemLevel = GemLevel + 1
    end
    if 0 == GemLevel then
      GemLevel = 1
    end
    Widget.Text_Num:SetText(self:GetFormattedTransText(1910000149, GemLevel))
    local MyCoinNum = self.ShopDataSys:GetCurrencyCount()
    local LinearColor
    local SlateColor = UE.FSlateColor()
    if MyCoinNum < CommodityData.Price then
      LinearColor = self.WidgetBP.ItemNumColor1
    else
      LinearColor = self.WidgetBP.ItemNumColor2
    end
    if LinearColor then
      SlateColor.SpecifiedColor = LinearColor
      Widget.Txt_ItemNum:SetColorAndOpacity(SlateColor)
    end
    if self.ChoiceIndex == index then
      Widget.SelectPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.SelectPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if CommodityData.RemainingCount > 0 and self.GemDataSys:GetGemInBag(CommodityData.ItemID) then
      Widget.SizeBox_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.SizeBox_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local QualityIconPath = "/Game/UI/Common/Atlas/Sprites/Common/ItemBg/CommodityBG/bg_com_store_commoditybg_catalyst.bg_com_store_commoditybg_catalyst"
    if "" ~= QualityIconPath then
      self.IconLoader:LoadIcon(QualityIconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Shop, index, "Img_ItemBg")
    end
  end
  if CommodityData.RemainingCount <= 0 then
    Widget.Tet_SellOut:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010700016))
    Widget.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WP_WantedPosterGemShop:SwitchChoiceIndex(Index)
  if self.ChoiceIndex then
    local Widget = self.WidgetBP.List_Shop:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
    if Widget then
      Widget.SelectPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.ChoiceIndex = Index
  local Widget = self.WidgetBP.List_Shop:GetEntryWidgetFromItem(self.ChoiceIndex - 1)
  if Widget then
    Widget.SelectPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_WantedPosterGemShop:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ShopDataSys:TryExitSystem()
end

function c_UMG_WP_WantedPosterGemShop:BindEvent_Btn_OpenBag_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchMutexGroup("HilbertActivatorBagDependent", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {BagType = 2}, false)
end

function c_UMG_WP_WantedPosterGemShop:BindEvent_Btn_Purchase_ButtonClickedEvent()
  if self.CommodityList[self.ChoiceIndex].RemainingCount <= 0 then
    self:ShowTipNoRemainingCount()
    return
  end
  local MyCoinNum = self.ShopDataSys:GetCurrencyCount()
  if MyCoinNum < self.CommodityList[self.ChoiceIndex].Price then
    self:ShowTipNoCoinForBuy()
    return
  end
  self.ShopDataSys:ReqBuyCommodity(self.ChoiceIndex)
end

function c_UMG_WP_WantedPosterGemShop:ShowTipNoCoinForBuy()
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

function c_UMG_WP_WantedPosterGemShop:ShowTipNoRemainingCount()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local PopupSys = PopupModule:GetSubModuleSystem("PopupSystem")
    if PopupSys then
      PopupSys:ShowToastWidgetByID(1910000125)
    end
  end
end

function c_UMG_WP_WantedPosterGemShop:OnLoadGemItemIcon(Image, index)
  if index then
    local Widget = self.WidgetBP.List_Shop:GetEntryWidgetFromItem(index - 1)
    if not Widget then
      return
    end
    if Image then
      Widget.Img_ItemIcon:SetBrushFromTexture(Image, true)
    end
  elseif Image then
    self.WidgetBP.Img_ItemIcon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_WP_WantedPosterGemShop:OnLoadCoinIcon(Image, index)
  if index then
    local Widget = self.WidgetBP.List_Shop:GetEntryWidgetFromItem(index - 1)
    if not Widget then
      return
    end
    if Image then
      Widget.Img_Currency:SetBrushFromTexture(Image, true)
    end
  elseif Image then
    self.WidgetBP.IconCost:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_WP_WantedPosterGemShop:OnClickedHyperLink(DelegateID, HyperLinkContent)
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local Params = {}
    Params[#Params + 1] = {ID = AnnotationId}
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false)
  end
end

function c_UMG_WP_WantedPosterGemShop:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_WP_WantedPosterGemShop:InitRightItemDetail()
  if not self.ItemTooltipInfo then
    self.ItemTooltipInfo = _SP.MakeClass("Module/CommonSubModule/SubModule_Popup/ItemTool/ItItemToolTip").New(self, self.WidgetBP.ItemTooltip, "ItemToolTip", "Bag", true)
  end
end

function c_UMG_WP_WantedPosterGemShop:RefreshRightItemDetail(CommodityData)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "ItemOrMotive_Switch"
  }
  self.StopUserWidgetAnimation(self.WidgetBP, "ItemOrMotive_Switch")
  self:PlayUserWidgetAnimation(Args)
  local ItemData = CommodityData.ItemData
  if nil == ItemData then
    _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop:RefreshRightItemDetail: ItemData is nil")
    return
  end
  local GemLevel = self.GemDataSys:GetGemLevel(CommodityData.ItemID) or 0
  if CommodityData.RemainingCount > 0 then
    GemLevel = GemLevel + 1
  end
  if 0 == GemLevel then
    GemLevel = 1
  end
  local Desc = self:GetDesc(CommodityData.ItemID, GemLevel)
  self:SetWidgetLuaBindingLocalizedText("ItemTooltip_Text_Num_Text", 1910000191, nil, GemLevel)
  self.WidgetBP.ItemTooltip.ItemInfo.Txt_Details:SetText(Desc)
  self.WidgetBP.ItemTooltip.UMG_BW_WPUI_ItemTooltip_Panel.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemData.GemName))
  if ItemData.GemIcon then
    self.IconLoader:LoadIcon(ItemData.GemIcon, self, self.OnLoadItemIcon)
  end
  local BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, FakeRareSet[ItemData.ModeType] or 1)
  if BGPath then
    self.IconLoader:LoadIcon(BGPath, self, self.OnLoadItemBG)
  end
end

function c_UMG_WP_WantedPosterGemShop:OnLoadItemIcon(Image)
  if Image then
    self.WidgetBP.ItemTooltip.UMG_BW_WPUI_ItemTooltip_Panel.Image_ItemIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_WP_WantedPosterGemShop:OnLoadItemBG(Image)
  if Image then
    self.WidgetBP.ItemTooltip.UMG_BW_WPUI_ItemTooltip_Panel.Image_Quality:SetBrushFromTexture(Image)
  end
end

function c_UMG_WP_WantedPosterGemShop:GetDesc(GemID, Level)
  if nil == GemID or nil == Level then
    return ""
  end
  local GemData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if nil == GemData then
    _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop:GetDesc: Gem data not found for id = %s", tostring(GemID))
    return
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

function c_UMG_WP_WantedPosterGemShop:GetFormattedTransText(TransID, ...)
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

function c_UMG_WP_WantedPosterGemShop:FormatValue(value, type)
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

function c_UMG_WP_WantedPosterGemShop:BindEvent_UMG_Common_Btn_SetUp_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchDependentGroup("HilbertActivatorBagDependent", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 2}, false)
end

function c_UMG_WP_WantedPosterGemShop:BindEvent_Btn_SetPurchaseDisable_OnClicked()
  self.WidgetBP.Btn_Purchase:WBPSetDisable(true)
end

function c_UMG_WP_WantedPosterGemShop:BindEvent_Btn_SetPurchaseEnable_OnClicked()
  self:UpdateBtnPurchaseState()
end

function c_UMG_WP_WantedPosterGemShop:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_WP_WantedPosterGemShop:BindEvent_Btn_GemRoute_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterGemRouteUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
end

return c_UMG_WP_WantedPosterGemShop
