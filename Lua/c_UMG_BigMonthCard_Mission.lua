local c_UMG_BigMonthCard_Mission = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Mission:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.UISystem = self:GetSubModuleSystem("System")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Mission:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Mission:OnShow()
  self.UISystem:TrackDataReport_BigMonthCard_EventEnter()
  self.UISystem:ResetMissionTabIndex()
  local EventPeriodCount = _SP.SPUtil.CountTableNum(_SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod)
  self.WidgetBP.UniFallView_Tab:BP_ResetItems(EventPeriodCount)
  self.WidgetBP.SpineFlower:SetAnimation(0, "S1_In", false)
  self.WidgetBP.SpineFlower:SetAnimation(0, "S1_Loop", true)
end

function c_UMG_BigMonthCard_Mission:OnHidden()
  self.UISystem:ClearMissionTabIndex()
end

function c_UMG_BigMonthCard_Mission:OnExitKeyExecute()
  self.bExitFromKey = true
  local UMG_BigMonthCard_LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard")
  if UMG_BigMonthCard_LuaObject then
    UMG_BigMonthCard_LuaObject:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
    return true
  end
  return false
end

function c_UMG_BigMonthCard_Mission:OnMissionTabClicked(TabIndex, bForceRefresh)
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Mission:OnMissionTabClicked TabIndex:%s bForceRefresh:%s", TabIndex, bForceRefresh)
  local PrevMissionTabIndex = self.UISystem:GetPrevMissionTabIndex()
  local CurrMissionTabIndex = self.UISystem:GetCurrMissionTabIndex()
  local bIsTheSameTab = PrevMissionTabIndex == CurrMissionTabIndex
  local bCanRefresh = bForceRefresh and bForceRefresh or not bIsTheSameTab
  if bCanRefresh then
    local BigMonthCardEventInfo = self.UISystem:GetBigMonthCardEventInfo(CurrMissionTabIndex)
    if BigMonthCardEventInfo then
      self.WidgetBP.UniFallView_Mission:BP_ResetItems(_SP.SPUtil.CountTableNum(BigMonthCardEventInfo))
    else
      _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission:OnMissionTabClicked BigMonthCardEventInfo is nil, CurrMissionTabIndex:%s", CurrMissionTabIndex)
    end
  else
    _SP.Logger.LogFormat("c_UMG_BigMonthCard_Mission:OnMissionTabClicked \229\189\147\229\137\141\228\184\141\229\143\175\229\136\183\230\150\176\239\188\140\230\152\175\229\144\166\229\188\186\229\136\182\229\136\183\230\150\176\239\188\136bForceRefresh\239\188\137\228\184\186\239\188\154%s\239\188\140\229\137\141\229\144\142\231\130\185\229\135\187\230\152\175\229\144\166\228\184\186\229\144\140\228\184\128\233\161\181\231\173\190\239\188\136bIsTheSameTab\239\188\137\228\184\186\239\188\154%s\239\188\140\229\137\141\228\184\128\233\161\181\231\173\190\239\188\154%s\239\188\140\229\189\147\229\137\141\233\161\181\231\173\190\239\188\154%s", bForceRefresh, bIsTheSameTab, PrevMissionTabIndex, CurrMissionTabIndex)
  end
end

function c_UMG_BigMonthCard_Mission:OnBigMonthCardInfoChange()
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Mission:OnBigMonthCardInfoChange!!!")
  local EventPeriodCount = _SP.SPUtil.CountTableNum(_SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod)
  local ListItemNum = self.WidgetBP.UniFallView_Tab:GetListItems()
  if ListItemNum == EventPeriodCount then
    self:_OnTabListInitFinished(true)
  else
    self.WidgetBP.UniFallView_Tab:BP_ResetItems(EventPeriodCount)
  end
end

function c_UMG_BigMonthCard_Mission:_OnTabListInitFinished(bForceRefresh)
  local PrevMissionTabIndex = self.UISystem:GetPrevMissionTabIndex()
  local CurrMissionTabIndex = self.UISystem:GetCurrMissionTabIndex()
  local bIsTheSameTab = PrevMissionTabIndex == CurrMissionTabIndex
  local bCanRefresh = bForceRefresh and bForceRefresh or not bIsTheSameTab
  if bCanRefresh then
    local TabWidgetBP = self.WidgetBP.UniFallView_Tab:GetEntryWidgetFromItem(CurrMissionTabIndex - 1)
    local TabController = self.ViewModel:GetWidgetLuaObjectByUserWidget(TabWidgetBP)
    if TabController then
      TabController:BindEvent_Btn_Click_OnClicked(nil, bForceRefresh)
    else
      _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission:_OnTabListInitFinished TabController is nil, CurrMissionTabIndex is %s, TabWidgetBP is %s", CurrMissionTabIndex, TabWidgetBP)
    end
  else
    _SP.Logger.LogFormat("c_UMG_BigMonthCard_Mission:_OnTabListInitFinished \229\189\147\229\137\141\228\184\141\229\143\175\229\136\183\230\150\176\239\188\140\230\152\175\229\144\166\229\188\186\229\136\182\229\136\183\230\150\176\239\188\136bForceRefresh\239\188\137\228\184\186\239\188\154%s\239\188\140\229\137\141\229\144\142\231\130\185\229\135\187\230\152\175\229\144\166\228\184\186\229\144\140\228\184\128\233\161\181\231\173\190\239\188\136bIsTheSameTab\239\188\137\228\184\186\239\188\154%s\239\188\140\229\137\141\228\184\128\233\161\181\231\173\190\239\188\154%s\239\188\140\229\189\147\229\137\141\233\161\181\231\173\190\239\188\154%s", bForceRefresh, bIsTheSameTab, PrevMissionTabIndex, CurrMissionTabIndex)
  end
end

function c_UMG_BigMonthCard_Mission:BindEvent_UniFallView_Tab_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_Mission:BindEvent_UniFallView_Tab_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_Mission:BindEvent_UniFallView_Tab_BP_OnListInitFinished()
  self:_OnTabListInitFinished(true)
end

function c_UMG_BigMonthCard_Mission:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.UISystem and not self.OnMissionTabClickedHandle then
    self.OnMissionTabClickedHandle = self.UISystem:RegisterMissionTabClickedDelegate(self, self.OnMissionTabClicked)
  end
  if self.BigMonthCardModule and not self.OnBigMonthCardInfoChangeBindID then
    self.OnBigMonthCardInfoChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardInfoChangeDelegate(self, self.OnBigMonthCardInfoChange)
  end
end

function c_UMG_BigMonthCard_Mission:UnRegisterDelegateEvents()
  if self.UISystem and self.OnMissionTabClickedHandle then
    self.UISystem:UnRegisterMissionTabClickedDelegate(self.OnMissionTabClickedHandle)
    self.OnMissionTabClickedHandle = nil
  end
  if self.BigMonthCardModule and self.OnBigMonthCardInfoChangeBindID then
    self.BigMonthCardModule:UnRegisterBigMonthCardInfoChangeDelegate(self.OnBigMonthCardInfoChangeBindID)
    self.OnBigMonthCardInfoChangeBindID = nil
  end
end

return c_UMG_BigMonthCard_Mission
