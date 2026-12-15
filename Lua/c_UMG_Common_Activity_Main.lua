local c_UMG_Common_Activity_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Activity_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RuleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RuleGamepTips = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TabBtnList = self.WidgetBP.Left_ListView_List_Item
  self.TabBtnListItemBind = {}
  self.ActivityMain = self.ParentSubModule:GetActivityMainSystem()
  self.ActivityCenter = self.ParentSubModule:GetActivityCenterSystem()
  self.AttachedUISubModules = {}
  self.bSelectLimitTime = false
  self.LimitTimeActivityList = {}
  self.UnLimitTimeActivityList = {}
  self:InitTabBtnListDelegates()
end

function c_UMG_Common_Activity_Main:OnUnInitialize()
  self.LimitTimeActivityList = {}
  self.UnLimitTimeActivityList = {}
  self.AttachedUISubModules = {}
  self:UnInitTabBtnListDelegates()
end

function c_UMG_Common_Activity_Main:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:InitActivityList()
  self:InitTabBtnListContent()
  if self.WidgetBP.Panel_Prompt then
    self.WidgetBP.Panel_Prompt:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Rule", 1030000203)
  self:SetWidgetLuaBindingLocalizedText("Title", 1010100004)
  self:InitRuleBtn()
end

function c_UMG_Common_Activity_Main:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
  self:UnInitRuleBtn()
  self.LimitTimeActivityList = {}
  self.UnLimitTimeActivityList = {}
  self.AttachedUISubModules = {}
end

function c_UMG_Common_Activity_Main:OnTabBtnListEntryInitialized(DelegateID, Index, Widget)
  local TabIndex = Index + 1
  local ActivityData = self.LimitTimeActivityList[TabIndex]
  Widget.CanvasPanel_Item:SetRenderOpacity(0)
  Widget.SPTex_Tab_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ActivityData.Name))
  Widget.Panel_Prompt:SetVisibility(UE.ESlateVisibility.Hidden)
  self:BindTabBtnListItemEvent(TabIndex, Widget)
  local StartUpArgs = self.ActivityMain:GetStartUpArgs()
  local StartUpIndex = StartUpArgs and StartUpArgs.ActivityIndex or 1
  Widget:StopAnimation(Widget.Common_In)
  if TabIndex == StartUpIndex then
    Widget:PlayAnimation(Widget.Select_In)
  else
    Widget:PlayAnimation(Widget.Common_In)
  end
  if ActivityData.BGPath then
    _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(ActivityData.BGPath, self, self.OnLoadTabIcon, Widget)
  end
end

function c_UMG_Common_Activity_Main:OnTabBtnListEntryReleased()
  local num = self.TabBtnList:GetListItems()
  for i = 1, num do
    local Widget = self.TabBtnList:GetEntryWidgetFromItem(i - 1)
    if not Widget and self.TabBtnListItemBind[i] then
      self:ClearTabBtnListItemBind(i)
    end
  end
end

function c_UMG_Common_Activity_Main:OnTabBtnListEntryInitFinished()
  self.ActivityMain:UpdateActivityListRedDot()
  local StartUpArgs = self.ActivityMain:GetStartUpArgs()
  self:ShowActivityByIndex(StartUpArgs.ActivityIndex, StartUpArgs.bLimitTime)
  self:UpdateSelectedState()
end

function c_UMG_Common_Activity_Main:OnTabBtnClicked(DelegateID, Index)
  self:ClickTabBtn(Index)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    self:ShowActivityByIndex(Index, self.bSelectLimitTime)
  end
end

function c_UMG_Common_Activity_Main:OnTabBtnHover(DelegateID, Index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self:ShowActivityByIndex(Index, self.bSelectLimitTime)
  end
end

function c_UMG_Common_Activity_Main:OnLoadTabIcon(Image, Widget)
  Widget.Img_Tab_Icon:SetBrushFromTexture(Image)
end

function c_UMG_Common_Activity_Main:Close_Btn_OnClicked()
  self.ActivityMain:TryExitSystem()
end

function c_UMG_Common_Activity_Main:Info_Btn_OnClicked()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  local FeatureKey = self.ActivityMain:GetSelectActivityInfoFeatureKey()
end

function c_UMG_Common_Activity_Main:ClearAllTabBtnListItemBind()
  if not type(self.TabBtnListItemBind) == "table" then
    return
  end
  for Index, Bind in pairs(self.TabBtnListItemBind) do
    self:ClearTabBtnListItemBind(Index)
  end
end

function c_UMG_Common_Activity_Main:OnActivityListUpdate()
  if not self.bIsShow then
    return
  end
  self:ClearAllTabBtnListItemBind()
  self:InitActivityList()
  self:InitTabBtnListContent()
end

function c_UMG_Common_Activity_Main:OnActivityUnlockResult(ActivityID, bSucceed)
  if not self.bIsShow then
    return
  end
end

function c_UMG_Common_Activity_Main:InitActivityList()
  self.LimitTimeActivityList = self.ActivityCenter:GetLimitTimeActivityList()
  self.UnLimitTimeActivityList = self.ActivityCenter:GetUnlimitTimeActivityList()
end

function c_UMG_Common_Activity_Main:InitTabBtnListContent()
  self.TabBtnList:BP_SetListItems(#self.LimitTimeActivityList)
end

function c_UMG_Common_Activity_Main:AddActivityWidgetToPanelContent(SystemFunctionType, ActivityDetailUIController, bSetNowChild)
  SystemFunctionType = SystemFunctionType or 0
  if ActivityDetailUIController then
    local OverlaySlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.Panel_Content, self.WidgetBP, self.ControllerID, ActivityDetailUIController.WidgetBP, ActivityDetailUIController.ControllerID)
    if OverlaySlot then
      OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
      OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    end
    self:SetNowChild(ActivityDetailUIController)
    self.AttachedUISubModules[SystemFunctionType] = true
  else
    _SP.Logger.LogError(string.format("c_UMG_Common_Activity_Main:AddActivityWidgetToPanelContent ActivityDetailUIController is nil!!! SystemFunctionType:%d", SystemFunctionType))
  end
end

function c_UMG_Common_Activity_Main:InitTabBtnListDelegates()
  self.TabBtnListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabBtnList.BP_OnEntryInitialized, self, self.OnTabBtnListEntryInitialized)
  self.TabBtnListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabBtnList.BP_OnEntryReleased, self, self.OnTabBtnListEntryReleased)
  self.TabBtnListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabBtnList.BP_OnListInitFinished, self, self.OnTabBtnListEntryInitFinished)
  self.ActivityMain:RegisterTabBtnRedDotUpdateDelegate(self, self.UpdateTabBtnRedDot)
end

function c_UMG_Common_Activity_Main:UnInitTabBtnListDelegates()
  if self.TabBtnListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabBtnListInitHandle)
    self.TabBtnListInitHandle = nil
  end
  if self.TabBtnListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabBtnListReleaseHandle)
    self.TabBtnListReleaseHandle = nil
  end
end

function c_UMG_Common_Activity_Main:BindTabBtnListItemEvent(Index, Widget)
  self:ClearTabBtnListItemBind(Index)
  if not self.TabBtnListItemBind[Index] then
    self.TabBtnListItemBind[Index] = {}
  end
  self.TabBtnListItemBind[Index] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabBtnClicked, Index),
    OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnTabBtnHover, Index),
    OnIconLoaded = _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(self.ControllerID, self.LimitTimeActivityList[Index].BGPath, self, self.OnLoadTabIcon, Widget)
  }
end

function c_UMG_Common_Activity_Main:ClearTabBtnListItemBind(Index)
  local TabBtnListItemEvent = self.TabBtnListItemBind[Index]
  if _SP.SPUtil.CountTableNum(TabBtnListItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabBtnListItemEvent.OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabBtnListItemEvent.OnHovered)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.TabBtnListItemBind[Index].OnIconLoaded)
  end
  self.TabBtnListItemBind[Index] = nil
end

function c_UMG_Common_Activity_Main:ClickTabBtn(Index, bLimitTime)
  local _, CurrIndex, _ = self.ActivityMain:GetSelectActivityIndex()
  if self.IsUseNavigation and self.ChildLuaObject and self.ChildLuaObject.OnNextNavigationFocus then
    self.ChildLuaObject:OnNextNavigationFocus()
    self.IsNavigationInChild = true
  end
end

function c_UMG_Common_Activity_Main:ShowActivityByIndex(Index, bLimitTime)
  local _, CurrIndex, CurrLimitTime = self.ActivityMain:GetSelectActivityIndex()
  if CurrIndex == Index and CurrLimitTime == bLimitTime then
    return
  end
  self.bSelectLimitTime = bLimitTime or false
  self.ActivityMain:SetSelectActivityIndex(Index, self.bSelectLimitTime)
  self.ActivityMain:ProcessTabClicked()
  self:UpdateSelectedState()
end

function c_UMG_Common_Activity_Main:InitSetNextNavigationTo()
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Left_ListView_List_Item, (self.ActivityMain.SelectActivityIndex or 1) - 1)
end

function c_UMG_Common_Activity_Main:UpdateSelectedState()
  local PreActivityIndex, CurrActivityIndex, bSelectLimitTime = self.ActivityMain:GetSelectActivityIndex()
  local PreWidget = self.TabBtnList:GetEntryWidgetFromItem(PreActivityIndex - 1)
  local CurrWidget = self.TabBtnList:GetEntryWidgetFromItem(CurrActivityIndex - 1)
  if PreWidget then
    PreWidget:PlayAnimation(PreWidget.Select_Out)
  end
  if CurrWidget then
    if PreWidget then
      CurrWidget:PlayAnimation(CurrWidget.Select)
    else
      local CurrentDisplayActivityList = bSelectLimitTime and self.LimitTimeActivityList or self.UnLimitTimeActivityList
      for Index, ActivityData in ipairs(CurrentDisplayActivityList) do
        if Index ~= CurrActivityIndex then
          local TabBtnWidget = self.TabBtnList:GetEntryWidgetFromItem(Index - 1)
          if TabBtnWidget then
            TabBtnWidget:PlayAnimation(TabBtnWidget.Select_Out)
          end
        end
      end
      CurrWidget:PlayAnimation(CurrWidget.Select_In)
      CurrWidget:PlayAnimation(CurrWidget.Select)
    end
  end
end

function c_UMG_Common_Activity_Main:UpdateTabBtnRedDot(Index, HasRedDot)
  local BtnWidget = self.TabBtnList:GetEntryWidgetFromItem(Index - 1)
  local RedDotVisibility = HasRedDot and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed
  if BtnWidget then
    BtnWidget.Panel_Prompt:SetVisibility(RedDotVisibility)
  end
end

function c_UMG_Common_Activity_Main:InitRuleBtn()
  self.WidgetBP.UMG_Common_Info_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("RuleText", 1030000203)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("RuleGamepTips", 1010900100)
  self.RuleBtnClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Info_Btn.Btn_Info_Cilck.OnClicked, self, self.Info_Btn_OnClicked)
end

function c_UMG_Common_Activity_Main:UnInitRuleBtn()
  self.WidgetBP.UMG_Common_Info_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.RuleBtnClickBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RuleBtnClickBind)
  end
  self.RuleBtnClickBind = nil
end

function c_UMG_Common_Activity_Main:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.IsUseNavigation = true
    self.IsNavigationInChild = false
    self.WidgetBP.UMG_Common_Info_Btn.WidgetSwitcher_IconState:SetActiveWidgetIndex(1)
    _SP.UIManager:ResetCurrentNavigationView()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Left_ListView_List_Item, (self.ActivityMain.SelectActivityIndex or 1) - 1)
  elseif 1 == InputDeviceType then
    self.IsUseNavigation = false
    self.WidgetBP.UMG_Common_Info_Btn.WidgetSwitcher_IconState:SetActiveWidgetIndex(0)
  end
end

function c_UMG_Common_Activity_Main:SetNowChild(InChildLuaObject)
  self.ChildLuaObject = InChildLuaObject
end

function c_UMG_Common_Activity_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      if self.IsNavigationInChild then
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Left_ListView_List_Item, (self.ActivityMain.SelectActivityIndex or 1) - 1)
        self.IsNavigationInChild = false
      else
        self:Close_Btn_OnClicked()
      end
      return true
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
    self:Info_Btn_OnClicked()
    return true
  end
  return false
end

return c_UMG_Common_Activity_Main
