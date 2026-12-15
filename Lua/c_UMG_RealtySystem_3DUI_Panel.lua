local c_UMG_RealtySystem_3DUI_Panel = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_RealtySystem_3DUI_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_RS_3DUI_Reward_Open_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Conditions_Text_Conditions_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_MouseTooltip_Text_Purchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_MouseTooltip_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_3DUI_Price_Text_PriceHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Require_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Require_Text_Require_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_EnhanceAttr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_EnhanceAttr_Text_EnhanceAttr_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Reward_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_BasicInfo_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_BasicInfo_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Reward_Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Earnings_Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Conditions_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Purchased_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Text_Earnings_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Open_Text_Earnings_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_BasicInfo_PrimaryEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_BasicInfo_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Open_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_MouseTooltip_Text_Purchase_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_3DUI_MouseTooltip_Mouse_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_BasicInfo_SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CornerTag_Size_Text_Size_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CornerTag_Size_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Cohabitant_Text_Cohabitant_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Cohabitant_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Cohabitant_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_StewardSkills_Text_StewardSkills_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Requirement_Text_RequirementTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Requirement_Text_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Requirement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Cohabitant_1_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Cohabitant_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_StewardSkills_1_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Cohabitant_1_Text_Cohabitant_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_1_Text_StewardSkills_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StaffInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_StaffInfo_Text_StaffInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StaffInfo_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HouseInfoWidgetSystem = self:GetSubModuleSystem("HouseInfoWidgetSystem")
  self.HouseModule = self:GetOtherSubModule("House")
  self.bHouseDependenciesReady = self.HouseInfoWidgetSystem ~= nil and self.HouseModule ~= nil
  if not self.bHouseDependenciesReady then
    local MissingDependencies = {}
    if not self.HouseInfoWidgetSystem then
      table.insert(MissingDependencies, "HouseInfoWidgetSystem")
    end
    if not self.HouseModule then
      table.insert(MissingDependencies, "House")
    end
    _SP.Logger.LogError("c_UMG_RealtySystem_3DUI_Panel missing required dependencies: %s", table.concat(MissingDependencies, ", "))
  end
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  self.HomesteadButlerModule = self:GetOtherSubModule("HomesteadButler")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.AttrList = self.WidgetBP.UMG_RS_3DUI_EnhanceAttr.UniFallView_Attr
  self.AttrRequiredList = self.WidgetBP.UMG_RS_3DUI_Require.UniFallView_Require
  self.RewardItemsList = self.WidgetBP.UMG_RS_3DUI_Reward.UniFallView_Require
  self.RewardOpenedItemsList = self.WidgetBP.UMG_RS_3DUI_Reward_Open.UniFallView_Require
  self.CohabitantItemsList = self.WidgetBP.UMG_RS_3DUI_Cohabitant_1.UniFallView_Avatar
  self.StewardSkillsItemsList = self.WidgetBP.UMG_RS_3DUI_StewardSkills.UniFallView_Skill
  self.StewardSkillsOpenedItemsList = self.WidgetBP.UMG_RS_3DUI_StewardSkills_1.UniFallView_Skill
  self.SkillStatus = {}
  self.AttrListEvents = {}
  self.AttrRequiredListEvents = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:InitData()
  self:InitDeviceHandle()
  if self.bHouseDependenciesReady then
    self:InitListHandle()
    self:RegisterDelegateEvents()
    self:BindInputAction()
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnUnInitialize()
  self:UnInitDeviceHandle()
  self:UnInitListHandle()
  self:UnregisterDelegateEvents()
  self:UnBindInputAction()
  self:ClearIconLoader()
end

function c_UMG_RealtySystem_3DUI_Panel:OnShow()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  if not self.bHouseDependenciesReady then
    return
  end
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  if HouseV2Data and HouseV2Data:IsIntelHouse() and self.IntelCenterModule then
    self.IntelCenterModule:Req_IntelCenterInfo()
  end
  if HouseV2Data and self.HomesteadButlerModule and HouseV2Data.HouseType == _SP.CommonEnumType.EnmHouseType.Interior then
    self.HomesteadButlerModule:RequestHouseButlerInfo(HouseID)
  else
    self:RefreshPanel()
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnHidden()
end

function c_UMG_RealtySystem_3DUI_Panel:InitData()
  self.HouseInteriorButlerSkillTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseInteriorButlerSkillTable)
end

function c_UMG_RealtySystem_3DUI_Panel:OnHouseStateChanged(HouseID, CurrentState)
  if not HouseID then
    return
  end
  self:RefreshPanelForHouseBuySuccessful()
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Get_In",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayGetInAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_RealtySystem_3DUI_Panel:OnPlayGetInAnimEnd()
  self:RefreshPanel()
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Common_In",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayCommonInAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
  self.WidgetBP.Bg:PlayAnimation(self.WidgetBP.Bg.Common_In)
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  if not ItemsidePanelModule then
    return
  end
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local RewardList = self:_GetPatrolRewards(HouseID)
  if RewardList and #RewardList > 0 then
    ItemsidePanelModule:PushNewNormalItem(RewardList, ItemsidePanelModule.SubModuleConfig.NormalItemType.Item)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnPlayCommonInAnimEnd()
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Common_Out",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayCommonOutAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_RealtySystem_3DUI_Panel:OnPlayCommonOutAnimEnd()
  if self.bHouseDependenciesReady then
    self.HouseInfoWidgetSystem:FinishBuyHouse()
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnLoadIcon(Image, Widget, bIsMaterial)
  if Image and Widget then
    if bIsMaterial then
      local Material = Widget:GetDynamicMaterial()
      if Material then
        Material:SetTextureParameterValue("BaseColorTexture", Image)
      end
    else
      Widget:SetBrushFromTexture(Image)
    end
  end
end

function c_UMG_RealtySystem_3DUI_Panel:ClearIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RealtySystem_3DUI_Panel:InitDeviceHandle()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_RealtySystem_3DUI_Panel:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnInputDeviceChanged(DeviceType)
  local InputDeviceText = DeviceType == UE.EHardwareDevicePrimaryType.Gamepad and _SP.MultiLanguageManager:GetLanguageTransData(1000001008) or "<img id=\"LeftMouseButton\"/>"
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_MouseTooltip_Mouse_Text", InputDeviceText)
end

function c_UMG_RealtySystem_3DUI_Panel:InitListHandle()
  self.AttrListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrList.BP_OnEntryInitialized, self, self.OnAttrListInitialized)
  self.AttrListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrList.BP_OnEntryReleased, self, self.OnAttrListReleased)
  self.AttrRequiredListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrRequiredList.BP_OnEntryInitialized, self, self.OnAttrListInitialized, true)
  self.AttrRequiredListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrRequiredList.BP_OnEntryReleased, self, self.OnAttrListReleased, true)
  self.RewardItemsListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardItemsList.BP_OnEntryInitialized, self, self.OnRewardItemsListInitialized, true)
  self.RewardItemsListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardItemsList.BP_OnEntryReleased, self, self.OnRewardItemsListReleased, true)
  self.RewardOpenedItemsListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardOpenedItemsList.BP_OnEntryInitialized, self, self.OnRewardItemsListInitialized, true)
  self.RewardOpenedItemsListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardOpenedItemsList.BP_OnEntryReleased, self, self.OnRewardItemsListReleased, true)
  self.CohabitantItemsListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CohabitantItemsList.BP_OnEntryInitialized, self, self.OnCohabitantItemsListInitialized, true)
  self.CohabitantItemsListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CohabitantItemsList.BP_OnEntryReleased, self, self.OnCohabitantItemsListReleased, true)
  self.StewardSkillsItemsListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.StewardSkillsItemsList.BP_OnEntryInitialized, self, self.OnStewardSkillsItemsListInitialized, true)
  self.StewardSkillsItemsListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.StewardSkillsItemsList.BP_OnEntryReleased, self, self.OnStewardSkillsItemsListReleased, true)
  self.StewardSkillsOpenedItemsListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.StewardSkillsOpenedItemsList.BP_OnEntryInitialized, self, self.OnStewardSkillsOpenedItemsListInitialized, true)
  self.StewardSkillsOpenedItemsListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.StewardSkillsOpenedItemsList.BP_OnEntryReleased, self, self.OnStewardSkillsOpenedItemsListReleased, true)
end

function c_UMG_RealtySystem_3DUI_Panel:UnInitListHandle()
  if self.AttrListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AttrListInitHandle)
    self.AttrListInitHandle = nil
  end
  if nil ~= self.AttrListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AttrListReleaseHandle)
    self.AttrListReleaseHandle = nil
  end
  if nil ~= self.AttrRequiredListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AttrRequiredListInitHandle)
    self.AttrRequiredListInitHandle = nil
  end
  if nil ~= self.AttrRequiredListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AttrRequiredListReleasedHandle)
    self.AttrRequiredListReleasedHandle = nil
  end
  if nil ~= self.RewardItemsListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemsListInitHandle)
    self.RewardItemsListInitHandle = nil
  end
  if nil ~= self.RewardItemsListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemsListReleasedHandle)
    self.RewardItemsListReleasedHandle = nil
  end
  if nil ~= self.RewardOpenedItemsListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardOpenedItemsListInitHandle)
    self.RewardOpenedItemsListInitHandle = nil
  end
  if nil ~= self.RewardOpenedItemsListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardOpenedItemsListReleasedHandle)
    self.RewardOpenedItemsListReleasedHandle = nil
  end
  if nil ~= self.CohabitantItemsListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CohabitantItemsListInitHandle)
    self.CohabitantItemsListInitHandle = nil
  end
  if nil ~= self.CohabitantItemsListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CohabitantItemsListReleasedHandle)
    self.CohabitantItemsListReleasedHandle = nil
  end
  if nil ~= self.StewardSkillsItemsListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.StewardSkillsItemsListInitHandle)
    self.StewardSkillsItemsListInitHandle = nil
  end
  if nil ~= self.StewardSkillsItemsListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.StewardSkillsItemsListReleasedHandle)
    self.StewardSkillsItemsListReleasedHandle = nil
  end
  if nil ~= self.StewardSkillsOpenedItemsListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.StewardSkillsOpenedItemsListInitHandle)
    self.StewardSkillsOpenedItemsListInitHandle = nil
  end
  if nil ~= self.StewardSkillsOpenedItemsListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.StewardSkillsOpenedItemsListReleasedHandle)
    self.StewardSkillsOpenedItemsListReleasedHandle = nil
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnAttrListInitialized(DelegateID, Index, Widget, bRequired)
  if not self.bHouseDependenciesReady then
    return
  end
  local IconIndex = Index + 1
  local HouseV2Data = self.HouseModule:GetHouseV2Data(self.HouseInfoWidgetSystem:GetFocusOnHouseId()) or {}
  local AttrList = bRequired and (HouseV2Data.AttrRequired or {}) or HouseV2Data.Properties or {}
  local ValidAttrCount, CurrValidIndex = 0, 0
  for index, attr_value in ipairs(AttrList) do
    if attr_value > 0 then
      ValidAttrCount = ValidAttrCount + 1
    end
    if ValidAttrCount == IconIndex then
      CurrValidIndex = index
      break
    end
  end
  local AttrIconPath = self.HouseModule:GetPropertyIcon(CurrValidIndex)
  local AttrValue = self.HouseModule:GetPropertyValue(CurrValidIndex)
  local AttrRequired = AttrList[CurrValidIndex] or 0
  local bMatch = true
  if bRequired then
    bMatch = AttrValue >= AttrRequired
  end
  if AttrIconPath and "" ~= AttrIconPath then
    self.IconLoader:LoadIcon(AttrIconPath, self, self.OnLoadIcon, Widget.Img_Attribute)
  end
  local TextColorTable = Widget.TextColor:ToTable()
  local LinearColor = TextColorTable[bMatch and 1 or 2]
  if LinearColor then
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    Widget.Text_Num:SetColorAndOpacity(SlateColor)
  end
  Widget.Text_Num:SetText(tostring(AttrRequired))
end

function c_UMG_RealtySystem_3DUI_Panel:OnAttrListReleased(DelegateID, Index, Widget, bRequired)
end

function c_UMG_RealtySystem_3DUI_Panel:OnRewardItemsListInitialized(DelegateID, Index, Widget, bOpened)
  if not self.bHouseDependenciesReady then
    return
  end
  local ItemIndex = Index + 1
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local RewardItems = self:_GetPatrolRewards(HouseID)
  local RewardItem = RewardItems[ItemIndex]
  if RewardItem then
    local ItemUIData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, RewardItem.item_id)
    if ItemUIData then
      local IconPath, IconBGPath = ItemUIData.Icon, _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemUIData.Rare)
      if IconPath then
        self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.ItemContent.Img_Item)
      end
      if IconBGPath then
        self.IconLoader:LoadIcon(IconBGPath, self, self.OnLoadIcon, Widget.ItemContent.Img_Bg_Quality)
      end
      if RewardItem.item_count and RewardItem.item_count > 0 then
        Widget.ItemContent.Txt_Num:SetText(tostring(RewardItem.item_count))
      end
    end
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnRewardItemsListReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_3DUI_Panel:OnCohabitantItemsListInitialized(DelegateID, Index, Widget)
  local ResidentCharacterID = self.ResidentCharacterIDList[Index + 1]
  local ResidentCharacterUID = self.ResidentCharacterUIDList and self.ResidentCharacterUIDList[Index + 1]
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local iconPath = ResidentCharacterUID and PlayerDetailDataModule and PlayerDetailDataModule:GetCharacterHeadIcon(ResidentCharacterUID) or nil
  local bgQualityPath = ResidentCharacterUID and PlayerDetailDataModule and PlayerDetailDataModule:GetCharacterQualityFramePath(ResidentCharacterUID)
  if iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, Widget.Img_Avatar, true)
  end
  if bgQualityPath then
    self.IconLoader:LoadIcon(bgQualityPath, self, self.OnLoadIcon, Widget.Img_Bg_Quality)
  end
  if self.HomesteadButlerModule:IsCharacterButler(ResidentCharacterID) then
    Widget.Img_Steward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Img_Steward:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnCohabitantItemsListReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_3DUI_Panel:OnStewardSkillsItemsListInitialized(DelegateID, Index, Widget)
  if not self.ButlerConfig then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel OnStewardSkillsItemsListInitialized ButlerConfig is nil")
    return
  end
  if Index >= #self.ButlerConfig.SkillGroupIDList then
    Widget.Panel_Skill:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_NoSkill:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    return
  end
  Widget.Panel_Skill:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Img_NoSkill:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Panel_SkillLevel:SetVisibility(UE.ESlateVisibility.Collapsed)
  local SkillGroupID = self.ButlerConfig.SkillGroupIDList[Index + 1]
  Widget.SW_State:SetActiveWidgetIndex(0)
  local SkillIcon = self.HouseInteriorButlerSkillTable[SkillGroupID] and self.HouseInteriorButlerSkillTable[SkillGroupID].SkillIcon or ""
  self.IconLoader:LoadIcon(SkillIcon, self, self.OnLoadIcon, Widget.Img_Icon_Lock)
end

function c_UMG_RealtySystem_3DUI_Panel:OnStewardSkillsItemsListReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_3DUI_Panel:OnStewardSkillsOpenedItemsListInitialized(DelegateID, Index, Widget)
  if not self.ButlerConfig then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel OnStewardSkillsItemsListInitialized ButlerConfig is nil")
    return
  end
  if Index >= #self.ButlerConfig.SkillGroupIDList then
    Widget.Panel_Skill:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Img_NoSkill:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    return
  end
  Widget.Panel_Skill:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Img_NoSkill:SetVisibility(UE.ESlateVisibility.Collapsed)
  local SkillGroupID = self.ButlerConfig.SkillGroupIDList[Index + 1]
  local SkillIcon = self.HouseInteriorButlerSkillTable[SkillGroupID] and self.HouseInteriorButlerSkillTable[SkillGroupID].SkillIcon or ""
  Widget.SW_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Img_NoSkill:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.SW_State:SetActiveWidgetIndex(self.SkillStatus[SkillGroupID] or 0)
  if 1 == self.SkillStatus[SkillGroupID] then
    Widget.Img_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.IconLoader:LoadIcon(SkillIcon, self, self.OnLoadIcon, Widget.Img_Icon_NotActivated)
  elseif 2 == self.SkillStatus[SkillGroupID] then
    Widget.Img_Light:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(SkillIcon, self, self.OnLoadIcon, Widget.Img_Icon_Activated)
  elseif 0 == self.SkillStatus[SkillGroupID] then
    Widget.Img_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.IconLoader:LoadIcon(SkillIcon, self, self.OnLoadIcon, Widget.Img_Icon_Lock)
  end
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local SkillLevel = self.HomesteadButlerModule:GetSkillGroupLevel(HouseID, SkillGroupID)
  local MaxSkillLevel = self.ButlerConfig.SkillGroupLevelCapList[Index + 1]
  Widget.Panel_SkillLevel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if 0 ~= SkillLevel then
    Widget.Panel_SkillLevel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local IsMaxLevel = SkillLevel >= MaxSkillLevel
    local LevelStr = IsMaxLevel and "Max" or _SP.MultiLanguageManager:TryGetLocalizedText(1920100183, nil, SkillLevel)
    Widget.Text_Level:SetText(LevelStr)
    Widget.Text_Level:SetColorAndOpacity(Widget.TextColor[IsMaxLevel and 2 or 1])
  else
    Widget.Panel_SkillLevel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.HomesteadButlerModule:CanSkillGroupUpgrade(HouseID, SkillGroupID) or self.HomesteadButlerModule:CanSkillGroupUnlock(HouseID, SkillGroupID) then
    Widget.Img_Light:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Img_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnStewardSkillsOpenedItemsListReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_3DUI_Panel:RegisterDelegateEvents()
  if self.bHouseDependenciesReady then
    self.HouseInfoWidgetSystem:RegisterBuySuccessDelegate(self, self.OnHouseStateChanged)
  end
  if self.HomesteadButlerModule then
    self.OnHouseButlerInfoRegisterID = self.HomesteadButlerModule:RegisterOnHouseButlerInfoDelegate(self, self.OnHouseButlerInfoDelegate)
  end
  if self.IntelCenterModule and not self.OnIntelCenterInfoRegisterID then
    self.OnIntelCenterInfoRegisterID = self.IntelCenterModule:RegisterIntelCenterInfoDelegate(self, self.IntelCenterInfoDelegate)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:UnregisterDelegateEvents()
  if self.bHouseDependenciesReady then
    self.HouseInfoWidgetSystem:UnregisterBuySuccessDelegate()
  end
  if self.HomesteadButlerModule and self.OnHouseButlerInfoRegisterID then
    self.HomesteadButlerModule:UnRegisterOnHouseButlerInfoDelegate(self.OnHouseButlerInfoRegisterID)
  end
  if self.IntelCenterModule and self.OnIntelCenterInfoRegisterID then
    self.IntelCenterModule:UnRegisterIntelCenterInfoDelegate(self.OnIntelCenterInfoRegisterID)
    self.OnIntelCenterInfoRegisterID = nil
  end
end

function c_UMG_RealtySystem_3DUI_Panel:BindInputAction()
  if self.InputSystem then
    self.InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self, self.OnActionInFocusPress)
    self.InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self, self.OnActionInFocusRelease)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:UnBindInputAction()
  if self.InputSystem then
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self)
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:OnActionInFocusPress()
  if not self.bHouseDependenciesReady then
    return
  end
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseState = self.HouseInfoWidgetSystem:GetHouseState(HouseID)
  if HouseState == UE.ESPHouseItemState.ToBeOpened or HouseState == UE.ESPHouseItemState.Opening then
    return
  end
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData()
  if not HouseBuyData then
    return
  end
  local bEnoughCoin = (_SP.NetWork:GetMoneyAmount(HouseBuyData.PriceMoneyType) or 0) >= HouseBuyData.HousePrice
  local bEnoughAttr = self:_CalcAttrState()
  local TipsTextID
  if not bEnoughAttr then
    TipsTextID = bEnoughCoin and 1920100165 or 1920100167
  elseif not bEnoughCoin then
    TipsTextID = 1920100166
  end
  if TipsTextID then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Insufficient)
    return
  end
  self.HouseInfoWidgetSystem:StartBuyHouse(self.HouseInfoWidgetSystem:GetFocusOnHouseId())
end

function c_UMG_RealtySystem_3DUI_Panel:OnActionInFocusRelease()
end

function c_UMG_RealtySystem_3DUI_Panel:OnHouseButlerInfoDelegate()
  self:RefreshPanel()
end

function c_UMG_RealtySystem_3DUI_Panel:IntelCenterInfoDelegate()
  self:RefreshPanel()
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshPanel()
  if not self.bHouseDependenciesReady then
    return
  end
  self:RefreshTransText()
  self:RefreshTitle()
  self:RefreshTotalVisibility()
  self:RefreshAttrList()
  self:RefreshIncome()
  self:RefreshPatrolRewards()
  self:RefreshPrice()
  self:RefreshBuyConditionTips()
  self:RefreshHouseButler()
  self:RefreshIntelStaffInfo()
  self:RefreshInvestmentCondition()
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshPanelForHouseBuySuccessful()
  self:SetWidgetLuaBindingValue("Open_Visibility", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Purchased:SetRenderOpacity(0)
  self:SetWidgetLuaBindingValue("Purchased_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshTotalVisibility()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  if HouseV2Data then
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Reward_Visibility", HouseV2Data:IsLandMarkHouse() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Reward_Open_Visibility", HouseV2Data:IsLandMarkHouse() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Earnings_Visibility", not (HouseV2Data:IsLandMarkHouse() or HouseV2Data:IsIntelHouse() or HouseV2Data:IsInteriorHouse()) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Earnings_Open_Visibility", not (HouseV2Data:IsLandMarkHouse() or HouseV2Data:IsInteriorHouse()) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_CornerTag_Size_Visibility", HouseV2Data:IsInteriorHouse() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Requirement_Visibility", HouseV2Data.UnlockCondition and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StaffInfo_Visibility", HouseV2Data:IsIntelHouse() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(HouseID)
    self:SetWidgetLuaBindingValue("NotPurchased_Visibility", bIsOwnedHouse and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Open_Visibility", bIsOwnedHouse and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Purchased_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshTransText()
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_EnhanceAttr_Text_EnhanceAttr_Text", 1920100154)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Reward_Text_Reward_Text", 1920100155)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Require_Text_Require_Text", 1920100156)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Price_Text_PriceHint_Text", 1920100157)
  self:SetWidgetLuaBindingLocalizedText("Text_Purchased_Text", 1920100227)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Reward_Open_Text_Reward_Text", 1920100129)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Earnings_Text_Earnings_Text", 1920100162)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Earnings_Open_Text_Earnings_Text", 1920100162)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_MouseTooltip_Text_Purchase_Text", 1920100176)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Requirement_Text_RequirementTitle_Text", 1890100015)
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID) or {}
  if HouseV2Data.HouseType == _SP.CommonEnumType.EnmHouseType.Interior then
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Cohabitant_Text_Cohabitant_Text", 1925100005)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Cohabitant_1_Text_Cohabitant_Text", 1925100005)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_StewardSkills_Text_StewardSkills_Text", 1925100006)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_StewardSkills_1_Text_StewardSkills_Text", 1925100006)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Reward_Text_Reward_Text", 1925100007)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Requirement_Text_RequirementTitle_Text", 1925100008)
    self:SetWidgetLuaBindingLocalizedText("Text_Purchased_Text", 1925100009)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_MouseTooltip_Text_Purchase_Text", 1925100268)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshTitle()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  local HouseIconPath = self.HouseModule:GetHouseIconPath(HouseID)
  if HouseIconPath then
    self.IconLoader:LoadIcon(HouseIconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_RS_3DUI_BasicInfo.Icon_Realty)
  end
  local PropertyName = self.HouseModule:GetHousePropertyOwnerName(HouseID)
  local BusinessName = self.HouseModule:GetHouseBusinessName(HouseID)
  local LevelText = HouseV2Data and HouseV2Data.Level or 1
  local PrimaryEstateVis = UE.ESlateVisibility.Collapsed
  local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(HouseID)
  if bIsOwnedHouse and HouseV2Data and HouseV2Data:IsCentralHouse() then
    PrimaryEstateVis = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_BasicInfo_Text_Property_Text", PropertyName, nil, _SP.NetWork:GetMainRoleName())
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_BasicInfo_Text_Name_Text", BusinessName)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_BasicInfo_Text_Level_Text", 1920100197, nil, LevelText)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_BasicInfo_PrimaryEstate_Visibility", PrimaryEstateVis)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_BasicInfo_SW_Bg_ActiveWidgetIndex", bIsOwnedHouse and 1 or 0)
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshHouseButler()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID) or {}
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Cohabitant_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Cohabitant_1_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StewardSkills_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StewardSkills_1_Visibility", UE.ESlateVisibility.Collapsed)
  if HouseV2Data.HouseType ~= _SP.CommonEnumType.EnmHouseType.Interior then
    return
  end
  local SizeType
  self.ResidentCount = 0
  local HouseInteriorData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
  for _, InteriorData in pairs(HouseInteriorData) do
    if InteriorData.HouseID == HouseID then
      SizeType = InteriorData.SizeType
      self.ResidentCount = InteriorData.ResidentCount
    end
  end
  local SizeTypeText = {
    [_SP.DataManager.DataEnumTypeConfig.HouseInteriorSizeType.Small] = "S",
    [_SP.DataManager.DataEnumTypeConfig.HouseInteriorSizeType.Medium] = "M",
    [_SP.DataManager.DataEnumTypeConfig.HouseInteriorSizeType.Large] = "L"
  }
  if SizeType then
    self:SetWidgetLuaBindingValue("UMG_CornerTag_Size_Text_Size_Text", SizeTypeText[SizeType])
  end
  self.ResidentCharacterIDList = self.HomesteadButlerModule:GetHouseResidentCharacterIDListByHouseID(HouseID)
  self.ResidentCharacterUIDList = self.HomesteadButlerModule:GetHouseResidentCharacterUIDListByHouseID(HouseID)
  self.HouseButlerCharacterID = self.HomesteadButlerModule:GetHouseButlerCharacterUIDByHouseID(HouseID)
  self.ButlerConfig = self.HomesteadButlerModule:GetSubModuleSystem("HomesteadButler"):GetButlerConfigByHouseId(HouseID)
  local ActivatedSkillNum = 0
  for _, ButlerSkill in pairs(self.ButlerConfig.SkillGroupIDList) do
    local bIsUnlocked = self.HomesteadButlerModule:IsSkillGroupUnlocked(ButlerSkill)
    if bIsUnlocked and self.HouseButlerCharacterID then
      self.SkillStatus[ButlerSkill] = 2
      ActivatedSkillNum = ActivatedSkillNum + 1
    elseif bIsUnlocked then
      self.SkillStatus[ButlerSkill] = 1
    else
      self.SkillStatus[ButlerSkill] = 0
    end
  end
  local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(HouseID)
  if bIsOwnedHouse then
    self.CohabitantItemsList:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.CohabitantItemsList:BP_ResetItems(#self.ResidentCharacterIDList)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Cohabitant_1_Text_Num_Text", #self.ResidentCharacterIDList .. "/" .. self.ResidentCount)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Cohabitant_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.StewardSkillsOpenedItemsList:BP_ResetItems(10)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StewardSkills_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_StewardSkills_1_Text_Num_Text", 1925100040, nil, ActivatedSkillNum, #self.ButlerConfig.SkillGroupIDList)
  else
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Cohabitant_Text_Num_Text", self.ResidentCount)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Cohabitant_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.StewardSkillsItemsList:BP_ResetItems(10)
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StewardSkills_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.ButlerConfig then
      self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StewardSkills_Text_Num_Text", tostring(#self.ButlerConfig.SkillGroupIDList))
    end
  end
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshIntelStaffInfo()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  local bIsIntel = HouseV2Data and HouseV2Data:IsIntelHouse() or false
  local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(HouseID)
  local bCanRefresh = bIsIntel and bIsOwnedHouse
  if not bCanRefresh then
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StaffInfo_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID) or {}
  local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList or {}
  local CharacterCount = _SP.SPUtil.CountTableNum(DispatchedCharacterList)
  local TotalSlotNum = self:_GetIntelTotalSlotNum(HouseID)
  local SlotNum = self:_GetIntelUnlockedSlotNum(HouseID, TotalSlotNum)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_StaffInfo_Text_StaffInfo_Text", 1890000103)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StaffInfo_Text_Num_Text", string.format("%s/%s", CharacterCount, SlotNum))
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_StaffInfo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local StaffInfoWidget = self.WidgetBP.UMG_RS_3DUI_StaffInfo
  local AvatarWidget = StaffInfoWidget and StaffInfoWidget.Avatar
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local FirstCharacterInstID = DispatchedCharacterList[1]
  local AvatarVis = UE.ESlateVisibility.Collapsed
  local AvatarIconPath, CharacterQualityFramePath
  if FirstCharacterInstID and 0 ~= FirstCharacterInstID then
    if PlayerDetailDataModule then
      AvatarIconPath = PlayerDetailDataModule:GetCharacterHeadIcon(FirstCharacterInstID)
      CharacterQualityFramePath = PlayerDetailDataModule:GetCharacterQualityFramePath(FirstCharacterInstID)
    end
    if AvatarIconPath then
      self.IconLoader:LoadIcon(AvatarIconPath, self, self.OnLoadIcon, AvatarWidget.Img_Avatar, true)
    end
    if CharacterQualityFramePath then
      self.IconLoader:LoadIcon(CharacterQualityFramePath, self, self.OnLoadIcon, AvatarWidget.Img_Bg_Quality)
    end
    AvatarVis = UE.ESlateVisibility.SelfHitTestInvisible
  end
  AvatarWidget:SetVisibility(AvatarVis)
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshInvestmentCondition()
  local bIsUnlocked = self:_CalcUnlockConditionState()
  local UnlockConditionUnFinishText = self:_GetUnlockConditionUnFinishText()
  local SlateColor = UE.FSlateColor()
  if bIsUnlocked then
    local LinearColor = self.WidgetBP.UMG_RS_3DUI_Requirement.TextColor[1]
    SlateColor.SpecifiedColor = LinearColor
    self.WidgetBP.UMG_RS_3DUI_Requirement.Text_Requirement:SetColorAndOpacity(SlateColor)
  else
    local LinearColor = self.WidgetBP.UMG_RS_3DUI_Requirement.TextColor[2]
    SlateColor.SpecifiedColor = LinearColor
    self.WidgetBP.UMG_RS_3DUI_Requirement.Text_Requirement:SetColorAndOpacity(SlateColor)
  end
  if UnlockConditionUnFinishText then
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Requirement_Text_Requirement_Text", UnlockConditionUnFinishText)
  end
end

function c_UMG_RealtySystem_3DUI_Panel:_GetIntelTotalSlotNum(HouseID)
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID) or {}
  local SlotNum = 0
  for Key, Value in pairs(HouseData) do
    if type(Key) == "string" and string.match(Key, "^Slot%d+CountLevel$") and Value > 0 then
      SlotNum = SlotNum + 1
    end
  end
  return SlotNum
end

function c_UMG_RealtySystem_3DUI_Panel:_GetIntelUnlockedSlotNum(HouseID, SlotNum)
  local UnlockedSlotNum = 0
  for i = 1, SlotNum do
    if self.HouseModule:IsDispatchSlotUnlocked(HouseID, i) then
      UnlockedSlotNum = UnlockedSlotNum + 1
    end
  end
  return UnlockedSlotNum
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshAttrList()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID) or {}
  local Properties = HouseV2Data.Properties or {}
  local PropertiesCount = _SP.SPUtil.CountTableNum(Properties)
  local AttrRequired = HouseV2Data.AttrRequired or {}
  local AttrRequiredCount = _SP.SPUtil.CountTableNum(AttrRequired)
  local ValidPropCount = 0
  for Index, Prop in pairs(Properties) do
    if Prop > 0 then
      ValidPropCount = ValidPropCount + 1
    end
  end
  local bShow = PropertiesCount > 0 and ValidPropCount > 0
  if bShow then
    self.AttrList:BP_ResetItems(PropertiesCount)
  end
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_EnhanceAttr_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local ValidAttrRequiredCount = 0
  for Index, Attr in pairs(AttrRequired) do
    if Attr > 0 then
      ValidAttrRequiredCount = ValidAttrRequiredCount + 1
    end
  end
  bShow = AttrRequiredCount > 0 and ValidAttrRequiredCount > 0
  if bShow then
    self.AttrRequiredList:BP_ResetItems(AttrRequiredCount)
  end
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Require_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshIncome()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  local bIsIntelHouse = HouseV2Data and HouseV2Data:IsIntelHouse() or false
  local IncomePerMinute, IntelIncomePerMinute, EffectExtra = 0, 0, 0
  local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
  intervalMin = math.max(1, intervalMin)
  if self.HouseModule:IsOwnedHouse(HouseID) then
    IncomePerMinute = self.HouseModule:GetSingleIncomePerMinute(HouseID)
    if bIsIntelHouse then
      IntelIncomePerMinute = self.HouseModule:GetEffectiveIntelIncomePerMinute(HouseID)
      if self.IntelCenterModule then
        EffectExtra = self.IntelCenterModule:GetIntelEffectRatePerHourForHouse(HouseID)
        IntelIncomePerMinute = IntelIncomePerMinute * intervalMin + EffectExtra * intervalMin / 60
        IntelIncomePerMinute = math.floor(IntelIncomePerMinute)
      end
    end
  else
    IncomePerMinute = HouseV2Data and HouseV2Data.BaseIncome or 0
    if 0 == IncomePerMinute then
      IncomePerMinute = HouseV2Data and HouseV2Data.LevelBaseIncome or 0
    end
  end
  IncomePerMinute = bIsIntelHouse and IntelIncomePerMinute or IncomePerMinute
  local IncomePerMinuteText = string.format("%s%s", IncomePerMinute, _SP.MultiLanguageManager:GetLanguageTransData(1920100260))
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Earnings_Text_YieldPerUnit_Text", IncomePerMinuteText)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Earnings_Open_Text_YieldPerUnit_Text", IncomePerMinuteText)
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshPatrolRewards()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local RewardItems = self:_GetPatrolRewards(HouseID)
  self.RewardItemsList:BP_ResetItems(#RewardItems)
  self.RewardOpenedItemsList:BP_ResetItems(#RewardItems)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Reward_Visibility", #RewardItems > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Reward_Open_Visibility", #RewardItems > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_3DUI_Panel:_GetPatrolRewards(HouseID)
  local RewardItems = {}
  local RewardItemsRaw = {}
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID) or {}
  if HouseV2Data.HouseType == _SP.CommonEnumType.EnmHouseType.Interior then
    local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(HouseID)
    if not bIsOwnedHouse then
      local HouseInteriorData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTable)
      for _, InteriorData in pairs(HouseInteriorData) do
        if InteriorData.HouseID == HouseID then
          RewardItemsRaw = InteriorData.ItemReward or {}
        end
      end
    end
  else
    local P_HouseDispatch = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable, HouseID)
    RewardItemsRaw = P_HouseDispatch and P_HouseDispatch.DispatchItem or {}
  end
  for Index, Rewards in pairs(RewardItemsRaw) do
    local ItemData = _SP.SPUtil.split(Rewards, "=")
    if 2 == #ItemData then
      table.insert(RewardItems, Index, {
        item_id = tonumber(ItemData[1]),
        item_count = tonumber(ItemData[2])
      })
    end
  end
  return RewardItems
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshPrice()
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData()
  if not HouseBuyData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel RefreshPrice house buy data is unavailable")
    return
  end
  local CurrOwnedHouseMoneyNum = _SP.NetWork:GetMoneyAmount(HouseBuyData.PriceMoneyType) or 0
  local TextColorTable = self.WidgetBP.UMG_RS_3DUI_Price.TextColor:ToTable()
  local bEnough = CurrOwnedHouseMoneyNum >= HouseBuyData.HousePrice
  local LinearColor = TextColorTable[bEnough and 1 or 2]
  if LinearColor then
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    self.WidgetBP.UMG_RS_3DUI_Price.Text_Price:SetColorAndOpacity(SlateColor)
  end
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, HouseBuyData.PriceMoneyType)
  self.IconLoader:LoadIcon(MoneyData.IconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_RS_3DUI_Price.Icon_Currency)
  if HouseBuyData.HousePrice then
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Price_Text_Price_Text", self.HouseModule:FormatNumber(HouseBuyData.HousePrice))
  end
end

function c_UMG_RealtySystem_3DUI_Panel:RefreshBuyConditionTips()
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData()
  if not HouseBuyData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel RefreshBuyConditionTips house buy data is unavailable")
    return
  end
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local CurrOwnedHouseMoneyNum = _SP.NetWork:GetMoneyAmount(HouseBuyData.PriceMoneyType) or 0
  local bEnoughCoin = CurrOwnedHouseMoneyNum >= HouseBuyData.HousePrice
  local bEnoughUnlockCondition = self:_CalcUnlockConditionState()
  local bCanBuy = bEnoughCoin and bEnoughUnlockCondition
  local MoneyImgTag = string.format("<img id=\"%s\"/>", self.HouseModule:GetHousePriceRichImgID(HouseID))
  local ConditionTips = string.format("%s  %s", MoneyImgTag, self.HouseModule:FormatNumber(CurrOwnedHouseMoneyNum))
  local MoneyType = self.HouseModule:GetHousePriceMoneyType(HouseID)
  local MoneyItemID = self.ItemTableReader:GetMoneyItemID(MoneyType)
  local MoneyItemInfo = self.ItemTableReader:GetItemInfoById(MoneyItemID) or {}
  if not MoneyItemInfo.Name then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel:RefreshBuyConditionTips MoneyItemInfo.Name is nil, HouseID:%s, MoneyType:%s, MoneyItemID:%s", HouseID, MoneyType, MoneyItemID)
  end
  local NotEnoughHouseCoinText = _SP.MultiLanguageManager:TryGetLocalizedText(1910000223, nil, _SP.MultiLanguageManager:GetLanguageTransData(MoneyItemInfo.Name or 0))
  local NotEnoughInvestmentText = _SP.MultiLanguageManager:GetLanguageTransData(1890100016)
  if not bEnoughUnlockCondition then
    if bEnoughCoin then
      ConditionTips = NotEnoughInvestmentText
    else
      ConditionTips = string.format("%s&%s", NotEnoughInvestmentText, NotEnoughHouseCoinText)
    end
  elseif not bEnoughCoin then
    ConditionTips = string.format("%s:%s %s", NotEnoughHouseCoinText, MoneyImgTag, self.HouseModule:FormatNumber(CurrOwnedHouseMoneyNum))
  end
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Conditions_Img_Bg_Visibility", bCanBuy and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  if "string" == type(ConditionTips) then
    self:SetWidgetLuaBindingValue("UMG_RS_3DUI_Conditions_Text_Conditions_Text", ConditionTips)
  elseif type(ConditionTips) == "number" then
    self:SetWidgetLuaBindingLocalizedText("UMG_RS_3DUI_Conditions_Text_Conditions_Text", ConditionTips)
  end
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_MouseTooltip_WidgetSwitcher_ActiveWidgetIndex", bCanBuy and 0 or 1)
  self:SetWidgetLuaBindingValue("UMG_RS_3DUI_MouseTooltip_Text_Purchase_RenderOpacity", bCanBuy and 1 or 0.4)
end

function c_UMG_RealtySystem_3DUI_Panel:_GetUnlockConditionUnFinishText()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(self.HouseInfoWidgetSystem:GetFocusOnHouseId() or 0)
  local UnlockCondition = HouseV2Data and HouseV2Data.UnlockCondition
  if type(UnlockCondition) ~= "number" or UnlockCondition <= 0 then
    return nil
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    return nil
  end
  local UnFinishDesc, Params = GlobalEventModule:GetUnlockConditionUnFinishDesc(UnlockCondition)
  if type(UnFinishDesc) ~= "number" or UnFinishDesc <= 0 then
    return nil
  end
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(UnFinishDesc)
  if DescText and Params and #Params > 0 then
    DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(Params))
  end
  return DescText and "" ~= DescText and DescText or nil
end

function c_UMG_RealtySystem_3DUI_Panel:_CalcAttrState()
  local bEnoughAttr = true
  local HouseV2Data = self.HouseModule:GetHouseV2Data(self.HouseInfoWidgetSystem:GetFocusOnHouseId()) or {}
  local AttrRequired = HouseV2Data.AttrRequired or {}
  for _, Index in pairs(_SP.DataManager.DataEnumTypeConfig.HousePropertyType) do
    local RequiredValue = AttrRequired[Index] or 0
    local AttrValue = self.HouseModule:GetPropertyValue(Index)
    if RequiredValue > AttrValue then
      bEnoughAttr = false
      break
    end
  end
  return bEnoughAttr
end

function c_UMG_RealtySystem_3DUI_Panel:_CalcUnlockConditionState()
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel:_CalcUnlockConditionState GlobalEventModule is nil")
    return false
  end
  local FocusedHouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseV2Data = self.HouseModule:GetHouseV2Data(FocusedHouseID) or {}
  local UnlockCondition = HouseV2Data.UnlockCondition
  if not UnlockCondition then
    _SP.Logger.LogFormat("c_UMG_RealtySystem_3DUI_Panel:_CalcUnlockConditionState UnlockCondition is nil")
    return true
  end
  local bIsUnlocked = GlobalEventModule:IsUnlockConditionReached(UnlockCondition)
  return bIsUnlocked
end

return c_UMG_RealtySystem_3DUI_Panel
