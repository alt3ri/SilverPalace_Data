local c_UMG_RegionalExplorationDetail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local COMMON_CLOSE_AUDIO_ID = 14012
local RewardSlots = {
  {
    Name = "Item_Reward_25",
    Event = "BindEvent_Item_Reward_25_Btn_Get_OnClicked",
    Index = 1
  },
  {
    Name = "Item_Reward_50",
    Event = "BindEvent_Item_Reward_50_Btn_Get_OnClicked",
    Index = 2
  },
  {
    Name = "Item_Reward_75",
    Event = "BindEvent_Item_Reward_75_Btn_Get_OnClicked",
    Index = 3
  },
  {
    Name = "Item_Reward_100",
    Event = "BindEvent_Item_Reward_100_Btn_Get_OnClicked",
    Index = 4
  }
}

function c_UMG_RegionalExplorationDetail:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SubRegionName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExplorationName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExplorationValue = _SP.CommonDefine.WidgetLuaBindingType.FText,
    KeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Entrance_RichText_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Entrance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Item_Reward_75_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Item_Reward_100_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Progress_Reward_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Reward_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    HandleKey_Btn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Entrance_HandleKey_ToTotal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.RegionalExplorationDetailUISystem
  self.UISystem.OnEventGetReward:Bind(self, self.OnGetReward)
  self.POIListAnimController = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/lt_ListAnimationIn").New(self, self.POIListDelayShow, 0.02)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:InitButtonsEvent()
end

function c_UMG_RegionalExplorationDetail:InitButtonsEvent()
  for _, slot in ipairs(RewardSlots) do
    local rewardIndex = slot.Index
    self[slot.Event] = function()
      self.UISystem:ClickRewardButton(rewardIndex)
    end
  end
end

function c_UMG_RegionalExplorationDetail:SetRewardItemState(index, state)
  local slot = RewardSlots[index]
  if not slot then
    return
  end
  local item = self.WidgetBP[slot.Name]
  if not item then
    return
  end
  local rewardState = self.UISystem.RewardState
  local show = UE.ESlateVisibility.SelfHitTestInvisible
  local hide = UE.ESlateVisibility.Collapsed
  if item.Img_Reward_Lock then
    item.Img_Reward_Lock:SetVisibility(state == rewardState.Locked and show or hide)
  end
  if item.Img_Reward_Over then
    item.Img_Reward_Over:SetVisibility(state == rewardState.Got and show or hide)
  end
  if item.Reward_Get then
    item.Reward_Get:SetVisibility(state == rewardState.Finished and show or hide)
  end
end

function c_UMG_RegionalExplorationDetail:OnUnInitialize()
  self.UISystem.OnEventGetReward:UnBind()
  if self.POIListAnimController then
    self.POIListAnimController:OnDestruct()
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RegionalExplorationDetail:OnShow()
  self:InitTrans()
  self:InitListBind()
  self.POIOnClickedBind = {}
  self.POIButtonBind = {}
  self.POIListAnimController:OnShow()
  self:InitSubRegionInfo()
  self:AddOperation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.UISystem:MakeFunctionalTrack(self.UISystem.ShowType.Show, nil, nil)
end

function c_UMG_RegionalExplorationDetail:OnHidden()
  self.UISystem:MakeFunctionalTrack(self.UISystem.ShowType.Detail, self.UISystem.ButtonName.Click_Close, nil)
  self.POIListAnimController:OnHidden()
  self:ClearListPOIBind()
  self:ClearListBind()
  self:RemoveOperation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_RegionalExplorationDetail:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1010100022)
  local top = self.WidgetBP.UMG_Common_Top
  local titleWidget = top and top.WBP_Common_Title
  local systemText = _SP.MultiLanguageManager:GetLanguageTransData(1010100022)
  if titleWidget and titleWidget.WBPSetText_System and systemText then
    titleWidget:WBPSetText_System(systemText)
  end
  self:SetWidgetLuaBindingLocalizedText("ExplorationName", 1820100009)
  self:SetWidgetLuaBindingLocalizedText("Btn_Entrance_RichText_Info_Text", 1820100032)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Btn_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Entrance_HandleKey_ToTotal_Text", 1000001009)
  local dataModule = self.UISystem.RegionalExplorationDataModule
  for _, slot in ipairs(RewardSlots) do
    local threshold = dataModule:GetRewardThresholdByIndex(self.UISystem.SubRegionID, slot.Index) or 0
    local item = self.WidgetBP[slot.Name]
    if item and item.Text_Num then
      item.Text_Num:SetText(tostring(threshold) .. "%")
    end
  end
end

function c_UMG_RegionalExplorationDetail:InitListBind()
  self.ListPOIBtn = self.WidgetBP.List_Item_Btn
  self.ListPOIHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListPOIBtn.BP_OnEntryInitialized, self, self.OnListPOIEntryInitialized)
  self.ListPOIReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListPOIBtn.BP_OnEntryReleased, self, self.OnListPOIEntryReleased)
  self.ListPOIFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.ListPOIBtn.BP_OnListInitFinished, self, self.OnListPOIEntryFinished)
end

function c_UMG_RegionalExplorationDetail:ClearListPOIBind()
  for k, v in pairs(self.POIOnClickedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.POIOnClickedBind = {}
  for k, v in pairs(self.POIButtonBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnReleased)
  end
  self.POIButtonBind = {}
end

function c_UMG_RegionalExplorationDetail:ClearListBind()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListPOIHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListPOIReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListPOIFinishedHandle)
end

function c_UMG_RegionalExplorationDetail:GetFakeProgressPercent(ProgressPercent)
  local FakeValueTable = {
    [0] = 0,
    [1] = 0.231,
    [2] = 0.454,
    [3] = 0.68,
    [4] = 0.91
  }
  local dataModule = self.UISystem.RegionalExplorationDataModule
  local reachedTier = dataModule:GetReachedRewardTierCount(self.UISystem.SubRegionID, ProgressPercent)
  return FakeValueTable[reachedTier]
end

function c_UMG_RegionalExplorationDetail:GetRewardBarMaxProgress()
  local dataModule = self.UISystem.RegionalExplorationDataModule
  local subRegionID = self.UISystem.SubRegionID
  if not dataModule or not subRegionID then
    return 100
  end
  local maxProgress = 0
  local index = 1
  while true do
    local threshold = dataModule:GetRewardThresholdByIndex(subRegionID, index)
    if not threshold then
      break
    end
    if maxProgress < threshold then
      maxProgress = threshold
    end
    index = index + 1
  end
  if maxProgress <= 0 then
    return 100
  end
  return maxProgress
end

function c_UMG_RegionalExplorationDetail:SetRewardsBarProcess(ProgressPercent)
  local maxProgress = self:GetRewardBarMaxProgress()
  local ratio = math.max(0, math.min((ProgressPercent or 0) / maxProgress, 1))
  self:SetWidgetLuaBindingValue("Progress_Reward_Percent", ratio)
  self:SetWidgetLuaBindingValue("Slider_Reward_Value", ratio)
end

function c_UMG_RegionalExplorationDetail:RefreshSelectBtn()
  self:SetWidgetLuaBindingValue("Button_Page_Pre_bIsEnabled", not self.UISystem:CheckIsFirstSubRegion())
  self:SetWidgetLuaBindingValue("Button_Page_Next_bIsEnabled", not self.UISystem:CheckIsLastSubRegion())
end

function c_UMG_RegionalExplorationDetail:InitSubRegionInfo()
  self:RefreshSelectBtn()
  self.SubRegionDetailInfo = self.UISystem:GetSubRegionDetailInfo()
  self:SetWidgetLuaBindingLocalizedText("SubRegionName", self.SubRegionDetailInfo.SubRegionTransID)
  local ExplorationValueStr = string.format("%.2f%%", self.SubRegionDetailInfo.ProgressPercent or 0)
  self:SetWidgetLuaBindingValue("ExplorationValue", ExplorationValueStr)
  self:SetRewardsBarProcess(self.SubRegionDetailInfo.ProgressPercent)
  local bgName = self.UISystem:GetSubRegionBackgroundIconName()
  if bgName then
    local bHas, IconPath = self.UISystem:ConcatIconPath(bgName, "bg")
    if bHas then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Image_BG)
    end
  end
  local rewardState = self.UISystem.RewardState
  for k, v in ipairs(self.SubRegionDetailInfo.RewardList) do
    if v == rewardState.Locked or v == rewardState.Finished or v == rewardState.Got then
      self:SetRewardItemState(k, v)
    else
      self:SetRewardItemState(k, 0)
      _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:InitSubRegionInfo with wrong reward state: " .. tostring(v))
    end
  end
  self.POIList = self.UISystem:GetPOIList()
  self.ListPOIBtn:BP_SetListItems(#self.POIList)
  self.POIListAnimController:BeginTick(#self.POIList)
end

function c_UMG_RegionalExplorationDetail:RewardInAnimEndEvent()
end

function c_UMG_RegionalExplorationDetail:ResetTimer()
end

function c_UMG_RegionalExplorationDetail:OnCoreTick(DeltaTime)
end

function c_UMG_RegionalExplorationDetail:OnListPOIEntryInitialized(DelegateID, Index, Widget)
  if Widget then
    Index = Index + 1
    local POIType = self.POIList[Index]
    local POIInfo = self.UISystem:GetPOIInfo(POIType)
    local POINameID = POIInfo.tableData.TypeName
    local POINameStr = _SP.MultiLanguageManager:GetLanguageTransData(POINameID)
    Widget.SPTex_Item_Name:SetText(POINameStr)
    local PercentStr = ""
    if 2 == POIInfo.tableData.RegistShowType then
      PercentStr = table.concat({
        POIInfo.TotalParam,
        "/",
        POIInfo.NeedParam
      })
    else
      PercentStr = tostring(POIInfo.ProgressPercent) .. "%"
    end
    Widget.SPTex_Item_Percent:SetText(PercentStr)
    if POIInfo.tableData.RegistTypeIcon then
      local bHas, IconPath = self.UISystem:ConcatIconPath(POIInfo.tableData.RegistTypeIcon, "icon")
      if bHas then
        self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.ListPOIBtn, Index, "Img_Icon")
      end
    end
    if self.POIOnClickedBind[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIOnClickedBind[Index])
    end
    self.POIOnClickedBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:OnPOIBtnClicked(POIType, POIInfo.ProgressPercent)
    end)
    if 3 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      if self.POIButtonBind[Index] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnHovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnUnhovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnPressed)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnReleased)
      end
      self.POIButtonBind[Index] = {}
      self.POIButtonBind[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, function()
        self:OnPOIHovered(Index, Widget, true)
      end)
      self.POIButtonBind[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, function()
        self:OnPOIHovered(Index, Widget, false)
      end)
      self.POIButtonBind[Index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, function()
        self:OnPOIPressed(Index, Widget, true)
      end)
      self.POIButtonBind[Index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, function()
        self:OnPOIPressed(Index, Widget, false)
      end)
    end
    if self.POIListAnimController:CheckIsFirstIn(Index) then
      Widget:SetRenderOpacity(0)
    else
      Widget:SetRenderOpacity(1)
    end
  end
end

function c_UMG_RegionalExplorationDetail:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_RegionalExplorationDetail:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_RegionalExplorationDetail:OnPOIBtnClicked(POIType, ProgressPercent)
  local mission = {mission_id = POIType, mission_progress = ProgressPercent}
  self.UISystem:MakeFunctionalTrack(self.UISystem.ShowType.Detail, self.UISystem.ButtonName.Click_Type, mission)
  _SP.Logger.LogFormat("c_UMG_RegionalExplorationDetail:OnPOIBtnClicked with POIType: " .. POIType)
  self.UISystem:ShowPOIDetail(POIType)
end

function c_UMG_RegionalExplorationDetail:OnPOIHovered(Index, widget, bHovered)
  if 3 == _SP.GameSettingSystem:GetCurrentInputDevice() and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local hover = widget and widget.Img_Hover
  if not hover or not hover.SetVisibility then
    return
  end
  if bHovered then
    hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RegionalExplorationDetail:OnPOIPressed(Index, widget, bPressed)
  if 3 == _SP.GameSettingSystem:GetCurrentInputDevice() and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if bPressed then
    widget.CanvasPanel_Root:SetRenderOpacity(0.6)
  else
    widget.CanvasPanel_Root:SetRenderOpacity(1)
  end
end

function c_UMG_RegionalExplorationDetail:OnListPOIEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.POIOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIOnClickedBind[Index])
    self.POIOnClickedBind[Index] = nil
  end
  if self.POIButtonBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.POIButtonBind[Index].OnReleased)
    self.POIButtonBind[Index] = nil
  end
end

function c_UMG_RegionalExplorationDetail:OnListPOIEntryFinished()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.ListPOIBtn:BP_SetSelectedItem(0)
  end
end

function c_UMG_RegionalExplorationDetail:BindEvent_Button_Page_Pre_ButtonClickedEvent()
  self:Btn_PreSubRegion_OnButtonClicked()
end

function c_UMG_RegionalExplorationDetail:BindEvent_Button_Page_Next_ButtonClickedEvent()
  self:Btn_NextSubRegion_OnButtonClicked()
end

function c_UMG_RegionalExplorationDetail:Btn_PreSubRegion_OnButtonClicked()
  if 1 == self.UISystem:GetSubRegionNum() then
    return
  end
  self.ListPOIBtn:BP_SetSelectedItem(0)
  if self.UISystem:SelectPreSubRegion() then
    self:PlayAnimation("Panel_In")
    self:InitSubRegionInfo()
  end
  self.UISystem:MakeFunctionalTrack(self.UISystem.ShowType.Detail, self.UISystem.ButtonName.Click_Pre, nil)
end

function c_UMG_RegionalExplorationDetail:Btn_PreSubRegion_OnButtonHovered()
  self.WidgetBP.Button_Page_Pre:PlayAnimation(self.WidgetBP.Button_Page_Pre.Hover)
end

function c_UMG_RegionalExplorationDetail:Btn_PreSubRegion_OnButtonUnhovered()
  self.WidgetBP.Button_Page_Pre:PlayAnimationReverse(self.WidgetBP.Button_Page_Pre.Hover)
end

function c_UMG_RegionalExplorationDetail:Btn_PreSubRegion_OnButtonPressed()
  self.WidgetBP.Button_Page_Pre:PlayAnimation(self.WidgetBP.Button_Page_Pre.Click)
end

function c_UMG_RegionalExplorationDetail:Btn_PreSubRegion_OnButtonReleased()
  self.WidgetBP.Button_Page_Pre:PlayAnimationReverse(self.WidgetBP.Button_Page_Pre.Click)
end

function c_UMG_RegionalExplorationDetail:Btn_NextSubRegion_OnButtonClicked()
  if 1 == self.UISystem:GetSubRegionNum() then
    return
  end
  self.ListPOIBtn:BP_SetSelectedItem(0)
  if self.UISystem:SelectNextSubRegion() then
    self:PlayAnimation("Panel_In")
    self:InitSubRegionInfo()
  end
  self.UISystem:MakeFunctionalTrack(self.UISystem.ShowType.Detail, self.UISystem.ButtonName.Click_Next, nil)
end

function c_UMG_RegionalExplorationDetail:Btn_NextSubRegion_OnButtonHovered()
  self.WidgetBP.Button_Page_Next:PlayAnimation(self.WidgetBP.Button_Page_Next.Hover)
end

function c_UMG_RegionalExplorationDetail:Btn_NextSubRegion_OnButtonUnhovered()
  self.WidgetBP.Button_Page_Next:PlayAnimationReverse(self.WidgetBP.Button_Page_Next.Hover)
end

function c_UMG_RegionalExplorationDetail:Btn_NextSubRegion_OnButtonPressed()
  self.WidgetBP.Button_Page_Next:PlayAnimation(self.WidgetBP.Button_Page_Next.Click)
end

function c_UMG_RegionalExplorationDetail:Btn_NextSubRegion_OnButtonReleased()
  self.WidgetBP.Button_Page_Next:PlayAnimationReverse(self.WidgetBP.Button_Page_Next.Click)
end

function c_UMG_RegionalExplorationDetail:OnExitKeyExecute()
  _SP.AudioUtil.PlayAudioAt2DSync(COMMON_CLOSE_AUDIO_ID)
  self:Btn_Close_OnButtonClicked()
  return true
end

function c_UMG_RegionalExplorationDetail:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyExecute()
end

function c_UMG_RegionalExplorationDetail:Btn_Close_OnButtonClicked()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_RegionalExplorationDetail:BindEvent_Btn_Entrance_Button_Click_OnClicked()
  self.UISystem:MakeFunctionalTrack(self.UISystem.ShowType.Detail, self.UISystem.ButtonName.Click_All, nil)
  local regionID = self.UISystem.RegionID
  local areaID = self.UISystem.RegionalExplorationDataModule:GetZoneIDByRegionID(regionID)
  local systemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RegionalExplorationTotal
  local systemFunctionGroup = _SP.SystemFunctionController:GetSystemSubModuleName(systemFunctionType)
  self.SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup(systemFunctionGroup, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {AreaID = areaID, RegionID = regionID}, false)
end

function c_UMG_RegionalExplorationDetail:OnGetReward(ProgressValue)
  local newGetReward = {}
  local rewardState = self.UISystem.RewardState
  for k, v in ipairs(ProgressValue) do
    local index = self.UISystem.RegionalExplorationDataModule:GetRewardTierIndex(self.UISystem.SubRegionID, v)
    if index and self.SubRegionDetailInfo.RewardList[index] == rewardState.Finished then
      newGetReward[#newGetReward + 1] = index
      self.SubRegionDetailInfo.RewardList[index] = rewardState.Got
      self:SetRewardItemState(index, rewardState.Got)
    end
  end
end

function c_UMG_RegionalExplorationDetail:POIListDelayShow(Index)
  local curWidget = self.ListPOIBtn:GetEntryWidgetFromItem(Index - 1)
  if curWidget then
    curWidget:SetRenderOpacity(1)
    curWidget:PlayAnimation(curWidget.Item_In)
  end
end

function c_UMG_RegionalExplorationDetail:IsDetailPopupShowing()
  if self.ViewModel == nil or nil == self.ViewModel.GetWidgetLuaObject then
    return false
  end
  local Popup = self.ViewModel:GetWidgetLuaObject("UMG_RegionalExplorationDetail_Popup")
  return nil ~= Popup and Popup.bIsShow == true
end

function c_UMG_RegionalExplorationDetail:ApplyPageKeyPrompts(InputDeviceType)
  local bGamepad = 2 == InputDeviceType
  local LeftText = ""
  local RightText = ""
  local Visibility = UE.ESlateVisibility.Collapsed
  if bGamepad then
    LeftText = "<img id=\"Gamepad_LeftShoulder\"/>"
    RightText = "<img id=\"Gamepad_RightShoulder\"/>"
    Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetPageButtonKeyPrompt(self.WidgetBP and self.WidgetBP.Button_Page_Pre, LeftText, Visibility)
  self:SetPageButtonKeyPrompt(self.WidgetBP and self.WidgetBP.Button_Page_Next, RightText, Visibility)
end

function c_UMG_RegionalExplorationDetail:SetPageButtonKeyPrompt(PageButton, Text, Visibility)
  local KeyConsole = PageButton and PageButton.Key_Console
  if nil == KeyConsole then
    if not self.PageKeyPromptMissing then
      self.PageKeyPromptMissing = true
      _SP.Logger.LogFormat("[DEBUG-LOG] RegionalExplorationDetail page Key_Console missing")
    end
    return
  end
  if KeyConsole.WBPSetText then
    KeyConsole:WBPSetText(Text)
  end
  KeyConsole:SetVisibility(Visibility)
end

function c_UMG_RegionalExplorationDetail:OnInputDeviceChanged(InputDeviceType)
  self:ApplyPageKeyPrompts(InputDeviceType)
  if self.NowInputDeviceType == InputDeviceType then
    return
  end
  if 2 == InputDeviceType and self.NowInputDeviceType then
    self:ResetNavigation()
  else
  end
  self.NowInputDeviceType = InputDeviceType
end

function c_UMG_RegionalExplorationDetail:ResetNavigation()
  self.ListPOIBtn:BP_SetSelectedItem(0)
end

function c_UMG_RegionalExplorationDetail:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_RegionalExplorationDetail:SetOperationOnGamepad(InOperationListGamepad)
  if self.OperationController then
    self.OperationController:SetOperationOnGamepad(InOperationListGamepad)
  else
    self.OperationListGamepad = InOperationListGamepad
  end
end

function c_UMG_RegionalExplorationDetail:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.OverlaySlot_HandleDisplay:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1000012121},
    {DescID = 1000012122}
  }
  self.OperationController:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_RegionalExplorationDetail:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_RegionalExplorationDetail
