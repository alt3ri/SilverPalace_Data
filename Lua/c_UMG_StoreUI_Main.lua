local c_UMG_StoreUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ItemTagType = {
  Discount = 1,
  Free = 2,
  GreatValue = 3,
  Recommend = 4,
  IsFirstPresent = 5,
  IsNormalPresent = 6
}

function c_UMG_StoreUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PcBoxVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MobileBoxVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StoreTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StoreName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MonthlyCardVsi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SubTabListVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemPageVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("PcBoxVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("MobileBoxVisi", UE.ESlateVisibility.Collapsed)
  self.StoreUIName = self.WidgetBP.UMG_StoreUI_PC
  self.StoreItemList = self.StoreUIName.List_Item
  self.StoreTabList = self.StoreUIName.UniFallView_Tab
  self.StoreSubTabList = self.StoreUIName.UMG_StoreUI_Horizon.UniFallView_Tab
  self.SubTabSelectBgVar = "PC_SelectBg"
  self.SubTabSelectNameVar = "Text_TabPC"
  self.Bind_TabList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreTabList.BP_OnEntryInitialized, self, self.RefreshTabList)
  self.Bind_TabListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreTabList.BP_OnEntryReleased, self, self.ReleasedTabList)
  self.Bind_SubTabList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreSubTabList.BP_OnEntryInitialized, self, self.RefreshSubTabList)
  self.Bind_SubTabListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreSubTabList.BP_OnEntryReleased, self, self.ReleasedSubTabList)
  self.Bind_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreItemList.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Bind_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreItemList.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.StoreModuleModule = self:GetOtherSubModule("StoreModule")
  self.SysStoreUI = self:GetSubModuleSystem("CommonSys")
  self.SysGiftPopupUI = self:GetSubModuleSystem("PopupGiftSys")
  self.SysGiftPopupUI.Delegate_UpdateCoin:Bind(self, self.UpdateCoin)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("StoreTips", 1010700088)
  self.IconLoader:LoadIcon("/Game/UI/Common/Atlas/Icon/Title/icon_title_store_text.icon_title_store_text", self, self.OnLoadIcon, self.WidgetBP.UMG_Common_Top.UMG_Common_Title.Title_Img)
  self.IconLoader:LoadIcon("/Game/UI/Common/Atlas/Icon/Title/icon_title_store.icon_title_store", self, self.OnLoadIcon, self.WidgetBP.UMG_Common_Top.UMG_Common_Title.Title_Icon)
  self.CurMoneyTypeList = {}
  self.BindTab_TabListChild = {}
  self.BindTab_TabListChildOnHover = {}
  self.BindTab_TabListChildOnUnHover = {}
  self.BindTab_SubTabListChild = {}
  self.BindTab_SubTabListChildOnHover = {}
  self.BindTab_SubTabListChildOnUnHover = {}
  self.BindTab_SubTabListChildOnPressed = {}
  self.BindTab_SubTabListChildOnReleased = {}
  self.BindTab_ItemListChild = {}
end

function c_UMG_StoreUI_Main:OnUnInitialize()
  if self.Bind_TabList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_TabList)
  end
  if self.Bind_TabListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_TabListReleased)
  end
  if self.Bind_SubTabList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_SubTabList)
  end
  if self.Bind_SubTabListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_SubTabListReleased)
  end
  if self.Bind_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemList)
  end
  if self.Bind_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListReleased)
  end
  for _, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_SubTabListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_SubTabListChildOnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_SubTabListChildOnUnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_SubTabListChildOnPressed) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_SubTabListChildOnReleased) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_TabListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_TabListChildOnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_TabListChildOnUnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.SysGiftPopupUI.Delegate_UpdateCoin:UnBind()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_StoreUI_Main:OnShow()
  _SP.Logger.Log("c_UMG_StoreUI_Main:OnShow")
  self.IsOpenState = true
  if self.ViewModel.MonthlyCardVsi ~= UE.ESlateVisibility.Collapsed then
    self:SetWidgetLuaBindingValue("MonthlyCardVsi", UE.ESlateVisibility.Collapsed)
  end
  if self.ViewModel.ItemPageVisi ~= UE.ESlateVisibility.Collapsed then
    self:SetWidgetLuaBindingValue("ItemPageVisi", UE.ESlateVisibility.Collapsed)
  end
  self.GoodsInfoUpdateHandle = self.StoreModuleModule:RegisterOnGoodsInfoUpdate(self, self.RefreshGoodsInfoUpdate)
  self.SysStoreUI:InitStoreRegisterOnShow()
  self:OnPageShowPlayAnim()
  self.RefreshItemListTimeCycle = 0
  self.CurMoneyTypeList = {}
  self.popup = self:GetOtherSubModule("Popup")
  if self.popup then
    self.popup:OnCreateCurrencyWidget(self.WidgetName)
    self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_BagMain:OnShow popup is nil")
  end
  self:OnShowPlatformCallFunc()
  self:RefreshTabListCount()
  if self.SysStoreUI:GetCurSubStoreType() ~= _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard then
    self:RefreshSubTabListCount()
  end
  if self.SysStoreUI:GetStoreNameId() > 0 then
    self:SetWidgetLuaBindingLocalizedText("StoreName", self.SysStoreUI:GetStoreNameId())
  end
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.WidgetBP.UMG_Common_Top:PlayAnimation(self.WidgetBP.UMG_Common_Top.In)
  self.StoreUIName:PlayAnimation(self.StoreUIName.StoreTap_In)
end

function c_UMG_StoreUI_Main:OnPageShowPlayAnim()
  if self.SysStoreUI:GetCurSubStoreType() ~= _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard then
    self.StoreUIName:StopAllAnimations()
    self.StoreUIName:PlayAnimation(self.StoreUIName.Listltem_In)
    self.StoreUIName:PlayAnimation(self.StoreUIName.Top_In)
  end
end

function c_UMG_StoreUI_Main:OnHidden()
  _SP.Logger.Log("c_UMG_StoreUI_Main:OnHidden")
  self.IsOpenState = false
  if self.GoodsInfoUpdateHandle then
    self.StoreModuleModule:UnRegisterOnGoodsInfoUpdate(self.GoodsInfoUpdateHandle)
    self.GoodsInfoUpdateHandle = nil
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.AnimOutTimer then
    self.AnimOutTimer = nil
  end
  self.RefreshItemListTimeCycle = nil
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.UMG_Common_CurrencyList = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
  self:UnInitCoin()
  self:OnHidePlatformCallFunc()
end

function c_UMG_StoreUI_Main:OnCoreTick(DeltaTime)
  self:RefreshItemListTime(DeltaTime)
  if self.AnimOutTimer then
    self.AnimOutTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_StoreUI_Main:RefreshGoodsInfoUpdate(PageGoodsInfo)
  local StoreId, SubStoreId = self.SysStoreUI:GetCurStoreIdAndSubStoreId()
  _SP.Logger.Log(string.format("c_UMG_StoreUI_Main:RefreshGoodsInfoUpdate   CurStoreId:%d ,CurSubStoreId:%d,GoodsInfoStoreID:%d,GoodsInfoSubStoreID:%d,", StoreId, SubStoreId, PageGoodsInfo.StoreID, PageGoodsInfo.SubStoreID))
  if PageGoodsInfo.StoreID == StoreId and PageGoodsInfo.SubStoreID == SubStoreId then
    self.SysStoreUI:RefreshSubStoreTabSort()
    if self.ViewModel.MonthlyCardVsi == UE.ESlateVisibility.Collapsed then
      self:RefreshSubTabListCount()
    end
  end
end

function c_UMG_StoreUI_Main:RefreshTabListCount()
  local TabInfo = self.SysStoreUI:GetTabInfo()
  if TabInfo then
    local TabCount = #TabInfo
    _SP.Logger.Log(string.format("c_UMG_StoreUI_Main:RefreshTabListCount   GetTabInfo Len:%d,", TabCount))
    self.StoreTabList:BP_SetListItems(TabCount)
  else
    _SP.Logger.Log("c_UMG_StoreUI_Main:RefreshTabListCount   SysStoreUI:GetTabInfo() is nil")
  end
end

function c_UMG_StoreUI_Main:RefreshTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local TabInfo = self.SysStoreUI:GetTabInfo()
  local SingleTabInfo = TabInfo[IndexNum]
  if not SingleTabInfo then
    return
  end
  local TabName = _SP.MultiLanguageManager:GetLanguageTransData(SingleTabInfo)
  ItemListChild.Text_Tab:SetText(TabName)
  local CurTabIndex = self.SysStoreUI:GetCurTabIndex()
  if CurTabIndex == IndexNum then
    ItemListChild:PlayAnimation(ItemListChild.Anim_Tab_Panel_Select)
  else
    ItemListChild:PlayAnimation(ItemListChild.Anim_Tab_Panel_UnSelect)
  end
  if self.BindTab_TabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_TabListChild[IndexNum])
  end
  if self.BindTab_TabListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_TabListChildOnHover[IndexNum])
  end
  if self.BindTab_TabListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_TabListChildOnUnHover[IndexNum])
  end
  self.BindTab_TabListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnClicked, self, function()
    self:OnClicked_TabListChild(IndexNum)
  end)
  self.BindTab_TabListChildOnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnHovered, self, function()
    self:OnHover_TabListChild(IndexNum)
  end)
  self.BindTab_TabListChildOnUnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnUnHovered, self, function()
    self:OnUnHover_TabListChild(IndexNum)
  end)
end

function c_UMG_StoreUI_Main:ReleasedTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_TabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_TabListChild[IndexNum])
    self.BindTab_TabListChild[IndexNum] = nil
  end
  if self.BindTab_TabListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_TabListChildOnHover[IndexNum])
    self.BindTab_TabListChildOnHover[IndexNum] = nil
  end
  if self.BindTab_TabListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_TabListChildOnUnHover[IndexNum])
    self.BindTab_TabListChildOnUnHover[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Main:OnClicked_TabListChild(IndexNum)
  if not self.IsOpenState then
    return
  end
  self:SwitchTabBtnByIndex(IndexNum)
end

function c_UMG_StoreUI_Main:OnHover_TabListChild(IndexNum)
  local CurTabIndex = self.SysStoreUI:GetCurTabIndex()
  if CurTabIndex == IndexNum then
    return
  end
  local ChildWidget = self.StoreTabList:GetEntryWidgetFromItem(IndexNum - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Anim_Tab_Panel_Focus)
  end
end

function c_UMG_StoreUI_Main:OnUnHover_TabListChild(IndexNum)
  local CurTabIndex = self.SysStoreUI:GetCurTabIndex()
  if CurTabIndex == IndexNum then
    return
  end
  local ChildWidget = self.StoreTabList:GetEntryWidgetFromItem(IndexNum - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Anim_Tab_Panel_Disperse)
  end
end

function c_UMG_StoreUI_Main:SwitchTabBtnByIndex(IndexNum)
  local CurTabIndex = self.SysStoreUI:GetCurTabIndex()
  _SP.Logger.Log(string.format("c_UMG_StoreUI_Main:SwitchTabBtnByIndex(IndexNum:%d),  CurTabIndex:%d", IndexNum, CurTabIndex))
  if CurTabIndex == IndexNum then
    return
  end
  if CurTabIndex > 0 then
    local PreChildWidget = self.StoreTabList:GetEntryWidgetFromItem(CurTabIndex - 1)
    if PreChildWidget then
      PreChildWidget:StopAllAnimations()
      PreChildWidget:PlayAnimation(PreChildWidget.Anim_Tab_Panel_UnSelect)
    end
  end
  if IndexNum > 0 then
    local NextChildWidget = self.StoreTabList:GetEntryWidgetFromItem(IndexNum - 1)
    if NextChildWidget then
      NextChildWidget:StopAllAnimations()
      NextChildWidget:PlayAnimation(NextChildWidget.Anim_Tab_Panel_Select)
    end
  end
  self.SysStoreUI:SetCurTabIndex(IndexNum)
  self:OnPageShowPlayAnim()
  self:UpdateCoin()
end

function c_UMG_StoreUI_Main:RefreshSubTabListCount()
  _SP.Logger.Log("c_UMG_StoreUI_Main:RefreshSubTabListCount")
  local SubTabInfo = self.SysStoreUI:GetSubTabInfo()
  if SubTabInfo then
    local SubTabCount = #SubTabInfo
    if SubTabCount > 1 then
      if self.ViewModel.SubTabListVisi == UE.ESlateVisibility.Collapsed then
        self:SetWidgetLuaBindingValue("SubTabListVisi", UE.ESlateVisibility.SelfHitTestInvisible)
        self.StoreSubTabList:BP_SetListItems(SubTabCount)
        self.SysStoreUI:SetCurSubTabIndex(1)
      end
    else
      self:SetWidgetLuaBindingValue("SubTabListVisi", UE.ESlateVisibility.Collapsed)
      if SubTabCount > 0 then
        self.SysStoreUI:SetCurSubTabIndex(1)
      else
        self.SysStoreUI:SetCurSubTabIndex(-1)
      end
    end
  end
  self:RefreshItemListCount()
end

function c_UMG_StoreUI_Main:RefreshSubTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  ItemListChild.Mobile:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.PC:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local SubTabInfo = self.SysStoreUI:GetSubTabInfo()
  local GroupId = SubTabInfo[IndexNum]
  if not GroupId then
    return
  end
  local GroupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopGroupUITable, GroupId)
  if GroupData then
    if GroupData.Name then
      local NameStr = _SP.MultiLanguageManager:GetLanguageTransData(GroupData.Name)
      ItemListChild[self.SubTabSelectNameVar]:SetText(NameStr)
    else
      _SP.Logger.LogWarn(string.format("c_UMG_StoreUI_Main:RefreshSubTabList get Table:C_ShopGroupUITable GroupId:%d  Name Data is nil", GroupId))
    end
  end
  local CurTabIndex = self.SysStoreUI:GetCurSubTabIndex()
  if CurTabIndex == IndexNum then
    ItemListChild[self.SubTabSelectBgVar]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemListChild[self.SubTabSelectBgVar]:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.BindTab_SubTabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChild[IndexNum])
  end
  if self.BindTab_SubTabListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnHover[IndexNum])
  end
  if self.BindTab_SubTabListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnUnHover[IndexNum])
  end
  if self.BindTab_SubTabListChildOnPressed[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnPressed[IndexNum])
  end
  if self.BindTab_SubTabListChildOnReleased[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnReleased[IndexNum])
  end
  self.BindTab_SubTabListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnClicked, self, function()
    self:OnClicked_SubTabListChild(IndexNum)
  end)
  self.BindTab_SubTabListChildOnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnHovered, self, function()
    self:OnHover_SubTabListChild(IndexNum)
  end)
  self.BindTab_SubTabListChildOnUnHover[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnUnHovered, self, function()
    self:OnUnHover_SubTabListChild(IndexNum)
  end)
  self.BindTab_SubTabListChildOnPressed[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnPressed, self, function()
    self:OnPressed_SubTabListChild(IndexNum)
  end)
  self.BindTab_SubTabListChildOnReleased[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_Tab.OnReleased, self, function()
    self:OnReleased_SubTabListChild(IndexNum)
  end)
end

function c_UMG_StoreUI_Main:ReleasedSubTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_SubTabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChild[IndexNum])
    self.BindTab_SubTabListChild[IndexNum] = nil
  end
  if self.BindTab_SubTabListChildOnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnHover[IndexNum])
    self.BindTab_SubTabListChildOnHover[IndexNum] = nil
  end
  if self.BindTab_SubTabListChildOnUnHover[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnUnHover[IndexNum])
    self.BindTab_SubTabListChildOnUnHover[IndexNum] = nil
  end
  if self.BindTab_SubTabListChildOnPressed[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnPressed[IndexNum])
    self.BindTab_SubTabListChildOnPressed[IndexNum] = nil
  end
  if self.BindTab_SubTabListChildOnReleased[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_SubTabListChildOnReleased[IndexNum])
    self.BindTab_SubTabListChildOnReleased[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Main:OnClicked_SubTabListChild(IndexNum)
  if not self.IsOpenState then
    return
  end
  self:SwitchSubTabBtnByIndex(IndexNum)
end

function c_UMG_StoreUI_Main:OnHover_SubTabListChild(IndexNum)
  local CurSubTabIndex = self.SysStoreUI:GetCurSubTabIndex()
  if CurSubTabIndex == IndexNum then
    return
  end
  local ChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(IndexNum - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Hover)
  end
end

function c_UMG_StoreUI_Main:OnUnHover_SubTabListChild(IndexNum)
  local CurSubTabIndex = self.SysStoreUI:GetCurSubTabIndex()
  if CurSubTabIndex == IndexNum then
    return
  end
  local ChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(IndexNum - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimationReverse(ChildWidget.Hover)
  end
end

function c_UMG_StoreUI_Main:OnPressed_SubTabListChild(IndexNum)
  local ChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(IndexNum - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimation(ChildWidget.Click)
  end
end

function c_UMG_StoreUI_Main:OnReleased_SubTabListChild(IndexNum)
  local ChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(IndexNum - 1)
  if ChildWidget then
    ChildWidget:StopAllAnimations()
    ChildWidget:PlayAnimationReverse(ChildWidget.Click)
  end
end

function c_UMG_StoreUI_Main:SwitchSubTabBtnByIndex(IndexNum)
  local CurSubTabIndex = self.SysStoreUI:GetCurSubTabIndex()
  if CurSubTabIndex == IndexNum then
    return
  end
  if CurSubTabIndex > 0 then
    local PreChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(CurSubTabIndex - 1)
    if PreChildWidget then
      PreChildWidget[self.SubTabSelectBgVar]:SetVisibility(UE.ESlateVisibility.Collapsed)
      local LinearColor = PreChildWidget.TextColor.Get(0)
      local SlateColor = UE.FSlateColor()
      SlateColor.SpecifiedColor = LinearColor
      PreChildWidget[self.SubTabSelectNameVar]:SetColorAndOpacity(SlateColor)
    end
  end
  if IndexNum > 0 then
    local NextChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(IndexNum - 1)
    if NextChildWidget then
      NextChildWidget[self.SubTabSelectBgVar]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local LinearColor = NextChildWidget.TextColor.Get(1)
      local SlateColor = UE.FSlateColor()
      SlateColor.SpecifiedColor = LinearColor
      NextChildWidget[self.SubTabSelectNameVar]:SetColorAndOpacity(SlateColor)
    end
  end
  self.SysStoreUI:SetCurSubTabIndex(IndexNum)
  self:RefreshItemListCount()
end

function c_UMG_StoreUI_Main:RefreshItemListCount()
  local CurItemList = self.SysStoreUI:GetCurItemListSort()
  if CurItemList then
    local CurItemListLen = #CurItemList
    _SP.Logger.Log(string.format("c_UMG_StoreUI_Main:RefreshItemListCount(),  CurItemListLen:%d", CurItemListLen))
    self.StoreItemList:BP_SetListItems(CurItemListLen)
    self:SetWidgetLuaBindingValue("ItemPageVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    _SP.Logger.Log("c_UMG_StoreUI_Main:RefreshItemListCount  SysStoreUI:GetCurItemListSort() is nil")
  end
end

function c_UMG_StoreUI_Main:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local CurItemList = self.SysStoreUI:GetCurItemListSort()
  if not CurItemList then
    return
  end
  local CurGoodId = CurItemList[IndexNum]
  if not CurGoodId then
    return
  end
  local ItemInfo = self.SysStoreUI:GetCurItemInfoById(CurGoodId)
  if not ItemInfo then
    return
  end
  if not ItemInfo.ItemID then
    return
  end
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemInfo.ItemID)
  if not ItemUIInfo then
    return
  end
  if self.SysStoreUI:GetCurSubStoreType() == _SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney then
    ItemListChild.Image_ItemBg_SDK:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.Image_ItemBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.IconLoader:LoadIcon(ItemInfo.IconPath, self, self.OnListLoadIcon, self.StoreItemList, IndexNum, "Image_ItemIcon")
  else
    ItemListChild.Image_ItemBg_SDK:SetVisibility(UE.ESlateVisibility.Collapsed)
    ItemListChild.Image_ItemBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(ItemUIInfo.Icon, self, self.OnListLoadIcon, self.StoreItemList, IndexNum, "Image_ItemIcon")
    local args = {
      bShowMarkers = false,
      bShowItemNum = false,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, ItemListChild, ItemInfo.ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Complex, args)
  end
  local IsSellOut = false
  if ItemInfo.LimitNum and ItemInfo.LimitNum > 0 then
    local LimitCountStrTab = {
      "99",
      "/",
      "99"
    }
    LimitCountStrTab[3] = tostring(ItemInfo.LimitNum)
    if ItemInfo.StoreNum then
      if ItemInfo.StoreNum < 1 then
        IsSellOut = true
      end
      LimitCountStrTab[1] = tostring(ItemInfo.StoreNum)
    end
    local LimitCountStr = table.concat(LimitCountStrTab)
    ItemListChild.TextLimitCount:SetText(LimitCountStr)
    ItemListChild.BoxLimitInfo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemListChild.BoxLimitInfo:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:SetGoodItemUIState(ItemListChild, IsSellOut)
  local ExistTimeLimit, TextCountdown
  TextCountdown = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType(ItemInfo.LimitType)
  if not TextCountdown or "" == TextCountdown then
    ExistTimeLimit = false
  else
    ExistTimeLimit = true
  end
  if ExistTimeLimit then
    ItemListChild.BoxCountdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.TextCountdown:SetText(TextCountdown)
  else
    ItemListChild.BoxCountdown:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if ItemInfo.PayType == _SP.DataManager.DataEnumTypeConfig.PayType.Money then
    self:InitItemIconByMoneyInfo(ItemListChild, ItemInfo, ItemUIInfo, IndexNum)
  elseif ItemInfo.PayType == _SP.DataManager.DataEnumTypeConfig.PayType.SDK then
    self:InitItemIconByChargeSDKInfo(ItemListChild, ItemInfo, ItemUIInfo, IndexNum)
  else
    return
  end
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700016)
  ItemListChild.TextSellOut:SetText(TempTextStr)
  TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700074)
  ItemListChild.TextLimit:SetText(TempTextStr)
  local GoodNameTextID = ItemUIInfo.Name or 0
  local GoodName = _SP.MultiLanguageManager:GetLanguageTransData(GoodNameTextID)
  local CurSubStoreType = self.SysStoreUI:GetCurSubStoreType()
  local ItemNum = 1
  if CurSubStoreType == _SP.DataManager.DataEnumTypeConfig.StoreType.Gift then
    if ItemInfo.ItemNum then
      ItemNum = ItemInfo.ItemNum
    end
  elseif CurSubStoreType == _SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney and ItemInfo.BaseItemNum then
    ItemNum = ItemInfo.BaseItemNum
  end
  if ItemNum > 1 then
    GoodName = _SP.MultiLanguageManager:TryGetLocalizedText(1040030008, nil, GoodName, ItemNum)
  end
  ItemListChild.ItemName:SetText(GoodName)
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
  end
  self.BindTab_ItemListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Button_OnSele.OnClicked, self, function()
    if not IsSellOut then
      self:OnClicked_ItemListChild(IndexNum, CurGoodId, GoodName)
    end
  end)
end

function c_UMG_StoreUI_Main:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
    self.BindTab_ItemListChild[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Main:OnClicked_ItemListChild(ItemTabIndex, GoodId, GoodName)
  if not self.IsOpenState then
    return
  end
  local CurSubStoreType = self.SysStoreUI:GetCurSubStoreType()
  if CurSubStoreType == _SP.DataManager.DataEnumTypeConfig.StoreType.Gift then
    self.SysGiftPopupUI:OpenPopup(GoodId, GoodName)
  elseif CurSubStoreType == _SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney then
    local ChildWidget = self.StoreItemList:GetEntryWidgetFromItem(ItemTabIndex - 1)
    if ChildWidget then
      local GoodCost = ChildWidget.SPRichTextCoin:GetText()
      local GoodsTab = {}
      GoodsTab.ID = GoodId
      GoodsTab.Num = 1
      self.SysStoreUI:ShowPopupTipsPurchaseConfirmation(GoodCost, GoodName, GoodsTab)
    end
  end
end

function c_UMG_StoreUI_Main:InitItemIconByMoneyInfo(ItemListChild, ItemInfo, ItemUIInfo, IndexNum)
  local MoneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MoneyTable)
  if not MoneyTable then
    _SP.Logger.LogCfgError("C_MoneyTable", nil, nil, "c_UMG_StoreUI_Main:InitItemIconByMoneyInfo  Get C_MoneyTable Failed")
  end
  local MoneyInfo = MoneyTable[ItemInfo.MoneyType]
  if MoneyInfo and MoneyInfo.IconPath ~= "" then
    ItemListChild.CoinIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(MoneyInfo.IconPath, self, self.OnListLoadIcon, self.StoreItemList, IndexNum, "CoinIcon")
  end
  local MyCoinNum = _SP.NetWork:GetMoneyAmount(ItemUIInfo.MoneyType)
  local CoinsNumInt = tonumber(ItemInfo.CostNum)
  local CoinsNumStr = ItemInfo.CostNum
  if MyCoinNum < CoinsNumInt then
    local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
    CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
  end
  ItemListChild.SPRichTextCoin:SetText(CoinsNumStr)
  local ItemTagIndex = 0
  if ItemInfo.GiftTag then
    ItemTagIndex = ItemInfo.GiftTag
  end
  ItemListChild.UMG_StoreRecharge_Label.Switcher_Label:SetActiveWidgetIndex(ItemTagIndex)
  self:InitItemTagInfo(ItemListChild.UMG_StoreRecharge_Label, ItemInfo, ItemTagIndex)
end

function c_UMG_StoreUI_Main:InitItemIconByChargeSDKInfo(ItemListChild, ItemInfo, ItemUIInfo, IndexNum)
  ItemListChild.CoinIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  local CoinsNumStr = "\239\191\165" .. ItemInfo.CostNum
  ItemListChild.SPRichTextCoin:SetText(CoinsNumStr)
  local ItemTagIndex = 0
  if ItemInfo.GiftTag then
    ItemTagIndex = ItemInfo.GiftTag
  end
  if ItemInfo.BaseItemNum then
    if ItemInfo.IsFirstPresent then
      ItemTagIndex = ItemTagType.IsFirstPresent
    elseif ItemInfo.PresentItemNum and ItemInfo.PresentItemNum > 0 then
      ItemTagIndex = ItemTagType.IsNormalPresent
    end
  end
  ItemListChild.UMG_StoreRecharge_Label.Switcher_Label:SetActiveWidgetIndex(ItemTagIndex)
  self:InitItemTagInfo(ItemListChild.UMG_StoreRecharge_Label, ItemInfo, ItemTagIndex)
end

function c_UMG_StoreUI_Main:InitItemTagInfo(ItemTagObj, ItemInfo, CurItemTagType)
  local ParamNumStr = ""
  if CurItemTagType == ItemTagType.Discount then
    local ParamNum = 10
    if ItemInfo.GiftParam then
      ParamNum = ItemInfo.GiftParam
    end
    ParamNumStr = tostring(ParamNum / 10)
    ItemTagObj.Text_Gift_Num:SetText(ParamNumStr)
    local DisCountWord = _SP.MultiLanguageManager:GetLanguageTransData(1010700089)
    ItemTagObj.Text_Gift:SetText(DisCountWord)
  elseif CurItemTagType == ItemTagType.GreatValue then
    local ParamNum = 100
    if ItemInfo.GiftParam then
      ParamNum = ItemInfo.GiftParam
    end
    ParamNumStr = tostring(ParamNum / 100)
    ParamNumStr = ParamNumStr .. "%"
    ItemTagObj.Text_Discount_Num:SetText(ParamNumStr)
  elseif CurItemTagType == ItemTagType.IsFirstPresent then
    if ItemInfo.FirstPresentNum then
      ParamNumStr = tostring(ItemInfo.FirstPresentNum)
    end
    ParamNumStr = "+" .. ParamNumStr
    ItemTagObj.Text_Multiple_Num:SetText(ParamNumStr)
    local MultipleWord = _SP.MultiLanguageManager:GetLanguageTransData(1010700109)
    ItemTagObj.Text_Multiple:SetText(MultipleWord)
  elseif CurItemTagType == ItemTagType.IsNormalPresent then
    if ItemInfo.PresentItemNum then
      ParamNumStr = tostring(ItemInfo.PresentItemNum)
    end
    ParamNumStr = "+" .. ParamNumStr
    ItemTagObj.Text_Discount_Num:SetText(ParamNumStr)
    local GiftWord = _SP.MultiLanguageManager:GetLanguageTransData(1010700110)
    ItemTagObj.Text_Discount:SetText(GiftWord)
  end
end

function c_UMG_StoreUI_Main:SetGoodItemUIState(ItemWidget, IsSellOut)
  local bDisAddCartStateVisi = false
  local bDisAddCartStateSwit = false
  if IsSellOut then
    ItemWidget.DisAddCartStateSwit:SetActiveWidgetIndex(1)
    bDisAddCartStateVisi = true
    bDisAddCartStateSwit = true
  end
  if bDisAddCartStateVisi then
    ItemWidget.DisAddCartState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemWidget.DisAddCartState:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if bDisAddCartStateSwit then
    ItemWidget.DisAddCartStateSwit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemWidget.DisAddCartStateSwit:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_StoreUI_Main:RefreshItemListTime(DeltaTime)
  if not self.RefreshItemListTimeCycle then
    return
  end
  if self.RefreshItemListTimeCycle < 5 then
    self.RefreshItemListTimeCycle = self.RefreshItemListTimeCycle + DeltaTime
    return
  end
  self.RefreshItemListTimeCycle = 0
  local ItemsNum = self.StoreItemList:GetListItems()
  ItemsNum = ItemsNum - 1
  for Index = 0, ItemsNum do
    local ItemListChild = self.StoreItemList:GetEntryWidgetFromItem(Index)
    if ItemListChild then
      local ExistTimeLimit = false
      local TextCountdown = ""
      local EntryIndex = self.StoreItemList:GetEntryIndex(Index)
      local ItemListDataSort = self.SysStoreUI:GetCurItemListSort()
      if not ItemListDataSort then
        return
      end
      local CurItemId = ItemListDataSort[EntryIndex + 1]
      if not CurItemId then
        return
      end
      local ItemInfo = self.SysStoreUI:GetCurItemInfoById(CurItemId)
      if not ItemInfo then
        return
      end
      if ItemInfo then
        TextCountdown = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType(ItemInfo.LimitType)
        if not TextCountdown or "" == TextCountdown then
          ExistTimeLimit = false
        else
          ExistTimeLimit = true
        end
        if ExistTimeLimit then
          ItemListChild.BoxCountdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          ItemListChild.TextCountdown:SetText(TextCountdown)
        else
          ItemListChild.BoxCountdown:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
end

function c_UMG_StoreUI_Main:Close_Btn_OnButtonClicked()
  if not self.IsOpenState then
    return
  end
  self.IsOpenState = false
  self:OnClosePlayAnim()
end

function c_UMG_StoreUI_Main:OnClosePlayAnim()
  local AnimEndTime = self.StoreUIName.StoreTap_Out:GetEndTime()
  local AnimEndTime2 = self.WidgetBP.UMG_Common_Top.Out:GetEndTime()
  AnimEndTime = math.max(AnimEndTime, AnimEndTime2)
  if self.SysStoreUI:GetCurSubStoreType() ~= _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard then
    self.StoreUIName:PlayAnimation(self.StoreUIName.Listltem_Out)
    self.StoreUIName:PlayAnimation(self.StoreUIName.Tap_Out)
  end
  self.WidgetBP.UMG_Common_Top:PlayAnimation(self.WidgetBP.UMG_Common_Top.Out)
  self.StoreUIName:PlayAnimation(self.StoreUIName.StoreTap_Out)
  self.AnimOutTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AnimOutTimer:Bind(self, self.EndAnimOutEvent)
  self.AnimOutTimer:Start(false, AnimEndTime)
  local MonthCardModule = self:GetOtherSubModule("MonthCardUI")
  if MonthCardModule then
    MonthCardModule:OnClickCloseMonthCardMainUI()
  else
    _SP.Logger.LogWarn("c_UMG_StoreUI_Main:Close_Btn_OnButtonClicked    MonthCardModule is nil")
  end
end

function c_UMG_StoreUI_Main:EndAnimOutEvent()
  self.SysStoreUI:CloseStore()
  if self.AnimOutTimer then
    self.AnimOutTimer = nil
  end
end

function c_UMG_StoreUI_Main:OnShowCurrencyWidget()
  self.UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  self:InitCoin()
end

function c_UMG_StoreUI_Main:InitCoin()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, self.UMG_Common_CurrencyList.WidgetBP, self.UMG_Common_CurrencyList.ControllerID)
  self.UMG_Common_CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateCoin()
end

function c_UMG_StoreUI_Main:UpdateCoin()
  local CurSubStoreType = self.SysStoreUI:GetCurSubStoreType()
  local IsNoChargeMoneyPage = CurSubStoreType ~= _SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney
  local CurTypeList = self.SysStoreUI:GetCurStoreMoneyType() or {}
  if self.UMG_Common_CurrencyList then
    local AddBtnCurrencyList = {}
    for Index, CurrencyType in pairs(CurTypeList) do
      AddBtnCurrencyList[Index] = {
        currencyType = CurrencyType,
        isShowAdd = IsNoChargeMoneyPage and (CurrencyType == _SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond or CurrencyType == _SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond),
        luaObject = self,
        Callback = self.CoinCallback,
        args = {CoinType = CurrencyType}
      }
    end
    self.UMG_Common_CurrencyList:OnShowListCurrencyWithCallback(AddBtnCurrencyList)
  end
end

function c_UMG_StoreUI_Main:CoinCallback(Params)
  local CoinType = Params.CoinType
  if CoinType == _SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond then
  else
    if CoinType == _SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond then
      local IndexNum = self.SysStoreUI:GetSubStoreIndexByStoreType(_SP.DataManager.DataEnumTypeConfig.StoreType.ChargeMoney)
      if IndexNum then
        self:SwitchTabBtnByIndex(IndexNum)
      end
    else
    end
  end
end

function c_UMG_StoreUI_Main:UnInitCoin()
end

function c_UMG_StoreUI_Main:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_StoreUI_Main:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_StoreUI_Main:OnShowPlatformCallFunc()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_StoreUI_Main:OnOperationLoaded(Controller)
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

function c_UMG_StoreUI_Main:OnHidePlatformCallFunc()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_StoreUI_Main
