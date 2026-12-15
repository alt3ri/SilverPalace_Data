local c_UMG_AbyssEntranceUI_Entrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AbyssEntranceUI_Entrance:OnConstruct()
end

function c_UMG_AbyssEntranceUI_Entrance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Abyss_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Reward_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExchangeShop_Txt_ExchangeShop_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_StarReward_Txt_Total_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_StarReward_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_StarReward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExchangeShop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Reward_Txt_Abyss_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Btn_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AbyssEntranceUIMain = self:GetSubModuleSystem("AbyssEntranceUIMain")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RewardItemList = self.WidgetBP.List_StarReward.List_Reward
  self.RewardItemBindEvents = {}
  self.LevelEntranceList = self.WidgetBP.List_Level
  self.LevelEntranceBindEvents = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TitleRedDotRegisterID = nil
  self.RewardBtnRedDotRegisterID = nil
  self.RewardItemRedDotRegisterIDTable = {}
  self.CountdownTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CountdownTimer:Bind(self, self.UpdateCountdown)
  self.ECloseBtnType = {Close = 0, Return = 1}
  self:InitListHandle()
  self:RegisterDelegateEvent()
end

function c_UMG_AbyssEntranceUI_Entrance:OnUnInitialize()
  self:_UnRegisterRedDotWidget()
  if self.CountdownTimer then
    self.CountdownTimer:UnBind()
    self.CountdownTimer = nil
  end
  self:UnInitListHandle()
  self:UnBindRewardItemEvents()
  self:UnBindEntranceEvents()
  self:UnRegisterDelegateEvent()
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnShow()
  self:InitSwitchBtnState()
  self:RefreshUI()
  self:InitDeviceHandle()
  self:JumpToLatestUnlockLevel()
  self:_RegisterRedDotWidget()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.CountdownTimer:Reset()
  self.CountdownTimer:Start(false, 0.1)
end

function c_UMG_AbyssEntranceUI_Entrance:OnHidden()
  self:UnInitDeviceHandle()
  self:_UnRegisterRedDotWidget()
  self.CountdownTimer:Pause()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnCoreTick(DeltaTime)
  if self.CountdownTimer then
    self.CountdownTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:InitListHandle()
  self.RewardItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardItemList.BP_OnEntryInitialized, self, self.OnRewardItemListInitialized)
  self.RewardItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardItemList.BP_OnEntryReleased, self, self.OnRewardItemListReleased)
  self.LevelEntranceListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.LevelEntranceList.BP_OnEntryInitialized, self, self.OnLevelEntranceListInitialized)
  self.LevelEntranceListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.LevelEntranceList.BP_OnEntryReleased, self, self.OnLevelEntranceListReleased)
end

function c_UMG_AbyssEntranceUI_Entrance:UnInitListHandle()
  if self.RewardItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemListInitHandle)
    self.RewardItemListInitHandle = nil
  end
  if self.RewardItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemListReleaseHandle)
    self.RewardItemListReleaseHandle = nil
  end
  if self.LevelEntranceListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LevelEntranceListInitHandle)
    self.LevelEntranceListInitHandle = nil
  end
  if self.LevelEntranceListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LevelEntranceListReleaseHandle)
    self.LevelEntranceListReleaseHandle = nil
  end
end

function c_UMG_AbyssEntranceUI_Entrance:RegisterDelegateEvent()
  self.AbyssEntranceDataUpdateDelegateID = self.AbyssEntranceUIMain:RegisterAbyssEntranceDataUpdateDelegate(self, self.RefreshUI)
  self.OnSystemFunctionActiveDelegateID = _SP.SystemFunctionController:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
  
  function self.OpacityCallbackWrapper(ContextWidget, Opacity)
    self:OnTitleRenderOpacityChanged(Opacity)
  end
  
  self.WidgetBP.Title.ED_VerticalBox_RenderOpacity:Add(self.WidgetBP.Title, self.OpacityCallbackWrapper)
end

function c_UMG_AbyssEntranceUI_Entrance:UnRegisterDelegateEvent()
  if self.AbyssEntranceDataUpdateDelegateID then
    self.AbyssEntranceUIMain:UnregisterAbyssEntranceDataUpdateDelegate(self.AbyssEntranceDataUpdateDelegateID)
    self.AbyssEntranceDataUpdateDelegateID = nil
  end
  if self.OnSystemFunctionActiveDelegateID then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionActive(self.OnSystemFunctionActiveDelegateID)
    self.OnSystemFunctionActiveDelegateID = nil
  end
  if self.OpacityCallbackWrapper then
    self.WidgetBP.Title.ED_VerticalBox_RenderOpacity:Remove(self.WidgetBP.Title, self.OpacityCallbackWrapper)
    self.OpacityCallbackWrapper = nil
  end
end

function c_UMG_AbyssEntranceUI_Entrance:InitDeviceHandle()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_AbyssEntranceUI_Entrance:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnInputDeviceChanged(DeviceType)
  self:RefreshRewardItemList()
end

function c_UMG_AbyssEntranceUI_Entrance:OnSystemFunctionActive(FunctionType, IsActive, Params)
  if FunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.CommonPropsTips and false == IsActive and self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup.Type == self.ECloseBtnType.Return then
    _SP.UIManager:SwitchFocus(self.WidgetBP.List_StarReward)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:InitSwitchBtnState()
  local PermanentAbyssID = self.AbyssEntranceUIMain.PermanentAbyssID
  local RotationAbyssID = self.AbyssEntranceUIMain.RotationAbyssID
  if not PermanentAbyssID or not RotationAbyssID then
    _SP.Logger.Log("c_UMG_AbyssEntranceUI_Entrance InitSwitchBtnState no active abyss to switch")
    self:SetWidgetLuaBindingValue("Title_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
    local BasicInfo = AbyssEntranceUIData.BasicInfo
    local bIsPermanent = BasicInfo.ID == PermanentAbyssID
    self.WidgetBP.Title:SetState(bIsPermanent and 0 or 1)
    self:SetWidgetLuaBindingLocalizedText("Title_Txt_Abyss_Text", BasicInfo.AbyssSwitchText)
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Rule_Cell_Btn_Info_Visibility", UE.ESlateVisibility.Visible)
end

function c_UMG_AbyssEntranceUI_Entrance:OnRewardItemListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local RewardList = AbyssEntranceUIData.RewardList
  local RewardInfo = RewardList[ItemIndex] or {}
  local RewardShow = RewardInfo.RewardShow or {}
  for i, data in pairs(RewardShow) do
    local RewardIcon = Widget[string.format("Reward_%d", i)]
    if RewardIcon then
      if data.ItemCount > 0 then
        _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, RewardIcon, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, data.ItemID, tostring(data.ItemCount), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
        RewardIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        _SP.UIManager.UIItemBPManager:SetItemSpecialState(RewardIcon, 2 == RewardInfo.State and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None)
      else
        RewardIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  Widget.Txt_Claimed:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1030000208))
  Widget.Btn_Claimed.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000186))
  Widget.Btn_Claimed.Key_Console.Txt_Key:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  Widget.Txt_Num:SetText(tostring(RewardInfo.Star or 0))
  Widget.Image_Select_Frame:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget:WBPSetRewardState(RewardInfo.State or 0)
  Widget.Txt_Total:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000164))
  Widget.HandleKey_L:SetVisibility(_SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:BindRewardItemEvent(ItemIndex, Widget)
  if self.RedDotUIModule then
    self:RegisterRewardItemRedDot(ItemIndex, Widget)
    if RewardInfo.State == self.AbyssEntranceUIMain.ERewardState.Unlock then
      self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_AbyssReward_Single, ItemIndex, true, "OnRewardItemListInitialized")
    else
      self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_AbyssReward_Single, ItemIndex, false, "OnRewardItemListInitialized")
    end
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnRewardItemListReleased(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:UnRegisterRewardItemRedDot(ItemIndex)
  self:UnBindRewardItemEvent(ItemIndex)
  if Widget then
    Widget.Focus:WBPSetFocusState(false)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:BindRewardItemEvent(ItemIndex, Widget)
  self:UnBindRewardItemEvent(ItemIndex)
  self.RewardItemBindEvents[ItemIndex] = {
    OnClaimedBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claimed.Btn_ClickArea.OnClicked, self, self.OnClaimedBtnClicked, ItemIndex),
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnStarRewardBtnClicked, ItemIndex)
  }
  for i = 1, 3 do
    local RewardIcon = Widget[string.format("Reward_%d", i)]
    if RewardIcon then
      self.RewardItemBindEvents[ItemIndex][string.format("OnRewardIcon%dClicked", i)] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RewardIcon.Btn_ClickArea.OnClicked, self, self.OnRewardIconClicked, ItemIndex, i)
    end
  end
end

function c_UMG_AbyssEntranceUI_Entrance:UnBindRewardItemEvent(ItemIndex)
  local ItemEvent = self.RewardItemBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(ItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ItemEvent.OnClaimedBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ItemEvent.OnBtnClicked)
    for i = 1, 3 do
      local OnRewardIconClicked = ItemEvent[string.format("OnRewardIcon%dClicked", i)]
      if OnRewardIconClicked then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(OnRewardIconClicked)
      end
    end
  end
  self.RewardItemBindEvents[ItemIndex] = nil
end

function c_UMG_AbyssEntranceUI_Entrance:UnBindRewardItemEvents()
  if _SP.SPUtil.CountTableNum(self.RewardItemBindEvents) <= 0 then
    return
  end
  for ItemIndex, _ in pairs(self.RewardItemBindEvents) do
    self:UnBindRewardItemEvent(ItemIndex)
  end
  self.RewardItemBindEvents = {}
end

function c_UMG_AbyssEntranceUI_Entrance:OnLevelEntranceListInitialized(DelegateID, Index, Widget)
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local LayerList = AbyssEntranceUIData.LayerList
  local LatestUnlockLevel = self.AbyssEntranceUIMain:GetLatestUnlockLevel()
  local LayerInfo = LayerList[Index + 1] or {}
  local LayerIndex = LayerInfo.LayerIndex or -1
  if Widget then
    Widget:WBPSetLock(LatestUnlockLevel < LayerIndex)
    local Quotient, Remainder = LayerIndex // 10, LayerIndex % 10
    Widget.Img_Num_1:SetVisibility(Quotient > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if Quotient > 0 then
      self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.LevelNumIconPath, Quotient, Quotient), self, self.OnLoadIcon, Widget.Img_Num_1)
    end
    self.IconLoader:LoadIcon(string.format(self.ParentSubModule.SubModuleConfig.LevelNumIconPath, Remainder, Remainder), self, self.OnLoadIcon, Widget.Img_Num_2)
    if LayerInfo.LayerIcon then
      self.IconLoader:LoadIcon(LayerInfo.LayerIcon, self, self.OnLoadIcon, Widget.Img_Levels)
    end
    for i = 1, 3 do
      local StarWidget = Widget[string.format("EntranceStar_%d", i)]
      if StarWidget then
        StarWidget:WBPSetLight(i <= LayerInfo.StarRankCount)
      end
    end
    Widget.Switcher_Level_BG:SetActiveWidgetIndex(LayerInfo.AbyssID == self.AbyssEntranceUIMain.PermanentAbyssID and 0 or 1)
    Widget.Focus:WBPSetFocusState(false)
    self:BindEntranceEvent(Index + 1, Widget)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnLevelEntranceListReleased(DelegateID, Index, Widget)
  self:UnBindEntranceEvent(Index + 1)
  if Widget then
    Widget.Focus:WBPSetFocusState(false)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnStarRewardBtnClicked(DelegateID, ItemIndex)
  self.AbyssEntranceUIMain:SetAbyssStarRewardItemIndex(ItemIndex)
end

function c_UMG_AbyssEntranceUI_Entrance:OnClaimedBtnClicked(DelegateID, ItemIndex)
  self.AbyssEntranceUIMain:RequestStarReward(ItemIndex)
end

function c_UMG_AbyssEntranceUI_Entrance:OnRewardIconClicked(DelegateID, ItemIndex, IconIndex)
  local RewardIDList = self.AbyssEntranceUIMain:GetRewardIDList(ItemIndex)
  if _SP.SPUtil.CountTableNum(RewardIDList) > 0 then
    local Args = {
      ItemListIds = RewardIDList,
      CurClickIndex = IconIndex,
      isShowJumpLocked = true
    }
    if self.PopupModule then
      self.PopupModule:OnShowPropsTips(Args, "AbyssEntrance")
    else
      _SP.Logger.LogWarn("c_UMG_AbyssEntranceUI_Entrance OnRewardIconClicked \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
    end
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnEntranceUIClicked(DelegateID, LayerIndex)
  local LatestUnlockLevel = self.AbyssEntranceUIMain:GetLatestUnlockLevel()
  if LayerIndex > LatestUnlockLevel then
    _SP.Logger.LogFormat("c_UMG_AbyssEntranceUI_Entrance Current LayerIndex is greater than the LatestUnlockLevel, LayerIndex:%s, LatestUnlockLevel:%s", tostring(LayerIndex), tostring(LatestUnlockLevel))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1910000137)
    end
    return
  end
  self.AbyssEntranceUIMain:SetSelectedEntranceLayerIndex(LayerIndex)
  self.AbyssEntranceUIMain:Switch2AbyssFormation()
end

function c_UMG_AbyssEntranceUI_Entrance:BindEvent_ExchangeShop_Btn_ExchangeShop_OnClicked()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    _SP.Logger.Log("c_UMG_AbyssEntranceUI_Entrance BindEvent_ExchangeShop_Btn_ExchangeShop_OnClicked, current module type is Dungeon, disable exchange shop")
    return
  end
  local ShopModule = self:GetOtherSubModule("ShopModule")
  if ShopModule then
    ShopModule:OpenShop(199)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local ParentModule = self:GetParentSubModule()
  local BtnType = self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup.Type
  if BtnType == self.ECloseBtnType.Close then
    if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
      self.AbyssEntranceUIMain.AbyssDataModule:LeaveAbyss()
    end
    if ParentModule then
      ParentModule:TryExitSystem()
    end
  elseif BtnType == self.ECloseBtnType.Return then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(0)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 0)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.ExchangeShop, 0)
    self:PlayListStarRewardCommonOutAnim()
  end
end

function c_UMG_AbyssEntranceUI_Entrance:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_AbyssEntranceUI_Entrance:BindEvent_UMG_Common_Rule_Cell_ButtonClickedEvent()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("Abyss")
  end
end

function c_UMG_AbyssEntranceUI_Entrance:BindEvent_UMG_Reward_Btn_Reward_OnClicked()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    _SP.Logger.Log("c_UMG_AbyssEntranceUI_Entrance BindEvent_UMG_Reward_Btn_Reward_OnClicked CurrentModuleType is Dungeon, disable reward")
    return
  end
  self:SetWidgetLuaBindingValue("List_StarReward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.List_StarReward:PlayAnimation(self.WidgetBP.List_StarReward.Common_In)
  self.WidgetBP.List_StarReward.UMG_SidePopup_L_Gradient_Bg:PlayAnimation(self.WidgetBP.List_StarReward.UMG_SidePopup_L_Gradient_Bg.Common_In)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 1)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.ExchangeShop, 1)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(1)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.UIManager:SwitchFocus(self.WidgetBP.List_StarReward)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:BindEvent_Title_Btn_AbyssSwitch_OnClicked()
  local PermanentAbyssID = self.AbyssEntranceUIMain.PermanentAbyssID
  local RotationAbyssID = self.AbyssEntranceUIMain.RotationAbyssID
  if not PermanentAbyssID or not RotationAbyssID then
    _SP.Logger.Log("c_UMG_AbyssEntranceUI_Entrance BindEvent_Title_Btn_AbyssSwitch_OnClicked no active abyss to switch")
    return
  end
  local CurrAbyssID = self.AbyssEntranceUIMain:GetAbyssID()
  local TargetAbyssID
  if CurrAbyssID == PermanentAbyssID then
    TargetAbyssID = RotationAbyssID
  else
    TargetAbyssID = PermanentAbyssID
  end
  local TargetAbyssUIData = self.AbyssEntranceUIMain:GetAbyssEntranceUIData(TargetAbyssID)
  if not TargetAbyssUIData then
    _SP.Logger.LogFormat("c_UMG_AbyssEntranceUI_Entrance BindEvent_Title_Btn_AbyssSwitch_OnClicked AbyssEntranceUIData is nil, TargetAbyssID is %s", tostring(TargetAbyssID))
    return
  end
  local bTargetAbyssIsUnlocked = self.AbyssEntranceUIMain:IsAbyssUnlock(TargetAbyssID)
  if not bTargetAbyssIsUnlocked then
    local bIsRotationAbyss = TargetAbyssID == RotationAbyssID
    if self.PopupModule then
      if bIsRotationAbyss then
        self.PopupModule:ShowToastWidgetByID(1880000175)
      else
        self.PopupModule:ShowToastWidgetByID(1010600063, nil, _SP.MultiLanguageManager:GetLanguageTransData(TargetAbyssUIData.BasicInfo.AbyssName))
      end
    else
      _SP.Logger.LogWarn("c_UMG_AbyssEntranceUI_Entrance BindEvent_Title_Btn_AbyssSwitch_OnClicked \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
    end
    return
  end
  self.AbyssEntranceUIMain:SetAbyssID(TargetAbyssID)
  self:RefreshUI()
  self:PlaySwitchBtnAnim()
  self:JumpToLatestUnlockLevel()
end

function c_UMG_AbyssEntranceUI_Entrance:BindEvent_List_StarReward_Btn_ClickArea_OnClicked()
  if self.WidgetBP.List_StarReward:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 0)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.ExchangeShop, 0)
    self:PlayListStarRewardCommonOutAnim()
  end
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(0)
  self.AbyssEntranceUIMain:ClearAbyssStarRewardItemIndex()
  _SP.UIManager:SwitchFocus(self.WidgetBP.List_Level)
end

function c_UMG_AbyssEntranceUI_Entrance:OnListStarRewardCommonOutAnimEnd()
  self:SetWidgetLuaBindingValue("List_StarReward_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_AbyssEntranceUI_Entrance:PlayListStarRewardCommonOutAnim()
  self.WidgetBP.List_StarReward.UMG_SidePopup_L_Gradient_Bg:PlayAnimation(self.WidgetBP.List_StarReward.UMG_SidePopup_L_Gradient_Bg.Common_Out)
  local Args = {
    WidgetBP = self.WidgetBP.List_StarReward,
    AnimationName = "Common_Out",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnListStarRewardCommonOutAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_AbyssEntranceUI_Entrance:JumpToLatestUnlockLevel()
  local LatestUnlockLevel = self.AbyssEntranceUIMain:GetLatestUnlockLevel()
  self.LevelEntranceList:BP_ScrollItemIntoTop(LatestUnlockLevel - 1)
end

function c_UMG_AbyssEntranceUI_Entrance:BindEntranceEvent(LayerIndex, Widget)
  self:UnBindEntranceEvent(LayerIndex)
  self.LevelEntranceBindEvents[LayerIndex] = {
    OnEntranceClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Entrance.OnClicked, self, self.OnEntranceUIClicked, LayerIndex)
  }
end

function c_UMG_AbyssEntranceUI_Entrance:UnBindEntranceEvent(LayerIndex)
  local BindEvent = self.LevelEntranceBindEvents[LayerIndex]
  if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnEntranceClicked)
  end
  self.LevelEntranceBindEvents[LayerIndex] = nil
end

function c_UMG_AbyssEntranceUI_Entrance:UnBindEntranceEvents()
  for LayerIndex, _ in pairs(self.LevelEntranceBindEvents) do
    self:UnBindEntranceEvent(LayerIndex)
  end
  self.LevelEntranceBindEvents = {}
end

function c_UMG_AbyssEntranceUI_Entrance:RefreshUI()
  self:RefreshBackground()
  self:RefreshLayerList()
  self:RefreshRewardItemList()
  self:RefreshRedDot()
end

function c_UMG_AbyssEntranceUI_Entrance:RefreshLayerList()
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local LayerList = AbyssEntranceUIData.LayerList
  local LatestUnlockLevel = self.AbyssEntranceUIMain:GetLatestUnlockLevel()
  _SP.Logger.LogFormat("c_UMG_AbyssEntranceUI_Entrance RefreshLayerList \229\189\147\229\137\141\230\183\177\230\184\138\230\156\128\230\150\176\232\167\163\233\148\129\229\133\179\229\141\161\228\184\186:%s", LatestUnlockLevel)
  self.LevelEntranceList:BP_ResetItems(_SP.SPUtil.CountTableNum(LayerList))
end

function c_UMG_AbyssEntranceUI_Entrance:RefreshBackground()
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local BasicInfo = AbyssEntranceUIData.BasicInfo
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Rule_Cell_Text_Info_Text", 1880000187)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", BasicInfo.AbyssName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1880000171)
  self:SetWidgetLuaBindingValue("UMG_Reward_Txt_Num_Text", string.format("%s/%s", BasicInfo.StarTotal, BasicInfo.AbyssTotalStar))
  self:SetWidgetLuaBindingLocalizedText("Txt_Time_Text", BasicInfo.TimeTips)
  self:SetWidgetLuaBindingValue("VerticalBox_Time_Visibility", BasicInfo.bShowTime and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP:WBPAbyssState(self.AbyssEntranceUIMain:GetAbyssType())
  self:SetWidgetLuaBindingLocalizedText("ExchangeShop_Txt_ExchangeShop_Text", 1880000162)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text", "<img id=\"Gamepad_RightThumbstick\"/>")
  self:SetWidgetLuaBindingLocalizedText("UMG_Reward_Txt_Abyss_Text", 1880000194)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 0)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.ExchangeShop, 0)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001026))
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    self:SetWidgetLuaBindingValue("UMG_Reward_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:SetWidgetLuaBindingValue("ExchangeShop_Visibility", UE.ESlateVisibility.Collapsed)
  self:UpdateCountdown()
end

function c_UMG_AbyssEntranceUI_Entrance:RefreshRewardItemList()
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local RewardList, BasicInfo = AbyssEntranceUIData.RewardList, AbyssEntranceUIData.BasicInfo
  self.RewardItemList:BP_ResetItems(_SP.SPUtil.CountTableNum(RewardList))
  self:SetWidgetLuaBindingValue("List_StarReward_Txt_Num_Text", BasicInfo.StarTotal)
  self:SetWidgetLuaBindingLocalizedText("List_StarReward_Txt_Total_Text", 1880000163)
end

function c_UMG_AbyssEntranceUI_Entrance:PlaySwitchBtnAnim()
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local BasicInfo = AbyssEntranceUIData.BasicInfo
  local PlayMode = BasicInfo.ID == self.AbyssEntranceUIMain.PermanentAbyssID and UE.EUMGSequencePlayMode.Reverse or UE.EUMGSequencePlayMode.Forward
  self.WidgetBP.Title:PlayAnimation(self.WidgetBP.Title.Switch, 0, 1, PlayMode)
end

function c_UMG_AbyssEntranceUI_Entrance:UpdateCountdown()
  local TimeStr = self.AbyssEntranceUIMain:GetTimeStr()
  self:SetWidgetLuaBindingValue("Txt_Time_1_Text", TimeStr)
end

function c_UMG_AbyssEntranceUI_Entrance:OnTitleRenderOpacityChanged(RenderOpacity)
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local BasicInfo = AbyssEntranceUIData.BasicInfo
  self:SetWidgetLuaBindingLocalizedText("Title_Txt_Abyss_Text", BasicInfo.AbyssSwitchText)
end

function c_UMG_AbyssEntranceUI_Entrance:_RegisterRedDotWidget()
  if not self.RedDotUIModule then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local AbyssID = self.AbyssEntranceUIMain:GetAbyssID()
  local TargetAbyssID
  if AbyssID == self.AbyssEntranceUIMain.PermanentAbyssID then
    TargetAbyssID = self.AbyssEntranceUIMain.RotationAbyssID
  else
    TargetAbyssID = self.AbyssEntranceUIMain.PermanentAbyssID
  end
  local TargetAbyssUIData = self.AbyssEntranceUIMain:GetAbyssEntranceUIData(TargetAbyssID)
  if TargetAbyssUIData and self.AbyssEntranceUIMain:IsAbyssUnlock(TargetAbyssID) then
    self.TitleRedDotRegisterID = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.Abyss_AbyssID, self.WidgetBP.Title.UMG_Common_RedDot, TargetAbyssID)
  end
end

function c_UMG_AbyssEntranceUI_Entrance:_UnRegisterRedDotWidget()
  if not self.RedDotUIModule then
    return
  end
  for _, RegisterID in pairs(self.RewardItemRedDotRegisterIDTable) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
  end
  self.RewardItemRedDotRegisterIDTable = {}
  if self.RewardBtnRedDotRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RewardBtnRedDotRegisterID)
    self.RewardBtnRedDotRegisterID = nil
  end
  if self.TitleRedDotRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TitleRedDotRegisterID)
    self.TitleRedDotRegisterID = nil
  end
end

function c_UMG_AbyssEntranceUI_Entrance:RefreshRedDot()
  if not self.RedDotUIModule then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local AbyssID = self.AbyssEntranceUIMain:GetAbyssID()
  local AbyssEntranceUIData = self.AbyssEntranceUIMain:GetCurrAbyssEntranceUIData()
  local RewardList = AbyssEntranceUIData.RewardList or {}
  if self.RewardBtnRedDotRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RewardBtnRedDotRegisterID)
    self.RewardBtnRedDotRegisterID = nil
  end
  self.RewardBtnRedDotRegisterID = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.Abyss_AbyssReward, self.WidgetBP.UMG_Reward.UMG_Common_RedDot, AbyssID)
  local bHasUnlockReward = false
  for _, RewardInfo in pairs(RewardList) do
    if RewardInfo.State == self.AbyssEntranceUIMain.ERewardState.Unlock then
      bHasUnlockReward = true
      break
    end
  end
  self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Abyss_AbyssReward, AbyssID, bHasUnlockReward, "RefreshRedDot")
end

function c_UMG_AbyssEntranceUI_Entrance:RegisterRewardItemRedDot(ItemIndex, Widget)
  if not self.RedDotUIModule then
    return
  end
  self.RewardItemRedDotRegisterIDTable[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_AbyssReward_Single, Widget.Btn_Claimed.UMG_Common_RedDot, ItemIndex)
end

function c_UMG_AbyssEntranceUI_Entrance:UnRegisterRewardItemRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RegisterID = self.RewardItemRedDotRegisterIDTable[ItemIndex]
  if RegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.RewardItemRedDotRegisterIDTable[ItemIndex] = nil
  end
end

return c_UMG_AbyssEntranceUI_Entrance
