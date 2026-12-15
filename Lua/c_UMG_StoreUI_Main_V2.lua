local c_UMG_StoreUI_Main_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_Main_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CustomerService_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CustomerSupport_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CustomerService_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SysStoreUI = self:GetSubModuleSystem("CommonSys")
  self.SysUtilUI = self:GetSubModuleSystem("StoreUI_Util")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.StoreTabList = self.WidgetBP.UniFallView_TabLeft
  self.StoreSubTabList = self.WidgetBP.UniFallView_TabTop
  self.Handle_TabListChild = {}
  self.Handle_SubTabListChild = {}
  self.CurBgBPName = nil
  self.HasInitTab = false
  self.CachedNavigationContextID = nil
  self.CachedNavigationContextForceReplace = nil
end

function c_UMG_StoreUI_Main_V2:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_StoreUI_Main_V2:OnShow()
  _SP.Logger.Log("c_UMG_StoreUI_Main_V2:OnShow")
  self.HasInitTab = false
  self.CachedNavigationContextID = nil
  self.CachedNavigationContextForceReplace = nil
  self.bShowCommunity = false
  self:RegisterHandles()
  local TitleLocID = self.ParentSubModule.SubModuleConfig.TitleLocID
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(TitleLocID))
  self:UpdateSubTabNavigationTipsKey(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", 1010700088)
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1010900187)
  self:UpdateRulesFeatureKey(nil)
  self.SysStoreUI:OpenStore()
  self:RefreshTabListCount()
  self:UpdateShopSystemName()
end

function c_UMG_StoreUI_Main_V2:OnHidden()
  _SP.Logger.Log("c_UMG_StoreUI_Main_V2:OnHidden")
  _SP.UIManager:ClearFullExclusive()
  self:UpdateRulesFeatureKey(nil)
  self:UnRegisterHandles()
  self.SysStoreUI:UnRegisterTabRedDot()
end

function c_UMG_StoreUI_Main_V2:RegisterHandles()
  self.Handle_TabList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreTabList.BP_OnEntryInitialized, self, self.RefreshTabList)
  self.Handle_TabListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreTabList.BP_OnEntryReleased, self, self.ReleasedTabList)
  self.Handle_SubTabList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreSubTabList.BP_OnEntryInitialized, self, self.RefreshSubTabList)
  self.Handle_SubTabListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.StoreSubTabList.BP_OnEntryReleased, self, self.ReleasedSubTabList)
  if self.Handle_InputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.Handle_InputDeviceChanged)
    self.Handle_InputDeviceChanged = nil
  end
  self.Handle_InputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_StoreUI_Main_V2:UnRegisterHandles()
  if self.Handle_TabList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_TabList)
    self.Handle_TabList = nil
  end
  if self.Handle_TabListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_TabListReleased)
    self.Handle_TabListReleased = nil
  end
  for _, v in pairs(self.Handle_TabListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Handle_TabListChild = {}
  if self.Handle_SubTabList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_SubTabList)
    self.Handle_SubTabList = nil
  end
  if self.Handle_SubTabListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_SubTabListReleased)
    self.Handle_SubTabListReleased = nil
  end
  for _, v in pairs(self.Handle_SubTabListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.Handle_SubTabListChild = {}
  if self.Handle_InputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.Handle_InputDeviceChanged)
    self.Handle_InputDeviceChanged = nil
  end
end

function c_UMG_StoreUI_Main_V2:UpdateRulesFeatureKey(FeatureKey)
  if type(FeatureKey) ~= "string" or "" == FeatureKey then
    FeatureKey = nil
  end
  local TopInfoWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Top and self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group
  if not TopInfoWidget then
    _SP.Logger.LogError("c_UMG_StoreUI_Main_V2:UpdateRulesFeatureKey TopInfo_Group \230\142\167\228\187\182\228\184\186 nil (UMG_Common_Top.UMG_Common_TopInfo_Group)")
    return
  end
  local TopInfoController = self.ViewModel and self.ViewModel:GetWidgetLuaObjectByUserWidget(TopInfoWidget)
  if not TopInfoController then
    _SP.Logger.LogError("c_UMG_StoreUI_Main_V2:UpdateRulesFeatureKey \230\142\167\228\187\182\229\173\152\229\156\168\228\189\134\230\151\160\229\138\168\230\128\129\230\142\167\229\136\182\229\153\168(\232\181\132\228\186\167\233\157\158\229\133\172\229\133\177 UMG_Common_TopInfo_Group_C?)")
    return
  end
  TopInfoController:SetFeatureKey(FeatureKey)
end

function c_UMG_StoreUI_Main_V2:NotifyGoodsListMounted(GoodsBoxType)
  if "ChargeMoney" == GoodsBoxType then
    self:SetWidgetLuaBindingValue("CustomerSupport_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_CustomerService_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif "MonthCard" == GoodsBoxType then
    self:SetWidgetLuaBindingValue("CustomerSupport_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_CustomerService_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("CustomerSupport_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_StoreUI_Main_V2:SetEmptyPlaceholderVisible(bShow)
  if bShow then
    self.WidgetBP.EmptyPlaceHolder:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.EmptyPlaceHolder:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_StoreUI_Main_V2:ClearMountedGoodsList()
  self.SysUtilUI:ClearMountedGoodsList(self.WidgetBP.Slot_List)
end

function c_UMG_StoreUI_Main_V2:RefreshTabListCount()
  self.SysStoreUI:UnRegisterTabRedDot()
  local TabCount = self.SysStoreUI:GetStoreTabCount()
  if TabCount > 0 then
    self.HasInitTab = false
    _SP.Logger.Log(string.format("c_UMG_StoreUI_Main_V2:RefreshTabListCount   TabCount:%d,", TabCount))
    self.StoreTabList:BP_SetListItems(TabCount)
  else
    _SP.Logger.Log("c_UMG_StoreUI_Main_V2:RefreshTabListCount   no store tab config")
    self.HasInitTab = false
    self.StoreTabList:BP_SetListItems(0)
    self.HasInitTab = true
  end
end

function c_UMG_StoreUI_Main_V2:RefreshTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  local StoreInfo = self.SysStoreUI:GetStoreInfoByTabIndex(IndexNum)
  if not StoreInfo then
    return
  end
  local TabName = _SP.MultiLanguageManager:GetLanguageTransData(StoreInfo.Name)
  ItemListChild.Text_Tab:SetText(TabName)
  local CurTabIndex = self.SysStoreUI:GetCurTabIndex()
  if self.SysUtilUI ~= nil then
    ItemListChild.Image_TabIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(StoreInfo.TabIcon, self, self.SysUtilUI.OnListLoadIcon, ItemListChild.Image_TabIcon)
  end
  ItemListChild:StopAllAnimations()
  if CurTabIndex == IndexNum then
    ItemListChild:WBPSetSelect(true)
    ItemListChild:PlayAnimation(ItemListChild.Select_Loop, 0, 0, UE.EUMGSequencePlayMode.Forward, 1)
  else
    ItemListChild:WBPSetSelect(false)
  end
  if self.Handle_TabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_TabListChild[IndexNum])
  end
  self.Handle_TabListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, self.OnClicked_TabListChild, IndexNum)
  self.SysStoreUI:RegisterTabRedDot(StoreInfo.ChargeType, ItemListChild.UMG_Common_RedDot)
end

function c_UMG_StoreUI_Main_V2:ReleasedTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  if self.Handle_TabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_TabListChild[IndexNum])
    self.Handle_TabListChild[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Main_V2:OnClicked_TabListChild(ObjectID, IndexNum, ServerName)
  if not self.HasInitTab then
    return
  end
  self:SwitchTabByIndex(IndexNum)
end

function c_UMG_StoreUI_Main_V2:SwitchTabByIndex(IndexNum, SubStoreID)
  local CurTabIndex = self.SysStoreUI:GetCurTabIndex()
  _SP.Logger.Log(string.format("c_UMG_StoreUI_Main_V2:SwitchTabByIndex(IndexNum:%d), CurTabIndex:%d", IndexNum, CurTabIndex))
  if CurTabIndex == IndexNum or IndexNum < 0 or not self.StoreTabList then
    return
  end
  local StoreID = self.SysStoreUI:GetStoreIdByTabIndex(IndexNum)
  if nil == StoreID then
    return
  end
  self.SysStoreUI:OpenStore(StoreID, SubStoreID)
  self:UpdateShopSystemName()
  if not self.HasInitTab then
    return
  end
  local PreChildWidget = self.StoreTabList:GetEntryWidgetFromItem(CurTabIndex)
  if PreChildWidget then
    PreChildWidget:StopAllAnimations()
    PreChildWidget:WBPSetSelect(false)
  end
  local NextChildWidget = self.StoreTabList:GetEntryWidgetFromItem(IndexNum)
  if NextChildWidget then
    NextChildWidget:StopAllAnimations()
    NextChildWidget:WBPSetSelect(true)
    NextChildWidget:PlayAnimation(NextChildWidget.Select_Loop, 0, 0, UE.EUMGSequencePlayMode.Forward, 1)
  end
  self.WidgetBP.UniFallView_TabLeft:BP_SetSelectedItem(IndexNum)
end

function c_UMG_StoreUI_Main_V2:BindEvent_UniFallView_TabLeft_BP_OnListInitFinished()
  self.HasInitTab = false
  local CurTabIndex = self.SysStoreUI:GetCurTabIndex()
  if not self.SysStoreUI:GetStoreInfoByTabIndex(CurTabIndex) then
    self.HasInitTab = true
    return
  end
  self.StoreTabList:BP_SetSelectedItem(CurTabIndex)
  self.StoreTabList:BP_ScrollItemIntoView(CurTabIndex)
  for IndexNum = 0, self.SysStoreUI:GetStoreTabCount() - 1 do
    local ChildWidget = self.StoreTabList:GetEntryWidgetFromItem(IndexNum)
    if ChildWidget then
      ChildWidget:StopAllAnimations()
      ChildWidget:WBPSetSelect(IndexNum == CurTabIndex)
      if IndexNum == CurTabIndex then
        ChildWidget:PlayAnimation(ChildWidget.Select_Loop, 0, 0, UE.EUMGSequencePlayMode.Forward, 1)
      end
    end
  end
  if self.CachedNavigationContextID ~= nil then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.CachedNavigationContextID, self.CachedNavigationContextForceReplace)
  end
  self.HasInitTab = true
end

function c_UMG_StoreUI_Main_V2:RefreshSubTabListCount()
  _SP.Logger.Log("c_UMG_StoreUI_Main_V2:RefreshSubTabListCount")
  local TabSystem = self.SysStoreUI:GetActiveTabSystem()
  if not TabSystem then
    return
  end
  local SubTabCount = TabSystem:GetSubTabCount() or 0
  if SubTabCount >= 2 then
    self.WidgetBP.HorizontalBox_Tab_Top:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.StoreSubTabList:BP_ResetItems(SubTabCount)
  else
    self.WidgetBP.HorizontalBox_Tab_Top:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_StoreUI_Main_V2:RefreshSubTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  local TabSystem = self.SysStoreUI:GetActiveTabSystem()
  if not TabSystem then
    return
  end
  local SubTabData = TabSystem:GetSingleSubStoreInfoBySubTabIndex(IndexNum)
  if not SubTabData then
    return
  end
  if SubTabData.Name then
    local NameStr = _SP.MultiLanguageManager:GetLanguageTransData(SubTabData.Name)
    ItemListChild.Text_Tab:SetText(NameStr)
  end
  local CurSubTabIndex = TabSystem:GetCurSubTabIndex()
  if CurSubTabIndex == IndexNum then
    ItemListChild:NativeSetSelect(true)
  else
    ItemListChild:NativeSetSelect(false)
  end
  if self.Handle_SubTabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_SubTabListChild[IndexNum])
  end
  self.Handle_SubTabListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, self.OnClicked_SubTabListChild, IndexNum)
  local SubStoreID = TabSystem:GetSubStoreIdByTabIndex(IndexNum)
  if SubStoreID and TabSystem.RegisterSubTabRedDot ~= nil then
    TabSystem:RegisterSubTabRedDot(SubStoreID, ItemListChild.UMG_Common_RedDot)
  end
end

function c_UMG_StoreUI_Main_V2:ReleasedSubTabList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex
  if self.Handle_SubTabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_SubTabListChild[IndexNum])
    self.Handle_SubTabListChild[IndexNum] = nil
  end
end

function c_UMG_StoreUI_Main_V2:OnClicked_SubTabListChild(ObjectID, IndexNum)
  self:SwitchSubTabBtnByIndex(IndexNum)
  local TabSystem = self.SysStoreUI:GetActiveTabSystem()
  if TabSystem and TabSystem.OnSubTabClicked ~= nil then
    TabSystem:OnSubTabClicked(IndexNum)
  end
end

function c_UMG_StoreUI_Main_V2:SwitchSubTabBtnByIndex(IndexNum)
  local TabSystem = self.SysStoreUI:GetActiveTabSystem()
  if not TabSystem then
    return
  end
  local CurSubTabIndex = TabSystem:GetCurSubTabIndex()
  if CurSubTabIndex == IndexNum or IndexNum < 0 or not self.StoreSubTabList then
    return
  end
  local TrackBeforeSubStoreId = TabSystem:GetSubStoreIdByTabIndex(CurSubTabIndex)
  if TabSystem.OnActivateBySubPage then
    TabSystem:OnDeActivateBySubPage()
    TabSystem:OnActivateBySubPage(IndexNum)
  else
    TabSystem:SwitchSubTab(IndexNum)
  end
  self.SysStoreUI:TrackDataReport_Store_StoreChange({
    before_shop_tab_id = TrackBeforeSubStoreId,
    shop_tab_id = TabSystem:GetSubStoreIdByTabIndex(IndexNum)
  })
  local PreChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(CurSubTabIndex)
  if PreChildWidget then
    PreChildWidget:NativeSetSelect(false)
  end
  local NextChildWidget = self.StoreSubTabList:GetEntryWidgetFromItem(IndexNum)
  if NextChildWidget then
    NextChildWidget:NativeSetSelect(true)
  end
end

function c_UMG_StoreUI_Main_V2:UpdateShopSystemName()
  local StoreInfo = self.SysStoreUI:GetStoreInfoByCurTab()
  if not StoreInfo then
    return
  end
  local SystemName = _SP.MultiLanguageManager:GetLanguageTransData(StoreInfo.Name)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(SystemName)
  local TitleWidget = self.WidgetBP.UMG_Common_Top and self.WidgetBP.UMG_Common_Top.WBP_Common_Title
  if TitleWidget and TitleWidget.Img_Icon and StoreInfo.Icon and self.SysUtilUI then
    self.IconLoader:LoadIcon(StoreInfo.Icon, self, self.OnLoadTopTitleIcon)
  end
end

function c_UMG_StoreUI_Main_V2:OnLoadTopTitleIcon(Image)
  if Image then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Image)
  end
end

function c_UMG_StoreUI_Main_V2:UpdateNavigationState(ContextId, ForceReplace)
  self.CachedNavigationContextID = ContextId
  self.CachedNavigationContextForceReplace = ForceReplace
  if self.HasInitTab then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, ContextId, ForceReplace)
  end
end

function c_UMG_StoreUI_Main_V2:UpdateSubTabNavigationTipsKey(DeviceType)
  local INPUT_PROMPT_KEY_LEFT = 1000001005
  local INPUT_PROMPT_KEY_RIGHT = 1000001006
  local INPUT_PROMPT_KEY_SERVICE = 1000001010
  if 1 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Left_Txt_Key_Text", INPUT_PROMPT_KEY_LEFT)
    self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Right_Txt_Key_Text", INPUT_PROMPT_KEY_RIGHT)
    self:SetWidgetLuaBindingLocalizedText("Btn_CustomerService_UMG_InputPrompt_Txt_Key_Text", INPUT_PROMPT_KEY_SERVICE)
  elseif 2 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Left_Txt_Key_Text", INPUT_PROMPT_KEY_LEFT)
    self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Right_Txt_Key_Text", INPUT_PROMPT_KEY_RIGHT)
    self:SetWidgetLuaBindingLocalizedText("Btn_CustomerService_UMG_InputPrompt_Txt_Key_Text", INPUT_PROMPT_KEY_SERVICE)
  end
end

function c_UMG_StoreUI_Main_V2:UpdateShopBg(BgBPName)
  if not BgBPName or "" == BgBPName then
    BgBPName = self.ParentSubModule.SubModuleConfig.DefaultBgWBPName
  end
  self.WidgetBP.SPSlot_Bg:SetActiveByTag(BgBPName)
  if BgBPName ~= self.CurBgBPName then
    self.CurBgBPName = BgBPName
    local BgWidget = self.WidgetBP.SPSlot_Bg:GetActiveChildWidget()
    if BgWidget and BgWidget.Common_In then
      BgWidget:PlayAnimation(BgWidget.Common_In)
    end
  end
  _SP.Logger.Log(string.format("c_UMG_StoreUI_Main_V2:UpdateShopBg BgBPName:%s", tostring(BgBPName)))
end

function c_UMG_StoreUI_Main_V2:UpdateCurrency(CurrencyList)
  CurrencyList = CurrencyList or {}
  local TopInfoWidget = self.WidgetBP.UMG_Common_Top and self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group
  if not TopInfoWidget then
    _SP.Logger.LogError("c_UMG_StoreUI_Main_V2:UpdateCurrency TopInfo_Group \230\142\167\228\187\182\228\184\186 nil (UMG_Common_Top.UMG_Common_TopInfo_Group)")
    return
  end
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(TopInfoWidget)
  if nil == CurrencyController then
    _SP.Logger.LogError("c_UMG_StoreUI_Main_V2:UpdateCurrency \230\142\167\228\187\182\229\173\152\229\156\168\228\189\134\230\151\160\229\138\168\230\128\129\230\142\167\229\136\182\229\153\168(\232\181\132\228\186\167\233\157\158\229\133\172\229\133\177 UMG_Common_TopInfo_Group_C?)")
    return
  end
  local CurrencyType = _SP.DataManager.DataEnumTypeConfig.CurrencyType
  local RMBItemID = CurrencyType.RMBDiamond
  local ActiveSys = self.SysStoreUI:GetActiveTabSystem()
  local IsChargeMoneyPage = nil ~= ActiveSys and ActiveSys.GoodsBoxType == "ChargeMoney"
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  local CurrencyInfoList = {}
  for i, CurrencyItemID in ipairs(CurrencyList) do
    local bPremium = ItemTableReader and ItemTableReader.IsPremiumCurrency and ItemTableReader:IsPremiumCurrency(CurrencyItemID)
    local bIsStamina = StaminaExchange and StaminaExchange.GetStaminaTypeByItemID and nil ~= StaminaExchange:GetStaminaTypeByItemID(CurrencyItemID, true)
    local bShowAddButton = false
    if bPremium then
      bShowAddButton = not IsChargeMoneyPage or CurrencyItemID ~= RMBItemID
    elseif bIsStamina then
      bShowAddButton = true
    else
      bShowAddButton = self.SysStoreUI:CanExchange(CurrencyItemID)
    end
    local CurrencyInfo = {ItemID = CurrencyItemID, bShowAddButton = bShowAddButton}
    if not IsChargeMoneyPage and bShowAddButton then
      CurrencyInfo.LuaObject = self
      CurrencyInfo.ButtonCallback = self.AddCoinCallback
      CurrencyInfo.ButtonCallbackParam = {
        {CoinType = CurrencyItemID, Index = i}
      }
    end
    CurrencyInfoList[i] = CurrencyInfo
  end
  _SP.Logger.Log(string.format("c_UMG_StoreUI_Main_V2:UpdateCurrency \229\135\134\229\164\135\228\184\139\229\143\145 list=%d IsChargeMoneyPage=%s", _SP.SPUtil.CountTableNum(CurrencyInfoList), tostring(IsChargeMoneyPage)))
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_StoreUI_Main_V2:AddCoinCallback(Params)
  local CoinType = Params and Params.CoinType
  if CoinType then
    self.SysStoreUI:RouteCurrencyReplenish(CoinType)
  end
end

function c_UMG_StoreUI_Main_V2:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.SysStoreUI:CloseStore()
end

function c_UMG_StoreUI_Main_V2:BindEvent_Btn_CustomerService_Btn_Click_OnClicked()
  if _SP.HESDKExt == nil then
    _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2:BindEvent_Btn_CustomerService_Btn_Click_OnClicked HESDKExt is nil")
    return
  end
  if self.bShowCommunity then
    return
  end
  local PoorNetworkTips = _SP.MultiLanguageManager:GetLanguageTransData(1010300320) or ""
  local SureTips = _SP.MultiLanguageManager:GetLanguageTransData(1010300321) or ""
  local LoadFailedTips = _SP.MultiLanguageManager:GetLanguageTransData(1010300322) or ""
  _SP.HESDKExt:ShowCommunity(PoorNetworkTips, SureTips, LoadFailedTips, function()
    self:OnCommunityClosed()
  end)
  self.bShowCommunity = true
  _SP.UIManager:SetFullExclusive(self.ControllerID, 1)
  _SP.Logger.Log("c_UMG_StoreUI_Main_V2:BindEvent_Btn_CustomerService_Btn_Click_OnClicked ShowCommunity !")
end

function c_UMG_StoreUI_Main_V2:OnCommunityClosed()
  _SP.Logger.Log("c_UMG_StoreUI_Main_V2:OnCommunityClosed")
  self.bShowCommunity = false
  _SP.UIManager:ClearFullExclusive()
end

function c_UMG_StoreUI_Main_V2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self.bShowCommunity then
    if not bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B and _SP.HESDKExt ~= nil then
      _SP.UIManager:ForwardUIInputEventToSDK(UIInputEvent)
      return true
    end
    return false
  end
  if not bIsTrigger then
    return false
  end
  return false
end

function c_UMG_StoreUI_Main_V2:OnInputDeviceChanged(DeviceType)
  self:UpdateSubTabNavigationTipsKey(DeviceType)
end

return c_UMG_StoreUI_Main_V2
