local c_UMG_Intelligence_Center_Change_Dispatch_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Dispatch_Price_Txt_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Character_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Character_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Dispatch_Price_Txt_Efficiency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Architecture_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_RoundText_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Character_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Character_Describe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Sw_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Dispatch_Price_1_Txt_Efficiency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Dispatch_Price_1_Txt_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Dispatch_Price_1_Txt_Price_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Dispatch_Price_1_Img_Horse_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Deailt_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Price_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Output_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_AttrRequired_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Deailt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HouseModule = self:GetOtherSubModule("House")
  self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  self.HouseRegionModule = self:GetOtherSubModule("HouseRegion")
  self.MapSubModule = self:GetOtherSubModule("MapSubModule")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.ArchitectureUISystem = self:GetSubModuleSystem("ArchitectureUISystem")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RightPanelWidgetList = self.ParentSubModule.SubModuleConfig.RightPanelWidgetList
  self.CharacterList = self.WidgetBP.List_Character
  self.RequiredAttrList = self.WidgetBP.UMG_Intelligence_Center_Item_Require.UniFallView_Require
  self.CharacterListBindEvents = {}
  self.DefaultDispatchCharIconIndex = 1
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.House
  self:InitListHandle()
  self:RegisterDelegateEvents()
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnUnInitialize()
  self:UnBindCharacterListEvents()
  self:UnRegisterDelegateEvents()
  self:UnInitListHandle()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnShow()
  self:RefreshBaseInfo()
  self:RefreshPage()
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnHidden()
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnLoadAvatar(Image, Widget)
  if Image and Widget then
    local ImageMaterial = Widget:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseTexture", Image)
    end
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:RegisterDelegateEvents()
  if self.ArchitectureUISystem then
    self.OnHouseItemClickedDelegateEventID = self.ArchitectureUISystem:RegisterOnHouseItemClicked(self, self.OnHouseItemClicked)
    self.OnReturnBtnClickedDelegateEventID = self.ArchitectureUISystem:RegisterOnReturnBtnClicked(self, self.OnReturnBtnClicked)
  end
  if self.IntelCenterModule then
    self.OnIntelTimedItemOutputDelegateID = self.IntelCenterModule:RegisterIntelTimedItemOutputDelegate(self, self._OnIntelTimedItemOutput)
  end
  if self.HouseModule then
    self.OnDispatchChangedDelegateID = self.HouseModule:RegisterOnDispatchChanged(self, self.OnDispatchChanged)
  end
  if self.PlayerDetailDataModule then
    self.OnCharacterLevelUpDelegateID = self.PlayerDetailDataModule:RegisterOnCharacterLevelUp(self, self.OnCharacterLevelUp)
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:UnRegisterDelegateEvents()
  if self.OnHouseItemClickedDelegateEventID then
    self.ArchitectureUISystem:UnRegisterOnHouseItemClicked(self.OnHouseItemClickedDelegateEventID)
    self.OnHouseItemClickedDelegateEventID = nil
  end
  if self.OnReturnBtnClickedDelegateEventID then
    self.ArchitectureUISystem:UnRegisterOnReturnBtnClicked(self.OnReturnBtnClickedDelegateEventID)
    self.OnReturnBtnClickedDelegateEventID = nil
  end
  if self.OnIntelTimedItemOutputDelegateID and self.IntelCenterModule then
    self.IntelCenterModule:UnRegisterIntelTimedItemOutputDelegate(self.OnIntelTimedItemOutputDelegateID)
    self.OnIntelTimedItemOutputDelegateID = nil
  end
  if self.OnDispatchChangedDelegateID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.OnDispatchChangedDelegateID)
    self.OnDispatchChangedDelegateID = nil
  end
  if self.OnCharacterLevelUpDelegateID then
    self.PlayerDetailDataModule:UnRegisterOnCharacterLevelUp(self.OnCharacterLevelUpDelegateID)
    self.OnCharacterLevelUpDelegateID = nil
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnDispatchChanged(...)
  self:RefreshPage()
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnCharacterLevelUp(InstID, LevelBefore, LevelAfter, RecycleItems)
  self:RefreshCharacterDisplayInfo()
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:_OnIntelTimedItemOutput()
  self:RefreshPage()
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnHouseItemClicked()
  if self.bIsShow then
    self:RefreshBaseInfo()
    self:RefreshPage()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  else
    self.ViewModel:OpenWidget(self.WidgetName)
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnReturnBtnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:RefreshBaseInfo()
  local SMC = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("Dispatch_Price_Txt_Efficiency_Text", SMC.TextID_Efficiency)
  self:SetWidgetLuaBindingLocalizedText("Txt_Architecture_Text", SMC.TextID_StationCharacter)
  self:SetWidgetLuaBindingLocalizedText("Dispatch_Price_1_Txt_Efficiency_Text", SMC.TextID_Efficiency)
  self:SetWidgetLuaBindingLocalizedText("Txt_Requirement_Text", SMC.TextID_BuyRequirement)
  self:SetWidgetLuaBindingLocalizedText("Txt_Price_Text", SMC.TextID_Price)
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingValue("Txt_Character_Title_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Txt_Character_Describe_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:RefreshPage()
  local CurrHouseInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo() or {}
  local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(CurrHouseInfo.HouseID or 0)
  self:SetWidgetLuaBindingValue("Sw_State_ActiveWidgetIndex", bIsOwnedHouse and 0 or 1)
  local IntelName = CurrHouseInfo.BusinessName ~= nil and CurrHouseInfo.BusinessName or CurrHouseInfo.FullShopAddressSub
  self:SetWidgetLuaBindingValue("Txt_Name_Text", IntelName or "")
  if bIsOwnedHouse then
    self:RefreshOwnedHouse()
  else
    self:RefreshNotOwnedHouse()
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:RefreshOwnedHouse()
  local CurrHouseInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo() or {}
  local UnlockedSlotNum = self.ArchitectureUISystem:GetUnlockedSlotNum(CurrHouseInfo.HouseID, CurrHouseInfo.SlotNum)
  local DispatchCharacterInfos = self.ArchitectureUISystem:GetCurrDispatchedCharacterInfos()
  if UnlockedSlotNum > 0 then
    self.ArchitectureUISystem:SetCurrDispatchCharIconIndex(self.DefaultDispatchCharIconIndex)
  end
  self:SetWidgetLuaBindingValue("Txt_Num_Text", string.format("%s/%s", #DispatchCharacterInfos, UnlockedSlotNum))
  self.CharacterList:BP_ResetItems(UnlockedSlotNum or 0)
  local HouseV2Data = self.HouseModule:GetHouseV2Data(CurrHouseInfo.HouseID)
  if HouseV2Data then
    local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
    if intervalMin <= 0 then
      intervalMin = 1
    end
    local base = self.HouseModule:GetEffectiveIntelIncomePerMinute(CurrHouseInfo.HouseID)
    local effectExtra = self.IntelCenterModule and self.IntelCenterModule:GetIntelEffectRatePerHourForHouse(CurrHouseInfo.HouseID) or 0
    local IntelIncome = base * intervalMin + effectExtra * intervalMin / 60
    self:SetWidgetLuaBindingValue("Dispatch_Price_Txt_Price_Text", self.IntelCenterModule:FormatMoneyPerInterval(math.floor(IntelIncome), _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, intervalMin))
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("Txt_Architecture_Text", SMC.TextID_StationCharacter)
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Text_Info_Text", SMC.TextID_SelectAssistant)
  if CurrHouseInfo.IntelDes then
    self:SetWidgetLuaBindingLocalizedText("Txt_Deailt_Text", CurrHouseInfo.IntelDes)
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:RefreshNotOwnedHouse()
  local HouseItemInfo, bAttrRequired = self.ArchitectureUISystem:GetCurrHouseItemInfo(), false
  local SMC = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Text_Info_Text", SMC.TextID_Track)
  self:SetWidgetLuaBindingValue("Dispatch_Price_1_Img_Horse_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Dispatch_Price_1_Txt_Price_Visibility", UE.ESlateVisibility.Collapsed)
  if HouseItemInfo then
    local HouseID = HouseItemInfo.HouseID
    local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID) or {}
    self:SetWidgetLuaBindingLocalizedText("Dispatch_Price_1_Txt_Efficiency_Text", SMC.TextID_PropertyOwner, nil, _SP.MultiLanguageManager:GetLanguageTransData(self.HouseModule:GetHousePropertyOwnerName(HouseID)))
    self:SetWidgetLuaBindingValue("Txt_Output_Num_Text", self.IntelCenterModule:FormatMoneyIconPerValue(HouseV2Data.Price or 0, _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins))
    self.RequiredAttrList:BP_ResetItems(_SP.SPUtil.CountTableNum(HouseItemInfo.AttrRequired))
    bAttrRequired = HouseItemInfo.AttrRequired and true or false
    if HouseItemInfo.IntelDes then
      self:SetWidgetLuaBindingLocalizedText("Txt_Deailt_1_Text", HouseItemInfo.IntelDes)
    end
  end
  self:SetWidgetLuaBindingValue("Overlay_AttrRequired_Visibility", bAttrRequired and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:InitListHandle()
  self.CharacterListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CharacterList.BP_OnEntryInitialized, self, self.OnCharacterListInitialized)
  self.CharacterListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CharacterList.BP_OnEntryReleased, self, self.OnCharacterListReleased)
  self.CharacterListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.CharacterList.BP_OnListInitFinished, self, self.OnCharacterListInitFinished)
  self.RequiredAttrListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RequiredAttrList.BP_OnEntryInitialized, self, self.OnRequiredAttrListInitialized)
  self.RequiredAttrListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RequiredAttrList.BP_OnEntryReleased, self, self.OnRequiredAttrListReleased)
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:UnInitListHandle()
  if self.CharacterListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListInitHandle)
    self.CharacterListInitHandle = nil
  end
  if self.CharacterListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListReleaseHandle)
    self.CharacterListReleaseHandle = nil
  end
  if self.CharacterListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CharacterListInitFinishedHandle)
    self.CharacterListInitFinishedHandle = nil
  end
  if nil ~= self.RequiredAttrListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RequiredAttrListInitHandle)
    self.RequiredAttrListInitHandle = nil
  end
  if nil ~= self.RequiredAttrListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RequiredAttrListReleaseHandle)
    self.RequiredAttrListReleaseHandle = nil
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnCharacterListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local CurrDispatchCharIconIndex = math.max(1, self.ArchitectureUISystem:GetCurrDispatchCharIconIndex())
  self:BindCharacterListEvent(ItemIndex, Widget)
  local CharacterBaseInfo = self.ArchitectureUISystem:GetCurrDispatchCharacterBaseInfo(ItemIndex) or {}
  local AvatarIconPath, CharacterName = CharacterBaseInfo.HeadIcon, CharacterBaseInfo.Name
  Widget.UMG_Intelligence_Center_Avatar.Switcher_None:SetActiveWidgetIndex(AvatarIconPath and 0 or 1)
  if AvatarIconPath then
    self.IconLoader:LoadIcon(AvatarIconPath, self, self.OnLoadAvatar, Widget.UMG_Intelligence_Center_Avatar.Image_PlayerHead)
  end
  local bIsSelectedItem = ItemIndex == CurrDispatchCharIconIndex
  local WidgetVisibility = bIsSelectedItem and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local CharNameText = CharacterName and _SP.MultiLanguageManager:GetLanguageTransData(CharacterName) or _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.TextID_NoAssistant)
  Widget.Txt_Name:SetText(CharNameText)
  Widget.Txt_Name:SetVisibility(WidgetVisibility)
  if bIsSelectedItem then
    self:RefreshCharacterDisplayInfo()
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnCharacterListReleased(DelegateID, Index, Widget)
  self:UnBindCharacterListEvent(Index + 1)
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnCharacterListInitFinished()
  self:OnCharacterIconClicked(_, 1, true)
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:BindCharacterListEvent(ItemIndex, Widget)
  self:UnBindCharacterListEvent(ItemIndex)
  self.CharacterListBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Switch.OnClicked, self, self.OnCharacterIconClicked, ItemIndex)
  }
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:UnBindCharacterListEvent(ItemIndex)
  local CharacterListEvent = self.CharacterListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(CharacterListEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(CharacterListEvent.OnClicked)
  end
  self.CharacterListBindEvents[ItemIndex] = nil
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:UnBindCharacterListEvents()
  for Index, _ in pairs(self.CharacterListBindEvents) do
    self:UnBindCharacterListEvent(Index)
  end
  self.CharacterListBindEvents = {}
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnCharacterIconClicked(DelegateID, ItemIndex, bInitFinished)
  local PrevIconIndex = self.ArchitectureUISystem:GetCurrDispatchCharIconIndex()
  local CurrIcon = self.CharacterList:GetEntryWidgetFromItem(ItemIndex - 1)
  if PrevIconIndex ~= ItemIndex then
    local PrevIcon = self.CharacterList:GetEntryWidgetFromItem(PrevIconIndex - 1)
    if PrevIcon then
      PrevIcon.Txt_Name:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if CurrIcon then
    CurrIcon.Txt_Name:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.ArchitectureUISystem:SetCurrDispatchCharIconIndex(ItemIndex)
  self:RefreshCharacterDisplayInfo()
  if not bInitFinished then
    self:BindEvent_Btn_Go_ButtonClickedEvent()
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:RefreshCharacterDisplayInfo()
  local CurrDispatchCharIconIndex = self.ArchitectureUISystem:GetCurrDispatchCharIconIndex()
  local CharacterBaseInfo = self.ArchitectureUISystem:GetCurrDispatchCharacterBaseInfo(CurrDispatchCharIconIndex)
  local HouseItemInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo() or {}
  if CharacterBaseInfo then
    local HouseID = HouseItemInfo.HouseID or 0
    local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID) or {}
    local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList or {}
    local CharacterInstID = DispatchedCharacterList[CurrDispatchCharIconIndex] or 0
    local SkillName, SkillEffectDesc = self.HouseModule:GetCharacterEffectDisplayByInstID(CharacterInstID, HouseID)
    self:SetWidgetLuaBindingValue("Txt_Character_Title_Text", SkillName)
    self:SetWidgetLuaBindingValue("Txt_Character_Describe_Text", SkillEffectDesc)
    self:SetWidgetLuaBindingValue("Txt_Character_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Txt_Character_Describe_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingLocalizedText("Txt_Character_Describe_Text", self.ParentSubModule.SubModuleConfig.TextID_NoAssistant)
    self:SetWidgetLuaBindingValue("Txt_Character_Title_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Txt_Character_Describe_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnRequiredAttrListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local HouseItemInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo()
  if HouseItemInfo then
    local AttrRequired = HouseItemInfo.AttrRequired or {}
    local AttrValue = AttrRequired[ItemIndex]
    if AttrValue then
      local PropertyIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HousePropertyIconTable, ItemIndex) or {}
      local IconPath = PropertyIconConfig.IconPath
      if IconPath then
        self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.Img_Attribute)
      end
      Widget.Text_Num:SetText(tostring(AttrValue))
    end
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:OnRequiredAttrListReleased(DelegateID, Index, Widget)
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:BindEvent_UMG_Common_Btn_RoundText_ButtonClickedEvent()
  local HouseItemInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo()
  if HouseItemInfo then
    self.ArchitectureUISystem:TrackDataReport_IntelCenter_DeployedManagementEnter({
      HouseID = HouseItemInfo.HouseID
    })
    _SP.SystemFunctionController:SwitchMutexGroup("IntelligenceCenterDispatchUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "IntelligenceCenterDispatchUI", {
      HouseID = HouseItemInfo.HouseID
    }, false)
  end
end

function c_UMG_Intelligence_Center_Change_Dispatch_Panel:BindEvent_Btn_Go_ButtonClickedEvent()
  local CurrHouseInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo() or {}
  local bIsOwnedHouse = self.HouseModule:IsOwnedHouse(CurrHouseInfo.HouseID or 0)
  if not bIsOwnedHouse then
    if not CurrHouseInfo.HouseID then
      return
    end
    local JumpID = math.tointeger(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_IntelCenterConfig, "RealtyJumpID"))
    local bCanExecute
    if JumpID then
      bCanExecute = _SP.SystemFunctionController:CanExecuteSystemJump(JumpID)
      if not bCanExecute then
        _SP.SystemFunctionController:ExecuteSystemJump(JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
        return
      end
    end
    local RealtySystemType = _SP.SystemFunctionController.Config.SystemFunctionType.RealtySystem
    local bIsRealtySystemUnlocked = _SP.SystemFunctionController:IsSystemFunctionUnlock(RealtySystemType)
    if not bIsRealtySystemUnlocked then
      local PopupModule = self:GetOtherSubModule("Popup")
      if PopupModule then
        PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.TextID_RealtySystemLocked)
      end
      return
    end
    local SubRegionID = self.HouseModule:GetHouseMapID(CurrHouseInfo.HouseID)
    local MapExplorationManger = self:GetOtherSubModule("MapExplorationManger")
    local bIsSubRegionUnlocked = 0 ~= SubRegionID and MapExplorationManger and MapExplorationManger:IsSubRegionUnLock(SubRegionID)
    if bIsSubRegionUnlocked then
      local BlockInfo = self.HouseModule:GetBlockInfoByHouseID(CurrHouseInfo.HouseID)
      if not BlockInfo then
        _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Change_Dispatch_Panel:Btn_Go BlockInfo not found for HouseID=%s", CurrHouseInfo.HouseID)
        return
      end
      _SP.SystemFunctionController:SwitchMutexGroup("RealtySystem", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystem", {
        TargetZoneID = BlockInfo.ZoneID,
        TargetHouseID = CurrHouseInfo.HouseID
      }, false)
      return
    end
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.TextID_SubRegionLocked)
    end
  else
    self.ArchitectureUISystem:TrackDataReport_IntelCenter_DeployedManagementEnter({
      HouseID = CurrHouseInfo.HouseID or 0
    })
    if CurrHouseInfo.HouseID then
      _SP.SystemFunctionController:SwitchMutexGroup("IntelligenceCenterDispatchUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "IntelligenceCenterDispatchUI", {
        HouseID = CurrHouseInfo.HouseID
      }, false)
    end
  end
end

return c_UMG_Intelligence_Center_Change_Dispatch_Panel
