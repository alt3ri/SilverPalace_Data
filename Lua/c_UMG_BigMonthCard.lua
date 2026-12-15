local c_UMG_BigMonthCard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local BuyOpenPollInterval = 1

function c_UMG_BigMonthCard:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Reward_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reward_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Buy_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Buy_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Buy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Character_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.CountdownTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CountdownTimer:Bind(self, self.UpdateCountdown)
  self.BuyOpenPollTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.BuyOpenPollTimer:Bind(self, self.OnBuyOpenPoll)
  self.TabWidget = nil
  self:RegisterDelegateEvents()
  self:InitUniFallViewHandle()
  self:InitDeviceHandle()
end

function c_UMG_BigMonthCard:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  self:UnInitUniFallViewHandle()
  self:UnInitDeviceHandle()
  if self.CountdownTimer then
    self.CountdownTimer:UnBind()
    self.CountdownTimer = nil
  end
  if self.BuyOpenPollTimer then
    self.BuyOpenPollTimer:UnBind()
    self.BuyOpenPollTimer = nil
  end
  self.RedDotUIModule = nil
end

function c_UMG_BigMonthCard:OnShow()
  self:AddTabList()
  self:AddRuleBtn()
  self:InitBaseInfo()
  self:RegisterCoreTickHandle()
  self.CountdownTimer:Reset()
  self.CountdownTimer:Start(true, 0.1)
  self.BuyOpenPollTimer:Reset()
  self.BuyOpenPollTimer:Start(true, BuyOpenPollInterval)
end

function c_UMG_BigMonthCard:OnHidden()
  self.CountdownTimer:Pause()
  self.BuyOpenPollTimer:Pause()
  self:UnRegisterCoreTickHandle()
end

function c_UMG_BigMonthCard:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_BigMonthCard:OnTabSelected(TabIndex)
  self.UISystem:SetBigMonthCardTrackTabIndex(TabIndex)
  self.UISystem:SetCurrTabIndex(TabIndex)
  local TabList = {
    "UMG_BigMonthCard_Main",
    "UMG_BigMonthCard_Mission",
    "UMG_BigMonthCard_WeaponCheck"
  }
  local SystemTextIDList = {
    1010700257,
    1010700258,
    1010700259
  }
  local SMC = self.ParentSubModule.SubModuleConfig
  local SubPageInfoList = SMC.SubPageInfoList
  for Index, WidgetName in pairs(TabList) do
    local SubPageInfo = SubPageInfoList[Index] or {}
    local SlotName = SubPageInfo.SlotName
    if Index == TabIndex then
      self.ViewModel:OpenWidget(WidgetName)
      if SlotName and self.WidgetBP[SlotName] then
        _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, self.WidgetBP[SlotName], true)
        _SP.UIManager:SwitchFocus(self.WidgetBP[SlotName])
      end
    else
      self.ViewModel:CloseWidget(WidgetName)
    end
  end
  self:UpdateButtonOperationButton(TabIndex)
  self:SetWidgetLuaBindingValue("Text_Time_Visibility", TabIndex == SMC.EPageType.WeaponCheck and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", SystemTextIDList[TabIndex])
end

function c_UMG_BigMonthCard:OnBigMonthCardInfoChange()
  if self.TabController then
    local SelectIndex = self.TabController.SelectIndex
    self:OnTabSelected(SelectIndex)
    self:UpdateTabLevelRedDot()
  end
end

function c_UMG_BigMonthCard:OnBigMonthCardLevelAwardStatusChange()
  if self.TabController then
    self:UpdateButtonOperationButton()
    self:UpdateTabLevelRedDot()
  end
end

function c_UMG_BigMonthCard:OnBigMonthCardEventExpAwardStatusChange()
  self:UpdateButtonOperationButton()
  self:UpdateTabEventRedDot()
end

function c_UMG_BigMonthCard:OnBigMonthCardGradeChange()
  if self.TabController then
    self:UpdateButtonOperationButton()
  end
end

function c_UMG_BigMonthCard:InitBaseInfo()
  local PeriodInfo = self.UISystem:GetBigMonthCardPeriodInfo()
  if PeriodInfo then
    self.PeriodEndTime = PeriodInfo.end_time
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Tab_Character_Mobile_Visibility", UE.ESlateVisibility.Collapsed)
  self:InitTransText()
  local Common_Title = self.WidgetBP.UMG_Common_Top.WBP_Common_Title
  if Common_Title then
    Common_Title:WBPSetTitleVisable(true)
  end
  local bBuyOpen = self.UISystem:GetBigMonthCardBuyOpen()
  local bBuyDisable = self.UISystem:GetBigMonthCardBuyDisable()
  self:RefreshBuyOpenBtnVisibility(bBuyOpen)
  self:RefreshBuyBtnDisable(bBuyDisable)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_BigMonthCard:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Btn_Reward_WBPText", 1920100019)
  self:SetWidgetLuaBindingLocalizedText("Btn_Reward_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Buy_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1010700158)
end

function c_UMG_BigMonthCard:AddTabList()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not PlatformUIModule then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard PlatformUIModule is nil")
    return
  end
  local TabWidget
  TabWidget = self.WidgetBP.Tab_PC
  self.TabController = self.ViewModel:GetWidgetLuaObjectByUserWidget(TabWidget)
  if not self.TabController then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard:AddTabList TabController is nil")
    return
  end
  local TabIconList = self.UISystem:GetTabIconList()
  self.TabController:FormatView({
    IconPathList = TabIconList,
    SelectIndex = 1,
    OnTabSelected = function(Index)
      self:OnTabSelected(Index)
    end,
    RedDotInfoList = {
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.BigMonthCard_TabLevel
      },
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.BigMonthCard_TabEvent
      }
    }
  })
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Tab_PC, 1)
  if self.BigMonthCardModule and self.TabController.RedDotUIModule then
    self.TabController.RedDotUIModule:MarkStaticRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MainMenu_BigMonthCard)
    self:UpdateTabLevelRedDot()
    self:UpdateTabEventRedDot()
  end
end

function c_UMG_BigMonthCard:AddRuleBtn()
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if TopInfoController then
    TopInfoController:SetFeatureKey("BigMonthCard")
    TopInfoController:SetWidgetLuaBindingLocalizedText("Key_Console_WBPText", 1000001026)
  end
end

function c_UMG_BigMonthCard:UpdateButtonOperationButton(SelectIndex)
  SelectIndex = SelectIndex or self.TabController and self.TabController.SelectIndex
  if not SelectIndex then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard:UpdateButtonOperationButton SelectIndex:%s", SelectIndex)
    return
  end
  local bIsClaimAllAvailable = self.UISystem:CheckClaimAllAvailable(SelectIndex)
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  local TextID = 1010700279
  if BigMonthCardInfo then
    local Grade = BigMonthCardInfo.grade
    if Grade == self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
      TextID = 1010700280
    elseif Grade == self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PRIME then
      TextID = 1010700281
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Buy_WBPText", TextID)
  self:SetWidgetLuaBindingValue("Btn_Reward_Visibility", bIsClaimAllAvailable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:_RefreshBuyBtnVisibility(SelectIndex)
end

function c_UMG_BigMonthCard:OnBuyOpenPoll()
  local bBuyOpen = self.UISystem:GetBigMonthCardBuyOpen()
  if bBuyOpen ~= self.bLastBuyOpen then
    self:RefreshBuyOpenBtnVisibility(bBuyOpen)
  end
end

function c_UMG_BigMonthCard:RefreshBuyOpenBtnVisibility(bBuyOpen)
  self.bLastBuyOpen = bBuyOpen
  self:_RefreshBuyBtnVisibility()
end

function c_UMG_BigMonthCard:_RefreshBuyBtnVisibility(SelectIndex)
  SelectIndex = SelectIndex or self.TabController and self.TabController.SelectIndex
  local bBuyOpen = self.bLastBuyOpen ~= false
  local bShow = bBuyOpen and SelectIndex ~= self.ParentSubModule.SubModuleConfig.EPageType.WeaponCheck
  self:SetWidgetLuaBindingValue("Btn_Buy_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMonthCard:RefreshBuyBtnDisable(bBuyDisable)
  self.bLastBuyDisable = bBuyDisable
  self.WidgetBP.Btn_Buy:WBPSetDisable(true == bBuyDisable)
end

function c_UMG_BigMonthCard:UpdateTabLevelRedDot()
  if self.BigMonthCardModule and self.TabController and self.TabController.RedDotUIModule then
    local bReceive = self.BigMonthCardModule:CheckBigMonthCardLevelRedDot()
    self.TabController.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.BigMonthCard_TabLevel, nil, bReceive, "TabBigMonthCardLevelAward")
  end
end

function c_UMG_BigMonthCard:UpdateTabEventRedDot()
  if not (self.BigMonthCardModule and self.TabController) or not self.TabController.RedDotUIModule then
    return
  end
  local dataEnum = _SP.DataManager.DataEnumTypeConfig
  local eventPeriodTable = {}
  eventPeriodTable[dataEnum.BigMonthCardEventPeriod.Daily] = dataEnum.RedDotClientConfigType.BigMonthCard_TabEvent_DailyItem
  eventPeriodTable[dataEnum.BigMonthCardEventPeriod.Weekly] = dataEnum.RedDotClientConfigType.BigMonthCard_TabEvent_WeekItem
  eventPeriodTable[dataEnum.BigMonthCardEventPeriod.Period] = dataEnum.RedDotClientConfigType.BigMonthCard_TabEvent_PeriodItem
  for period, redDotType in pairs(eventPeriodTable) do
    local receiveEventIDs, unReceiveEventIDs = self.BigMonthCardModule:CheckBigMonthCardEventRedDot(period)
    if receiveEventIDs then
      for i, eventID in ipairs(receiveEventIDs) do
        self.TabController.RedDotUIModule:SetRedDotActive(redDotType, eventID, true, "TabBigMonthCardEventClaim")
      end
    end
    if unReceiveEventIDs then
      for i, eventID in ipairs(unReceiveEventIDs) do
        self.TabController.RedDotUIModule:SetRedDotActive(redDotType, eventID, false, "TabBigMonthCardEventClaim")
      end
    end
  end
end

function c_UMG_BigMonthCard:UpdateCountdown()
  local CountDownText
  if self.PeriodEndTime then
    local CurrTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
    local RestTime = self.PeriodEndTime - CurrTime
    CountDownText = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(RestTime)
  end
  if CountDownText then
    CountDownText = string.format("%s:%s", _SP.MultiLanguageManager:GetLanguageTransData(1010700164), CountDownText)
    self:SetWidgetLuaBindingValue("Text_Time_Text", CountDownText)
  end
end

function c_UMG_BigMonthCard:InitUniFallViewHandle()
  local TabWidget
  TabWidget = self.WidgetBP.Tab_PC
  self.TabWidget = TabWidget
  self.TabListBindEvents = {}
  if not self.TabListInitFinishHandle then
    self.TabListInitFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabWidget.List_Tab.BP_OnListInitFinished, self, self.OnTabListInitFinished)
  end
end

function c_UMG_BigMonthCard:UnInitUniFallViewHandle()
  if self.TabListInitFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListInitFinishHandle)
    self.TabListInitFinishHandle = nil
  end
end

function c_UMG_BigMonthCard:InitDeviceHandle()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_BigMonthCard:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_BigMonthCard:OnInputDeviceChanged(DeviceType)
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.Key_Console:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group.Key_Console:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMonthCard:OnTabListInitFinished()
end

function c_UMG_BigMonthCard:RegisterDelegateEvents()
  if not self.OnCarouselClickedDeleID then
    self.OnCarouselClickedDeleID = self.UISystem:RegisterCarouselClickedDelegate(self, self.OnCarouselClicked)
  end
  if not self.OnBigMonthCardBuyEnableDelegateID then
    self.OnBigMonthCardBuyEnableDelegateID = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self.OnBigMonthCardBuyEnable)
  end
  if not self.OnBigMonthCardBuyUnlockDelegateID then
    self.OnBigMonthCardBuyUnlockDelegateID = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self.OnBigMonthCardBuyUnlock)
  end
  if self.BigMonthCardModule then
    if not self.OnBigMonthCardPeriodTimeChangeBindID then
      self.OnBigMonthCardPeriodTimeChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardPeriodTimeChangeDelegate(self, self.UpdateCountdown)
    end
    if not self.OnBigMonthCardInfoChangeBindID then
      self.OnBigMonthCardInfoChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardInfoChangeDelegate(self, self.OnBigMonthCardInfoChange)
    end
    if not self.OnBigMonthCardLevelAwardStatusChangeBindID then
      self.OnBigMonthCardLevelAwardStatusChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardLevelAwardStatusChangeDelegate(self, self.OnBigMonthCardLevelAwardStatusChange)
    end
    if not self.OnBigMonthCardEventExpAwardStatusChangeBindID then
      self.OnBigMonthCardEventExpAwardStatusChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardEventExpAwardStatusChangeDelegate(self, self.OnBigMonthCardEventExpAwardStatusChange)
    end
    if not self.OnBigMonthCardGradeChangeBindID then
      self.OnBigMonthCardGradeChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardGradeChangeDelegate(self, self.OnBigMonthCardGradeChange)
    end
  end
end

function c_UMG_BigMonthCard:UnRegisterDelegateEvents()
  if self.OnCarouselClickedDeleID then
    self.UISystem:UnRegisterCarouselClickedDelegate(self.OnCarouselClickedDeleID)
    self.OnCarouselClickedDeleID = nil
  end
  if self.OnBigMonthCardBuyEnableDelegateID then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnBigMonthCardBuyEnableDelegateID)
    self.OnBigMonthCardBuyEnableDelegateID = nil
  end
  if self.OnBigMonthCardBuyUnlockDelegateID then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.OnBigMonthCardBuyUnlockDelegateID)
    self.OnBigMonthCardBuyUnlockDelegateID = nil
  end
  if self.BigMonthCardModule then
    if self.OnBigMonthCardPeriodTimeChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardPeriodTimeChangeDelegate(self.OnBigMonthCardPeriodTimeChangeBindID)
      self.OnBigMonthCardPeriodTimeChangeBindID = nil
    end
    if self.OnBigMonthCardInfoChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardInfoChangeDelegate(self.OnBigMonthCardInfoChangeBindID)
      self.OnBigMonthCardInfoChangeBindID = nil
    end
    if self.OnBigMonthCardLevelAwardStatusChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardLevelAwardStatusChangeDelegate(self.OnBigMonthCardLevelAwardStatusChangeBindID)
      self.OnBigMonthCardLevelAwardStatusChangeBindID = nil
    end
    if self.OnBigMonthCardEventExpAwardStatusChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardEventExpAwardStatusChangeDelegate(self.OnBigMonthCardEventExpAwardStatusChangeBindID)
      self.OnBigMonthCardEventExpAwardStatusChangeBindID = nil
    end
    if self.OnBigMonthCardGradeChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardGradeChangeDelegate(self.OnBigMonthCardGradeChangeBindID)
      self.OnBigMonthCardGradeChangeBindID = nil
    end
  end
end

function c_UMG_BigMonthCard:RegisterCoreTickHandle()
  self:UnRegisterCoreTickHandle()
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function c_UMG_BigMonthCard:UnRegisterCoreTickHandle()
  if self.OnCoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_BigMonthCard:SetTabShortcutKeyEnable(bEnable)
  if self.TabController and self.TabController.SetShortcutKeyEnable then
    self.TabController:SetShortcutKeyEnable(bEnable)
  end
end

function c_UMG_BigMonthCard:OnCarouselClicked()
  if self.TabController then
    local CurrCarouseMotiveID = self.UISystem:GetCurrCarouseMotiveID()
    if CurrCarouseMotiveID then
      self.UISystem:SetCurrCheckMotiveID(CurrCarouseMotiveID)
    end
    self.TabController:SelectTabByIndex(3)
    self.TabController.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
    if self.TabController.SetShortcutKeyEnable then
      self.TabController:SetShortcutKeyEnable(false)
    end
  end
end

function c_UMG_BigMonthCard:OnCoreTick(DeltaTime)
  if self.CountdownTimer then
    self.CountdownTimer:TickEvent(DeltaTime)
  end
  if self.BuyOpenPollTimer then
    self.BuyOpenPollTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_BigMonthCard:OnBigMonthCardBuyEnable(FunctionType, IsEnable, Params)
  self:RefreshBuyBtnDisable(self.UISystem:GetBigMonthCardBuyDisable())
end

function c_UMG_BigMonthCard:OnBigMonthCardBuyUnlock(FunctionType, IsUnlock, Params)
  self:RefreshBuyBtnDisable(self.UISystem:GetBigMonthCardBuyDisable())
end

function c_UMG_BigMonthCard:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.TabController then
    local TabControllerVis = self.TabController.WidgetBP:GetVisibility()
    local PrevTabIndex, CurrTabIndex = self.UISystem:GetCurrTabIndex()
    if (TabControllerVis == UE.ESlateVisibility.Hidden or TabControllerVis == UE.ESlateVisibility.Collapsed) and PrevTabIndex ~= CurrTabIndex then
      local TargetTabIndex = PrevTabIndex > 0 and PrevTabIndex or CurrTabIndex
      self.TabController:SelectTabByIndex(TargetTabIndex)
      local WeaponCheckPageSourceWidgetName = self.UISystem:GetWeaponCheckSourceWidgetName()
      if WeaponCheckPageSourceWidgetName then
        self.ViewModel:OpenWidget(WeaponCheckPageSourceWidgetName)
        self.UISystem:SetWeaponCheckSourceWidgetName(nil)
        return
      end
      self.TabController.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.TabController.SetShortcutKeyEnable then
        self.TabController:SetShortcutKeyEnable(true)
      end
      return
    end
  end
  self.UISystem:TryExitSystem()
end

function c_UMG_BigMonthCard:BindEvent_Btn_Buy_ButtonClickedEvent()
  if self.bLastBuyDisable == true then
    if self.PopupModule then
      self.PopupModule:ShowToastWidgetByID(1011220083)
    end
    return
  end
  self.UISystem:OpenBigMonthCardBuyUI(1)
end

function c_UMG_BigMonthCard:BindEvent_Btn_Reward_ButtonClickedEvent()
  local SMC = self.ParentSubModule.SubModuleConfig
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if self.TabController then
    local TabIndex = self.TabController.SelectIndex
    if TabIndex == SMC.EPageType.Reward then
      if BigMonthCardInfo then
        self.UISystem:ReqBigMonthCardReceiveAward(BigMonthCardInfo.level, true)
      end
    elseif TabIndex == SMC.EPageType.Mission and BigMonthCardInfo then
      self.UISystem:ReqBigMonthCardReceiveEventExp(nil, true)
    end
  end
end

return c_UMG_BigMonthCard
