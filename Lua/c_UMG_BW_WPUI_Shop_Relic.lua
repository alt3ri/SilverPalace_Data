local c_UMG_BW_WPUI_Shop_Relic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Shop_Relic:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Catalyst_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_ItemInfo_Txt_Details_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_UMG_Common_ItemTooltip_Panel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Purchase_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("Top_Txt_ShopName", 1910000097)
  self:SetWidgetLuaBindingLocalizedText("Btn_Catalyst_Text_Info_Text", 1910000014)
  self:SetWidgetLuaBindingLocalizedText("Txt_Btn_Confirm", 1910000100)
  self.SysShopUI = self:GetSubModuleSystem("RelicShopSys")
  self.SellOutTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700016)
  self.Bind_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Items.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Bind_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Items.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.Bind_ItemListFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Items.BP_OnListInitFinished, self, self.RefreshItemListFinished)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1910000061)
  self:SetWidgetLuaBindingLocalizedText("Btn_Purchase_Text_Info_Text", 1910000197)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ItemWidgetIndexTabForOnShow = {}
end

function c_UMG_BW_WPUI_Shop_Relic:OnUnInitialize()
  if self.Bind_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemList)
    self.Bind_ItemList = nil
  end
  if self.Bind_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListReleased)
    self.Bind_ItemListReleased = nil
  end
  if self.Bind_ItemListFinished then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Bind_ItemListFinished)
    self.Bind_ItemListFinished = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BW_WPUI_Shop_Relic:OnShow()
  self.bPlayAnimCommonInBegin = false
  self:InitCoin()
  self.CurItemListChildIndex = -1
  self.CurItemListChildId = -1
  self.BindTab_ItemListChild = {}
  self.BindTab_ItemListChildOnHover = {}
  self.BindTab_ItemListChildOnUnHover = {}
  self.Btn_Confirm_Enabled = true
  self:OnShowPlatformCallFunc()
  local CostTypePath = self.SysShopUI:GetShopCostItemIconPath()
  self.IconLoader:LoadIcon(CostTypePath, self, self.OnLoadIcon, self.WidgetBP.IconCost)
end

function c_UMG_BW_WPUI_Shop_Relic:OnHidden()
  for k, v in pairs(self.BindTab_ItemListChild) do
    _SP.UIUtil.UnbindButtonClickWithTolerance(v)
  end
  self.BindTab_ItemListChild = {}
  for k, v in pairs(self.BindTab_ItemListChildOnHover) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindTab_ItemListChildOnHover = {}
  for k, v in pairs(self.BindTab_ItemListChildOnUnHover) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindTab_ItemListChildOnUnHover = {}
  self.WidgetBP:StopAllAnimations()
  self.ItemWidgetIndexTabForOnShow = {}
  self.bPlayAnimCommonInBegin = false
  self:UnInitCoin()
  self:OnHidePlatformCallFunc()
end

function c_UMG_BW_WPUI_Shop_Relic:InitItemInfo()
end

function c_UMG_BW_WPUI_Shop_Relic:RefreshItemListCount(IsFirst)
  local ItemListData = self.SysShopUI:GetShopItemListDataSort()
  local ItemsLen = _SP.SPUtil.CountTableNum(ItemListData)
  self.WidgetBP.List_Items:BP_SetListItems(ItemsLen)
end

function c_UMG_BW_WPUI_Shop_Relic:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local ItemListDataSort = self.SysShopUI:GetShopItemListDataSort()
  local ItemListData = self.SysShopUI:GetShopItemListData()
  local ItemId = ItemListDataSort[IndexNum] or 0
  local ChildInfo = ItemListData[ItemId]
  if not self.bPlayAnimCommonInBegin then
    local NumItemsPerLine = self.WidgetBP.List_Items:GetNumItemsPerLine()
    local TabIndex = math.floor(itemIndex / NumItemsPerLine) + itemIndex % NumItemsPerLine + 1
    if not self.ItemWidgetIndexTabForOnShow[TabIndex] then
      self.ItemWidgetIndexTabForOnShow[TabIndex] = {}
    end
    table.insert(self.ItemWidgetIndexTabForOnShow[TabIndex], ItemListChild)
    ItemListChild:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  ItemListChild.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  ItemListChild.Img_Hover:SetRenderOpacity(0)
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700016)
  ItemListChild.Txt_SellOut:SetText(TempTextStr)
  local CostTypePath = self.SysShopUI:GetShopCostItemIconPath()
  if "" ~= CostTypePath then
    self.IconLoader:LoadIcon(CostTypePath, self, self.OnListLoadIcon, self.WidgetBP.List_Items, IndexNum, "IconCost")
  end
  local ChildName = ""
  local IsSellOut = false
  if nil ~= ChildInfo then
    ChildName = ChildInfo.Name
    if ChildInfo.IsLimitCont and ChildInfo.StoreNum < 1 then
      IsSellOut = true
    end
    if "" ~= ChildInfo.IconPath then
      self.IconLoader:LoadIcon(ChildInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Items, IndexNum, "Img_ItemIcon")
    end
    local QualityIconPath = self.SysShopUI:GetItemBgPathByQualityType(ChildInfo.QualityType)
    if "" ~= QualityIconPath then
      self.IconLoader:LoadIcon(QualityIconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Items, IndexNum, "Img_ItemBg")
    end
    local CoinsNumStr = tostring(ChildInfo.Cost_Money)
    ItemListChild.Txt_ItemNum:SetText(CoinsNumStr)
    local LinearColor
    local SlateColor = UE.FSlateColor()
    local MyCoinNum = self.SysShopUI:GetCurrencyCount()
    if MyCoinNum < ChildInfo.Cost_Money then
      LinearColor = ItemListChild.ItemNumColor1
    else
      LinearColor = ItemListChild.ItemNumColor2
    end
    if LinearColor then
      SlateColor.SpecifiedColor = LinearColor
      ItemListChild.Txt_ItemNum:SetColorAndOpacity(SlateColor)
    else
      _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic:RefreshItemList  can not find UMG Var ItemNumColor Value")
    end
  end
  ItemListChild.Txt_ProductName:SetText(ChildName)
  if not IsSellOut then
    ItemListChild.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    ItemListChild.Txt_SellOut:SetText(self.SellOutTextStr)
    ItemListChild.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.UIUtil.UnbindButtonClickWithTolerance(self.BindTab_ItemListChild[IndexNum])
  end
  if self.BindTab_ItemListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnHover[IndexNum])
  end
  if self.BindTab_ItemListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnUnHover[IndexNum])
  end
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Bind Item->ClickWithTolerance  ")
  self.BindTab_ItemListChild[IndexNum] = _SP.UIUtil.BindButtonClickWithTolerance(ItemListChild.Btn_Click, self, function()
    _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:OnClicked_ItemListChild")
    self:OnClickItem(IndexNum, ItemId)
  end, nil, self.WidgetBP.List_Items)
  self.BindTab_ItemListChildOnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnHovered, self, function()
    self:OnHoverItem(IndexNum)
  end)
  self.BindTab_ItemListChildOnUnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnUnHovered, self, function()
    self:OnUnHoverItem(IndexNum)
  end)
  if self.CurItemListChildIndex < 0 then
    self.CurItemListChildIndex = IndexNum
    self.CurItemListChildId = ItemId
  end
  if self.CurItemListChildId == ItemId then
    self.CurItemListChildIndex = IndexNum
    ItemListChild.SelectPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:UpdateItemDetailInfo()
  else
    ItemListChild.SelectPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_WPUI_Shop_Relic:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.UIUtil.UnbindButtonClickWithTolerance(self.BindTab_ItemListChild[IndexNum])
    self.BindTab_ItemListChild[IndexNum] = nil
  end
  if self.BindTab_ItemListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnHover[IndexNum])
    self.BindTab_ItemListChildOnHover[IndexNum] = nil
  end
  if self.BindTab_ItemListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindTab_ItemListChildOnUnHover[IndexNum])
    self.BindTab_ItemListChildOnUnHover[IndexNum] = nil
  end
end

function c_UMG_BW_WPUI_Shop_Relic:RefreshItemListFinished()
  if not self.bPlayAnimCommonInBegin then
    self.bPlayAnimCommonInBegin = true
    self.ViewModel:StartTimer_Callback(0.01, self, self.PlayAnimItemCommonIn, {1})
  end
end

function c_UMG_BW_WPUI_Shop_Relic:PlayAnimItemCommonIn(CurIndex)
  local CurWidgetTab = self.ItemWidgetIndexTabForOnShow[CurIndex]
  local EndTime = 0
  if CurWidgetTab then
    for _, CurWidget in pairs(CurWidgetTab) do
      if CurWidget then
        CurWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        CurWidget:PlayAnimation(CurWidget.Common_In)
        if 0 == EndTime then
          EndTime = CurWidget.Common_In:GetEndTime()
        end
      end
    end
  end
  CurIndex = CurIndex + 1
  if self.ItemWidgetIndexTabForOnShow[CurIndex] then
    self.ViewModel:StartTimer_Callback(0.01, self, self.PlayAnimItemCommonIn, {CurIndex})
  else
    self.ViewModel:StartTimer_Callback(EndTime, self, self.PlayAnimItemCommonInEnd, {})
  end
end

function c_UMG_BW_WPUI_Shop_Relic:PlayAnimItemCommonInEnd()
  self.ItemWidgetIndexTabForOnShow = {}
end

function c_UMG_BW_WPUI_Shop_Relic:OnClickItem(ListIndex, ItemID)
  _SP.Logger.Log(string.format("c_UMG_BW_WPUI_Shop_Relic:OnClickItem    ItemTabIndex:%d ,ItemId:%d", ListIndex, ItemID))
  if self.CurItemListChildIndex == ListIndex then
    return
  end
  if self.CurItemListChildIndex > 0 then
    local PreChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(self.CurItemListChildIndex - 1)
    if PreChildWidget then
      PreChildWidget.SelectPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.CurItemListChildIndex = ListIndex
  self.CurItemListChildId = ItemID
  self.WidgetBP:PlayAnimation(self.WidgetBP.Change_In)
  self:UpdateItemSelectedInfo()
end

function c_UMG_BW_WPUI_Shop_Relic:UpdateItemSelectedInfo()
  local ChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(self.CurItemListChildIndex - 1)
  if ChildWidget then
    ChildWidget.SelectPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Click)
    ChildWidget.Img_Hover:SetRenderOpacity(0)
  end
  self:UpdateItemDetailInfo()
end

function c_UMG_BW_WPUI_Shop_Relic:OnHoverItem(ListIndex)
  if self.CurItemListChildIndex == ListIndex or self.ItemWidgetIndexTabForOnShow[1] then
    return
  end
  local ChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(ListIndex - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Hover)
  end
end

function c_UMG_BW_WPUI_Shop_Relic:OnUnHoverItem(ListIndex)
  if self.CurItemListChildIndex == ListIndex or self.ItemWidgetIndexTabForOnShow[1] then
    return
  end
  local ChildWidget = self.WidgetBP.List_Items:GetEntryWidgetFromItem(ListIndex - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimationReverse(ChildWidget.Hover)
  end
end

function c_UMG_BW_WPUI_Shop_Relic:UpdateItemDetailInfo()
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "ItemOrMotive_Switch"
  }
  self.StopUserWidgetAnimation(self.WidgetBP, "ItemOrMotive_Switch")
  self:PlayUserWidgetAnimation(Args)
  local ItemListData = self.SysShopUI:GetShopItemListData()
  local ChildInfo = ItemListData[self.CurItemListChildId]
  if not ChildInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_BW_WPUI_Shop_Relic:UpdateItemDetailInfo  can not find ChildInfo   self.CurItemListChildId:%d", self.CurItemListChildId))
    return
  end
  self:RefreshRightItemDetail(ChildInfo)
  if ChildInfo.IconPath ~= "" then
    self.IconLoader:LoadIcon(ChildInfo.IconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_Detail_Icon.img_icon)
  end
  self:UpdateItemDetailQualityBG(ChildInfo.QualityType)
  self:SetWidgetLuaBindingValue("Txt_CurItemName", ChildInfo.Name)
  self:SetWidgetLuaBindingValue("Txt_CurItemDesc", ChildInfo.DescText)
  if ChildInfo.IsLimitCont and ChildInfo.StoreNum < 1 then
    self:SetWidgetLuaBindingValue("Txt_Btn_Tips_Cost", self.SellOutTextStr)
    self:SetWidgetLuaBindingValue("ImgCostVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Swit_Txt_Btn_Confirm", 1)
    self.Btn_Confirm_Enabled = false
  else
    self:SetWidgetLuaBindingValue("ImgCostVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    local MyCoinNum = self.SysShopUI:GetCurrencyCount()
    local CostStr = tostring(ChildInfo.Cost_Money)
    if MyCoinNum < ChildInfo.Cost_Money then
      local LackStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000101)
      CostStr = UE.USPFunctionLibrary.FormatText_CPP(LackStr, CostStr)
      self:SetWidgetLuaBindingValue("Swit_Txt_Btn_Confirm", 1)
      self.Btn_Confirm_Enabled = false
    else
      self:SetWidgetLuaBindingValue("Swit_Txt_Btn_Confirm", 0)
      self.Btn_Confirm_Enabled = true
    end
    self:SetWidgetLuaBindingValue("Txt_Btn_Tips_Cost", CostStr)
  end
end

function c_UMG_BW_WPUI_Shop_Relic:UpdateItemDetailQualityBG(QualityType)
  local BGColor = UE.FLinearColor()
  if QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
    BGColor = self.WidgetBP.UMG_Detail_Icon.Quality_Colour:Get(3)
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
    BGColor = self.WidgetBP.UMG_Detail_Icon.Quality_Colour:Get(2)
  elseif QualityType == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
    BGColor = self.WidgetBP.UMG_Detail_Icon.Quality_Colour:Get(1)
  end
  self.WidgetBP.UMG_Detail_Icon.img_icon_bg_quality:SetColorAndOpacity(BGColor)
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_ViewDetail_OnButtonClicked()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Btn_ViewDetail_OnButtonClicked ")
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 2}, false)
end

function c_UMG_BW_WPUI_Shop_Relic:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Btn_Close_OnButtonClicked ")
  self.SysShopUI:ExitSystem()
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonClicked()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonClicked ")
  if not self.Btn_Confirm_Enabled then
    local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
    if not popup then
      _SP.Logger.LogError("c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonClicked   popup is nil")
      return
    end
    local TipsId = 0
    if self.ViewModel.ImgCostVisi == UE.ESlateVisibility.Collapsed then
      TipsId = 1910000125
    else
      TipsId = 1910000124
    end
    popup:ShowToastWidgetByID(TipsId)
  elseif self.CurItemListChildId and self.CurItemListChildId > 0 then
    self.SysShopUI:ReqBuyCommodity(self.CurItemListChildId)
  end
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonHover()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonHover")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimation(self.WidgetBP.UMG_Btn_Confirm.Hover)
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonUnHover()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonUnHover")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimationReverse(self.WidgetBP.UMG_Btn_Confirm.Hover)
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonPressed()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonPressed")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimation(self.WidgetBP.UMG_Btn_Confirm.Pressed)
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonReleased()
  _SP.Logger.Log("c_UMG_BW_WPUI_Shop_Relic:Btn_Purchase_OnButtonReleased")
  self.WidgetBP.UMG_Btn_Confirm:PlayAnimationReverse(self.WidgetBP.UMG_Btn_Confirm.Pressed)
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_Examine_OnButtonHovered()
  self:SetWidgetLuaBindingValue("Top_ViewDetails_Btn_HoverVisi", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BW_WPUI_Shop_Relic:Btn_Examine_OnButtonUnhovered()
  self:SetWidgetLuaBindingValue("Top_ViewDetails_Btn_HoverVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_Shop_Relic:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Shop_Relic:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_BW_WPUI_Shop_Relic:InitCoin()
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if WantedPosterGameplayModule then
    local CurrencyID = WantedPosterGameplayModule:GetWPCurrencyID()
    local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
    if PlatformUIModule then
      self.CurrencyList_Controller = PlatformUIModule:GetWidgetController("UMG_Common_Currency_Cell", self.WidgetBP.UMG_Shop_Top.UMG_Common_Currency_Cell_54, CurrencyID, false)
    end
  end
end

function c_UMG_BW_WPUI_Shop_Relic:UpdateCoin()
  local CurrencyType = _SP.DataManager.DataEnumTypeConfig.MoneyType.ThoughtSand
  if self.UMG_Common_CurrencyList then
    local CurrencyID = self.SysShopUI:GetShopCostID()
    local Currency = {
      {
        currencyID = CurrencyID,
        isShowAdd = false,
        luaObject = self,
        Callback = self.CoinCallback
      }
    }
    self.UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs(Currency)
  end
end

function c_UMG_BW_WPUI_Shop_Relic:CoinCallback(Params)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic : PopupSystem is nil")
    return
  end
  local ItemListIds = {
    self.SysShopUI:GetShopCostID()
  }
  local args = {ItemListIds = ItemListIds, CurClickIndex = 1}
  PopupSystem:OnShowPropsTips(args, "Shop_Relic")
end

function c_UMG_BW_WPUI_Shop_Relic:UnInitCoin()
  if self.CurrencyList_Controller then
    self.CurrencyList_Controller:Release()
  end
end

function c_UMG_BW_WPUI_Shop_Relic:OnShowPlatformCallFunc()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_WPUI_Shop_Relic:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListKeyboard = {}
  local OperationListGamepad = {
    {DescID = 1000012120},
    {DescID = 1000012121},
    {DescID = 1000012122}
  }
  Controller:SetOperationOnKeyboard(OperationListKeyboard)
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_BW_WPUI_Shop_Relic:OnHidePlatformCallFunc()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BW_WPUI_Shop_Relic:BindEvent_Btn_Catalyst_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 2}, false)
end

function c_UMG_BW_WPUI_Shop_Relic:RefreshRightItemDetail(ItemData)
  if nil == ItemData then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Shop_Relic:RefreshRightItemDetail: ItemData is nil")
    return
  end
  self.WidgetBP.ItemTooltip.UMG_BW_WPUI_ItemTooltip_Panel.Text_ItemName:SetText(ItemData.Name)
  self.WidgetBP.ItemTooltip.ItemInfo.Txt_Details:SetText(ItemData.DescText)
end

return c_UMG_BW_WPUI_Shop_Relic
