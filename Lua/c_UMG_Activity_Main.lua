local c_UMG_Activity_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ActivitySystem = self:GetSubModuleSystem("ActivityUI_Main")
  self.ActivityModule = self:GetOtherSubModule("Activity")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.CommonTop = self.ViewModel:GetWidgetLuaObject("UMG_Common_Top")
  self.CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  self.TabRedDotHandles = {}
  self.LimitTimeActivityList = {}
  self.UnLimitTimeActivityList = {}
  self.bLeftSwitch = false
  self.ImgTable = {}
  self.TabClickBind = {}
  self.TabSelectIdx = 1
end

function c_UMG_Activity_Main:OnUnInitialize()
  self:RemoveActivityDetailCurrencyFocusObserver()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:UnRegisterAllTabRedDot()
  self.CommonTop = nil
  self.CurrencyController = nil
end

function c_UMG_Activity_Main:OnShow()
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_L_Txt_Key_Text", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Txt_Title_Text", 1030000248)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Txt_Title_R_Text", 1030000249)
  self.CommonTop:SetCommonTitle(nil, nil, 1010100004)
  self.CommonTop:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  self.CurrencyController:SetFeatureKey(nil)
  self.CurrencyController:SetCurrencyInfoList({})
  self.TabSelectIdx = 0
  self:InitTabBtnListDelegates()
  self:UpdateActivityListData(false, false)
  self.ActivitySystem:ResumeDeferredActivityDetail()
  self.ActivitySystem:TriggerMainExposureTrack()
  self.LastInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_Activity_Main:OnHidden()
  self:RemoveActivityDetailCurrencyFocusObserver()
  self.ActivitySystem:CancelActivityPreparation()
  if self.ActivityPreparationChangedUIHandle ~= nil then
    self.ActivitySystem.OnActivityPreparationChangedUIDelegate:UnRegister(self.ActivityPreparationChangedUIHandle)
    self.ActivityPreparationChangedUIHandle = nil
  end
  if nil ~= self.ActivitySelectionCommittedUIHandle then
    self.ActivitySystem.OnActivitySelectionCommittedUIDelegate:UnRegister(self.ActivitySelectionCommittedUIHandle)
    self.ActivitySelectionCommittedUIHandle = nil
  end
  self.WidgetBP.Left_ListView_List_Item:BP_SetListItems(0)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ActivityListInitHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ActivityListReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ActivityListFinishHandle)
  if nil ~= self.ActivityListUpdateUIHandle then
    self.ActivitySystem:UnRegisterActivityListUpdateUIDelegate(self.ActivityListUpdateUIHandle)
    self.ActivityListUpdateUIHandle = nil
  end
  self.ActivityModule:UnRegisterOtherActivitySystemActiveDelegate(self.OtherSystemActiveHandle)
  self.ActivityModule:UnRegisterActivityExpiredDelegate(self.ActivityExpiredHandle)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.LastInputDeviceType = nil
  self:ClearTabClickBind()
  self:UnRegisterAllTabRedDot()
end

function c_UMG_Activity_Main:ClearTabClickBind()
  for _, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind = {}
end

function c_UMG_Activity_Main:UpdateActivityListData(bResetList, bRequestActivityList)
  if bRequestActivityList and self.ActivityModule ~= nil then
    self.ActivityModule:RequestActivityList()
  end
  self.LimitTimeActivityList = self.ActivityModule:GetLimitTimeActivityList()
  self.UnLimitTimeActivityList = self.ActivityModule:GetUnlimitTimeActivityList()
  self.AllActivityList = self.ActivityModule:GetAllActivityList()
  local LimitTableCount = _SP.CountOfTableValue(self.LimitTimeActivityList)
  local UnLimitTableCount = _SP.CountOfTableValue(self.UnLimitTimeActivityList)
  local AllActivityCount = _SP.CountOfTableValue(self.AllActivityList)
  local bShowSwitchBtn = LimitTableCount > 0 and UnLimitTableCount > 0
  local bHasActivity = AllActivityCount > 0
  self.WidgetBinding.SW_MainPanel_ActiveWidgetIndex = bHasActivity and 1 or 0
  self.WidgetBinding.TabSwitch_Visibility = bShowSwitchBtn and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_List_Visibility = bHasActivity and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local StartUpArgs = self.ActivitySystem:GetStartUpArgs() or {}
  local bLimitTime = StartUpArgs.bLimitTime
  if self.ActivitySystem.SelectActivityID > 0 then
    bLimitTime = self.ActivitySystem.bSelectLimitTime
  end
  local ListNum = bLimitTime and _SP.CountOfTableValue(self.LimitTimeActivityList) or _SP.CountOfTableValue(self.UnLimitTimeActivityList)
  self:SwitchTabListAnim(bLimitTime)
  self.TabSelectIdx = self.ActivitySystem.SelectActivityIndex or 0
  self.bLeftSwitch = bLimitTime
  self._bSelectDefaultAfterListInit = true
  if bResetList then
    self.WidgetBP.Left_ListView_List_Item:BP_ResetItems(ListNum)
  else
    self.WidgetBP.Left_ListView_List_Item:BP_SetListItems(ListNum)
  end
  if self.TabSelectIdx > 0 then
    self.WidgetBP.Left_ListView_List_Item:BP_SetSelectedItem(self.TabSelectIdx - 1)
  else
    self.WidgetBP.Left_ListView_List_Item:BP_ClearSelection()
  end
  self:UpdateRedDotIndicator()
end

function c_UMG_Activity_Main:OnInputDeviceChanged(DeviceType)
  if 2 == self.LastInputDeviceType and 1 == DeviceType then
    local CurWidget = self.WidgetBP.Left_ListView_List_Item:GetEntryWidgetFromItem(self.TabSelectIdx - 1)
    if nil ~= CurWidget then
      CurWidget:PlayAnimation(CurWidget.Select_In)
      CurWidget.bSelect = true
      CurWidget.Switch_Txt_Color:SetActiveWidgetIndex(1)
    end
  end
  self.LastInputDeviceType = DeviceType
end

function c_UMG_Activity_Main:OnActivityListUpdate()
  if not self.bIsShow then
    return
  end
  self:ClearTabClickBind()
  self:UpdateActivityListData(true, false)
end

function c_UMG_Activity_Main:_SetActivityTabName(Widget, ActivityData)
  local ActivityName = _SP.MultiLanguageManager:GetLanguageTransData(ActivityData.Name)
  Widget.SPTex_Tab_Title_Back:SetText(ActivityName)
  Widget.SPTex_Tab_Title_White:SetText(ActivityName)
end

function c_UMG_Activity_Main:InitTabBtnListDelegates()
  self.ActivityListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Left_ListView_List_Item.BP_OnEntryInitialized, self, self.OnActivityListInitialized)
  self.ActivityListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Left_ListView_List_Item.BP_OnEntryReleased, self, self.OnActivityListReleased)
  self.ActivityListFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Left_ListView_List_Item.BP_OnListInitFinished, self, self.OnActivityListInitFinished)
  self.OtherSystemActiveHandle = self.ActivityModule:RegisterOtherActivitySystemActiveDelegate(self, self.AddActivityWidgetToPanelContent)
  self.ActivityExpiredHandle = self.ActivityModule:RegisterActivityExpiredDelegate(self, self.OnActivityExpired)
  self.ActivityListUpdateUIHandle = self.ActivitySystem:RegisterActivityListUpdateUIDelegate(self, self.OnActivityListUpdate)
  self.ActivityPreparationChangedUIHandle = self.ActivitySystem.OnActivityPreparationChangedUIDelegate:Register(self, self.SetActivityListNavigationLocked)
  self.ActivitySelectionCommittedUIHandle = self.ActivitySystem.OnActivitySelectionCommittedUIDelegate:Register(self, self.CommitActivitySelection)
end

function c_UMG_Activity_Main:OnActivityListInitialized(DelegateID, Index, Widget)
  local ItemIdx = Index + 1
  local CurrentTabData = self.bLeftSwitch and self.LimitTimeActivityList[ItemIdx] or self.UnLimitTimeActivityList[ItemIdx]
  if nil == CurrentTabData then
    return
  end
  local bSelect = self.TabSelectIdx == ItemIdx
  local Vis_Check = CurrentTabData.ActivityState == _SP.MsgEnum.EnmActivityState.ENM_ACTIVITY_STATE_COMPLETED and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_Select = bSelect and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local SelectScale = bSelect and UE.FVector2D(1.08, 1.08) or UE.FVector2D(1, 1)
  local SelectOpacity = bSelect and 1 or 0
  local UnselectOpacity = bSelect and 0 or 1
  if CurrentTabData.BGPath and CurrentTabData.BGPath ~= "" then
    self.IconLoader:LoadIcon(CurrentTabData.BGPath, self, self.OnLoadIcon, Index)
  end
  Widget.Panel_Check:SetVisibility(Vis_Check)
  self:_SetActivityTabName(Widget, CurrentTabData)
  Widget.bSelect = bSelect
  Widget.Switch_Txt_Color:SetActiveWidgetIndex(SelectOpacity)
  Widget.CanvasPanel_Item:SetRenderScale(SelectScale)
  Widget.Img_Tab_Icon_Mask:SetRenderOpacity(UnselectOpacity)
  Widget.Img_Tab_Line_Hover:SetRenderOpacity(0)
  Widget.Img_Tab_Icon_Select_Mask:SetRenderOpacity(SelectOpacity)
  Widget.Img_Tab_Line_Select:SetRenderOpacity(SelectOpacity)
  Widget.Img_Tab_Line_Select_Liquid:SetRenderOpacity(SelectOpacity)
  Widget.Img_Tab_Line_Select_Pic:SetRenderOpacity(SelectOpacity)
  if self.TabClickBind[ItemIdx] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickBind[ItemIdx])
  end
  self.TabClickBind[ItemIdx] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabBtnClicked, ItemIdx)
  self:RegisterTabRedDot(ItemIdx, Widget, CurrentTabData.ActivityID)
end

function c_UMG_Activity_Main:OnLoadIcon(Texture, Index)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.Left_ListView_List_Item:GetEntryWidgetFromItem(Index)
  if not Widget then
    return
  end
  Widget.Img_Tab_Icon:SetBrushFromTexture(Texture)
end

function c_UMG_Activity_Main:OnActivityListReleased(DelegateID, Index, Widget)
  if nil == Index then
    return
  end
  local ItemIdx = Index + 1
  local ClickBind = self.TabClickBind[ItemIdx]
  if nil ~= ClickBind then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ClickBind)
    self.TabClickBind[ItemIdx] = nil
  end
  self:UnRegisterTabRedDot(ItemIdx)
end

function c_UMG_Activity_Main:OnActivityListInitFinished()
  if self.TabSelectIdx > 0 then
    self.WidgetBP.Left_ListView_List_Item:BP_ScrollItemIntoView(self.TabSelectIdx - 1)
  end
  if self._bSelectDefaultAfterListInit then
    self._bSelectDefaultAfterListInit = false
    local StartUpArgs = self.ActivitySystem:GetStartUpArgs() or {}
    local TargetList = StartUpArgs.bLimitTime and self.LimitTimeActivityList or self.UnLimitTimeActivityList
    local TargetIndex = StartUpArgs.ActivityIndex or 1
    local Target = TargetList[TargetIndex]
    if Target then
      self.ActivitySystem:SetSelectActivityID(Target.ActivityID, TargetIndex, nil, StartUpArgs.bLimitTime)
    end
  end
  self:UpdateRedDotIndicator()
end

function c_UMG_Activity_Main:OnTabBtnClicked(DelegateID, Index)
  if self._bSelectDefaultAfterListInit then
    return
  end
  local currentList = self.bLeftSwitch and self.LimitTimeActivityList or self.UnLimitTimeActivityList
  local ActivityData = currentList[Index]
  local ActivityID = tonumber(ActivityData and ActivityData.ActivityID) or 0
  if ActivityID > 0 and ActivityData.ActivityType ~= nil then
    self.ActivitySystem:TrackDataReport_Activity_ActivityExposure({
      activity_type = ActivityData.ActivityType,
      activity_id = ActivityID,
      exposure_scene = self.ParentSubModule.SubModuleConfig.TrackExposureScene.ActivityPage,
      red_dot = self:_GetActivityRedDotState(ActivityID)
    })
  end
  if self.TabSelectIdx == Index then
    return
  end
  self:_TrackButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.ActivityTab, Index)
  if nil == ActivityData then
    return
  end
  if self.ActivitySystem:SetSelectActivityID(ActivityData.ActivityID, Index, nil, self.bLeftSwitch) and self.ActivitySystem:IsActivityPageOperationBlocked() and _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetActivityListNavigationLocked(true, Index - 1)
  end
end

function c_UMG_Activity_Main:SetActivityListNavigationLocked(bLocked, FocusIndex)
  local LeftView = self.WidgetBP.Left_ListView_List_Item
  if not bLocked then
    LeftView:UnlockListNavigation()
    return
  end
  if nil == FocusIndex then
    local NavigationManager = _SP.UIManager.UIManager and _SP.UIManager.UIManager.NavigationManager
    local FocusWidget = NavigationManager and NavigationManager:GetCurrentFocusWidget()
    while FocusWidget do
      if FocusWidget:IsA(UE.UUserWidget.StaticClass()) then
        local Index = LeftView:GetWidgetIndex(FocusWidget)
        if Index >= 0 then
          FocusIndex = Index
          break
        end
      end
      FocusWidget = FocusWidget:GetOuter()
    end
  end
  FocusIndex = FocusIndex or math.max(self.TabSelectIdx - 1, 0)
  LeftView:LockListNavigation(FocusIndex, FocusIndex)
end

function c_UMG_Activity_Main:CommitActivitySelection()
  if not self.bIsShow then
    return
  end
  local Index = self.ActivitySystem.SelectActivityIndex
  local bLimitTime = self.ActivitySystem.bSelectLimitTime
  local LeftView = self.WidgetBP.Left_ListView_List_Item
  if self.bLeftSwitch ~= bLimitTime then
    self:ClearTabClickBind()
    self:UnRegisterAllTabRedDot()
    self.bLeftSwitch = bLimitTime
    self.TabSelectIdx = Index
    self._bSelectDefaultAfterListInit = false
    local CurrentList = bLimitTime and self.LimitTimeActivityList or self.UnLimitTimeActivityList
    LeftView:BP_ResetItems(#CurrentList)
    self:SwitchTabListAnim(bLimitTime)
  else
    local PreWidget = LeftView:GetEntryWidgetFromItem(self.TabSelectIdx - 1)
    local CurWidget = LeftView:GetEntryWidgetFromItem(Index - 1)
    if PreWidget and self.TabSelectIdx ~= Index then
      PreWidget:StopAnimation(PreWidget.Select_In)
      PreWidget:PlayAnimation(PreWidget.Select_Out)
      PreWidget.bSelect = false
      PreWidget.Switch_Txt_Color:SetActiveWidgetIndex(0)
    end
    if CurWidget then
      CurWidget:StopAnimation(CurWidget.Select_Out)
      CurWidget:PlayAnimation(CurWidget.Select_In)
      CurWidget.bSelect = true
      CurWidget.Switch_Txt_Color:SetActiveWidgetIndex(1)
    end
    self.TabSelectIdx = Index
  end
  LeftView:BP_SetSelectedItem(Index - 1)
  LeftView:BP_ScrollItemIntoView(Index - 1)
  self:OnShowCurrencyWidget()
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ActivityCenter_Tab_New, {
      self.ActivitySystem.SelectActivityID
    })
  end
  self:UpdateRedDotIndicator()
end

function c_UMG_Activity_Main:SwitchTabList(bLeft)
  if self.bLeftSwitch == bLeft then
    return
  end
  local Target = (bLeft and self.LimitTimeActivityList or self.UnLimitTimeActivityList)[1]
  if Target then
    self.ActivitySystem:SetSelectActivityID(Target.ActivityID, 1, nil, bLeft)
  end
end

function c_UMG_Activity_Main:SwitchTabListAnim(bLeft)
  if bLeft then
    self.WidgetBP.TabSwitch:PlayAnimationReverse(self.WidgetBP.TabSwitch.Switch)
  else
    self.WidgetBP.TabSwitch:PlayAnimation(self.WidgetBP.TabSwitch.Switch)
  end
end

function c_UMG_Activity_Main:AddActivityWidgetToPanelContent(SystemFunctionType, ActivityDetailUIController, bCanNotFocus)
  SystemFunctionType = SystemFunctionType or 0
  if not ActivityDetailUIController then
    _SP.Logger.LogError(string.format("c_UMG_Common_Activity_Main:AddActivityWidgetToPanelContent ActivityDetailUIController is nil!!! SystemFunctionType:%d", SystemFunctionType))
    return
  end
  self.ActivitySystem:MountAndCommitActivityDetail(ActivityDetailUIController, true == bCanNotFocus)
end

function c_UMG_Activity_Main:MountActivityDetail(Detail, bCanNotFocus)
  local Slot = self.WidgetBP.Slot_ActivityContent
  local Widget = Detail.WidgetBP
  if not Slot or not Widget then
    return false
  end
  if Widget:GetParent() ~= Slot then
    Slot:ClearChildren()
    _SP.UIUtil.AddChildToPanel(Slot, self.WidgetBP, self.ControllerID, Widget, Detail.ControllerID)
    if Widget:GetParent() ~= Slot then
      return false
    end
  end
  if Detail.bIsShow then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, bCanNotFocus and 1 or 0, false, false, false, true)
  end
  return true
end

function c_UMG_Activity_Main:OnActivityExpired(ActivityID, bFromServerUpdate)
  local SelectActivityData = self.ActivitySystem:GetSelectActivityData()
  if not bFromServerUpdate then
    self.ActivitySystem:OnActivityListUpdate()
    self.ActivityModule:RequestActivityList()
  end
  if SelectActivityData and SelectActivityData.ActivityID == ActivityID then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil == PopupModule then
      return
    end
    local Popup = PopupModule:GetSubModuleSystem("PopupSystem")
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    args.content = _SP.MultiLanguageManager:GetLanguageTransData(1030000302)
    args.confirmCallBack = self.OnConfirmClick
    args.luaObject = self
    if nil ~= Popup then
      Popup:OnOpenDialog(args)
    end
  end
end

function c_UMG_Activity_Main:AddActivityDetailCurrencyFocusObserver(...)
  if not self.bIsShow or self.bActivityDetailCurrencyFocusObserverAdded then
    return
  end
  local CurrencyWidget = self:GetCurrencyWidgetBP()
  local ObserverWidgets = {
    ...
  }
  if not CurrencyWidget or 0 == #ObserverWidgets then
    return
  end
  _SP.UIManager:AddSelfFocusObserverView(CurrencyWidget, table.unpack(ObserverWidgets))
  self.ActivityDetailCurrencyFocusObserverCurrencyWidget = CurrencyWidget
  self.ActivityDetailCurrencyFocusObserverWidgets = ObserverWidgets
  self.bActivityDetailCurrencyFocusObserverAdded = true
end

function c_UMG_Activity_Main:RemoveActivityDetailCurrencyFocusObserver()
  if not self.bActivityDetailCurrencyFocusObserverAdded then
    return
  end
  local CurrencyWidget = self.ActivityDetailCurrencyFocusObserverCurrencyWidget
  local ObserverWidgets = self.ActivityDetailCurrencyFocusObserverWidgets
  if CurrencyWidget and ObserverWidgets then
    _SP.UIManager:RemoveSelfFocusObserverView(CurrencyWidget, table.unpack(ObserverWidgets))
  end
  self.ActivityDetailCurrencyFocusObserverCurrencyWidget = nil
  self.ActivityDetailCurrencyFocusObserverWidgets = nil
  self.bActivityDetailCurrencyFocusObserverAdded = false
end

function c_UMG_Activity_Main:OnShowCurrencyWidget()
  local SelectActivityData = self.ActivitySystem:GetSelectActivityData()
  local FeatureKey = SelectActivityData and 0 ~= SelectActivityData.FeatureInfoID and SelectActivityData.FeatureKey ~= "" and SelectActivityData.FeatureKey or nil
  self.CurrencyController:SetFeatureKey(FeatureKey)
  local CurrencyInfoList = {}
  local CurrencyTypeList = SelectActivityData and SelectActivityData.CurrencyList or {}
  local CurrencyAddItemIDs = self.ParentSubModule.SubModuleConfig.CurrencyAddItemIDs
  for Index, Currency in ipairs(CurrencyTypeList) do
    local ItemID = Currency.ItemID
    local CurrencyInfo = {ItemID = ItemID}
    if ItemID == CurrencyAddItemIDs.PaidDiamond or ItemID == CurrencyAddItemIDs.BlindBoxCoin then
      CurrencyInfo.bShowAddButton = true
      CurrencyInfo.LuaObject = self.ActivitySystem
      CurrencyInfo.ButtonCallback = self.ActivitySystem.OnCurrencyAddClicked
      CurrencyInfo.ButtonCallbackParam = {
        ItemID,
        SelectActivityData.ActivityID
      }
    end
    CurrencyInfoList[Index] = CurrencyInfo
  end
  self.CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_Activity_Main:GetCurrencyWidgetBP()
  return self.CurrencyController.WidgetBP
end

function c_UMG_Activity_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:_TrackButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.ClickExit, self.TabSelectIdx)
  self.ActivitySystem:MarkExitTracked()
  self.ActivitySystem:TryExitSystem()
end

function c_UMG_Activity_Main:BindEvent_TabSwitch_Btn_ClickArea_OnClicked()
  if self.bLeftSwitch then
    self:_TrackButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.NormalTab, self.TabSelectIdx)
    self:SwitchTabList(false)
  else
    self:_TrackButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.LimitTab, self.TabSelectIdx)
    self:SwitchTabList(true)
  end
end

function c_UMG_Activity_Main:_GetActivityRedDotState(ActivityID)
  local TrackRedDot = self.ParentSubModule.SubModuleConfig.TrackRedDot
  if not (self.RedDotUIModule and ActivityID) or 0 == ActivityID then
    return TrackRedDot.None
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local bActive = self.RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_Normal, ActivityID) or self.RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_New, ActivityID) or self.RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_Normal_Client, ActivityID)
  return bActive and TrackRedDot.Has or TrackRedDot.None
end

function c_UMG_Activity_Main:_TrackButtonClick(ButtonName, Index)
  Index = Index or self.TabSelectIdx
  local currentList = self.bLeftSwitch and self.LimitTimeActivityList or self.UnLimitTimeActivityList
  local ActivityData = currentList[Index]
  local ActivityID = ActivityData and ActivityData.ActivityID or 0
  self.ActivitySystem:TrackDataReport_Activity_ActivityHomeClick({
    button_name = ButtonName,
    activity_id = ActivityID,
    activity_type = ActivityData and ActivityData.ActivityType or 0,
    red_dot = self:_GetActivityRedDotState(ActivityID),
    status = ActivityData and ActivityData.ActivityState or 0
  })
end

function c_UMG_Activity_Main:OnConfirmClick()
end

function c_UMG_Activity_Main:GetRedDotIndicatorController()
  if self.ViewModel == nil then
    return nil
  end
  local Widget = self.WidgetBP and self.WidgetBP.UMG_RedDotIndicator_Vertical
  if nil ~= Widget and self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  end
  return nil
end

function c_UMG_Activity_Main:UpdateRedDotIndicator()
  local Controller = self:GetRedDotIndicatorController()
  if nil == Controller then
    return
  end
  Controller.WidgetRedDotInfo = {}
  local CurrentList = self.bLeftSwitch and self.LimitTimeActivityList or self.UnLimitTimeActivityList
  if type(CurrentList) ~= "table" or #CurrentList <= 0 then
    Controller:CleanRedDot()
    return
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  for Index, ActivityData in ipairs(CurrentList) do
    local ActivityID = ActivityData and ActivityData.ActivityID
    if nil ~= ActivityID and 0 ~= ActivityID then
      local WidgetIndex = Index - 1
      Controller:AddEntryRedDotInfo(ConfigType.ActivityCenter_Tab_Normal, WidgetIndex, ActivityID)
      Controller:AddEntryRedDotInfo(ConfigType.ActivityCenter_Tab_New, WidgetIndex, ActivityID)
      Controller:AddEntryRedDotInfo(ConfigType.ActivityCenter_Tab_Normal_Client, WidgetIndex, ActivityID)
    end
  end
  Controller:UpdateRedDot()
end

function c_UMG_Activity_Main:RegisterTabRedDot(ItemIdx, Widget, ActivityID)
  if not (self.RedDotUIModule and Widget) or not ActivityID then
    return
  end
  local Container = Widget.UMG_Common_RedDot
  if not Container then
    return
  end
  self:UnRegisterTabRedDot(ItemIdx)
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  self.TabRedDotHandles[ItemIdx] = {
    Handle_Normal = self.RedDotUIModule:RegisterRedDotWidget(ConfigType.ActivityCenter_Tab_Normal, Container, ActivityID),
    Handle_New = self.RedDotUIModule:RegisterRedDotWidget(ConfigType.ActivityCenter_Tab_New, Container, ActivityID),
    Handle_NormalClient = self.RedDotUIModule:RegisterRedDotWidget(ConfigType.ActivityCenter_Tab_Normal_Client, Container, ActivityID)
  }
end

function c_UMG_Activity_Main:UnRegisterTabRedDot(ItemIdx)
  if not self.RedDotUIModule then
    return
  end
  local Handles = self.TabRedDotHandles[ItemIdx]
  if not Handles then
    return
  end
  if Handles.Handle_Normal then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Handles.Handle_Normal)
  end
  if Handles.Handle_New then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Handles.Handle_New)
  end
  if Handles.Handle_NormalClient then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Handles.Handle_NormalClient)
  end
  self.TabRedDotHandles[ItemIdx] = nil
end

function c_UMG_Activity_Main:UnRegisterAllTabRedDot()
  for ItemIdx in pairs(self.TabRedDotHandles) do
    self:UnRegisterTabRedDot(ItemIdx)
  end
  self.TabRedDotHandles = {}
end

return c_UMG_Activity_Main
