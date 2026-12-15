local c_UMG_BigMonthCard_Mission_Tab = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_BigMonthCard_Mission_Tab:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_TitleSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TitleNoSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TimeNoSl_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_NoSl_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Sl_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.CountdownTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CountdownTimer:Bind(self, self.UpdateCountdown)
  self.TabRedDotRegisterID = nil
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_BigMonthCard_Mission_Tab:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  if self.CountdownTimer then
    self.CountdownTimer:UnBind()
    self.CountdownTimer = nil
  end
  self:UnRegisterRedDot()
  self.RedDotUIModule = nil
end

function c_UMG_BigMonthCard_Mission_Tab:OnShow()
  self:InitBaseInfo()
  self:RegisterRedDot()
end

function c_UMG_BigMonthCard_Mission_Tab:OnHidden()
  if self.CountdownTimer then
    self.CountdownTimer:Pause()
  end
  self:UnRegisterCoreTickHandle()
end

function c_UMG_BigMonthCard_Mission_Tab:OnCoreTick(DeltaTime)
  if self.CountdownTimer then
    self.CountdownTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_BigMonthCard_Mission_Tab:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  local TabIndex = EntryIndex + 1
  local CurrMissionTabIndex = self.UISystem:GetCurrMissionTabIndex()
  local bSelected = TabIndex == CurrMissionTabIndex
  local AnimName = bSelected and "Select_In" or "Select_Out"
  self.WidgetBP:PlayAnimation(self.WidgetBP[AnimName])
  if self.CountdownTimer then
    self.CountdownTimer:Reset()
    self.CountdownTimer:Start(true, 0.1)
  end
  self:UpdateCountdown()
  self:RegisterDelegateEvents()
  self:RegisterCoreTickHandle()
end

function c_UMG_BigMonthCard_Mission_Tab:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  if self.CountdownTimer then
    self.CountdownTimer:Pause()
  end
  self:UnRegisterCoreTickHandle()
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Mission_Tab:OnBigMonthCardPeriodTimeChanged()
  local PeriodInfo = self.UISystem:GetBigMonthCardPeriodInfo()
  if PeriodInfo then
    self.PeriodEndTime = PeriodInfo.end_time
  end
  self:UpdateCountdown()
end

function c_UMG_BigMonthCard_Mission_Tab:InitBaseInfo()
  local PeriodInfo = self.UISystem:GetBigMonthCardPeriodInfo()
  if PeriodInfo then
    self.PeriodEndTime = PeriodInfo.end_time
  end
  self:InitTransText()
  self:InitTabIcon()
end

function c_UMG_BigMonthCard_Mission_Tab:InitTransText()
  local TabNameTransID = 1010700166
  local TabIndex = (self.EntryWidgetIndex or 0) + 1
  if TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Weekly then
    TabNameTransID = 1010700167
  elseif TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Period then
    TabNameTransID = 1010700168
  end
  self:SetWidgetLuaBindingLocalizedText("Text_TitleSl_Text", TabNameTransID)
  self:SetWidgetLuaBindingLocalizedText("Text_TitleNoSl_Text", TabNameTransID)
end

function c_UMG_BigMonthCard_Mission_Tab:InitTabIcon()
  local _, MissionTabIconList = self.UISystem:GetTabIconList()
  if self.EntryWidgetIndex then
    local TabIndex = self.EntryWidgetIndex + 1
    local IconLoader = self:GetIconLoader()
    local IconPath = MissionTabIconList[TabIndex]
    if IconLoader and IconPath then
      IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Icon)
    end
  end
end

function c_UMG_BigMonthCard_Mission_Tab:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_BigMonthCard_Mission_Tab:BindEvent_Btn_Click_OnClicked(_, bForceRefresh)
  if self.EntryWidgetIndex then
    self.UISystem:SetCurrMissionTabIndex(self.EntryWidgetIndex + 1)
    self.UISystem:BroadcastMissionTabClickedEvent(self.EntryWidgetIndex + 1, bForceRefresh)
  end
end

function c_UMG_BigMonthCard_Mission_Tab:OnMissionTabClicked(TabIndex, bForceRefresh)
  TabIndex = TabIndex or self.UISystem:GetCurrMissionTabIndex()
  if self.EntryWidgetIndex then
    local ItemIndex = self.EntryWidgetIndex + 1
    local PrevTabIndex = self.UISystem:GetPrevMissionTabIndex()
    _SP.Logger.LogFormat("c_UMG_BigMonthCard_Mission_Tab OnMissionTabClicked TabIndex:%s ItemIndex:%s PrevTabIndex:%s", TabIndex, ItemIndex, PrevTabIndex)
    if PrevTabIndex ~= TabIndex then
      if PrevTabIndex == ItemIndex then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Select_Out)
      end
      if TabIndex == ItemIndex then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Select_In)
      end
    end
  end
end

function c_UMG_BigMonthCard_Mission_Tab:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.UISystem and not self.OnMissionTabClickedHandle then
    self.OnMissionTabClickedHandle = self.UISystem:RegisterMissionTabClickedDelegate(self, self.OnMissionTabClicked)
  end
  if not self.OnBigMonthCardPeriodTimeChangeBindID and self.BigMonthCardModule then
    self.OnBigMonthCardPeriodTimeChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardPeriodTimeChangeDelegate(self, self.OnBigMonthCardPeriodTimeChanged)
  end
end

function c_UMG_BigMonthCard_Mission_Tab:UnRegisterDelegateEvents()
  if self.UISystem and self.OnMissionTabClickedHandle then
    self.UISystem:UnRegisterMissionTabClickedDelegate(self.OnMissionTabClickedHandle)
    self.OnMissionTabClickedHandle = nil
  end
  if self.OnBigMonthCardPeriodTimeChangeBindID and self.BigMonthCardModule then
    self.BigMonthCardModule:UnRegisterBigMonthCardPeriodTimeChangeDelegate(self.OnBigMonthCardPeriodTimeChangeBindID)
    self.OnBigMonthCardPeriodTimeChangeBindID = nil
  end
end

function c_UMG_BigMonthCard_Mission_Tab:RegisterCoreTickHandle()
  self:UnRegisterCoreTickHandle()
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function c_UMG_BigMonthCard_Mission_Tab:UnRegisterCoreTickHandle()
  if self.OnCoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_BigMonthCard_Mission_Tab:UpdateCountdown()
  local CountDownText
  if self.EntryWidgetIndex then
    local TabIndex = self.EntryWidgetIndex + 1
    if TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Daily or TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Weekly then
      CountDownText = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType(TabIndex)
    elseif TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Period and self.PeriodEndTime then
      local CurrTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
      local RestTime = self.PeriodEndTime - CurrTime
      CountDownText = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(RestTime)
    end
  end
  if CountDownText then
    self:SetWidgetLuaBindingValue("Text_TimeSl_Text", CountDownText)
    self:SetWidgetLuaBindingValue("Text_TimeNoSl_Text", CountDownText)
  end
end

function c_UMG_BigMonthCard_Mission_Tab:RegisterRedDot()
  if not self.RedDotUIModule then
    return
  end
  if self.EntryWidgetIndex == nil then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local redDotType
  local TabIndex = self.EntryWidgetIndex + 1
  if TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Daily then
    redDotType = RedDotClientConfigType.BigMonthCard_TabEvent_Daily
  elseif TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Weekly then
    redDotType = RedDotClientConfigType.BigMonthCard_TabEvent_Week
  elseif TabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Period then
    redDotType = RedDotClientConfigType.BigMonthCard_TabEvent_Period
  end
  if nil == redDotType then
    return
  end
  self.TabRedDotRegisterID = self.RedDotUIModule:RegisterRedDotWidget(redDotType, self.WidgetBP.UMG_Common_RedDot)
end

function c_UMG_BigMonthCard_Mission_Tab:UnRegisterRedDot()
  if not self.RedDotUIModule then
    return
  end
  if self.TabRedDotRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TabRedDotRegisterID)
    self.TabRedDotRegisterID = nil
  end
end

return c_UMG_BigMonthCard_Mission_Tab
