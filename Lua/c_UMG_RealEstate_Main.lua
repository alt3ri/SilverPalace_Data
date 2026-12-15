local c_UMG_RealEstate_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealEstate_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CoreRealEstateTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateLevelNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateProperty = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstatePropertyName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstatePopularityNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateReviewNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstatePassengerNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateIncomeTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateIncomeForecast = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateMissionTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateLongBtnText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateShortBlackBtnText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstateShortGoldBtnText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PrevBasicIncome = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NextBasicIncome = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BasicIncomeDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BusinessName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LowLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoinCost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Landmark1LevelNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Landmark3LevelNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Landmark2LevelNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Landmark4LevelNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreLandmarkLevelNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreLandmarkBusinessName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UITitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Income = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Estimate = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstatePrice = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoreRealEstatePriceDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RefreshTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BasicIncomeDesc2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UpgradeBtnText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Claim = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Profit = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EstimateIncomeAmount = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EstimateIncomeTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RealEstatePriceGamepadText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HouseEventTabList = self.WidgetBP.List_Tab_Tips
  self.HouseEventTabListBindEvents = {}
  self.HouseEventTabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HouseEventTabList.BP_OnEntryInitialized, self, self.OnHouseEventTabListInitialized)
  self.HouseEventTabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HouseEventTabList.BP_OnEntryReleased, self, self.OnHouseEventTabListReleased)
  self.RealEstateItemList = self.WidgetBP.List_RealEstate_Item
  self.RealEstateItemInitFromEvent = false
  self.RealEstateItemInitFromEventDone = false
  self.RealEstateItemListBindEvents = {}
  self.RealEstateItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RealEstateItemList.BP_OnEntryInitialized, self, self.OnRealEstateItemListInitialized)
  self.RealEstateItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RealEstateItemList.BP_OnEntryReleased, self, self.OnRealEstateItemListReleased)
  self.UpgradeItemList = self.WidgetBP.UMG_RealEstate_Upgrade_Panel.List_Upgrade
  self.UpgradeItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.UpgradeItemList.BP_OnEntryInitialized, self, self.OnUpgradeItemListInitialized)
  self.UpgradeItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.UpgradeItemList.BP_OnEntryReleased, self, self.OnUpgradeItemListReleased)
  self.AreaItemList = self.WidgetBP.List_Tab_Tips_SelectArea
  self.AreaItemListBindEvents = {}
  self.AreaItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AreaItemList.BP_OnEntryInitialized, self, self.OnAreaItemListInitialized)
  self.AreaItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AreaItemList.BP_OnEntryReleased, self, self.OnAreaItemListReleased)
  self.AreaItemListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.AreaItemList.BP_OnListInitFinished, self, self.OnAreaItemListInitFinished)
  self.RealEstateUISystem = self:GetSubModuleSystem("RealEstateUISystem")
  self.HouseModule = self:GetOtherSubModule("House")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.House
  self.CoreHouseID = self.ParentSubModule.SubModuleConfig.CoreHouseID
  self.CurrencyCreateHandle = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.UpgradePanelOpened = false
  self.bInfoPanelVisible = false
  self.LastNavigateRealEstateTabItemIndex = nil
  self.bLastNavigatingRealEstateTabList = false
  self.bNavigatingToRealEstateTabList = false
  self.bNavigatingRealEstateItemList = false
  self.CurrentSelectAreaItemListIndex = 1
  self.CurrentLandMarkIconNavigateIndex = 0
  self.bHoveringCoreLandMarkIcon = true
  self.CurrentHoverLandMarkIconWidgetName = ""
  self.LastLandMarkIconNavigationItemId = nil
end

function c_UMG_RealEstate_Main:OnUnInitialize()
  self.FirstOpen = false
  self:ClearUniFallViewListHandle()
  self:ClearIconLoader()
end

function c_UMG_RealEstate_Main:OnShow()
  self.FirstOpen = true
  self.WidgetBP:PlayAnimation(self.WidgetBP.Tips_In)
  self.WidgetBP.Switch_Main_State:SetActiveWidgetIndex(0)
  self.WidgetBP.UMG_RealEstate_Price.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:RefreshBG(false)
  self:RefreshUIBaseInfo()
  self:RefreshUpgradePanel()
  self:RefreshHouseEventTabList()
  self:RefreshLandmarkLevel()
  self:CreateCurrencyWidget()
  self:RefreshIncomePanel()
  self:RefreshAreaList()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:AddOperation()
  self:Jump2HouseDetailPanel()
end

function c_UMG_RealEstate_Main:OnHidden()
  self.FirstOpen = false
  self:ClearCurrencyWidget()
  self.RealEstateUISystem:ClearLandmarkSelectedState()
  self:RemoveOperation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RealEstate_Main:OnHouseEventTabListInitialized(DelegateID, Index, Widget)
  local TabIndex = Index + 1
  local HouseEventIndex = self.RealEstateUISystem:GetHouseEventIndex2OrderMap()[TabIndex]
  local HouseEventData = self.RealEstateUISystem:GetHouseEventDataList()[HouseEventIndex]
  local TipCount = _SP.SPUtil.CountTableNum(HouseEventData)
  Widget.HandleKey_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget:SetVisibility(TipCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if TipCount > 0 then
    Widget:PlayAnimation(Widget.Common_In)
    Widget.Txt_ItemNum:SetText(string.format(" \195\151%d", TipCount))
    Widget.Txt_ItemContent:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.EventOrder2NameMap[HouseEventIndex]))
  end
  if 0 == Index and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Widget.HandleKey_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local IconIndex = HouseEventIndex
  if 3 == HouseEventIndex then
    local bFindCoreHouse = false
    for _, houseID in pairs(HouseEventData) do
      local P_HouseData = self.RealEstateUISystem:GetHouseServerData(houseID)
      if P_HouseData:IsCentralHouse() then
        bFindCoreHouse = true
        break
      end
    end
    if bFindCoreHouse then
      IconIndex = 4
    end
  end
  local HouseEventImgPath = self.ParentSubModule.SubModuleConfig.HouseEventIcons[IconIndex]
  self.IconLoader:LoadIcon(HouseEventImgPath, self, self.OnLoadHouseEventIcon, TabIndex)
  self:BindHouseEventTabListEvent(TabIndex, Widget)
end

function c_UMG_RealEstate_Main:OnHouseEventTabListReleased(DelegateID, Index, Widget)
  self:ClearHouseEventTabListEvent(Index + 1)
  Widget:PlayAnimation(Widget.Common_Out)
end

function c_UMG_RealEstate_Main:OnRealEstateItemListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local HouseListData = self.RealEstateUISystem:GetCurrHouseListData(self.CoreHouseID)
  if _SP.SPUtil.CountTableNum(HouseListData) <= 0 then
    return
  end
  local C_HouseData = HouseListData[ItemIndex]
  local P_HouseData = self.RealEstateUISystem:GetHouseServerData(C_HouseData.HouseID)
  local P_HouseState = self.RealEstateUISystem:GetHouseServerState(C_HouseData.HouseID)
  local HouseImagePath = C_HouseData.ImagePath
  local ActiveIndex = P_HouseState == UE.ESPHouseItemState.Opening and 1 or 0
  local CanBuyFlag = P_HouseState ~= UE.ESPHouseItemState.Opening and self.HouseModule:IsSatisfyHouseBuyPrice(C_HouseData.HouseID)
  local PriceText, DailyIncomeText = self:GetSurroundHousePriceText(P_HouseState, P_HouseData)
  local TrackBtnShowText = self:GetRealEstateItemBtnShowText(C_HouseData.HouseID)
  Widget.SPTxt_Business_Price_Num:SetText(C_HouseData.FullShopAddressSub)
  Widget.RichText_SkillDesc:SetText(PriceText)
  Widget.Panel_Price:SetVisibility(P_HouseState ~= UE.ESPHouseItemState.Opening and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Txt_Price:SetText(DailyIncomeText)
  Widget.Txt_Price_1:SetText(DailyIncomeText)
  Widget.Txt_Texture_Tips_Day:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100082))
  Widget.Txt_Texture_Tips_Day_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100082))
  Widget.Switch_Tittle_BG:SetActiveWidgetIndex(ActiveIndex)
  Widget.Switch_Tips:SetActiveWidgetIndex(ActiveIndex)
  Widget.Switch_Btn:SetActiveWidgetIndex(CanBuyFlag and 1 or 0)
  Widget.Txt_Texture_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100067))
  Widget.Panel_Texture:SetVisibility(CanBuyFlag and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Panel_Prompt:SetVisibility(CanBuyFlag and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Txt_Texture_Tips_1:SetText(P_HouseState == UE.ESPHouseItemState.Opening and _SP.MultiLanguageManager:GetLanguageTransData(1920100077) or _SP.MultiLanguageManager:GetLanguageTransData(1920100011))
  Widget.UMG_Common_Button_Short_Black.ButtonText:SetText(TrackBtnShowText)
  Widget.UMG_Common_Button_Short_Black.ButtonText_Enable:SetText(TrackBtnShowText)
  Widget.UMG_Common_Button_Short_Gold.ButtonText:SetText(TrackBtnShowText)
  Widget.UMG_Common_Button_Short_Gold.ButtonText_Enable:SetText(TrackBtnShowText)
  Widget.Txt_Texture_Tips_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100071))
  Widget.Txt_Texture_Tips_2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100071))
  Widget.Box_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_RealEstate_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.RealEstateItemInitFromEvent and CanBuyFlag and not self.RealEstateItemInitFromEventDone then
    if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      Widget.Img_RealEstate_Click:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.RealEstateItemInitFromEventDone = true
    local _, CurrIndex = self.RealEstateUISystem:GetRealEstateItemSelectedState()
    self.RealEstateUISystem:SetRealEstateItemSelectedState(CurrIndex, ItemIndex)
  end
  self.IconLoader:LoadIcon(C_HouseData.ImagePath, self, self.OnLoadRealEstateBanner, Widget.Img_RealEstate_Texture, P_HouseState)
  self:BindRealEstateItemListEvent(ItemIndex, Widget)
end

function c_UMG_RealEstate_Main:OnRealEstateItemListReleased(DelegateID, Index, Widget)
  if nil ~= Index then
    self:ClearRealEstateItemListEvent(Index + 1)
  end
end

function c_UMG_RealEstate_Main:OnUpgradeItemListInitialized(DelegateID, Index, Widget)
  local PropIndex = Index + 1
  local P_HouseData = self.RealEstateUISystem:GetHouseServerData(self.CoreHouseID)
  if _SP.SPUtil.CountTableNum(P_HouseData) > 0 then
    local Properties = P_HouseData.Properties
    local NextProperties = P_HouseData:IsAtMaxLevel() and Properties or P_HouseData.NextProperties
    local PropText = self:GetPropNameText(PropIndex)
    local AttrIconPath = self.ParentSubModule.SubModuleConfig.UpgradeAttrIconMap[PropIndex]
    Widget.TextBlock_AttributeName:SetText(PropText)
    Widget.TextBlock_Value:SetText(self.RealEstateUISystem:GetFormattedPrice(Properties[PropIndex]))
    Widget.SPRichTextBlock_PreviewValue:SetText(self.RealEstateUISystem:GetFormattedPrice(NextProperties[PropIndex]))
    Widget.HorizontalBox_Up:SetVisibility(P_HouseData:IsAtMaxLevel() and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    if nil ~= AttrIconPath then
      self.IconLoader:LoadIcon(AttrIconPath, self, self.OnLoadUpgradeItemAttrIcon)
    end
  end
end

function c_UMG_RealEstate_Main:OnLoadUpgradeItemAttrIcon(Image, Index)
  local Widget = self.UpgradeItemList:GetEntryWidgetFromItem(Index)
  if Image and Widget then
    Widget.Image_Attribute:SetBrushFromTexture(Image)
  end
end

function c_UMG_RealEstate_Main:OnUpgradeItemListReleased(DelegateID, Index, Widget)
  self:ClearRealEstateItemListEvent(Index + 1)
end

function c_UMG_RealEstate_Main:OnAreaItemListInitialized(DelegateID, Index, Widget)
  local UnlockedAreaIDList = self.ParentSubModule.SubModuleConfig.UnlockedAreaIDList
  local Index2NameIDMap = self.ParentSubModule.SubModuleConfig.Index2NameIDMap
  local IconActiveIndex = _SP.SPUtil.TableContains(UnlockedAreaIDList, Index + 1) and 0 or 1
  Widget.Switche_Icon:SetActiveWidgetIndex(IconActiveIndex)
  Widget.Switch_Grey:SetActiveWidgetIndex(IconActiveIndex)
  Widget.Txt_ItemContent:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Index2NameIDMap[Index + 1]))
  Widget.Txt_ItemContent_Grey:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Index2NameIDMap[Index + 1]))
  Widget.Panel_S:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:BindAreaItemListEvent(Index + 1, Widget)
end

function c_UMG_RealEstate_Main:OnAreaItemListReleased(DelegateID, Index, Widget)
  self:ClearAreaItemListEvent(Index + 1)
end

function c_UMG_RealEstate_Main:OnAreaItemListInitFinished()
  self:OnAreaItemClicked(_, 1)
end

function c_UMG_RealEstate_Main:OnCoreLandmarkClicked()
  self:ClickCoreLandmarkIcon()
  self.ParentSubModule:OnGuideAction("HouseGuide_Step3")
end

function c_UMG_RealEstate_Main:OnLandmarkClicked()
  self:ClickLandmarkIcon(1)
  self.ParentSubModule:OnGuideAction("HouseGuide_Step7")
end

function c_UMG_RealEstate_Main:OnLandmark1Clicked()
  self:ClickLandmarkIcon(2)
end

function c_UMG_RealEstate_Main:OnLandmark2Clicked()
  self:ClickLandmarkIcon(3)
end

function c_UMG_RealEstate_Main:OnLandmark3Clicked()
  self:ClickLandmarkIcon(4)
end

function c_UMG_RealEstate_Main:OnCoreLandmarkHovered()
  self:HoverCoreLandmarkIcon()
end

function c_UMG_RealEstate_Main:OnLandmarkHovered()
  self:HoverLandmarkIcon("UMG_RealEstate_Landmark")
end

function c_UMG_RealEstate_Main:OnLandmark1Hovered()
  self:HoverLandmarkIcon("UMG_RealEstate_Landmark_1")
end

function c_UMG_RealEstate_Main:OnLandmark2Hovered()
  self:HoverLandmarkIcon("UMG_RealEstate_Landmark_2")
end

function c_UMG_RealEstate_Main:OnLandmark3Hovered()
  self:HoverLandmarkIcon("UMG_RealEstate_Landmark_3")
end

function c_UMG_RealEstate_Main:OnCoreLandmarkUnHovered()
  self:UnHoverCoreLandmarkIcon()
end

function c_UMG_RealEstate_Main:OnLandmarkUnHovered()
  self:UnHoverLandmarkIcon("UMG_RealEstate_Landmark")
end

function c_UMG_RealEstate_Main:OnLandmark1UnHovered()
  self:UnHoverLandmarkIcon("UMG_RealEstate_Landmark_1")
end

function c_UMG_RealEstate_Main:OnLandmark2UnHovered()
  self:UnHoverLandmarkIcon("UMG_RealEstate_Landmark_2")
end

function c_UMG_RealEstate_Main:OnLandmark3UnHovered()
  self:UnHoverLandmarkIcon("UMG_RealEstate_Landmark_3")
end

function c_UMG_RealEstate_Main:OnCoreLandmarkPressed()
  self:PressCoreLandmarkIcon()
end

function c_UMG_RealEstate_Main:OnCoreLandmarkReleased()
  self:ReleaseCoreLandmarkIcon()
end

function c_UMG_RealEstate_Main:OnLandmarkPressed()
  self:PressLandmarkIcon("UMG_RealEstate_Landmark")
end

function c_UMG_RealEstate_Main:OnLandmark1Pressed()
  self:PressLandmarkIcon("UMG_RealEstate_Landmark_1")
end

function c_UMG_RealEstate_Main:OnLandmark2Pressed()
  self:PressLandmarkIcon("UMG_RealEstate_Landmark_2")
end

function c_UMG_RealEstate_Main:OnLandmark3Pressed()
  self:PressLandmarkIcon("UMG_RealEstate_Landmark_3")
end

function c_UMG_RealEstate_Main:OnLandmarkReleased()
  self:ReleaseLandmarkIcon("UMG_RealEstate_Landmark")
end

function c_UMG_RealEstate_Main:OnLandmark1Released()
  self:ReleaseLandmarkIcon("UMG_RealEstate_Landmark_1")
end

function c_UMG_RealEstate_Main:OnLandmark2Released()
  self:ReleaseLandmarkIcon("UMG_RealEstate_Landmark_2")
end

function c_UMG_RealEstate_Main:OnLandmark3Released()
  self:ReleaseLandmarkIcon("UMG_RealEstate_Landmark_3")
end

function c_UMG_RealEstate_Main:OnLongBlackTrackBtnClicked()
  self:TrackCoreRealEstate()
end

function c_UMG_RealEstate_Main:OnShortBlackTrackBtnClicked()
  self:TrackCoreRealEstate()
end

function c_UMG_RealEstate_Main:OnGoldShortUpgradeBtnClicked()
  self.WidgetBP.UMG_RealEstate_Core_Landmark.Btn_ClickArea:SetIsEnabled(false)
  if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.MoveUp_In) then
    self.WidgetBP:PlayAnimation(self.WidgetBP.MoveUp_In)
    self:RefreshBG(true)
  end
  self:SetWidgetLuaBindingLocalizedText("UITitle", 1920100072)
  self.WidgetBP.Switch_Main_State:SetActiveWidgetIndex(1)
  self.WidgetBP.UMG_RealEstate_Upgrade_Panel:PlayAnimation(self.WidgetBP.UMG_RealEstate_Upgrade_Panel.Common_In)
  self.WidgetBP.UMG_Common_Top.UMG_Common_Close_Btn.WidgetSwitcher_Btn:SetActiveWidgetIndex(1)
  self.WidgetBP.Switch_State:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Switch_State:SetActiveWidgetIndex(1)
  self:RefreshUpgradePanel()
  self.ParentSubModule:OnGuideAction("HouseGuide_Step4")
end

function c_UMG_RealEstate_Main:OnLongBlackUpgradeBtnClicked()
  local LevelMaxTipsNo = 1019900040
  local NotEnoughCoinTipsNo = 1920100087
  local P_CoreHouseData = self.RealEstateUISystem:GetHouseServerData(self.CoreHouseID)
  local HouseCoin = self.RealEstateUISystem:GetHouseCoin()
  local PopUpModule = self:GetOtherSubModule("Popup")
  if _SP.SPUtil.CountTableNum(P_CoreHouseData) > 0 then
    local LowLevel = math.min(P_CoreHouseData.Level, P_CoreHouseData.MaxLevel)
    local HighLevel = math.min(LowLevel + 1, P_CoreHouseData.MaxLevel)
    if LowLevel >= HighLevel then
      PopUpModule:ShowToastWidgetByID(LevelMaxTipsNo)
      return
    end
    if P_CoreHouseData.LevelUpCost == nil or HouseCoin < P_CoreHouseData.LevelUpCost then
      PopUpModule:ShowToastWidgetByID(NotEnoughCoinTipsNo)
      return
    end
  end
  _SP.Logger.LogFormat("c_UMG_RealEstate_Main>>>OnLongBlackUpgradeBtnClicked>>>Rep_HouseV2LevelUp>>>HouseID:%d", self.CoreHouseID)
  self.HouseModule:Rep_HouseV2LevelUp(self.CoreHouseID)
  self.ParentSubModule:OnGuideAction("HouseGuide_Step5")
end

function c_UMG_RealEstate_Main:OnButtonDisabledClicked()
  if self.PopupModule then
    self.PopupModule:ShowToastWidgetByID(1920100087)
    return
  end
end

function c_UMG_RealEstate_Main:OnRealEstatePriceClicked()
  _SP.AudioUtil.PlayAudioAt2DSync(14005)
  if not self.HouseModule:HasHouseV2Income() then
    local PopUpModule = self:GetOtherSubModule("Popup")
    local P_HouseState = self.RealEstateUISystem:GetHouseServerState(self.CoreHouseID)
    if P_HouseState ~= UE.ESPHouseItemState.Opening then
      PopUpModule:ShowToastWidgetByID(1920100086)
    else
      local NextRefreshCountdown = self.RealEstateUISystem:GetNextRefreshCountdown()
      if nil ~= NextRefreshCountdown then
        PopUpModule:ShowToastWidgetByID(1920100085, nil, NextRefreshCountdown)
      else
        PopUpModule:ShowToastWidgetByID(1920100069)
      end
    end
    return
  end
  self.HouseModule:Req_HouseIncome()
end

function c_UMG_RealEstate_Main:OnRealEstatePriceHovered()
  self.WidgetBP.UMG_RealEstate_Price.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealEstate_Main:OnRealEstatePriceUnHovered()
  self.WidgetBP.UMG_RealEstate_Price.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealEstate_Main:Btn_ClickArea_Icon_OnClicked()
end

function c_UMG_RealEstate_Main:Btn_ClickArea_OnClicked()
  local _, CurrState = self.RealEstateUISystem:GetLandmarkSelectedState()
  local Arg_1 = {
    WidgetBP = self.WidgetBP,
    AnimationName = "InfoPanel_Out",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayInfoPanelOutAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  if _SP.SPUtil.CountTableNum(CurrState) > 0 then
    if 1 == self.WidgetBP.Switch_Main_State:GetActiveWidgetIndex() then
      _SP.Logger.LogFormat("c_UMG_RealEstate_Main>>>Btn_ClickArea_OnClicked>>>UpgradePanelHasOpened")
      return
    end
    self:PlayUserWidgetAnimation(Arg_1)
    if CurrState.CoreLandmark then
      if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
        self.WidgetBP.UMG_RealEstate_Core_Landmark:PlayAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.UnSelect)
        self.WidgetBP.UMG_RealEstate_Core_Landmark:PlayAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
      end
    else
      for k, v in pairs(CurrState) do
        local LandmarkIcon = self.WidgetBP[k]
        if v then
          LandmarkIcon:PlayAnimation(LandmarkIcon.Select, 0, 1, UE.EUMGSequencePlayMode.Reverse)
        end
      end
    end
    self.RealEstateUISystem:ClearLandmarkSelectedState()
  end
end

function c_UMG_RealEstate_Main:OnPlayMoveUpOutAnimEnd()
  self.WidgetBP.UMG_RealEstate_Core_Landmark.Btn_ClickArea:SetIsEnabled(true)
  self.WidgetBP.Btn_ClickArea:SetIsEnabled(true)
  self.WidgetBP.Switch_Main_State:SetActiveWidgetIndex(0)
  self.RealEstateUISystem:ClearLandmarkSelectedState()
  self:ClickCoreLandmarkIcon()
end

function c_UMG_RealEstate_Main:OnPlayLevelMaxInAnimEnd()
  self:RestoreInfoPanelFromUpgradeState()
end

function c_UMG_RealEstate_Main:OnPlayInfoPanelOutAnimEnd()
  self.WidgetBP.InfoPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.bInfoPanelVisible = false
  self:UpdateOperation()
end

function c_UMG_RealEstate_Main:OnCloseBtnClicked()
  if self.WidgetBP.InfoPanel:GetRenderOpacity() >= 1 then
    self:Btn_ClickArea_OnClicked()
    return
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_RealEstate_Main:OnBackBtnClicked()
  self:RestoreInfoPanelFromUpgradeState()
  self.ParentSubModule:OnGuideAction("HouseGuide_Step6")
end

function c_UMG_RealEstate_Main:OnAreaItemClicked(DelegateID, ItemIndex)
  local UnlockedAreaIDList = self.ParentSubModule.SubModuleConfig.UnlockedAreaIDList
  local AreaItem = self.WidgetBP.List_Tab_Tips_SelectArea:GetEntryWidgetFromItem(ItemIndex - 1)
  if _SP.SPUtil.TableContains(UnlockedAreaIDList, ItemIndex) then
    AreaItem.Panel_S:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1920100112)
    end
  end
end

function c_UMG_RealEstate_Main:OnAreaItemHovered(DelegateID, ItemIndex)
  self.CurrentSelectAreaItemListIndex = ItemIndex
  local UnlockedAreaIDList = self.ParentSubModule.SubModuleConfig.UnlockedAreaIDList
  local AreaItem = self.WidgetBP.List_Tab_Tips_SelectArea:GetEntryWidgetFromItem(ItemIndex - 1)
  if _SP.SPUtil.TableContains(UnlockedAreaIDList, ItemIndex) then
    return
  else
    AreaItem.Panel_S:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_RealEstate_Main:OnAreaItemUnHovered(DelegateID, ItemIndex)
  local UnlockedAreaIDList = self.ParentSubModule.SubModuleConfig.UnlockedAreaIDList
  local AreaItem = self.WidgetBP.List_Tab_Tips_SelectArea:GetEntryWidgetFromItem(ItemIndex - 1)
  if _SP.SPUtil.TableContains(UnlockedAreaIDList, ItemIndex) then
    return
  else
    AreaItem.Panel_S:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealEstate_Main:OnHouseEventTabHovered(ItemIndex)
  local CurrWidget = self.HouseEventTabList:GetEntryWidgetFromItem(ItemIndex - 1)
  if CurrWidget then
    CurrWidget.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_RealEstate_Main:OnHouseEventTabUnHovered(ItemIndex)
  local CurrWidget = self.HouseEventTabList:GetEntryWidgetFromItem(ItemIndex - 1)
  if CurrWidget then
    CurrWidget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealEstate_Main:OnRealEstateItemClicked(DelegateID, ItemIndex)
  local _, CurrIndex = self.RealEstateUISystem:GetRealEstateItemSelectedState()
  self.RealEstateUISystem:SetRealEstateItemSelectedState(CurrIndex, ItemIndex)
  local PrevWidget, CurrWidget
  if math.max(CurrIndex, 1) == CurrIndex then
    PrevWidget = self.RealEstateItemList:GetEntryWidgetFromItem(CurrIndex - 1)
  end
  CurrWidget = self.RealEstateItemList:GetEntryWidgetFromItem(ItemIndex - 1)
  if nil ~= PrevWidget then
    PrevWidget.Img_RealEstate_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
    PrevWidget.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if CurrWidget then
      self:OnRealEstateItemTrackBtnClicked(nil, ItemIndex, 0 == CurrWidget.Switch_Btn:GetActiveWidgetIndex())
    end
  else
    CurrWidget.Img_RealEstate_Click:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    CurrWidget.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_RealEstate_Main:OnRealEstateItemHovered(DelegateID, ItemIndex)
end

function c_UMG_RealEstate_Main:OnRealEstateItemUnHovered(DelegateID, ItemIndex)
end

function c_UMG_RealEstate_Main:OnRealEstateItemTrackBtnClicked(DelegateID, ItemIndex, IsBlack)
  local HouseRegionModule = self:GetOtherSubModule("HouseRegion")
  local HouseRegionNavSystem = HouseRegionModule and HouseRegionModule.SubSystems and HouseRegionModule.SubSystems.HouseRegionNavSystem or nil
  local HouseListData = self.RealEstateUISystem:GetCurrHouseListData(self.CoreHouseID)
  local C_HouseData = HouseListData[ItemIndex]
  if HouseRegionNavSystem and HouseRegionNavSystem:IsSurroundHouseTracked(C_HouseData.HouseID) then
    if HouseRegionNavSystem then
      HouseRegionNavSystem:RemoveSurroundHouseTrackedTag(C_HouseData.HouseID)
    end
    self:RefreshRealEstateItemTrackState(C_HouseData, ItemIndex, IsBlack)
    return
  end
  local PrevTracedHouseID = self.NavModule:GetFirstNavPointIDByNavType(self.NavType) or 0
  local PrevTracedHouseServerData = self.RealEstateUISystem:GetHouseServerData(PrevTracedHouseID)
  if _SP.SPUtil.CountTableNum(PrevTracedHouseServerData) > 0 and HouseRegionNavSystem then
    HouseRegionNavSystem:RemoveSurroundHouseTrackedTag(PrevTracedHouseID)
  end
  local WorldID = C_HouseData.WorldID
  local TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.SurroundHouse
  if HouseRegionNavSystem then
    WorldID, TagType = HouseRegionNavSystem:SetSurroundHouseTrackedTag(C_HouseData.HouseID)
    WorldID = WorldID or C_HouseData.WorldID
    if not TagType then
      TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.SurroundHouse
    end
  elseif HouseRegionModule then
    HouseRegionModule:RegisterToMap(C_HouseData.HouseID)
  end
  self:RefreshRealEstateItemTrackState(C_HouseData, ItemIndex, IsBlack)
  _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
    IntArgs = {
      WorldID,
      TagType,
      C_HouseData.HouseID
    }
  }, false)
  self.ParentSubModule:OnGuideAction("HouseGuide_Step8")
end

function c_UMG_RealEstate_Main:OnRealEstateItemTrackBtnHovered(DelegateID, ItemIndex)
end

function c_UMG_RealEstate_Main:OnRealEstateItemTrackBtnUnHovered(DelegateID, ItemIndex)
end

function c_UMG_RealEstate_Main:OnHouseEventTabItemClicked(DelegateID, ItemIndex)
  local HouseEventEnum = self.RealEstateUISystem:GetHouseEventEnum()
  local HouseEventDataList = self.RealEstateUISystem:GetHouseEventDataList()
  local HouseEventIndex = self.RealEstateUISystem:GetHouseEventIndex2OrderMap()[ItemIndex]
  if HouseEventIndex == HouseEventEnum.CanBuy then
    local CanBuyIDList = HouseEventDataList[HouseEventIndex]
    if _SP.SPUtil.CountTableNum(CanBuyIDList) > 0 then
      if CanBuyIDList[1] == self.CoreHouseID then
        self:ClickCoreLandmarkIcon()
      else
        local SurroundHouseListID = self.RealEstateUISystem:GetSurroundHouseListIDByHouseID(CanBuyIDList[1])
        self:ClickLandmarkIcon(SurroundHouseListID, true)
      end
    end
  elseif HouseEventIndex == HouseEventEnum.CanLevelUp then
    local CanLevelUpIDList = HouseEventDataList[HouseEventIndex]
    if _SP.SPUtil.CountTableNum(CanLevelUpIDList) > 0 then
      self:ClickCoreLandmarkIcon(1)
    end
  elseif HouseEventIndex == HouseEventEnum.CanOpening then
    local CanOpeningIDList = HouseEventDataList[HouseEventIndex]
    if _SP.SPUtil.CountTableNum(CanOpeningIDList) > 0 then
      self:ClickCoreLandmarkIcon()
    end
  end
end

function c_UMG_RealEstate_Main:OnHouseEventTabItemHovered(DelegateID, ItemIndex)
  local TabItem = self.HouseEventTabList:GetEntryWidgetFromItem(ItemIndex - 1)
  if TabItem then
    TabItem.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.LastNavigateRealEstateTabItemIndex = ItemIndex
  end
end

function c_UMG_RealEstate_Main:OnHouseEventTabItemUnHovered(DelegateID, ItemIndex)
  local TabItem = self.HouseEventTabList:GetEntryWidgetFromItem(ItemIndex - 1)
  if TabItem then
    TabItem.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealEstate_Main:OnHouseEventTabItemPressed(DelegateID, ItemIndex)
  local TabItem = self.HouseEventTabList:GetEntryWidgetFromItem(ItemIndex - 1)
  if TabItem then
    TabItem:PlayAnimation(TabItem.Click)
  end
end

function c_UMG_RealEstate_Main:OnHouseEventTabItemReleased(DelegateID, ItemIndex)
  local TabItem = self.HouseEventTabList:GetEntryWidgetFromItem(ItemIndex - 1)
  if TabItem then
    TabItem:PlayAnimation(TabItem.Click, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_RealEstate_Main:OnLoadHouseEventIcon(Image, Index)
  local Widget = self.HouseEventTabList:GetEntryWidgetFromItem(Index)
  if Image and Widget then
    Widget.Img_Icon:SetBrushFromTexture(Image)
  end
end

function c_UMG_RealEstate_Main:OnPlayLevelUpInAnimEnd()
  self.WidgetBP.Switch_State:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealEstate_Main:OnPlayLevelMaxAnimEnd()
  self:OnBackBtnClicked()
end

function c_UMG_RealEstate_Main:OnLoadRealEstateIcon(Image, WidgetList)
  if Image and _SP.SPUtil.CountTableNum(WidgetList) > 0 then
    for _, Widget in pairs(WidgetList) do
      Widget:SetBrushFromTexture(Image)
    end
  end
end

function c_UMG_RealEstate_Main:OnLoadRealEstateBanner(Image, Widget, HouseState)
  if Image and Widget then
    local ImageMaterial = Widget:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseTexture", Image)
      local Desaturation = HouseState == UE.ESPHouseItemState.Opening and 0 or 1
      ImageMaterial:SetScalarParameterValue("Desaturation", Desaturation)
    end
  end
end

function c_UMG_RealEstate_Main:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_BagMain : PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local CurrencyTypeList = {}
  for Index, Item in ipairs(self.HouseModule:GetCurrencyBarItemList()) do
    CurrencyTypeList[Index] = {
      currencyType = Item.MoneyType,
      isShowAdd = Item.bShowAdd,
      luaObject = self,
      Callback = self.OnClickAddCoin,
      args = {
        Param_CoinType = ItemTableReader:GetMoneyItemID(Item.MoneyType),
        Index = Index
      }
    }
  end
  UMG_Common_CurrencyList:OnShowListCurrencyWithCallback(CurrencyTypeList)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  local FeatureKey = "House"
  UMG_Common_CurrencyList:OnShowRuleBtn(FeatureKey)
end

function c_UMG_RealEstate_Main:OnClickAddCoin(ParamTab)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_CommonShopUI_Main : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemList = {}
  ItemList[1] = ParamTab.Param_CoinType
  local args = {
    ItemListIds = ItemList,
    CurClickIndex = ParamTab.Index
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_RealEstate_Main:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_RealEstate_Main:OnShow popup is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("UITitle", 1920100015)
end

function c_UMG_RealEstate_Main:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_RealEstate_Main:RestoreInfoPanelFromUpgradeState()
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "MoveUp_Out",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayMoveUpOutAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  if 1 == self.WidgetBP.Switch_Main_State:GetActiveWidgetIndex() then
    self.WidgetBP.Btn_ClickArea:SetIsEnabled(false)
    if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.MoveUp_Out) then
      self:PlayUserWidgetAnimation(Args)
      self:RefreshBG(false)
    end
    self:SetWidgetLuaBindingLocalizedText("UITitle", 1920100015)
    self.WidgetBP.Switch_State:SetActiveWidgetIndex(0)
    self.WidgetBP.Switch_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_Common_Top.UMG_Common_Close_Btn.WidgetSwitcher_Btn:SetActiveWidgetIndex(0)
  end
end

function c_UMG_RealEstate_Main:RefreshUIBaseInfo()
  local C_CoreHouseData = self.RealEstateUISystem:GetHouseData(self.CoreHouseID)
  local P_CoreHouseData = self.RealEstateUISystem:GetHouseServerData(self.CoreHouseID)
  if _SP.SPUtil.CountTableNum(C_CoreHouseData) > 0 then
    local PropertyName = _SP.MultiLanguageManager:GetLanguageTransData(self.HouseModule:GetHousePropertyOwnerName(self.CoreHouseID))
    local RealEstateTitle = P_CoreHouseData.State == UE.ESPHouseItemState.Opening and string.format("%s(%s)", C_CoreHouseData.BusinessName, C_CoreHouseData.FullShopAddressSub) or C_CoreHouseData.FullShopAddressSub
    local CoreRealEstateIconPath = self:GetCoreRealEstateIconPath(self.CoreHouseID)
    local CoreRealEstateHouseImgPath = C_CoreHouseData.ImagePath
    local IconWidgetList = {
      self.WidgetBP.UMG_RealEstate_Core_Landmark.Img_Core_Landmark_Icon,
      self.WidgetBP.UMG_Real_Estate_OpeningForBusiness.Img_Business_Title_Icon
    }
    self.IconLoader:LoadIcon(CoreRealEstateIconPath, self, self.OnLoadRealEstateIcon, IconWidgetList)
    self.IconLoader:LoadIcon(CoreRealEstateHouseImgPath, self, self.OnLoadRealEstateBanner, self.WidgetBP.UMG_Real_Estate_OpeningForBusiness.Img_Business_Icon, P_CoreHouseData.State)
    local LevelTxtVisibility = P_CoreHouseData.State == UE.ESPHouseItemState.Opening and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    self.WidgetBP.UMG_RealEstate_Core_Landmark.OpeningForBusiness:SetVisibility(LevelTxtVisibility)
    self.WidgetBP.UMG_Real_Estate_OpeningForBusiness.UMG_Common_Button_Short_Gold:SetVisibility(P_CoreHouseData:IsAtMaxLevel() and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_Real_Estate_OpeningForBusiness.HorizontalBox_Lv:SetVisibility(P_CoreHouseData.State == UE.ESPHouseItemState.Opening and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    local CoreRealEstateShowText = P_CoreHouseData.State == UE.ESPHouseItemState.Opening and C_CoreHouseData.BusinessName or C_CoreHouseData.FullShopAddressSub
    local LinearColor = self.HouseModule:IsSatisfyHouseBuyPrice(self.CoreHouseID) and _SP.UIUtil.HexToFLinearColor("040404FF") or _SP.UIUtil.HexToFLinearColor("730F0CFF")
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    self.WidgetBP.UMG_Real_Estate_OpeningForBusiness.SPTxt_Business_Price:SetColorAndOpacity(SlateColor)
    self:SetWidgetLuaBindingValue("CoreRealEstateTitle", RealEstateTitle)
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstateLevel", 1920100081)
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstateProperty", 1920100083)
    self:SetWidgetLuaBindingValue("CoreRealEstatePropertyName", PropertyName)
    self:SetWidgetLuaBindingValue("CoreRealEstatePopularityNum", P_CoreHouseData.Properties[1])
    self:SetWidgetLuaBindingValue("CoreRealEstateReviewNum", P_CoreHouseData.Properties[2])
    self:SetWidgetLuaBindingValue("CoreRealEstatePassengerNum", P_CoreHouseData.Properties[3])
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstateIncomeTips", 1920100071)
    self:SetWidgetLuaBindingValue("CoreRealEstateIncomeForecast", self.RealEstateUISystem:GetFormattedPrice(P_CoreHouseData.EstimateIncome))
    self:SetWidgetLuaBindingValue("CoreRealEstatePrice", self.RealEstateUISystem:GetFormattedPrice(P_CoreHouseData.Price))
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstatePriceDesc", 1920100011)
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstateMissionTips", 1920100049)
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstateShortGoldBtnText", 1920100072)
    self:SetWidgetLuaBindingValue("CoreLandmarkBusinessName", CoreRealEstateShowText)
    self:SetWidgetLuaBindingValue("RefreshTime", "04:00")
    self.WidgetBP.UMG_Real_Estate_OpeningForBusiness.SPTxt_Business_Title_NotOpen:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100062))
    local HexColor = P_CoreHouseData.State == UE.ESPHouseItemState.Opening and "f1e5a7ff" or "efefefff"
    LinearColor = _SP.UIUtil.HexToFLinearColor(HexColor)
    SlateColor.SpecifiedColor = LinearColor
    self.WidgetBP.UMG_RealEstate_Core_Landmark.Txt_Position:SetDefaultColorAndOpacity(SlateColor)
    self:RefreshCoreRealEstateTrackState()
  end
end

function c_UMG_RealEstate_Main:RefreshUpgradePanel(ByServer)
  local C_CoreHouseData = self.RealEstateUISystem:GetHouseData(self.CoreHouseID)
  local P_CoreHouseData = self.RealEstateUISystem:GetHouseServerData(self.CoreHouseID)
  local _, CoinIconPath, CoinNameID = self.RealEstateUISystem:GetHouseCoinInfo()
  local HouseCoin = self.RealEstateUISystem:GetHouseCoin()
  local UMG_RealEstate_Upgrade_Panel = self.WidgetBP.UMG_RealEstate_Upgrade_Panel
  local UMG_Real_Estate_OpeningForBusiness = self.WidgetBP.UMG_Real_Estate_OpeningForBusiness
  if _SP.SPUtil.CountTableNum(P_CoreHouseData) > 0 then
    local LowLevel = math.min(P_CoreHouseData.Level, P_CoreHouseData.MaxLevel)
    local HighLevel = math.min(LowLevel + 1, P_CoreHouseData.MaxLevel)
    local PropertyItemNum = math.max(_SP.SPUtil.CountTableNum(P_CoreHouseData.Properties), _SP.SPUtil.CountTableNum(P_CoreHouseData.NextProperties))
    local LevelBaseIncome, NextLevelBaseIncome, LevelUpCost = P_CoreHouseData.LevelBaseIncome, P_CoreHouseData.NextLevelBaseIncome, P_CoreHouseData.LevelUpCost
    local NotEnoughCoin = nil == LevelUpCost or HouseCoin < LevelUpCost
    if LowLevel == HighLevel then
      NextLevelBaseIncome = LevelBaseIncome
    end
    if self.UpgradeItemList:GetEntryListNum() <= 0 then
      self.UpgradeItemList:BP_SetListItems(PropertyItemNum)
    else
      self.UpgradeItemList:BP_ResetItems(PropertyItemNum)
    end
    self:SetWidgetLuaBindingValue("LowLevel", LowLevel)
    self:SetWidgetLuaBindingValue("HighLevel", HighLevel)
    self:SetWidgetLuaBindingValue("PrevBasicIncome", self.RealEstateUISystem:GetFormattedPrice(LevelBaseIncome))
    self:SetWidgetLuaBindingValue("NextBasicIncome", self.RealEstateUISystem:GetFormattedPrice(NextLevelBaseIncome))
    self:SetWidgetLuaBindingValue("Profit", self.RealEstateUISystem:GetFormattedPrice(NextLevelBaseIncome))
    self:SetWidgetLuaBindingLocalizedText("BasicIncomeDesc", 1920100075)
    self:SetWidgetLuaBindingValue("CoinCost", self.RealEstateUISystem:GetFormattedPrice(P_CoreHouseData.LevelUpCost) or 0)
    self:SetWidgetLuaBindingValue("BusinessName", C_CoreHouseData.BusinessName)
    self:SetWidgetLuaBindingLocalizedText("UpgradeBtnText", 1920100072)
    self:SetWidgetLuaBindingValue("CoreLandmarkLevelNum", LowLevel)
    self:SetWidgetLuaBindingValue("CoreRealEstateLevelNum", LowLevel)
    UMG_RealEstate_Upgrade_Panel.Switch_Lv_MAX:SetActiveWidgetIndex(LowLevel == HighLevel and 0 or 1)
    UMG_RealEstate_Upgrade_Panel.Switch_Text_State:SetActiveWidgetIndex(LowLevel == HighLevel and 1 or 0)
    UMG_RealEstate_Upgrade_Panel.VerticalBox_1:SetVisibility(LowLevel == HighLevel and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    UMG_RealEstate_Upgrade_Panel.UMG_Common_Button_Long_Black_C_0.ButtonText:SetVisibility(NotEnoughCoin and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    UMG_RealEstate_Upgrade_Panel.UMG_Common_Button_Long_Black_C_0.ButtonText_Enable:SetVisibility(NotEnoughCoin and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    UMG_RealEstate_Upgrade_Panel.Switch_btn:SetActiveWidgetIndex(NotEnoughCoin and 1 or 0)
    local LinearColor = self:GetHouseCoinAmountColor(NotEnoughCoin)
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    UMG_RealEstate_Upgrade_Panel.SPTxt_Upgrade_Lv_Max_1:SetColorAndOpacity(SlateColor)
    local DayText = _SP.MultiLanguageManager:GetLanguageTransData(1920100082)
    self:SetWidgetLuaBindingLocalizedText("BasicIncomeDesc2", 1920100084)
    self.WidgetBP.UMG_RealEstate_Upgrade.Txt_Position_1:SetText(string.format("%s%s", LevelBaseIncome, DayText))
    UMG_RealEstate_Upgrade_Panel.Txt_Address:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100074))
    LinearColor = LowLevel >= HighLevel and _SP.UIUtil.HexToFLinearColor("F1D073FF") or _SP.UIUtil.HexToFLinearColor("FFFFFFFF")
    SlateColor.SpecifiedColor = LinearColor
    if LowLevel >= HighLevel then
      self:SetWidgetLuaBindingLocalizedText("CoreRealEstateLevelNum", 1900999046)
    else
      self:SetWidgetLuaBindingValue("CoreRealEstateLevelNum", LowLevel)
    end
    UMG_Real_Estate_OpeningForBusiness.SPTxt_Business_Lv_Num:SetColorAndOpacity(SlateColor)
    UMG_Real_Estate_OpeningForBusiness.SPTxt_Business_Lv:SetVisibility(LowLevel == HighLevel and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    UMG_RealEstate_Upgrade_Panel.SPTxt_Upgrade_Max:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1900999046))
    _SP.Logger.LogFormat("c_UMG_RealEstate_Main>>>RefreshUpgradePanel>>>ByServer:%s", ByServer)
    if ByServer then
      self:PlayUpgradeAnimEffect(LowLevel, HighLevel)
    end
  end
end

function c_UMG_RealEstate_Main:RefreshLandmarkLevel()
  local LandmarkIndex2Widget = self.ParentSubModule.SubModuleConfig.Landmark_Index_To_Widget
  local P_CoreHouseState = self.RealEstateUISystem:GetHouseServerState(self.CoreHouseID)
  for i, widgetName in pairs(LandmarkIndex2Widget) do
    local HouseListData = self.RealEstateUISystem:GetHouseListData(self.CoreHouseID, i)
    local Landmark = self.WidgetBP[widgetName]
    local HasOpenedNum, FullHouseAmount = 0, _SP.SPUtil.CountTableNum(HouseListData)
    for j, c_houseData in pairs(HouseListData) do
      local HouseState = self.RealEstateUISystem:GetHouseServerState(c_houseData.HouseID)
      if HouseState == UE.ESPHouseItemState.Opening then
        HasOpenedNum = HasOpenedNum + 1
      end
    end
    local FieldName, LevelNum = string.format("Landmark%dLevelNum", i), string.format("%d/%d", HasOpenedNum, FullHouseAmount)
    self:SetWidgetLuaBindingValue(FieldName, LevelNum)
    Landmark.Panel_Deco:SetVisibility(P_CoreHouseState == UE.ESPHouseItemState.Opening and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Landmark.Panel_RealEstate_Content:SetVisibility(P_CoreHouseState == UE.ESPHouseItemState.Opening and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    local IconPath = P_CoreHouseState == UE.ESPHouseItemState.Opening and "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_RealEstate_Nearby_Get.T_Navigation_Hud_RealEstate_Nearby_Get" or "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_RealEstate_Nearby_Locked.T_Navigation_Hud_RealEstate_Nearby_Locked"
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadRealEstateIcon, {
      Landmark.Img_RealEstate_Icon
    })
  end
end

function c_UMG_RealEstate_Main:RefreshIncomePanel(ByServer)
  local _, ClaimIncome = self.RealEstateUISystem:GetHouseClaimIncome()
  local EstimateIncome = self.RealEstateUISystem:GetHouseEstimateIncome()
  local HouseState = self.RealEstateUISystem:GetHouseServerState(self.CoreHouseID)
  local UMG_RealEstate_Price = self.WidgetBP.UMG_RealEstate_Price
  _SP.Logger.Log(string.format("c_UMG_RealEstate_Main>>>RefreshIncomePanel>>>ClaimIncome:%s>>>EstimateIncome:%s", ClaimIncome, EstimateIncome))
  UMG_RealEstate_Price:SetVisibility(HouseState == UE.ESPHouseItemState.Opening and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("RealEstatePriceGamepadText", 1920100113)
  self:SetWidgetLuaBindingLocalizedText("Estimate", 1920100106)
  self:SetWidgetLuaBindingLocalizedText("Claim", 1920100106)
  self:SetWidgetLuaBindingLocalizedText("EstimateIncomeTitle", 1920100107)
  self:SetWidgetLuaBindingValue("EstimateIncomeAmount", self.RealEstateUISystem:GetFormattedPrice(EstimateIncome))
  self:SetWidgetLuaBindingValue("Income", self.RealEstateUISystem:GetFormattedPrice(ClaimIncome))
  UMG_RealEstate_Price.Panel_Prompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  UMG_RealEstate_Price.Img_Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
  UMG_RealEstate_Price.Panel_VX_Highlight:SetVisibility(UE.ESlateVisibility.Collapsed)
  if ClaimIncome > 0 then
    UMG_RealEstate_Price.Panel_Prompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    UMG_RealEstate_Price.Img_Gold:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    UMG_RealEstate_Price.Panel_VX_Highlight:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    UMG_RealEstate_Price.Switch_BG:SetActiveWidgetIndex(0)
    UMG_RealEstate_Price.Switch_CanClaim:SetActiveWidgetIndex(0)
    UMG_RealEstate_Price.Switch_Pice_Num_BG:SetActiveWidgetIndex(0)
  else
    self:SetWidgetLuaBindingValue("Income", self.RealEstateUISystem:GetFormattedPrice(0))
    UMG_RealEstate_Price.Switch_BG:SetActiveWidgetIndex(1)
    UMG_RealEstate_Price.Switch_CanClaim:SetActiveWidgetIndex(1)
    UMG_RealEstate_Price.Switch_Pice_Num_BG:SetActiveWidgetIndex(1)
  end
  if ByServer then
    UMG_RealEstate_Price:PlayAnimation(UMG_RealEstate_Price.RevenueAdd_In)
  end
end

function c_UMG_RealEstate_Main:RefreshHouseEventTabList()
  local HouseEventTabLen = _SP.SPUtil.CountTableNum(self.RealEstateUISystem:GetHouseEventIndex2OrderMap())
  if self.HouseEventTabList:GetEntryListNum() <= 0 then
    self.HouseEventTabList:BP_SetListItems(HouseEventTabLen)
  else
    self.HouseEventTabList:BP_ResetItems(HouseEventTabLen)
  end
  local TipsPanelVisibility = HouseEventTabLen <= 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBP.Over_Tips:SetVisibility(TipsPanelVisibility)
end

function c_UMG_RealEstate_Main:RefreshAreaList()
  local Index2NameIDMap = self.ParentSubModule.SubModuleConfig.Index2NameIDMap
  self.AreaItemList:BP_SetListItems(_SP.SPUtil.CountTableNum(Index2NameIDMap))
end

function c_UMG_RealEstate_Main:RefreshBG(bUpgradePanelOpen)
  self.UpgradePanelOpened = bUpgradePanelOpen
  self.WidgetBP.Panel_Icon:SetVisibility(not bUpgradePanelOpen and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.VerticalBox_Income:SetVisibility(not bUpgradePanelOpen and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Panel_List:SetVisibility(not bUpgradePanelOpen and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Real_Estate_OpeningForBusiness:SetVisibility(not bUpgradePanelOpen and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealEstate_Main:RefreshCoreRealEstateTrackState()
  local CoreShortBlackBtnTextID = self:GetTrackBtnShowText(self.CoreHouseID)
  self:SetWidgetLuaBindingLocalizedText("CoreRealEstateLongBtnText", CoreShortBlackBtnTextID)
  self:SetWidgetLuaBindingLocalizedText("CoreRealEstateShortBlackBtnText", CoreShortBlackBtnTextID)
end

function c_UMG_RealEstate_Main:RefreshRealEstateItemTrackState(HouseData, ItemIndex, IsBlack)
  local ItemWidget = self.RealEstateItemList:GetEntryWidgetFromItem(ItemIndex - 1)
  local BtnText = self:GetRealEstateItemBtnShowText(HouseData.HouseID)
  if ItemWidget then
    local CommonBtn
    if IsBlack then
      CommonBtn = ItemWidget.UMG_Common_Button_Short_Black
    else
      CommonBtn = ItemWidget.UMG_Common_Button_Short_Gold
    end
    CommonBtn.ButtonText:SetText(BtnText)
    CommonBtn.ButtonText_Enable:SetText(BtnText)
  end
end

function c_UMG_RealEstate_Main:RefreshBusinessPanel()
  local P_CoreHouseData = self.RealEstateUISystem:GetHouseServerData(self.CoreHouseID)
  local HouseCoin = self.RealEstateUISystem:GetHouseCoin()
  local UMG_Real_Estate_OpeningForBusiness = self.WidgetBP.UMG_Real_Estate_OpeningForBusiness
  local Switch_State = UMG_Real_Estate_OpeningForBusiness.Switch_State
  local Switcher_State = UMG_Real_Estate_OpeningForBusiness.Switcher_State
  local Switch_Btn = UMG_Real_Estate_OpeningForBusiness.Switch_Btn
  if P_CoreHouseData:IsToBeOpened() then
    Switch_State:SetActiveWidgetIndex(2)
    Switcher_State:SetActiveWidgetIndex(1)
    Switch_Btn:SetActiveWidgetIndex(0)
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstateMissionTips", 1920100049)
  elseif P_CoreHouseData:IsOpening() then
    Switch_State:SetActiveWidgetIndex(0)
    Switcher_State:SetActiveWidgetIndex(0)
    Switch_Btn:SetActiveWidgetIndex(1)
  else
    Switch_State:SetActiveWidgetIndex(1)
    Switcher_State:SetActiveWidgetIndex(1)
    Switch_Btn:SetActiveWidgetIndex(0)
    self:SetWidgetLuaBindingLocalizedText("CoreRealEstateMissionTips", 1920100049)
  end
  if P_CoreHouseData:IsAtMaxLevel() then
    Switch_Btn:SetActiveWidgetIndex(0)
    UMG_Real_Estate_OpeningForBusiness.Panel_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealEstate_Main:PlayHouseCoinAddedAnim()
  if not self.UpgradePanelOpened then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Coin_In)
  end
end

function c_UMG_RealEstate_Main:GetPropNameText(PropIndex)
  local PropNameIDMap = self.ParentSubModule.SubModuleConfig.Prop_NameID_Map
  return _SP.MultiLanguageManager:GetLanguageTransData(PropNameIDMap[PropIndex])
end

function c_UMG_RealEstate_Main:GetHouseCoinAmountColor(NotEnough)
  local DefaultColor = _SP.UIUtil.HexToFLinearColor("9D9C95FF")
  local NotEnoughColor = _SP.UIUtil.HexToFLinearColor("730F0CFF")
  return NotEnough and NotEnoughColor or DefaultColor
end

function c_UMG_RealEstate_Main:GetSurroundHousePriceText(HouseState, HouseData)
  local PriceText, DailyIncomeText = "", ""
  local ShowIncome = math.max(0, HouseData.InCome > 0 and HouseData.InCome or HouseData.EstimateIncome)
  DailyIncomeText = string.format("%s", self.RealEstateUISystem:GetFormattedPrice(ShowIncome))
  if self.HouseModule:IsSatisfyHouseBuyPrice(HouseData.HouseID) then
    PriceText = string.format("<N_Highlight26>%s</>", self.RealEstateUISystem:GetFormattedPrice(HouseData.Price))
  else
    PriceText = string.format("<N_Warn26>%s</>", self.RealEstateUISystem:GetFormattedPrice(HouseData.Price))
  end
  return PriceText, DailyIncomeText
end

function c_UMG_RealEstate_Main:GetCoreRealEstateIconPath(HouseID)
  return self.HouseModule:GetHouseIconPath(HouseID)
end

function c_UMG_RealEstate_Main:GetRealEstateItemBtnShowText(HouseID)
  local TextID = 1920100020
  if self.NavModule ~= nil and self.NavModule:IsInNavigation(self.NavType, HouseID) then
    TextID = 1930200012
  end
  local TrackBtnShowText = _SP.MultiLanguageManager:GetLanguageTransData(TextID)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    TrackBtnShowText = _SP.RichTextUtil.TryRichTextConversation("<RickTextImage_Input Key=\"Gamepad_A\"/>") .. TrackBtnShowText
  end
  return TrackBtnShowText
end

function c_UMG_RealEstate_Main:GetTrackBtnShowText(HouseID)
  local TextID = 1920100012
  if self.NavModule ~= nil and self.NavModule:IsInNavigation(self.NavType, HouseID) then
    TextID = 1930300008
  end
  return TextID
end

function c_UMG_RealEstate_Main:TrackCoreRealEstate()
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  local HouseRegionNavSystem = HouseRegionSubModule and HouseRegionSubModule.SubSystems and HouseRegionSubModule.SubSystems.HouseRegionNavSystem or nil
  if self.NavModule:IsInNavigation(self.NavType, self.CoreHouseID) then
    self.NavModule:EndNavigation(self.NavType)
    self:RefreshCoreRealEstateTrackState()
    return
  end
  local C_CoreHouseData = self.RealEstateUISystem:GetHouseData(self.CoreHouseID)
  HouseRegionSubModule:SetNavPoint(self.CoreHouseID)
  self:RefreshCoreRealEstateTrackState()
  local WorldID = C_CoreHouseData.WorldID
  local TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.House
  if HouseRegionNavSystem then
    local MapWorldID, MapTagType = HouseRegionNavSystem:GetHouseMapTagInfo(self.CoreHouseID)
    WorldID = MapWorldID or WorldID
    TagType = MapTagType or TagType
  end
  _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SystemJump", {
    IntArgs = {
      WorldID,
      TagType,
      self.CoreHouseID
    }
  }, false)
end

function c_UMG_RealEstate_Main:PlayUpgradeAnimEffect(LowLevel, HighLevel)
  self.WidgetBP.Switch_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Switch_State:SetRenderOpacity(1)
  self.WidgetBP.UMG_RealEstate_Upgrade.Txt_Upgrade_Lv_Max:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1900999046))
  if LowLevel < HighLevel then
    self.WidgetBP.UMG_RealEstate_Upgrade.Switch_Max:SetActiveWidgetIndex(0)
    self.WidgetBP.UMG_RealEstate_Upgrade:PlayAnimation(self.WidgetBP.UMG_RealEstate_Upgrade.LevelUp_In)
    self.WidgetBP.UMG_RealEstate_Upgrade_Panel:PlayAnimation(self.WidgetBP.UMG_RealEstate_Upgrade_Panel.LevelUp_Update)
    _SP.Logger.LogFormat("c_UMG_RealEstate_Main>>>PlayUpgradeAnimEffect>>>LowLevel < HighLevel")
  elseif LowLevel == HighLevel then
    local Args = {
      WidgetBP = self.WidgetBP.UMG_RealEstate_Upgrade,
      AnimationName = "LevelMax_In",
      bIsReusable = false,
      LuaObject = self,
      Callback = self.OnPlayLevelMaxInAnimEnd,
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    }
    self.WidgetBP.UMG_RealEstate_Upgrade.Switch_Max:SetActiveWidgetIndex(1)
    self:PlayUserWidgetAnimation(Args)
    self.WidgetBP.UMG_RealEstate_Upgrade_Panel:PlayAnimation(self.WidgetBP.UMG_RealEstate_Upgrade_Panel.LevelMax_Update)
    _SP.Logger.LogFormat("c_UMG_RealEstate_Main>>>PlayUpgradeAnimEffect>>>LowLevel == HighLevel")
  end
  self.WidgetBP.UMG_RealEstate_Upgrade_Panel.UMG_Common_Button_Long_Black_C_0:SetVisibility(LowLevel == HighLevel and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealEstate_Main:ClickCoreLandmarkIcon(ForceActiveIndex)
  self:RefreshBusinessPanel()
  if 1 == ForceActiveIndex then
    self:OnGoldShortUpgradeBtnClicked()
  else
    self.WidgetBP.Switch_Main_State:SetActiveWidgetIndex(0)
  end
  local _, CurrMark = self.RealEstateUISystem:GetLandmarkSelectedState()
  if _SP.SPUtil.CountTableNum(CurrMark) <= 0 then
    self.WidgetBP.InfoPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.bInfoPanelVisible = true
    self:UpdateOperation()
    self.WidgetBP:PlayAnimation(self.WidgetBP.InfoPanel_In)
  end
  local selectingLandmarkIconName
  for key, _ in pairs(CurrMark) do
    selectingLandmarkIconName = key
    break
  end
  local selectingLandmarkIcon = self.WidgetBP[selectingLandmarkIconName]
  if selectingLandmarkIcon then
    selectingLandmarkIcon:PlayAnimation(selectingLandmarkIcon.UnSelect)
  end
  self.WidgetBP:StopAnimation(self.WidgetBP.CoreProperty_Hover)
  self.WidgetBP:StopAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.Hover)
  self.WidgetBP:PlayAnimation(self.WidgetBP.CoreProperty_Select, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.Hover)
  self.RealEstateUISystem:SetLandmarkSelectedState("CoreLandmark", true)
  if self.bNavigatingToRealEstateTabList then
    self:SaveAndQuitRealEstateTabItemNavigation()
  else
    self:SaveAndQuitLandMarkIconNavigation()
  end
end

function c_UMG_RealEstate_Main:HoverCoreLandmarkIcon()
  local _, CurrMark = self.RealEstateUISystem:GetLandmarkSelectedState()
  if not CurrMark.CoreLandmark then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      self.WidgetBP.UMG_RealEstate_Core_Landmark:PlayAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.Focus)
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.CoreProperty_Hover)
      self.WidgetBP.UMG_RealEstate_Core_Landmark:PlayAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.Hover)
    end
  end
  self.bHoveringCoreLandMarkIcon = true
end

function c_UMG_RealEstate_Main:UnHoverCoreLandmarkIcon()
  local _, CurrMark = self.RealEstateUISystem:GetLandmarkSelectedState()
  if not CurrMark.CoreLandmark and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.WidgetBP:PlayAnimation(self.WidgetBP.CoreProperty_Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    self.WidgetBP.UMG_RealEstate_Core_Landmark:PlayAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_RealEstate_Main:PressCoreLandmarkIcon()
  local CoreLandmarkIcon = self.WidgetBP.UMG_RealEstate_Core_Landmark
  CoreLandmarkIcon:PlayAnimation(CoreLandmarkIcon.Click)
end

function c_UMG_RealEstate_Main:ReleaseCoreLandmarkIcon()
  local CoreLandmarkIcon = self.WidgetBP.UMG_RealEstate_Core_Landmark
  CoreLandmarkIcon:PlayAnimation(CoreLandmarkIcon.Click, 0, 1, UE.EUMGSequencePlayMode.Reverse)
end

function c_UMG_RealEstate_Main:ClickLandmarkIcon(Index, fromEvent)
  if not fromEvent then
  end
  local _, CurrMark = self.RealEstateUISystem:GetLandmarkSelectedState()
  local P_CoreHouseState = self.RealEstateUISystem:GetHouseServerState(self.CoreHouseID)
  if P_CoreHouseState ~= UE.ESPHouseItemState.Opening then
    self.PopupModule:ShowToastWidgetByID(1920100109)
    return
  end
  if _SP.SPUtil.CountTableNum(CurrMark) <= 0 then
    self.WidgetBP.InfoPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.bInfoPanelVisible = true
    self:UpdateOperation()
    self.WidgetBP:PlayAnimation(self.WidgetBP.InfoPanel_In)
  end
  local Landmark2WidgetMap = self.RealEstateUISystem:GetLandmark2WidgetMap()
  local WidgetName = Landmark2WidgetMap[Index]
  if CurrMark[WidgetName] then
    return
  else
    local selectingLandmarkIconName
    for key, _ in pairs(CurrMark) do
      selectingLandmarkIconName = key
      break
    end
    local selectingLandmarkIcon = self.WidgetBP[selectingLandmarkIconName]
    if selectingLandmarkIcon then
      selectingLandmarkIcon:PlayAnimation(selectingLandmarkIcon.UnSelect)
    end
  end
  local LandmarkIcon = self.WidgetBP[WidgetName]
  LandmarkIcon:PlayAnimation(LandmarkIcon.Select)
  LandmarkIcon.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.RealEstateUISystem:SetLandmarkSelectedState(WidgetName, true)
  local HouseListData = self.RealEstateUISystem:GetHouseListData(self.CoreHouseID, Index)
  local HouseListTitle = self.RealEstateUISystem:GetHouseListTitle(self.CoreHouseID, Index)
  local PurchasedSurroundHouseAmount = self.RealEstateUISystem:GetPurchasedSurroundHouseAmount(self.CoreHouseID, Index)
  if nil == fromEvent then
  end
  self.RealEstateItemInitFromEvent = fromEvent
  self.RealEstateItemInitFromEventDone = false
  self.RealEstateItemList:BP_SetListItems(_SP.SPUtil.CountTableNum(HouseListData))
  self.WidgetBP.Switch_Main_State:SetActiveWidgetIndex(2)
  self.WidgetBP.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(HouseListTitle))
  self.WidgetBP.Txt_Title_Score:SetText(string.format("%s/%s", PurchasedSurroundHouseAmount, _SP.SPUtil.CountTableNum(HouseListData)))
  if CurrMark.CoreLandmark then
    self.WidgetBP:PlayAnimation(self.WidgetBP.CoreProperty_UnSelect)
    if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      self.WidgetBP.UMG_RealEstate_Core_Landmark:PlayAnimation(self.WidgetBP.UMG_RealEstate_Core_Landmark.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
    end
  end
  if self.bNavigatingToRealEstateTabList then
    self:SaveAndQuitRealEstateTabItemNavigation()
  else
    self:SaveAndQuitLandMarkIconNavigation()
  end
  _SP.UIManager:SetNextNavigationTo(self.RealEstateItemList, 0)
  self.bNavigatingRealEstateItemList = true
end

function c_UMG_RealEstate_Main:HoverLandmarkIcon(WidgetName)
  local LandmarkIcon = self.WidgetBP[WidgetName]
  local _, CurrMark = self.RealEstateUISystem:GetLandmarkSelectedState()
  if not CurrMark[WidgetName] then
    _SP.Logger.Log(string.format("c_UMG_RealEstate_Main>>>HoverLandmarkIcon>>>WidgetName:%s", WidgetName))
    if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      LandmarkIcon.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      LandmarkIcon:PlayAnimation(LandmarkIcon.Hover)
    end
  end
  self.bHoveringCoreLandMarkIcon = false
  self.CurrentHoverLandMarkIconWidgetName = WidgetName
end

function c_UMG_RealEstate_Main:UnHoverLandmarkIcon(WidgetName)
  local LandmarkIcon = self.WidgetBP[WidgetName]
  local _, CurrMark = self.RealEstateUISystem:GetLandmarkSelectedState()
  if not CurrMark[WidgetName] then
    _SP.Logger.Log(string.format("c_UMG_RealEstate_Main>>>UnHoverLandmarkIcon>>>WidgetName:%s", WidgetName))
    LandmarkIcon.Img_RealEstate_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    LandmarkIcon:PlayAnimation(LandmarkIcon.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_RealEstate_Main:PressLandmarkIcon(WidgetName)
  local LandmarkIcon = self.WidgetBP[WidgetName]
  LandmarkIcon:PlayAnimation(LandmarkIcon.Click)
end

function c_UMG_RealEstate_Main:ReleaseLandmarkIcon(WidgetName)
  local LandmarkIcon = self.WidgetBP[WidgetName]
  LandmarkIcon:PlayAnimation(LandmarkIcon.Click, 0, 1, UE.EUMGSequencePlayMode.Reverse)
end

function c_UMG_RealEstate_Main:ClearUniFallViewListHandle()
  if self.HouseEventTabListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HouseEventTabListInitHandle)
    self.HouseEventTabListInitHandle = nil
  end
  if nil ~= self.HouseEventTabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.HouseEventTabListReleaseHandle)
    self.HouseEventTabListReleaseHandle = nil
  end
  if nil ~= self.RealEstateItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RealEstateItemListInitHandle)
    self.RealEstateItemListInitHandle = nil
  end
  if nil ~= self.RealEstateItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RealEstateItemListReleaseHandle)
    self.RealEstateItemListReleaseHandle = nil
  end
  if nil ~= self.UpgradeItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UpgradeItemListInitHandle)
    self.UpgradeItemListInitHandle = nil
  end
  if nil ~= self.UpgradeItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UpgradeItemListReleaseHandle)
    self.UpgradeItemListReleaseHandle = nil
  end
end

function c_UMG_RealEstate_Main:ClearIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RealEstate_Main:ClearAreaItemListEvent(ItemIndex)
  local AreaItemEvent = self.AreaItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(AreaItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AreaItemEvent.OnBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AreaItemEvent.OnBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AreaItemEvent.OnBtnUnHovered)
  end
  self.AreaItemListBindEvents[ItemIndex] = nil
end

function c_UMG_RealEstate_Main:ClearRealEstateItemListEvent(ItemIndex)
  local RealEstateItemEvent = self.RealEstateItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(RealEstateItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnBtnUnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnTrackBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnTrackBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnTrackBtnUnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnGoldTrackBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnGoldTrackBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RealEstateItemEvent.OnGoldTrackBtnUnHovered)
  end
  self.RealEstateItemListBindEvents[ItemIndex] = nil
end

function c_UMG_RealEstate_Main:ClearHouseEventTabListEvent(ItemIndex)
  local HouseEventTabEvent = self.HouseEventTabListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(HouseEventTabEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseEventTabEvent.OnBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseEventTabEvent.OnBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseEventTabEvent.OnBtnUnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseEventTabEvent.OnBtnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(HouseEventTabEvent.OnBtnReleased)
  end
  self.HouseEventTabListBindEvents[ItemIndex] = nil
end

function c_UMG_RealEstate_Main:BindAreaItemListEvent(ItemIndex, Widget)
  self:ClearAreaItemListEvent(ItemIndex)
  if not self.AreaItemListBindEvents[ItemIndex] then
    self.AreaItemListBindEvents[ItemIndex] = {}
  end
  self.AreaItemListBindEvents[ItemIndex] = {
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnAreaItemClicked, ItemIndex),
    OnBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnAreaItemHovered, ItemIndex),
    OnBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnAreaItemUnHovered, ItemIndex)
  }
end

function c_UMG_RealEstate_Main:BindRealEstateItemListEvent(ItemIndex, Widget)
  self:ClearRealEstateItemListEvent(ItemIndex)
  if not self.RealEstateItemListBindEvents[ItemIndex] then
    self.RealEstateItemListBindEvents[ItemIndex] = {}
  end
  self.RealEstateItemListBindEvents[ItemIndex] = {
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRealEstateItemClicked, ItemIndex),
    OnBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnRealEstateItemHovered, ItemIndex),
    OnBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnRealEstateItemUnHovered, ItemIndex),
    OnTrackBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Button_Short_Black.Button.OnClicked, self, self.OnRealEstateItemTrackBtnClicked, ItemIndex, true),
    OnTrackBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Button_Short_Black.Button.OnHovered, self, self.OnRealEstateItemTrackBtnHovered, ItemIndex),
    OnTrackBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Button_Short_Black.Button.OnUnhovered, self, self.OnRealEstateItemTrackBtnUnHovered, ItemIndex),
    OnGoldTrackBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Button_Short_Gold.Button.OnClicked, self, self.OnRealEstateItemTrackBtnClicked, ItemIndex, false),
    OnGoldTrackBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Button_Short_Gold.Button.OnHovered, self, self.OnRealEstateItemTrackBtnHovered, ItemIndex),
    OnGoldTrackBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Button_Short_Gold.Button.OnUnhovered, self, self.OnRealEstateItemTrackBtnUnHovered, ItemIndex)
  }
end

function c_UMG_RealEstate_Main:BindHouseEventTabListEvent(ItemIndex, Widget)
  self:ClearHouseEventTabListEvent(ItemIndex)
  if not self.HouseEventTabListBindEvents[ItemIndex] then
    self.HouseEventTabListBindEvents[ItemIndex] = {}
  end
  self.HouseEventTabListBindEvents[ItemIndex] = {
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnHouseEventTabItemClicked, ItemIndex),
    OnBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnHouseEventTabItemHovered, ItemIndex),
    OnBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnHouseEventTabItemUnHovered, ItemIndex),
    OnBtnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, self.OnHouseEventTabItemPressed, ItemIndex),
    OnBtnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, self.OnHouseEventTabItemReleased, ItemIndex)
  }
end

function c_UMG_RealEstate_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    self:OnRemoveGamepadOperation()
  end
end

function c_UMG_RealEstate_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if 2 == self.WidgetBP.Switch_Main_State:GetActiveWidgetIndex() and 1 == self.WidgetBP.InfoPanel:GetRenderOpacity() then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B and true == bIsTrigger then
      if self.bLastNavigatingRealEstateTabList then
        self:ReturnToLastRealEstateTabItemNavigation()
      else
        if self.LastLandMarkIconNavigationItemId ~= nil then
          self:ReturnToLastLandMarkIconNavigation()
        else
        end
      end
      self.bNavigatingRealEstateItemList = false
      self:OnCloseBtnClicked()
    end
    return true
  end
  if self.bNavigatingToRealEstateTabList then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B and true == bIsTrigger then
      self:ReturnToLastLandMarkIconNavigation()
      self.bNavigatingToRealEstateTabList = false
    end
    return true
  end
  if 1 == self.WidgetBP.Switch_Main_State:GetActiveWidgetIndex() then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      if true == bIsTrigger then
        self:OnBackBtnClicked()
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      if true == bIsTrigger then
        local P_CoreHouseState = self.RealEstateUISystem:GetHouseServerState(self.CoreHouseID)
        if P_CoreHouseState == UE.ESPHouseItemState.Opening then
          self:OnLongBlackUpgradeBtnClicked()
        end
      end
      return true
    end
    return true
  end
  if true == bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self.bNavigatingRealEstateItemList = false
      self:OnCloseBtnClicked()
      if self.bLastNavigatingRealEstateTabList then
        self:ReturnToLastRealEstateTabItemNavigation()
      else
        self:ReturnToLastLandMarkIconNavigation()
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
      if false == self.bInfoPanelVisible or self.WidgetBP.InfoPanel:GetRenderOpacity() < 1 then
        self:OnRealEstatePriceClicked()
        return true
      end
      if 0 == self.WidgetBP.Switch_Main_State:GetActiveWidgetIndex() then
        local P_CoreHouseState = self.RealEstateUISystem:GetHouseServerState(self.CoreHouseID)
        if P_CoreHouseState ~= UE.ESPHouseItemState.Opening then
          self:OnLongBlackTrackBtnClicked()
        else
          self:OnShortBlackTrackBtnClicked()
        end
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      if false == self.bInfoPanelVisible then
        self:OnAreaItemClicked(nil, self.CurrentSelectAreaItemListIndex)
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      if false == self.bInfoPanelVisible or self.WidgetBP.InfoPanel:GetRenderOpacity() < 1 then
        return true
      end
      local P_CoreHouseState = self.RealEstateUISystem:GetHouseServerState(self.CoreHouseID)
      if P_CoreHouseState == UE.ESPHouseItemState.Opening then
        self:OnGoldShortUpgradeBtnClicked()
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
      if true == self.bInfoPanelVisible or 1 == self.WidgetBP.InfoPanel:GetRenderOpacity() then
        return true
      end
      self:SaveAndQuitLandMarkIconNavigation()
      self.bNavigatingToRealEstateTabList = true
      _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Tab_Tips, 0)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up then
      if self.CurrentSelectAreaItemListIndex > 1 then
        local UnlockedAreaIDList = self.ParentSubModule.SubModuleConfig.UnlockedAreaIDList
        if _SP.SPUtil.TableContains(UnlockedAreaIDList, self.CurrentSelectAreaItemListIndex - 1) then
          self:OnAreaItemUnHovered(nil, self.CurrentSelectAreaItemListIndex)
          self:OnAreaItemHovered(nil, self.CurrentSelectAreaItemListIndex - 1)
        else
          self:OnAreaItemClicked(nil, self.CurrentSelectAreaItemListIndex - 1)
        end
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down then
      if self.CurrentSelectAreaItemListIndex < self.AreaItemList:GetEntryListNum() then
        local UnlockedAreaIDList = self.ParentSubModule.SubModuleConfig.UnlockedAreaIDList
        if _SP.SPUtil.TableContains(UnlockedAreaIDList, self.CurrentSelectAreaItemListIndex + 1) then
          self:OnAreaItemUnHovered(nil, self.CurrentSelectAreaItemListIndex)
          self:OnAreaItemHovered(nil, self.CurrentSelectAreaItemListIndex + 1)
        else
          self:OnAreaItemClicked(nil, self.CurrentSelectAreaItemListIndex + 1)
        end
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        self:UpdateLandMarkIconNavigation(UIInputEvent.AxisValue, UIInputEvent.NavInputKey)
      end
      return true
    end
  end
  return false
end

function c_UMG_RealEstate_Main:UpdateRealEstateItemBtnText()
  local HouseListData = self.RealEstateUISystem:GetCurrHouseListData(self.CoreHouseID)
  for Index, C_HouseData in pairs(HouseListData) do
    local TrackBtnShowText = self:GetRealEstateItemBtnShowText(C_HouseData.HouseID)
    local Widget = self.RealEstateItemList:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      Widget.UMG_Common_Button_Short_Black.ButtonText:SetText(TrackBtnShowText)
      Widget.UMG_Common_Button_Short_Black.ButtonText_Enable:SetText(TrackBtnShowText)
      Widget.UMG_Common_Button_Short_Gold.ButtonText:SetText(TrackBtnShowText)
      Widget.UMG_Common_Button_Short_Gold.ButtonText_Enable:SetText(TrackBtnShowText)
    end
  end
end

function c_UMG_RealEstate_Main:OnEnterGamepadOperation()
  if self.bNavigatingRealEstateItemList == true then
    _SP.UIManager:SetNextNavigationTo(self.RealEstateItemList, 0)
  elseif true == self.bInfoPanelVisible then
    self:SaveAndQuitLandMarkIconNavigation()
  elseif self.LastLandMarkIconNavigationItemId ~= nil then
    self:ReturnToLastLandMarkIconNavigation()
  else
    _SP.UIManager:ResetCurrentNavigationView()
    _SP.UIManager:ReArriveCurrentNavigationView()
  end
  local HouseEventTabWidget = self.HouseEventTabList:GetEntryWidgetFromItem(0)
  if HouseEventTabWidget and HouseEventTabWidget.HandleKey_Btn then
    HouseEventTabWidget.HandleKey_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP.HandleKey_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateRealEstateItemBtnText()
end

function c_UMG_RealEstate_Main:OnRemoveGamepadOperation()
  local HouseEventTabWidget = self.HouseEventTabList:GetEntryWidgetFromItem(0)
  if HouseEventTabWidget and HouseEventTabWidget.HandleKey_Btn then
    HouseEventTabWidget.HandleKey_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP.HandleKey_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:UpdateRealEstateItemBtnText()
end

function c_UMG_RealEstate_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_RealEstate_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  if self.WidgetBP.Operation_Overlay then
    local OverlaySlot = self.WidgetBP.Operation_Overlay:AddChild(Controller.WidgetBP)
    OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
  self:UpdateOperation()
end

function c_UMG_RealEstate_Main:UpdateOperation()
  if not self.OperationController then
    return
  end
  if self.bInfoPanelVisible then
    local OperationListGamepad = {
      {DescID = 1000012122}
    }
    self.OperationController:SetOperationOnGamepad(OperationListGamepad)
  else
    local OperationListGamepad = {
      {DescID = 1000012121},
      {DescID = 1000012122}
    }
    self.OperationController:SetOperationOnGamepad(OperationListGamepad)
  end
end

function c_UMG_RealEstate_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_RealEstate_Main:SaveAndQuitRealEstateTabItemNavigation()
  if self.bNavigatingToRealEstateTabList == true then
    self.bLastNavigatingRealEstateTabList = true
    _SP.UIManager:ResetCurrentNavigationView()
    _SP.UIManager:ResetAllNavigation()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Img_Mian_2D_BG)
    self.bNavigatingToRealEstateTabList = false
  end
end

function c_UMG_RealEstate_Main:ReturnToLastRealEstateTabItemNavigation()
  if self.bNavigatingToRealEstateTabList == false and self.bLastNavigatingRealEstateTabList == true then
    _SP.UIManager:ResetCurrentNavigationView()
    _SP.UIManager:ResetAllNavigation()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Tab_Tips, self.LastNavigateRealEstateTabItemIndex - 1)
    self.bNavigatingToRealEstateTabList = true
    self.bNavigatingRealEstateItemList = false
    self.bLastNavigatingRealEstateTabList = false
  end
end

function c_UMG_RealEstate_Main:SaveAndQuitLandMarkIconNavigation()
  if self.LastLandMarkIconNavigationItemId == nil then
    self.LastLandMarkIconNavigationItemId = _SP.UIManager:GetCurrentNavigationItemID()
    _SP.UIManager:ResetAllNavigation()
  end
end

function c_UMG_RealEstate_Main:ReturnToLastLandMarkIconNavigation()
  if self.LastLandMarkIconNavigationItemId ~= nil then
    _SP.UIManager:ResetCurrentNavigationView()
    _SP.UIManager:ResetAllNavigation()
    _SP.UIManager:NavigationToItem(self.LastLandMarkIconNavigationItemId)
    self.bNavigatingRealEstateItemList = false
    self.LastLandMarkIconNavigationItemId = nil
  end
end

function c_UMG_RealEstate_Main:UpdateLandMarkIconNavigation(MoveVec, Direction)
  if self.LastLandMarkIconNavigationItemId ~= nil then
    return
  end
  if self.bHoveringCoreLandMarkIcon == true then
    if Direction == _SP.UIManager.UIManagerConfig.UINavigationEvent.Up then
      local LuaVector2D = _SP.TypeConversion.toLuaVector2D(MoveVec)
      local LuaVector = _SP.BaseType.FVector:new(LuaVector2D.x, LuaVector2D.y, 0)
      local CrossValue = LuaVector:cross(_SP.BaseType.FVector:new(0, 1, 0))
      local DotValue = LuaVector2D:dot(_SP.BaseType.FVector2D:new(0, 1))
      if CrossValue.z > 0 then
        self.CurrentHoverLandMarkIconWidgetName = "UMG_RealEstate_Landmark_3"
      elseif CrossValue.z < 0 then
        self.CurrentHoverLandMarkIconWidgetName = "UMG_RealEstate_Landmark"
      end
      if self.WidgetBP[self.CurrentHoverLandMarkIconWidgetName] then
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP[self.CurrentHoverLandMarkIconWidgetName])
      end
    end
  elseif self.CurrentHoverLandMarkIconWidgetName == "UMG_RealEstate_Landmark_2" and Direction == _SP.UIManager.UIManagerConfig.UINavigationEvent.Left then
    local LuaVector2D = _SP.TypeConversion.toLuaVector2D(MoveVec)
    local LuaVector = _SP.BaseType.FVector:new(LuaVector2D.x, LuaVector2D.y, 0)
    local CrossValue = LuaVector:cross(_SP.BaseType.FVector:new(-1, 0, 0))
    local DotValue = LuaVector2D:dot(_SP.BaseType.FVector2D:new(-1, 0))
    if CrossValue.z >= 0 then
      self.CurrentHoverLandMarkIconWidgetName = "UMG_RealEstate_Landmark_3"
      if self.WidgetBP[self.CurrentHoverLandMarkIconWidgetName] then
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP[self.CurrentHoverLandMarkIconWidgetName])
      end
    elseif CrossValue.z < 0 then
      _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UMG_RealEstate_Core_Landmark)
      return
    end
  end
end

function c_UMG_RealEstate_Main:Jump2HouseDetailPanel()
  local OpenJumpHouseID, LandmarkName = self.RealEstateUISystem:GetOpenJumpHouseID()
  if OpenJumpHouseID and LandmarkName then
    local FuncName = string.format("On%sClicked", LandmarkName)
    if self[FuncName] and type(self[FuncName]) == "function" then
      self[FuncName](self)
    end
  end
end

return c_UMG_RealEstate_Main
