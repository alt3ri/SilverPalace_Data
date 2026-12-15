local c_UMG_GenericSignIn_Activity_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GenericSignIn_Activity_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.SignInDataUpdateHandle = nil
  self.ActivityModule = self:GetOtherSubModule("Activity")
  if not self.ActivityModule then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnInitialize() ActivityModule is nil")
    return
  end
  self.SIASystem = self:GetSubModuleSystem("SignInActivityUI")
  if not self.SIASystem then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnInitialize() SIASystem is nil")
    return
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnInitialize() PopupModule is nil")
    return
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnInitialize() RedDotUIModule is nil")
    return
  end
  self.SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  if not self.SignInActivityModule then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnInitialize() SignInActivityModule is nil")
    return
  end
  self.ObtainItemsPopup = self:GetOtherSubModule("ObtainItemsPopup")
  if not self.ObtainItemsPopup then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnInitialize() ObtainItemsPopup is nil")
  else
    self.ObtainItemsUIOpenBindID = self.ObtainItemsPopup:RegisterOnObtainItemsUIOpenDelegate(self, self.OnObtainItemsUIOpen)
  end
  self.TitleController = nil
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Title)
  if not self.TitleController then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnInitialize() TitleController is nil")
  end
  self.SignEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.ListView_Sign.BP_OnEntryInitialized, self, self.OnSignEntryInitialized)
  self.SignEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.ListView_Sign.BP_OnEntryReleased, self, self.OnSignEntryReleased)
  self.SignListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ListView_Sign.BP_OnListInitFinished, self, self.OnSignListInitFinished)
  self.DataUpdateHandle = self.SIASystem:RegisterClaimSignInActivityRewardUIDelegate(self, self.OnClaimSignInActivityReward)
  self:ResetParam()
end

function c_UMG_GenericSignIn_Activity_Main:ResetParam()
  self:ClearSignItemControllers()
  self.CurrentEntryIndex = nil
  self.CurrentChildControllerPath = nil
  self.bBGLoaded = false
  self.bWaitingObtainItemsUIOpen = false
  self.bRefreshAfterClaim = false
  self.ClaimRefreshIndex = -1
end

function c_UMG_GenericSignIn_Activity_Main:_RegisterSignInActivityDataUpdateDelegate()
  if not self.SIASystem or self.SignInDataUpdateHandle then
    return
  end
  self.SignInDataUpdateHandle = self.SIASystem:RegisterSignInActivityDataUpdateUIDelegate(self, self.OnSignInActivityDataUpdate)
end

function c_UMG_GenericSignIn_Activity_Main:_UnRegisterSignInActivityDataUpdateDelegate()
  if self.SIASystem and self.SignInDataUpdateHandle then
    self.SIASystem:UnRegisterSignInActivityDataUpdateUIDelegate(self.SignInDataUpdateHandle)
  end
  self.SignInDataUpdateHandle = nil
end

function c_UMG_GenericSignIn_Activity_Main:OnUnInitialize()
  self:_UnRegisterSignInActivityDataUpdateDelegate()
  if self.SignEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SignEntryInitHandle)
    self.SignEntryInitHandle = nil
  end
  if self.SignEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SignEntryReleasedHandle)
    self.SignEntryReleasedHandle = nil
  end
  if self.SignListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SignListInitFinishedHandle)
    self.SignListInitFinishedHandle = nil
  end
  if self.DataUpdateHandle then
    self.SIASystem:UnRegisterClaimSignInActivityRewardUIDelegate(self.DataUpdateHandle)
    self.DataUpdateHandle = nil
  end
  if self.ObtainItemsPopup and self.ObtainItemsUIOpenBindID then
    self.ObtainItemsPopup:UnRegisterOnObtainItemsUIOpenDelegate(self.ObtainItemsUIOpenBindID)
  end
  self.ObtainItemsUIOpenBindID = nil
  self.ObtainItemsPopup = nil
  self:ClearSignItemControllers()
end

function c_UMG_GenericSignIn_Activity_Main:OnShow()
  self:_RegisterSignInActivityDataUpdateDelegate()
  self.ActivityModule:OnOtherActivitySubSystemActive(0, self, true)
  self:ResetParam()
  self:UpdateInfo()
end

function c_UMG_GenericSignIn_Activity_Main:OnHidden()
  self:_UnRegisterSignInActivityDataUpdateDelegate()
  self:ClearSignItemControllers()
end

function c_UMG_GenericSignIn_Activity_Main:_ClearSignItemController(Widget, Day)
  local Entry = self.SignItemControllerByWidget and self.SignItemControllerByWidget[Widget]
  if not Entry or Day and Entry.Day ~= Day then
    return
  end
  self.SignItemControllerByWidget[Widget] = nil
  Entry.ChildController:UnBindEvents()
end

function c_UMG_GenericSignIn_Activity_Main:ClearSignItemControllers()
  local ActiveEntries = self.SignItemControllerByWidget or {}
  self.SignItemControllerByWidget = {}
  for _, Entry in pairs(ActiveEntries) do
    Entry.ChildController:UnBindEvents()
  end
end

function c_UMG_GenericSignIn_Activity_Main:UpdateInfo()
  local UIInfo = self.SIASystem:GetCurrentSignInActivityUIData()
  if not UIInfo or not UIInfo.bValid then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:UpdateInfo() UIInfo is nil or invalid")
    return
  end
  if self.TitleController then
    self.TitleController:SetContent(UIInfo.Name, UIInfo.Desc, UIInfo.StartTime, UIInfo.EndTime, true)
  end
  self:LoadActivityBG()
  self:RefreshSignList()
end

function c_UMG_GenericSignIn_Activity_Main:RefreshSignList()
  local SignInWidgetInfo = self.SIASystem:GetSignWidgetInfo()
  if not SignInWidgetInfo then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:RefreshSignList() SignInWidgetInfo is nil")
    return
  end
  local StyleConfig = self.ParentSubModule.SubModuleConfig.SignInItemStyleConfig[SignInWidgetInfo.StyleIndex]
  if not StyleConfig then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:RefreshSignList() StyleConfig is nil, StyleIndex: " .. tostring(SignInWidgetInfo.StyleIndex))
    return
  end
  self.CurrentEntryIndex = StyleConfig.EntryIndex
  self.CurrentChildControllerPath = StyleConfig.ChildControllerPath
  self:ClearSignItemControllers()
  local EntryList = {}
  local ActivityNum = self.SIASystem:GetActivityNum()
  for Day = 1, ActivityNum do
    EntryList[Day] = StyleConfig.EntryIndex
  end
  self.WidgetBP.ListView_Sign:SetEntryList(EntryList)
  self:UpdateHorizontalRedDotInfo()
end

function c_UMG_GenericSignIn_Activity_Main:UpdateHorizontalRedDotInfo()
  local RedDotIndicatorController = self.ViewModel:GetWidgetLuaObject("UMG_RedDotIndicator_Horizontal")
  if RedDotIndicatorController then
    RedDotIndicatorController:CleanRedDot()
    local ActivityNum = self.SIASystem:GetActivityNum()
    for i = 1, ActivityNum do
      local RewardInfo = self.SIASystem:GetRewardData(i)
      if RewardInfo and RewardInfo.CanClaim then
        RedDotIndicatorController:AddEntryRedDotInfo(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivitySignIn_Reward_Claimable, i - 1, i)
      end
    end
    RedDotIndicatorController:UpdateRedDot()
  end
end

function c_UMG_GenericSignIn_Activity_Main:LoadActivityBG()
  if self.bBGLoaded then
    return
  end
  local SignInWidgetInfo = self.SIASystem:GetSignWidgetInfo()
  if not SignInWidgetInfo or _SP.SPUtil.IsNullOrEmpty(SignInWidgetInfo.BGWidgetName) then
    return
  end
  self.WidgetBP.SPSlot_Bg:SetActiveByTag(SignInWidgetInfo.BGWidgetName)
  local ChildWidget = self.WidgetBP.SPSlot_Bg:GetActiveChildWidget()
  if ChildWidget and ChildWidget.Common_In then
    ChildWidget:PlayAnimation(ChildWidget.Common_In)
  end
  self.bBGLoaded = true
end

function c_UMG_GenericSignIn_Activity_Main:OnSignEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  self:_ClearSignItemController(Widget)
  if nil == Index or not self.bIsShow then
    return
  end
  local Day = Index + 1
  local RewardInfo = self.SIASystem:GetRewardData(Day)
  if not RewardInfo then
    return
  end
  local bJackpot = RewardInfo.bJackPot or false
  local ChildControllerClass = _SP.MakeClass(self.CurrentChildControllerPath)
  local ChildController = ChildControllerClass.New(self, {
    OnRewardItemClick = self.OnRewardItemClicked,
    OnClaimClick = self.OnClaimButtonClicked,
    RegisterRedDot = self.RegisterEntryRedDot,
    UnRegisterRedDot = self.UnRegisterEntryRedDot
  })
  ChildController:InitEntry(Widget, RewardInfo, bJackpot, Day)
  self.SignItemControllerByWidget[Widget] = {Day = Day, ChildController = ChildController}
end

function c_UMG_GenericSignIn_Activity_Main:OnSignEntryReleased(DelegateID, Index, Widget)
  if Widget and nil ~= Index then
    self:_ClearSignItemController(Widget, Index + 1)
  end
end

function c_UMG_GenericSignIn_Activity_Main:RegisterEntryRedDot(RedDotWidget, Day)
  if not self.RedDotUIModule or not RedDotWidget then
    return nil
  end
  return self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivitySignIn_Reward_Claimable, RedDotWidget, Day)
end

function c_UMG_GenericSignIn_Activity_Main:UnRegisterEntryRedDot(RegisterID)
  if self.RedDotUIModule and RegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
  end
end

function c_UMG_GenericSignIn_Activity_Main:OnSignListInitFinished()
  if self.bRefreshAfterClaim then
    self.bRefreshAfterClaim = false
    if self.ClaimRefreshIndex >= 0 then
      local ListWidget = self.WidgetBP.ListView_Sign
      ListWidget:BP_ScrollItemIntoView(self.ClaimRefreshIndex)
      ListWidget:BP_SetSelectedItem(self.ClaimRefreshIndex)
    end
    return
  end
  local TargetDay = self:GetPriorityDay()
  self.WidgetBP.ListView_Sign:BP_ScrollItemIntoView(TargetDay - 1)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self:SwitchFocusToDay(TargetDay)
  end
end

function c_UMG_GenericSignIn_Activity_Main:GetPriorityDay()
  local UIInfo = self.SIASystem:GetCurrentSignInActivityUIData()
  local RewardInfoList = UIInfo and UIInfo.RewardInfoList or {}
  local TomorrowDay, ClaimedDay
  for Day = 1, #RewardInfoList do
    local RewardInfo = RewardInfoList[Day]
    if RewardInfo.CanClaim then
      return Day
    elseif RewardInfo.TomorrowAvailable and not TomorrowDay then
      TomorrowDay = Day
    elseif RewardInfo.HasClaimed and not ClaimedDay then
      ClaimedDay = Day
    end
  end
  return TomorrowDay or ClaimedDay or 1
end

function c_UMG_GenericSignIn_Activity_Main:SwitchFocusToDay(Day)
  self.WidgetBP.ListView_Sign:BP_SetSelectedItem(Day - 1)
end

function c_UMG_GenericSignIn_Activity_Main:OnClaimButtonClicked(Day)
  if self.bWaitingObtainItemsUIOpen then
    return
  end
  local RewardInfo = self.SIASystem:GetRewardData(Day)
  if not RewardInfo or not RewardInfo.CanClaim then
    self:OnRewardItemClicked(Day, 1)
    return
  end
  if not self.SignInActivityModule then
    _SP.Logger.LogWarn("c_UMG_GenericSignIn_Activity_Main:OnClaimButtonClicked() SignInActivityModule is nil")
    return
  end
  if self.SIASystem.ReportTrackDayRewardClick then
    self.SIASystem:ReportTrackDayRewardClick(Day)
  end
  self.SIASystem:RequestClaimSignInActivityReward(Day)
end

function c_UMG_GenericSignIn_Activity_Main:OnRewardItemClicked(Day, RewardIndex)
  local RewardInfo = self.SIASystem:GetRewardData(Day)
  if not RewardInfo then
    return
  end
  local ItemIDList = {}
  local CurClickIndex = 1
  local ActivityNum = self.SIASystem:GetActivityNum()
  for Index = 1, ActivityNum do
    local DayRewardInfo = self.SIASystem:GetRewardData(Index)
    local RewardItems = DayRewardInfo and DayRewardInfo.RewardItems
    for ItemIndex = 1, RewardItems and #RewardItems or 0 do
      ItemIDList[#ItemIDList + 1] = RewardItems[ItemIndex].ItemID
      if Index == Day and 1 == ItemIndex then
        CurClickIndex = #ItemIDList
      end
    end
  end
  if self.SIASystem.ReportTrackRewardPreviewClick then
    self.SIASystem:ReportTrackRewardPreviewClick(Day)
  end
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips({ItemListIds = ItemIDList, CurClickIndex = CurClickIndex})
  end
end

function c_UMG_GenericSignIn_Activity_Main:OnSignInActivityDataUpdate()
  if not self.bIsShow then
    return
  end
  self:UpdateInfo()
end

function c_UMG_GenericSignIn_Activity_Main:OnClaimSignInActivityReward()
  if not self.bIsShow then
    return
  end
  self.bWaitingObtainItemsUIOpen = self.ObtainItemsPopup ~= nil
  self.bRefreshAfterClaim = true
  self.ClaimRefreshIndex = self.WidgetBP.ListView_Sign:BP_GetSelectedItem() or -1
  self:UpdateInfo()
end

function c_UMG_GenericSignIn_Activity_Main:OnObtainItemsUIOpen()
  self.bWaitingObtainItemsUIOpen = false
end

return c_UMG_GenericSignIn_Activity_Main
