local c_UMG_BW_WPUI_Shop_Bless = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local WantedPosterQualityTypeToItemQuality = {
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative] = 6,
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = 3,
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = 4,
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = 5
}

function c_UMG_BW_WPUI_Shop_Bless:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_ConsumedQuantity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Purchase_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BlessingList = self.WidgetBP.List_Bless
  self.BondEffectList = self.WidgetBP.List_BondEffect
  self.BlessingListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BlessingList.BP_OnEntryInitialized, self, self.OnBlessingListInitialized)
  self.BlessingListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.BlessingList.BP_OnEntryReleased, self, self.OnBlessingListReleased)
  self.BondEffectListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BondEffectList.BP_OnEntryInitialized, self, self.OnBondEffectListInitialized)
  self.BondEffectListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.BondEffectList.BP_OnEntryReleased, self, self.OnBondEffectListReleased)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1910000060)
  self:SetWidgetLuaBindingLocalizedText("Btn_Purchase_Text_Info_Text", 1910000197)
  self.BondEffectLevelNumHandles = {}
  self.BlessingShopUISystem = self:GetSubModuleSystem("BlessingShopUISystem")
  self.BlessingShopUISystem:RegisterUpdateShopCommodityListDelegate(self, self.OnUpdateShopCommodityList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PreBlessingListInfo = {}
  self.BlessingListInfo = {}
  self.BlessingListBindEvents = {}
  self.BlessingDetailBindEvents = {}
  self.PreviewBondBindEvents = {}
  self.CostElementBindEvents = {}
end

function c_UMG_BW_WPUI_Shop_Bless:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BlessingListInitHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BlessingListReleaseHandle)
  self:ClearBlessingListBindEvents()
  self:ClearBlessingDetailBindEvent()
  self:ClearBondEffectLevelNum()
end

function c_UMG_BW_WPUI_Shop_Bless:OnShow()
  self:UpdateBlessingListInfo()
  self:AddCurrencyList()
  self:SetWidgetLuaBindingLocalizedText("BondEffect", 1910000123)
  self.WidgetBP.UMG_Common_Btn_SetUp.SPTextBlock_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000008))
  self.BlessingList:BP_SetListItems(#self.BlessingListInfo)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.IsBondEffectNavigation = false
  self.IsNavigationTop = false
  self:AddOperation()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Purchase, 1)
end

function c_UMG_BW_WPUI_Shop_Bless:OnHidden()
  self:RemoveCurrencyList()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  self.HandleInputDeviceChanged = nil
  self.IsBondEffectNavigation = nil
  self.IsNavigationTop = nil
  self:RemoveOperation()
end

function c_UMG_BW_WPUI_Shop_Bless:OnUpdateShopCommodityList()
  self:UpdateBlessingListInfo()
  self:UpdateBlessingListItem()
  self:RefreshBuyBtnState()
  self:PreviewBondChanges(true)
end

function c_UMG_BW_WPUI_Shop_Bless:OnBlessingListInitialized(DelegateID, Index, Widget)
  self:RefreshBlessingListItem(Index, Widget)
  if Index + 1 >= #self.BlessingListInfo then
    self:ClickBlessingIcon(1)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:OnBlessingListReleased(DelegateID, Index, Widget)
end

function c_UMG_BW_WPUI_Shop_Bless:OnBondEffectListInitialized(DelegateID, Index, Widget)
  self:RefreshBondEffectListItem(Index, Widget)
end

function c_UMG_BW_WPUI_Shop_Bless:OnBondEffectListReleased(DelegateID, Index, Widget)
  for index, BindEvents in pairs(self.PreviewBondBindEvents) do
    if BindEvents then
      _SP.UIManager.UIIconManager:ReleaseLoadHandle(BindEvents.ImgIcon)
    end
    self.PreviewBondBindEvents[index] = nil
  end
  self:ClearPreviewBondBindEvents(Index + 1)
end

function c_UMG_BW_WPUI_Shop_Bless:OnBondEffectLevelNumInitialized(DelegateID, Index, Widget, PreviewBondDetail)
  self:RefreshBondEffectLevelNum(Index, Widget, PreviewBondDetail)
end

function c_UMG_BW_WPUI_Shop_Bless:OnBondEffectLevelNumReleased(DelegateID, Index, Widget)
end

function c_UMG_BW_WPUI_Shop_Bless:OnLoadBlessingBGImage(Image, Index)
  local Widget = self.BlessingList:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Img_ItemBg:SetBrushFromTexture(Image)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:OnBlessingIconClicked(DelegateID, BlessingIndex)
  self:ClickBlessingIcon(BlessingIndex)
end

function c_UMG_BW_WPUI_Shop_Bless:OnBlessingIconHovered(DelegateID, BlessingIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Widget = self.BlessingList:GetEntryWidgetFromItem(BlessingIndex - 1)
  Widget:PlayAnimation(Widget.Hover, 0, 1, UE.EUMGSequencePlayMode.Forward)
end

function c_UMG_BW_WPUI_Shop_Bless:OnBlessingIconUnHovered(DelegateID, BlessingIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Widget = self.BlessingList:GetEntryWidgetFromItem(BlessingIndex - 1)
  Widget:PlayAnimation(Widget.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
end

function c_UMG_BW_WPUI_Shop_Bless:BindEvent_Btn_Purchase_ButtonClickedEvent()
  local _, CurrIndex = self.BlessingShopUISystem:GetSelectedBlessingIndex()
  local BlessingInfo = self.BlessingListInfo[CurrIndex]
  local MyCoinNum = self.BlessingShopUISystem:GetCurrencyCount()
  local PopUpModule = self:GetOtherSubModule("Popup")
  local SellOutTips = _SP.MultiLanguageManager:GetLanguageTransData(1910000125)
  local NotEnoughTips = _SP.MultiLanguageManager:GetLanguageTransData(1910000124)
  if BlessingInfo.Purchasable then
    if MyCoinNum < BlessingInfo.Price then
      PopUpModule:ShowToastWidget(NotEnoughTips)
      return
    else
      self.BlessingShopUISystem:BuyShopItem(1)
    end
  else
    PopUpModule:ShowToastWidget(SellOutTips)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.BlessingShopUISystem:CloseShop()
end

function c_UMG_BW_WPUI_Shop_Bless:OnExamineButtonClicked()
  self.BlessingShopUISystem:Switch2BlessingBuild()
end

function c_UMG_BW_WPUI_Shop_Bless:OnExamineButtonHovered()
  local UMG_BW_WPUI_ViewDetails = self.WidgetBP.UMG_BW_WPUI_Shop_Top.UMG_BW_WPUI_ViewDetails
  UMG_BW_WPUI_ViewDetails.Cavas_Examine_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BW_WPUI_Shop_Bless:OnExamineButtonUnHovered()
  local UMG_BW_WPUI_ViewDetails = self.WidgetBP.UMG_BW_WPUI_Shop_Top.UMG_BW_WPUI_ViewDetails
  UMG_BW_WPUI_ViewDetails.Cavas_Examine_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_Shop_Bless:AddCurrencyList()
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    local CurrencyID = WantedPosterGameplayModule:GetWPCurrencyID()
    local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
    if PlatformUIModule then
      self.CurrencyList_Controller = PlatformUIModule:GetWidgetController("UMG_Common_Currency_Cell", self.WidgetBP.UMG_Common_Currency_Cell_54, CurrencyID, false)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("ShopTitle", 1910000096)
  self:SetWidgetLuaBindingLocalizedText("ViewInspiration", 1910000008)
  local CostTypePath = self.BlessingShopUISystem:GetShopCostItemIconPath()
  self.CostElementBindEvents = {
    CostIcon = _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(CostTypePath, self, self.OnLoadCostIcon, self.WidgetBP.Img_ConsumptionIcon)
  }
end

function c_UMG_BW_WPUI_Shop_Bless:RemoveCurrencyList()
  if self.CurrencyList_Controller then
    self.CurrencyList_Controller:Release()
  end
  if _SP.SPUtil.CountTableNum(self.CostElementBindEvents) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.CostElementBindEvents.CostIcon)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:OnCurrencyWidgetClicked()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BagConsumeItemPop : Popup is nil")
    return
  end
  local ID = 770013
  local ItemListIds = {ID}
  local args = {ItemListIds = ItemListIds, CurClickIndex = 1}
  Popup:OnShowPropsTips(args)
end

function c_UMG_BW_WPUI_Shop_Bless:OnLoadCostIcon(Image, Widget)
  Widget:SetBrushFromTexture(Image)
end

function c_UMG_BW_WPUI_Shop_Bless:ClearPreviewBondBindEvents(Index)
  local BindEvent = self.PreviewBondBindEvents[Index]
  if BindEvent then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BindEvent.ImgIcon)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnBtnClicked)
  end
  self.PreviewBondBindEvents[Index] = nil
end

function c_UMG_BW_WPUI_Shop_Bless:BindPreviewBondEvents(Index, Widget, CurrPreviewBondDetail)
  self:ClearPreviewBondBindEvents(Index)
  if not self.PreviewBondBindEvents[Index] then
    self.PreviewBondBindEvents[Index] = {}
  end
  if not Widget.UMG_WPUI_Bond_Icon then
    return
  end
  self.PreviewBondBindEvents[Index] = {
    ImgIcon = _SP.UIManager.UIIconManager:SetImageByBondID(Widget.UMG_BW_WPUI_Bond_Icon.img_icon, CurrPreviewBondDetail.BondID),
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn.OnClicked, self, self.ClickPreviewBond, CurrPreviewBondDetail.BondID, CurrPreviewBondDetail.CurrBondPoint)
  }
  local ColorVisibility = CurrPreviewBondDetail.ExpectedBondLevel > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.UMG_BW_WPUI_Bond_Icon.img_icon_bg_quality:SetColorAndOpacity(CurrPreviewBondDetail.BondColor)
  Widget.UMG_BW_WPUI_Bond_Icon.Fx_img_icon_bg_quality:SetColorAndOpacity(CurrPreviewBondDetail.BondColor)
  Widget.UMG_BW_WPUI_Bond_Icon.img_icon_bg_quality:SetVisibility(ColorVisibility)
  Widget.UMG_BW_WPUI_Bond_Icon.Fx_img_icon_bg_quality:SetVisibility(ColorVisibility)
end

function c_UMG_BW_WPUI_Shop_Bless:ClickBlessingIcon(BlessingIndex)
  local _, CurrIndex = self.BlessingShopUISystem:GetSelectedBlessingIndex()
  self.BlessingShopUISystem:SetSelectedBlessingIndex(CurrIndex, BlessingIndex)
  local PreWidget = self.BlessingList:GetEntryWidgetFromItem(CurrIndex - 1)
  local Widget = self.BlessingList:GetEntryWidgetFromItem(BlessingIndex - 1)
  self:BindBlessingDetailEvent()
  self:UpdateBlessingDetail(BlessingIndex)
  self:PreviewBondChanges()
  if PreWidget then
    PreWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Bless:ClickBlessingIcon", CurrIndex, "  ", BlessingIndex)
  Widget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:RefreshBuyBtnState()
end

function c_UMG_BW_WPUI_Shop_Bless:ClickPreviewBond(DelegateID, BondID, CurrBondPoint)
  _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterDetailDesc", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Bond", {BondID, CurrBondPoint}, false)
end

function c_UMG_BW_WPUI_Shop_Bless:RefreshBuyBtnState()
  local PreIndex, CurrIndex = self.BlessingShopUISystem:GetSelectedBlessingIndex()
  local BlessingInfo = self.BlessingListInfo[CurrIndex]
  local ConfirmBtn = self.WidgetBP.UMG_BE_WPUI_Btn_Main
  local WidgetState = 0
  self.bCanBuy = false
  if BlessingInfo then
    self:SetWidgetLuaBindingLocalizedText("Disable_Text", 1010700082)
    self:SetWidgetLuaBindingLocalizedText("Btn_Text", 1010700082)
    local MyCoinNum = self.BlessingShopUISystem:GetCurrencyCount()
    local CostStr = tostring(BlessingInfo.Price)
    if BlessingInfo.Purchasable then
      if MyCoinNum < BlessingInfo.Price then
        WidgetState = 1
        local LackStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000101)
        CostStr = UE.USPFunctionLibrary.FormatText_CPP(LackStr, CostStr)
      else
        self.bCanBuy = true
      end
    else
      CostStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700023)
      WidgetState = 1
    end
    local CurrencyIconVisibility = BlessingInfo.Purchasable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    ConfirmBtn.WidgetSwitcher_State:SetActiveWidgetIndex(WidgetState)
    self:SetWidgetLuaBindingValue("Txt_ConsumedQuantity_Text", CostStr)
    self.WidgetBP.Img_ConsumptionIcon:SetVisibility(CurrencyIconVisibility)
  end
  self:UpdateBtnPurchaseState()
end

function c_UMG_BW_WPUI_Shop_Bless:UpdateBtnPurchaseState()
  self.WidgetBP.Btn_Purchase:WBPSetDisable(not self.bCanBuy)
end

function c_UMG_BW_WPUI_Shop_Bless:RefreshBlessingListItem(Index, Widget)
  local BlessingIndex = Index + 1
  local BlessingInfo = self.BlessingListInfo[BlessingIndex]
  self:BindBlessingListEvent(BlessingIndex, Widget)
  local MyCoinNum = self.BlessingShopUISystem:GetCurrencyCount()
  local CostStr = tostring(BlessingInfo.Price)
  local ColorText = Widget.ItemNum:ToTable()
  local ColorIndex = MyCoinNum < BlessingInfo.Price and 1 or 2
  local LinearColor = ColorText[ColorIndex]
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = LinearColor
  Widget.Txt_ItemNum:SetText(CostStr)
  Widget.Txt_ItemNum:SetColorAndOpacity(SlateColor)
  Widget.Txt_ProductName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(BlessingInfo.Name))
  local MaskVisibility = BlessingInfo.Purchasable and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.HitTestInvisible
  Widget.CanvasPanel_Mask:SetVisibility(MaskVisibility)
  Widget.Tet_SellOut:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010700016))
  local UpgradeAnimFlag = self.BlessingShopUISystem:CheckBondUpgradeAvailable(BlessingIndex)
  local UpgradeVisibility = UpgradeAnimFlag and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Hidden
  Widget:PlayAnimation(Widget.Common_In)
  local PreIndex, CurrIndex = self.BlessingShopUISystem:GetSelectedBlessingIndex()
  if CurrIndex == Index then
    Widget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:BindBlessingListEvent(BlessingIndex, Widget)
  self:ClearBlessingListBindEvent(BlessingIndex)
  local BlessingInfo = self.BlessingListInfo[BlessingIndex]
  if not self.BlessingListBindEvents.BlessingIndex then
    self.BlessingListBindEvents[BlessingIndex] = {}
  end
  if BlessingInfo then
    local CostTypePath = self.BlessingShopUISystem:GetShopCostItemIconPath()
    self.BlessingListBindEvents[BlessingIndex] = {
      ItemBG = _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(BlessingInfo.BGPath, self, self.OnLoadBlessingBGImage, BlessingIndex),
      ItemMainIcon = _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(Widget.Img_ItemIcon, BlessingInfo.MainIconID),
      ItemSubIcon = _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(Widget.Img_ItemIcon_1, BlessingInfo.SubIconID),
      BondIcon = BlessingInfo.Bond[1] and _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Img_BondIcon, BlessingInfo.Bond[1].BondID, true) or nil,
      CostIcon = _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(CostTypePath, self, self.OnLoadCostIcon, Widget.Img_Currency),
      OnBtnClicked = _SP.UIUtil.BindButtonClickWithTolerance(Widget.Btn_Click, self, self.OnBlessingIconClicked, nil, self.BlessingList, BlessingIndex),
      OnBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnHovered, self, self.OnBlessingIconHovered, BlessingIndex),
      OnBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnUnhovered, self, self.OnBlessingIconUnHovered, BlessingIndex)
    }
    if not BlessingInfo.Bond[2] or not UE.ESlateVisibility.HitTestInvisible then
      local BondIcon_1_Visibility = UE.ESlateVisibility.Collapsed
    end
  end
end

function c_UMG_BW_WPUI_Shop_Bless:ClearBlessingListBindEvent(BlessingIndex)
  local BlessingBindEvent = self.BlessingListBindEvents[BlessingIndex]
  if _SP.SPUtil.CountTableNum(BlessingBindEvent) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.ItemBG)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.ItemMainIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.ItemSubIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.BondIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.BondIcon_1)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.CostIcon)
    _SP.UIUtil.UnbindButtonClickWithTolerance(BlessingBindEvent.OnBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingBindEvent.OnBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingBindEvent.OnBtnUnHovered)
  end
  self.BlessingListBindEvents[BlessingIndex] = {}
end

function c_UMG_BW_WPUI_Shop_Bless:ClearBlessingListBindEvents()
  for index = 1, #self.BlessingListInfo do
    self:ClearBlessingListBindEvent(index)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:RefreshBondEffectListItem(Index, Widget)
  local PreIndex, CurrIndex = self.BlessingShopUISystem:GetSelectedBlessingIndex()
  local BlessingInfo = self.BlessingListInfo[CurrIndex]
  local OldPreviewBondDetail = PreIndex > 0 and self.BlessingShopUISystem:GetPreviewBondDetails()[PreIndex][Index + 1] or {}
  local CurrPreviewBondDetail = CurrIndex > 0 and self.BlessingShopUISystem:GetPreviewBondDetails()[CurrIndex][Index + 1] or {}
  self:BindPreviewBondEvents(Index + 1, Widget, CurrPreviewBondDetail)
  if not Widget.SPTextBlock_Type then
    return
  end
  Widget.SPTextBlock_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurrPreviewBondDetail.BondName))
  Widget.Txt_LevelNumber:SetText(CurrPreviewBondDetail.ExpectedBondPoint)
  local UpgradeVisibility = CurrPreviewBondDetail.UpgradeAnimFlag and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden
  local TxtLevelNumberVisibility = CurrPreviewBondDetail.TxtLevelVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden
  local MyCoinNum = self.BlessingShopUISystem:GetCurrencyCount()
  local HexColor = "FFFFFFFF"
  if CurrPreviewBondDetail.ExpectedBondLevel > CurrPreviewBondDetail.CurrBondLevel and MyCoinNum >= BlessingInfo.Price and BlessingInfo.Purchasable then
    HexColor = "28DEBCFF"
  end
  local LinearColor = _SP.UIUtil.HexToFLinearColor(HexColor)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = LinearColor
  Widget.Txt_LevelNumber:SetVisibility(TxtLevelNumberVisibility)
  Widget.Image_LevelIcon:SetVisibility(TxtLevelNumberVisibility)
  Widget.Image_VerticalSeparator:SetVisibility(TxtLevelNumberVisibility)
  Widget.Img_Quality:SetColorAndOpacity(CurrPreviewBondDetail.BondColor)
  Widget.Txt_LevelNumber:SetColorAndOpacity(SlateColor)
  if _SP.SPUtil.CountTableNum(self.BondEffectLevelNumHandles[Index + 1]) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondEffectLevelNumHandles[Index + 1].Init)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondEffectLevelNumHandles[Index + 1].Release)
    self.BondEffectLevelNumHandles[Index + 1] = nil
  end
  self.BondEffectLevelNumHandles[Index + 1] = {
    Init = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_BondText.BP_OnEntryInitialized, self, self.OnBondEffectLevelNumInitialized, CurrPreviewBondDetail),
    Release = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_BondText.BP_OnEntryReleased, self, self.OnBondEffectLevelNumReleased)
  }
  Widget.List_BondText:BP_ResetItems(#CurrPreviewBondDetail.BondStage)
  if CurrPreviewBondDetail.UpgradeAnimFlag then
    Widget:PlayAnimation(Widget.Change_In)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:BindBlessingDetailEvent()
  local PreIndex, CurrIndex = self.BlessingShopUISystem:GetSelectedBlessingIndex()
  if PreIndex == CurrIndex then
    return
  end
  self:ClearBlessingDetailBindEvent()
  local BlessingInfo = self.BlessingListInfo[CurrIndex]
  self.BlessingDetailBindEvents = {
    ItemMainIcon = _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(self.WidgetBP.Blessing_Icon.img_icon, BlessingInfo.MainIconID),
    ItemSubIcon = _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(self.WidgetBP.Blessing_Icon.img_Effect, BlessingInfo.SubIconID),
    BondIcon = BlessingInfo.Bond[1] and _SP.UIManager.UIIconManager:SetImageByBondID(self.WidgetBP.Img_BondIcon, BlessingInfo.Bond[1].BondID) or nil
  }
  local BondIcon_1_Visibility = BlessingInfo.Bond[2] and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.CanvasPanel_4:SetVisibility(BondIcon_1_Visibility)
  local LinearColorList = self.WidgetBP.Blessing_Icon.Quality_Colour:ToTable()
  self:SetWidgetLuaBindingValue("LinearColor", LinearColorList[BlessingInfo.BlessType])
end

function c_UMG_BW_WPUI_Shop_Bless:ClearBlessingDetailBindEvent()
  if _SP.SPUtil.CountTableNum(self.BlessingDetailBindEvents) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.BlessingDetailBindEvents.ItemMainIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.BlessingDetailBindEvents.ItemSubIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.BlessingDetailBindEvents.BondIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.BlessingDetailBindEvents.BondIcon_1)
  end
  self.BlessingDetailBindEvents = {}
end

function c_UMG_BW_WPUI_Shop_Bless:ClearBondEffectLevelNum()
  for _, handles in pairs(self.BondEffectLevelNumHandles) do
    if _SP.SPUtil.CountTableNum(handles) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handles.Init)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(handles.Release)
    end
  end
end

function c_UMG_BW_WPUI_Shop_Bless:RefreshBondEffectLevelNum(Index, Widget, PreviewBondDetail)
  local NumIndex = Index + 1
  local BondStage = PreviewBondDetail.BondStage
  local TxtLevelVisible = PreviewBondDetail.TxtLevelVisible
  local CurrState = BondStage[NumIndex]
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  if NumIndex == PreviewBondDetail.ExpectedBondLevel and TxtLevelVisible then
    LinearColor = _SP.UIUtil.HexToFLinearColor("28DEBCFF")
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = LinearColor
  Widget.Txt_Number:SetText(CurrState)
  Widget.Txt_Number:SetColorAndOpacity(SlateColor)
  local ListLen = _SP.SPUtil.CountTableNum(BondStage)
  if NumIndex == ListLen then
    Widget.Txt_Slash:SetVisibility(UE.ESlateVisibility.Hidden)
  else
    Widget.Txt_Slash:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:UpdateBlessingListInfo()
  self.PreBlessingListInfo, self.BlessingListInfo = self.BlessingShopUISystem:GetBlessingListInfo()
end

function c_UMG_BW_WPUI_Shop_Bless:UpdateBlessingListItem()
  local ShopInfoAmount = _SP.SPUtil.CountTableNum(self.BlessingShopUISystem:GetShopInfo())
  if ShopInfoAmount ~= self.BlessingList:GetEntryListNum() then
    self.BlessingList:BP_SetListItems(ShopInfoAmount)
  else
    self.BlessingList:BP_ResetItems(ShopInfoAmount)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:UpdateBlessingDetail(BlessingIndex)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "ItemOrMotive_Switch"
  }
  self.StopUserWidgetAnimation(self.WidgetBP, "ItemOrMotive_Switch")
  self:PlayUserWidgetAnimation(Args)
  local BlessingInfo = self.BlessingListInfo[BlessingIndex]
  self:RefreshRightItemDetail(BlessingInfo)
  self.WidgetBP.ItemTooltip.UMG_BW_WPUI_ItemTooltip_Panel.Image_ItemIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(self.WidgetBP.ItemTooltip.Img_Icon, BlessingInfo.MainIconID)
  if BlessingInfo.Bond[1] then
    _SP.UIManager.UIIconManager:SetImageByBondID(self.WidgetBP.ItemTooltip.Img_BondIcon, BlessingInfo.Bond[1].BondID)
  end
  _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(self.WidgetBP.ItemTooltip.Img_Effect, BlessingInfo.SubIconID)
  local BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, WantedPosterQualityTypeToItemQuality[BlessingInfo.BlessType] or 3)
  if BGPath then
    self.IconLoader:LoadIcon(BGPath, self, self.OnLoadItemBG)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:PreviewBondChanges(ForceRefresh)
  local PreIndex, CurrIndex = self.BlessingShopUISystem:GetSelectedBlessingIndex()
  if PreIndex == CurrIndex and not ForceRefresh then
    return
  end
  local CurrPreviewBondDetails = CurrIndex > 0 and self.BlessingShopUISystem:GetPreviewBondDetails()[CurrIndex] or {}
  local RealShowBondList = {}
  for _, v in pairs(CurrPreviewBondDetails) do
    local BondData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable, v.BondID)
    if BondData and BondData.Bond and #BondData.Bond > 0 then
      table.insert(RealShowBondList, v)
    end
  end
  self.BondEffectList:BP_ResetItems(#RealShowBondList)
end

function c_UMG_BW_WPUI_Shop_Bless:OnInputDeviceChanged(DeviceType)
end

function c_UMG_BW_WPUI_Shop_Bless:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1000012122},
    {DescID = 1010700007}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_BW_WPUI_Shop_Bless:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BW_WPUI_Shop_Bless:BindEvent_Btn_Reception_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 1}, false)
end

function c_UMG_BW_WPUI_Shop_Bless:RefreshRightItemDetail(ItemData)
  if nil == ItemData then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Bless:RefreshRightItemDetail: ItemData is nil")
    return
  end
  self.WidgetBinding.ItemTooltip_Text_Num_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.ItemTooltip.UMG_BW_WPUI_ItemTooltip_Panel.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemData.Name))
  self.WidgetBP.ItemTooltip.ItemInfo.Txt_Details:SetText(ItemData.DescTextFinal)
end

function c_UMG_BW_WPUI_Shop_Bless:BindEvent_UMG_Common_Btn_SetUp_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 1}, false)
end

function c_UMG_BW_WPUI_Shop_Bless:OnLoadItemIcon(Image)
  if Image then
    self.WidgetBP.ItemTooltip.Img_Icon:SetBrushFromTexture(Image)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:OnLoadItemBG(Image)
  if Image then
    self.WidgetBP.ItemTooltip.UMG_BW_WPUI_ItemTooltip_Panel.Image_Quality:SetBrushFromTexture(Image)
  end
end

function c_UMG_BW_WPUI_Shop_Bless:BindEvent_Btn_SetPurchaseDisable_OnClicked()
  self.WidgetBP.Btn_Purchase:WBPSetDisable(true)
end

function c_UMG_BW_WPUI_Shop_Bless:BindEvent_Btn_SetPurchaseEnable_OnClicked()
  self:UpdateBtnPurchaseState()
end

return c_UMG_BW_WPUI_Shop_Bless
