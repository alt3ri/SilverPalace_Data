local c_UMG_Intelligence_Center_Architecture_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Architecture_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Revenue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Output_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Output_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Output_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Output_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Go_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Collect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.HouseList = self.WidgetBP.List_Task
  self.HouseListEvents = {}
  self.DispatchHeadIconListHandles = {}
  self.HouseListDispatchCache = {}
  self.HouseListNavContextCache = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ArchitectureUISystem = self:GetSubModuleSystem("ArchitectureUISystem")
  self.HouseModule = self:GetOtherSubModule("House")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.HourRefreshTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.HourRefreshTimer:Bind(self, self.OnHourRefreshTick)
  self:InitListHandle()
  self:RegisterDelegateEvents()
end

function c_UMG_Intelligence_Center_Architecture_List:OnUnInitialize()
  self:UnBindHouseListEvents()
  self:UnInitListHandle()
  self:UnRegisterDelegateEvents()
  self:UnBindTimeEvent()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.HouseListDispatchCache = nil
  self.HouseListNavContextCache = nil
end

function c_UMG_Intelligence_Center_Architecture_List:OnShow()
  self:RefreshBaseInfo()
  self:RefreshIncomeAndHouseList(true)
  if self.IntelCenterModule then
    self.IntelCenterModule:Req_IntelCenterInfo()
  end
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:StartMinuteRefreshTimer()
end

function c_UMG_Intelligence_Center_Architecture_List:OnHidden()
  if self.HourRefreshTimer then
    self.HourRefreshTimer:Pause()
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnCoreTick(DeltaTime)
  if self.HourRefreshTimer then
    self.HourRefreshTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:StartMinuteRefreshTimer()
  local SecondsToNextMinute = self:_GetTimerCountdown()
  if not SecondsToNextMinute then
    return
  end
  if self.HourRefreshTimer then
    self.HourRefreshTimer:Reset()
    self.HourRefreshTimer:Start(true, SecondsToNextMinute)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnHourRefreshTick()
  if self.IntelCenterModule then
    self.IntelCenterModule:Req_IntelCenterInfo()
  end
  self:RefreshIncome()
  local SecondsToNextMinute = self:_GetTimerCountdown()
  if not SecondsToNextMinute then
    if self.HourRefreshTimer then
      self.HourRefreshTimer:Pause()
      self.HourRefreshTimer:Reset()
    end
    return
  end
  if self.HourRefreshTimer then
    self.HourRefreshTimer.Timer = SecondsToNextMinute
    self.HourRefreshTimer.Time = SecondsToNextMinute
  end
  _SP.Logger.LogFormat("c_UMG_Intelligence_Center_Architecture_List OnHourRefreshTick SecondsToNextMinute:%s", SecondsToNextMinute)
end

function c_UMG_Intelligence_Center_Architecture_List:_GetTimerCountdown()
  if not _SP.GameTimeClockSystem then
    return
  end
  local CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  local TimeData = _SP.GameTimeClockSystem:GetNewTimeData(CurrentTime)
  local SecondsToNextMinute = 60 - TimeData.sec
  if SecondsToNextMinute <= 0 then
    SecondsToNextMinute = 60
  end
  return SecondsToNextMinute
end

function c_UMG_Intelligence_Center_Architecture_List:RegisterDelegateEvents()
  if self.IntelCenterModule then
    self.OnIntelCenterInfoDelegateID = self.IntelCenterModule:RegisterIntelCenterInfoDelegate(self, self.OnIntelCenterInfoHandle)
    self.OnClaimIntelIncomeDelegateID = self.IntelCenterModule:RegisterClaimIntelIncomeDelegate(self, self.OnClaimIntelIncome)
    self.OnIntelTimedItemOutputDelegateID = self.IntelCenterModule:RegisterIntelTimedItemOutputDelegate(self, self._OnIntelTimedItemOutput)
  end
  if self.HouseModule then
    self.OnDispatchChangeDelegateID = self.HouseModule:RegisterOnDispatchChanged(self, self.OnDispatchChanged)
    self.OnHouseV2ClaimIncomeDelegateID = self.HouseModule:RegisterHouseV2ClaimIncomeDelegate(self, self.OnHouseV2ClaimIncome)
  end
  if self.ArchitectureUISystem then
    self.OnReturnBtnClickedDelegateID = self.ArchitectureUISystem:RegisterOnReturnBtnClicked(self, self.OnReturnBtnClicked)
  end
  if self.PlayerDetailDataModule then
    self.OnCharacterLevelUpDelegateID = self.PlayerDetailDataModule:RegisterOnCharacterLevelUp(self, self.OnCharacterLevelUp)
  end
  if _SP.UIManager then
    self.OnWidgetOpenedDelegateID = _SP.UIManager:RegisterListenOnWidgetOpened(self, self.OnWidgetOpened)
    self.OnWidgetClosedDelegateID = _SP.UIManager:RegisterListenOnWidgetClosed(self, self.OnWidgetClosed)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:UnRegisterDelegateEvents()
  if self.OnIntelCenterInfoDelegateID then
    self.IntelCenterModule:UnRegisterIntelCenterInfoDelegate(self.OnIntelCenterInfoDelegateID)
    self.OnIntelCenterInfoDelegateID = nil
  end
  if self.OnDispatchChangeDelegateID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.OnDispatchChangeDelegateID)
    self.OnDispatchChangeDelegateID = nil
  end
  if self.OnHouseV2ClaimIncomeDelegateID then
    self.HouseModule:UnRegisterHouseV2ClaimIncomeDelegate(self.OnHouseV2ClaimIncomeDelegateID)
    self.OnHouseV2ClaimIncomeDelegateID = nil
  end
  if self.OnClaimIntelIncomeDelegateID then
    self.IntelCenterModule:UnRegisterClaimIntelIncomeDelegate(self.OnClaimIntelIncomeDelegateID)
    self.OnClaimIntelIncomeDelegateID = nil
  end
  if self.OnIntelTimedItemOutputDelegateID then
    self.IntelCenterModule:UnRegisterIntelTimedItemOutputDelegate(self.OnIntelTimedItemOutputDelegateID)
    self.OnIntelTimedItemOutputDelegateID = nil
  end
  if self.OnReturnBtnClickedDelegateID then
    self.ArchitectureUISystem:UnRegisterOnReturnBtnClicked(self.OnReturnBtnClickedDelegateID)
    self.OnReturnBtnClickedDelegateID = nil
  end
  if self.OnCharacterLevelUpDelegateID then
    self.PlayerDetailDataModule:UnRegisterOnCharacterLevelUp(self.OnCharacterLevelUpDelegateID)
    self.OnCharacterLevelUpDelegateID = nil
  end
  if _SP.UIManager then
    if self.OnWidgetOpenedDelegateID then
      _SP.UIManager:UnRegisterListenOnWidgetOpened(self.OnWidgetOpenedDelegateID)
      self.OnWidgetOpenedDelegateID = nil
    end
    if self.OnWidgetClosedDelegateID then
      _SP.UIManager:UnRegisterListenOnWidgetClosed(self.OnWidgetClosedDelegateID)
      self.OnWidgetClosedDelegateID = nil
    end
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnCharacterLevelUp(InstID, LevelBefore, LevelAfter, RecycleItems)
  self:RefreshHouseList()
end

function c_UMG_Intelligence_Center_Architecture_List:_OnIntelTimedItemOutput()
  self:RefreshIncomeAndHouseList(false, true)
end

function c_UMG_Intelligence_Center_Architecture_List:UnBindTimeEvent()
  if self.HourRefreshTimer then
    self.HourRefreshTimer:UnBind()
    self.HourRefreshTimer = nil
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnIntelCenterInfoHandle()
  self:RefreshIncomeAndHouseList(false, true)
end

function c_UMG_Intelligence_Center_Architecture_List:OnDispatchChanged(...)
  if self.ArchitectureUISystem then
    self.ArchitectureUISystem:BuildIntelHouseList()
  end
  self:RefreshIncomeAndHouseList()
  if self.IntelCenterModule then
    self.IntelCenterModule:Req_IntelCenterInfo()
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnHouseV2ClaimIncome(...)
  self:RefreshIncomeAndHouseList()
end

function c_UMG_Intelligence_Center_Architecture_List:OnClaimIntelIncome()
  self:RefreshIncome()
end

function c_UMG_Intelligence_Center_Architecture_List:OnReturnBtnClicked()
  self:UpdateHouseList(true)
end

function c_UMG_Intelligence_Center_Architecture_List:OnWidgetOpened(ControllerID, WidgetPath)
  local OpenedWidget = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if OpenedWidget and OpenedWidget.WidgetName == "UMG_Intelligence_Center_Change_Dispatch_Panel" then
    self:UpdateHouseItemNavigationType(true)
    self:SetWidgetLuaBindingValue("SizeBox_Collect_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnWidgetClosed(ControllerID)
  local OpenedWidget = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if OpenedWidget and OpenedWidget.WidgetName == "UMG_Intelligence_Center_Change_Dispatch_Panel" then
    self:UpdateHouseItemNavigationType(false)
    self:SetWidgetLuaBindingValue("SizeBox_Collect_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:RefreshBaseInfo()
  local SMC = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("Txt_Output_Text", SMC.TextID_OutputLabel)
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Text_Info_Text", SMC.TextID_Collect)
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Key_Console_Txt_Key_Text", 1000001004)
end

function c_UMG_Intelligence_Center_Architecture_List:RefreshIncome()
  local TotalPerTimeUnitIntelOutput = self.ArchitectureUISystem:GetCurrTotalPerTimeUnitIntelOutput()
  local IntelCoin = _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin
  local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
  if intervalMin <= 0 then
    intervalMin = 1
  end
  self:SetWidgetLuaBindingValue("Txt_Output_Num_Text", self.IntelCenterModule:FormatMoneyPerInterval(math.floor(TotalPerTimeUnitIntelOutput), IntelCoin, intervalMin))
  local TotalIncome = self.IntelCenterModule:GetTotalPendingIncome() or 0
  local SMC = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingValue("Txt_Revenue_Text", self.IntelCenterModule:FormatMoneyLabelValue(_SP.MultiLanguageManager:GetLanguageTransData(SMC.TextID_TotalRevenue), TotalIncome, IntelCoin))
end

function c_UMG_Intelligence_Center_Architecture_List:RefreshIncomeAndHouseList(bForce, bSkipRefreshDispatchCharacterList)
  self:RefreshIncome()
  self:RefreshHouseList(bForce, bSkipRefreshDispatchCharacterList)
end

function c_UMG_Intelligence_Center_Architecture_List:RefreshHouseList(bForce, bSkipRefreshDispatchCharacterList)
  local EntryList, bIsSame = self.ArchitectureUISystem:GetEntryList()
  if not bIsSame or bForce then
    self.HouseList:SetEntryList(EntryList)
  else
    self:UpdateHouseList(bSkipRefreshDispatchCharacterList)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:UpdateHouseList(bSkipRefreshDispatchCharacterList)
  local EntryListNum = self.HouseList:GetEntryListNum() or 0
  for i = 1, EntryListNum do
    local Index, Widget = i - 1, self.HouseList:GetEntryWidgetFromItem(i - 1)
    if Index and Widget then
      self:OnHouseListInitialized(_, Index, Widget, bSkipRefreshDispatchCharacterList)
    end
  end
end

function c_UMG_Intelligence_Center_Architecture_List:UpdateHouseItemNavigationType(bIsDispatchPanelVisible)
  local EntryListNum = self.HouseList:GetEntryListNum() or 0
  for i = 1, EntryListNum do
    local ItemIndex, Widget = i - 1, self.HouseList:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local IntelHouseList = self.ArchitectureUISystem:GetIntelHouseInfoList()
      local HouseInfo = IntelHouseList[i]
      if not HouseInfo then
        _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_List UpdateHouseItemNavigationType \230\137\190\228\184\141\229\136\176\230\173\164\230\131\133\230\138\165\229\187\186\231\173\145\239\188\140\229\136\151\232\161\168\233\161\185\231\180\162\229\188\149\228\184\186\239\188\154%s", ItemIndex)
        break
      end
      local TabType = HouseInfo.TabType
      if TabType == self.ParentSubModule.SubModuleConfig.ETabType.Item then
        local NavContextId = bIsDispatchPanelVisible and 1 or 0
        if self.HouseListNavContextCache[ItemIndex] ~= NavContextId then
          self.HouseListNavContextCache[ItemIndex] = NavContextId
          _SP.UIManager:SetNavigationContextId(Widget, NavContextId)
        end
      end
    end
  end
end

function c_UMG_Intelligence_Center_Architecture_List:InitListHandle()
  self.HouseListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HouseList.BP_OnEntryInitialized, self, self.OnHouseListInitialized)
  self.HouseListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HouseList.BP_OnEntryReleased, self, self.OnHouseListReleased)
  self.HouseListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.HouseList.BP_OnListInitFinished, self, self.OnHouseListInitFinished)
end

function c_UMG_Intelligence_Center_Architecture_List:UnInitListHandle()
  if self.HouseListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HouseListInitHandle)
    self.HouseListInitHandle = nil
  end
  if nil ~= self.HouseListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HouseListReleaseHandle)
    self.HouseListReleaseHandle = nil
  end
  if nil ~= self.HouseListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HouseListInitFinishedHandle)
    self.HouseListInitFinishedHandle = nil
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnHouseListInitialized(DelegateID, Index, Widget, bSkipRefreshDispatchCharacterList)
  local ItemIndex = Index + 1
  local _, CurrItemIndex = self.ArchitectureUISystem:GetCurrHouseItemIndex()
  local IntelHouseList = self.ArchitectureUISystem:GetIntelHouseInfoList()
  local HouseInfo = IntelHouseList[ItemIndex]
  if not HouseInfo then
    _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_List OnHouseListInitialized \230\137\190\228\184\141\229\136\176\230\173\164\230\131\133\230\138\165\229\187\186\231\173\145\239\188\140\229\136\151\232\161\168\233\161\185\231\180\162\229\188\149\228\184\186\239\188\154%s", ItemIndex)
    return
  end
  local TabType = HouseInfo.TabType
  if TabType == self.ParentSubModule.SubModuleConfig.ETabType.Title then
    local TitleText = string.format("%s   %s", _SP.MultiLanguageManager:GetLanguageTransData(HouseInfo.TabNameID), HouseInfo.GroupListCount or 0)
    Widget.Txt_Obtained_1:SetText(TitleText)
  elseif TabType == self.ParentSubModule.SubModuleConfig.ETabType.Item then
    local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseInfo.HouseID)
    local PosText = HouseInfo.BusinessName ~= "" and HouseInfo.BusinessName or HouseInfo.FullShopAddressSub
    Widget.Txt_Position:SetText(PosText)
    self:BindHouseListEvent(ItemIndex, Widget)
    local bIsObtained = HouseInfo.HouseGroup == self.ParentSubModule.SubModuleConfig.EIntelHouseState.Obtained
    local DispatchCharacterInfos = bIsObtained and self.ArchitectureUISystem:GetSpecifiedDispatchedCharacterInfos(ItemIndex) or {}
    local DispatchCharacterCount = _SP.SPUtil.CountTableNum(DispatchCharacterInfos)
    local bValidObtained = bIsObtained and DispatchCharacterCount > 0
    local bInvalidObtained = bIsObtained and DispatchCharacterCount <= 0
    Widget.Switcher_Obtained:SetActiveWidgetIndex(bValidObtained and 0 or 1)
    if bIsObtained and not bSkipRefreshDispatchCharacterList then
      local DispatchSignature = self:_BuildDispatchCharacterSignature(DispatchCharacterInfos)
      local CacheInfo = self.HouseListDispatchCache[ItemIndex]
      if not CacheInfo or CacheInfo.Count ~= DispatchCharacterCount or CacheInfo.Signature ~= DispatchSignature then
        Widget.List_Character:BP_SetListItems(DispatchCharacterCount)
        self.HouseListDispatchCache[ItemIndex] = {Count = DispatchCharacterCount, Signature = DispatchSignature}
      end
    end
    Widget:WBP_SetOwnedState(bIsObtained)
    if HouseV2Data then
      local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
      if intervalMin <= 0 then
        intervalMin = 1
      end
      local IntelBasicOutput = HouseV2Data.IntelBasicOutput or 0
      local EffectiveBase = bIsObtained and self.HouseModule:GetEffectiveIntelIncomePerMinute(HouseInfo.HouseID) or 0
      local EffectExtra = bIsObtained and self.IntelCenterModule and self.IntelCenterModule:GetIntelEffectRatePerHourForHouse(HouseInfo.HouseID) or 0
      local IntelIncome = bIsObtained and EffectiveBase * intervalMin + EffectExtra * intervalMin / 60 or IntelBasicOutput
      Widget.Txt_Price:SetText(self.IntelCenterModule:FormatMoneyPerInterval(math.floor(IntelIncome), _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, intervalMin))
    end
    local SMC = self.ParentSubModule.SubModuleConfig
    local ObtainedTxtID = bInvalidObtained and SMC.TextID_NoAssistant or SMC.TextID_NotPurchased
    Widget.Txt_Obtained:SetText("")
    Widget.Img_Select:SetVisibility(CurrItemIndex == ItemIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Txt_Position:SetShrinkWrapWidth(bValidObtained and 180 or 520)
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnHouseListReleased(DelegateID, Index, Widget)
  self:UnBindHouseListEvent(Index + 1)
end

function c_UMG_Intelligence_Center_Architecture_List:OnHouseListInitFinished()
  local SwitcherParams = self.ArchitectureUISystem:GetSwitcherParams()
  local SelectedHouseID = SwitcherParams.SelectedHouseID or 0
  local SelectedHouseItemIndex = self.ArchitectureUISystem:GetHouseItemIndexByHouseID(SelectedHouseID)
  local _, CurrHouseItemIndex = self.ArchitectureUISystem:GetCurrHouseItemIndex()
  local TargetHouseItemIndex = SelectedHouseItemIndex and SelectedHouseItemIndex or CurrHouseItemIndex
  if TargetHouseItemIndex > 0 then
    self:OnHouseItemClicked(_, TargetHouseItemIndex, true)
  else
    self.ArchitectureUISystem:SetCurrHouseItemIndex(-1)
  end
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad then
    local DefaultFocusIndex = 2
    if TargetHouseItemIndex <= 0 then
      local EntryList, _ = self.ArchitectureUISystem:GetEntryList()
      for Index, EntryNo in ipairs(EntryList) do
        if 1 == EntryNo then
          DefaultFocusIndex = Index
          break
        end
      end
    else
      DefaultFocusIndex = TargetHouseItemIndex
    end
    local DefaultFocusWidget = self.HouseList:GetEntryWidgetFromItem(DefaultFocusIndex - 1)
    if DefaultFocusWidget then
      _SP.UIManager:SwitchFocus(DefaultFocusWidget)
    else
      _SP.Logger.LogFormat("c_UMG_Intelligence_Center_Architecture_List \230\137\139\230\159\132\229\175\188\232\136\170\228\184\139\230\137\190\228\184\141\229\136\176\233\187\152\232\174\164\229\175\188\232\136\170\230\142\167\228\187\182\239\188\140\233\187\152\232\174\164\232\129\154\231\132\166\231\180\162\229\188\149\228\184\186\239\188\154%s", DefaultFocusIndex)
    end
  end
  SwitcherParams.SelectedHouseItemIndex = nil
end

function c_UMG_Intelligence_Center_Architecture_List:BindHouseListEvent(ItemIndex, Widget)
  self:UnBindHouseListEvent(ItemIndex)
  self.HouseListEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Architecture.OnClicked, self, self.OnHouseItemClicked, ItemIndex),
    DispatchCharListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Character.BP_OnEntryInitialized, self, self.OnDispatchCharListInitialized, ItemIndex),
    DispatchCharListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Character.BP_OnEntryReleased, self, self.OnDispatchCharListReleased)
  }
end

function c_UMG_Intelligence_Center_Architecture_List:UnBindHouseListEvent(ItemIndex)
  local HouseListEvent = self.HouseListEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(HouseListEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseListEvent.OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseListEvent.DispatchCharListInitHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseListEvent.DispatchCharListReleaseHandle)
  end
  self.HouseListEvents[ItemIndex] = nil
  self.HouseListDispatchCache[ItemIndex] = nil
end

function c_UMG_Intelligence_Center_Architecture_List:UnBindHouseListEvents()
  for Index, _ in pairs(self.HouseListEvents) do
    self:UnBindHouseListEvent(Index)
  end
  self.HouseListEvents = {}
end

function c_UMG_Intelligence_Center_Architecture_List:OnHouseItemClicked(DelegateID, ItemIndex, bForce)
  local _, CurrItemIndex = self.ArchitectureUISystem:GetCurrHouseItemIndex()
  _SP.Logger.LogFormat("c_UMG_Intelligence_Center_Architecture_List OnHouseItemClicked \229\189\147\229\137\141\231\180\162\229\188\149:%s, \231\130\185\229\135\187\233\161\185\231\180\162\229\188\149:%s, \230\152\175\229\144\166\229\188\186\229\136\182\229\136\183\230\150\176:%s", CurrItemIndex, ItemIndex, bForce)
  if CurrItemIndex == ItemIndex and not bForce then
    return
  end
  local PrevItem = self.HouseList:GetEntryWidgetFromItem(CurrItemIndex - 1)
  if PrevItem and PrevItem.Img_Select and ItemIndex ~= CurrItemIndex then
    PrevItem.Img_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local CurrItem = self.HouseList:GetEntryWidgetFromItem(ItemIndex - 1)
  if CurrItem and CurrItem.Img_Select then
    CurrItem.Img_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.ArchitectureUISystem:SetCurrHouseItemIndex(ItemIndex)
  local HouseItemInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo()
  if not bForce then
    self.ArchitectureUISystem:TrackDataReport_IntelCenter_BuildingDetailEnter({
      HouseID = HouseItemInfo and HouseItemInfo.HouseID
    })
  end
  self.ArchitectureUISystem.OnHouseListClicked:Broadcast()
end

function c_UMG_Intelligence_Center_Architecture_List:OnDispatchCharListInitialized(DelegateID, Index, Widget, ParentItemIndex)
  local ItemIndex = Index + 1
  local HouseInfo = self.ArchitectureUISystem:GetSpecifiedHouseItemInfo(ParentItemIndex) or {}
  local HouseID = HouseInfo.HouseID
  if HouseID then
    local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID)
    local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList or {}
    local CharacterInstID = DispatchedCharacterList[ItemIndex]
    local CharacterBaseInfo = self.ArchitectureUISystem:GetCharacterBaseInfo(CharacterInstID) or {}
    local AvatarIconPath = CharacterBaseInfo.TeamHeadIcon
    if AvatarIconPath then
      if Widget.CurrAvatarCharacterInstID == CharacterInstID and Widget.CurrAvatarIconPath == AvatarIconPath then
        return
      end
      Widget.CurrAvatarCharacterInstID = CharacterInstID
      Widget.CurrAvatarIconPath = AvatarIconPath
      self.IconLoader:LoadIcon(AvatarIconPath, self, self.OnLoadIcon, Widget.Img_Head)
    else
      Widget.CurrAvatarCharacterInstID = nil
      Widget.CurrAvatarIconPath = nil
    end
  end
end

function c_UMG_Intelligence_Center_Architecture_List:OnDispatchCharListReleased(DelegateID, Index, Widget)
  Widget.CurrAvatarCharacterInstID = nil
  Widget.CurrAvatarIconPath = nil
end

function c_UMG_Intelligence_Center_Architecture_List:_BuildDispatchCharacterSignature(DispatchCharacterInfos)
  if not DispatchCharacterInfos or 0 == #DispatchCharacterInfos then
    return ""
  end
  local SignatureList = {}
  for Index, CharacterInfo in ipairs(DispatchCharacterInfos) do
    SignatureList[Index] = tostring(CharacterInfo and (CharacterInfo.ID or CharacterInfo.CharacterID or CharacterInfo.character_id or 0) or 0)
  end
  return table.concat(SignatureList, "|")
end

function c_UMG_Intelligence_Center_Architecture_List:RefreshTabVisibility()
  local _, CurrTabIndex = self.ArchitectureUISystem:GetCurrTabIndex()
  local _, CurrHouseItemIndex = self.ArchitectureUISystem:GetCurrHouseItemIndex()
  local ObtainedVisibility = CurrTabIndex == self.ArchitectureUISystem.EIntelHouseState.Obtained and CurrHouseItemIndex > 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local NotObtainedVisibility = CurrTabIndex == self.ArchitectureUISystem.EIntelHouseState.NotObtained and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local SMC = self.ParentSubModule.SubModuleConfig
  local TitleTextID = CurrTabIndex == self.ArchitectureUISystem.EIntelHouseState.Obtained and CurrHouseItemIndex > 0 and SMC.EIntelHouseStateTabName[SMC.EIntelHouseState.Obtained] or SMC.TextID_OutputLabel
  self:SetWidgetLuaBindingValue("Txt_Output_Num_Visibility", ObtainedVisibility)
  self:SetWidgetLuaBindingValue("Tab_Switch_Visibility", ObtainedVisibility)
  self:SetWidgetLuaBindingLocalizedText("Txt_Output_Text", TitleTextID)
  self:SetWidgetLuaBindingValue("Panel_Output_Visibility", NotObtainedVisibility)
end

function c_UMG_Intelligence_Center_Architecture_List:BindEvent_Btn_Go_ButtonClickedEvent()
  self.IntelCenterModule:Req_ClaimIntelIncome()
end

return c_UMG_Intelligence_Center_Architecture_List
