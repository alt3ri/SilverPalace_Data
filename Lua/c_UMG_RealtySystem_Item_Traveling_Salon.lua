local c_UMG_RealtySystem_Item_Traveling_Salon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_RealtySystem_Item_Traveling_Salon:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Earnings_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Add_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Add_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnUnInitialize()
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnShow()
  _SP.Logger.LogFormat("c_UMG_RealtySystem_Item_Traveling_Salon OnShow")
  self:SetWidgetLuaBindingLocalizedText("Btn_Add_Key_Console_WBPText", 1000001001)
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnHidden()
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnBtnAddClicked(DelegateID, EntryIndex)
  local HouseID = self.CurrHouseID
  if not self.bIsOwnedHouse then
    if not HouseID then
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
        PopupModule:ShowToastWidgetByID(1000012137)
      end
      return
    end
    local HouseModule = self:_GetHouseModule()
    local SubRegionID = HouseModule and HouseModule:GetHouseMapID(HouseID) or 0
    local MapExplorationManger = self:GetOtherSubModule("MapExplorationManger")
    local bIsSubRegionUnlocked = 0 ~= SubRegionID and MapExplorationManger and MapExplorationManger:IsSubRegionUnLock(SubRegionID)
    if bIsSubRegionUnlocked then
      local BlockInfo = HouseModule and HouseModule:GetBlockInfoByHouseID(HouseID)
      if not BlockInfo then
        _SP.Logger.LogWarn("c_UMG_RealtySystem_Item_Traveling_Salon:OnBtnAddClicked BlockInfo not found for HouseID=%s", HouseID)
        return
      end
      _SP.SystemFunctionController:SwitchDependentGroup("RealtySystemDetailUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystemDetailUI", {
        ZoneID = BlockInfo.ZoneID,
        BlockID = BlockInfo.BlockID
      }, false)
      local ParentController = self:GetParentController()
      if ParentController then
        ParentController.ViewModel:CloseWidget(ParentController.WidgetName)
      end
      return
    end
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1890000145)
    end
  elseif HouseID then
    self.ParentSubModule:MarkNextMainDeActiveSkipCameraReset()
    _SP.SystemFunctionController:SwitchMutexGroup("IntelligenceCenterDispatchUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "IntelligenceCenterDispatchUI", {HouseID = HouseID, bHideBg = true}, false)
  end
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  local ItemIndex = EntryIndex + 1
  local RealtyMainUI = self:_GetRealtyMainSystem()
  if not RealtyMainUI then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Item_Traveling_Salon:OnEntryWidgetInitialized RealtyMainUI is nil, EntryIndex:%s", EntryIndex)
    return
  end
  _SP.UIManager:SetNavigationContextId(EntryWidget.Btn_Add, 3, false, false, false, false, true)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_Item_Traveling_Salon SetNavigationContextId EntryIndex:%s ContextId:%s", EntryIndex, 3)
  local SMC = self.ParentSubModule.SubModuleConfig
  local IntelHouseInfoList = RealtyMainUI:GetHouseInfoListByType(_SP.DataManager.DataEnumTypeConfig.HouseType.Intel, true, true)
  local IntelHouseInfo = IntelHouseInfoList[ItemIndex] or {}
  local HouseName = IntelHouseInfo.BusinessName ~= nil and IntelHouseInfo.BusinessName or IntelHouseInfo.FullShopAddressSub
  self:SetWidgetLuaBindingValue("Text_Name_Text", HouseName or "")
  if IntelHouseInfo.HouseIconPath then
    self:LoadIcon(IntelHouseInfo.HouseIconPath, self, self.OnLoadIcon, self.WidgetBP.Icon_Realty)
  end
  local HouseModule = self:_GetHouseModule()
  local IntelCenterModule = self:_GetIntelCenterModule()
  if HouseModule and IntelCenterModule and IntelHouseInfo.HouseID then
    local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
    if intervalMin <= 0 then
      intervalMin = 1
    end
    local IntelCoinIncomePerMinute = HouseModule:GetEffectiveIntelIncomePerMinute(IntelHouseInfo.HouseID)
    local EffectExtra = IntelCenterModule:GetIntelEffectRatePerHourForHouse(IntelHouseInfo.HouseID)
    local IntelIncome = IntelCoinIncomePerMinute * intervalMin + EffectExtra * intervalMin / 60
    local EfficiencyValue = IntelCenterModule:FormatMoneyPerInterval(math.floor(IntelIncome), _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, intervalMin)
    self:SetWidgetLuaBindingValue("Text_Earnings_Text", EfficiencyValue)
  else
    self:SetWidgetLuaBindingValue("Text_Earnings_Text", "")
  end
  local HouseID = IntelHouseInfo.HouseID
  local bIsOwnedHouse = nil ~= HouseID and nil ~= HouseModule and HouseModule:IsOwnedHouse(HouseID) or false
  self.CurrHouseID = HouseID
  self.CurrDispatchedCharacterList = nil
  self.bIsOwnedHouse = bIsOwnedHouse
  if HouseModule and HouseID then
    local UnlockedSlotNum = 0
    local SlotNum = IntelHouseInfo.SlotNum or 0
    for i = 1, SlotNum do
      if HouseModule:IsDispatchSlotUnlocked(HouseID, i) then
        UnlockedSlotNum = UnlockedSlotNum + 1
      end
    end
    local DispatchInfo = bIsOwnedHouse and HouseModule:GetDispatchInfoConst(HouseID) or {}
    local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList or {}
    self.CurrDispatchedCharacterList = DispatchedCharacterList
    self:SetWidgetLuaBindingValue("Text_Num_Text", string.format("%s/%s", _SP.SPUtil.CountTableNum(DispatchedCharacterList), UnlockedSlotNum))
    self.WidgetBP.UniFallView_Avatar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if bIsOwnedHouse then
      self:SetWidgetLuaBindingValue("Btn_Add_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(SMC.TextID_SelectAssistant))
      self.WidgetBP.UniFallView_Avatar:BP_ResetItems(UnlockedSlotNum)
    else
      self:SetWidgetLuaBindingValue("Btn_Add_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(SMC.TextID_Track))
      self.WidgetBP.UniFallView_Avatar:BP_ResetItems(0)
    end
  else
    self:SetWidgetLuaBindingValue("Text_Num_Text", "")
    self.WidgetBP.UniFallView_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("Btn_Add_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(SMC.TextID_Track))
  end
end

function c_UMG_RealtySystem_Item_Traveling_Salon:RefreshIncome()
  local HouseID = self.CurrHouseID
  local HouseModule = self:_GetHouseModule()
  local IntelCenterModule = self:_GetIntelCenterModule()
  if not (HouseModule and IntelCenterModule) or not HouseID then
    self:SetWidgetLuaBindingValue("Text_Earnings_Text", "")
    return
  end
  local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
  if intervalMin <= 0 then
    intervalMin = 1
  end
  local IntelCoinIncomePerMinute = HouseModule:GetEffectiveIntelIncomePerMinute(HouseID)
  local EffectExtra = IntelCenterModule:GetIntelEffectRatePerHourForHouse(HouseID)
  local IntelIncome = IntelCoinIncomePerMinute * intervalMin + EffectExtra * intervalMin / 60
  local EfficiencyValue = IntelCenterModule:FormatMoneyPerInterval(math.floor(IntelIncome), _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, intervalMin)
  self:SetWidgetLuaBindingValue("Text_Earnings_Text", EfficiencyValue)
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  self.CurrHouseID = nil
  self.CurrDispatchedCharacterList = nil
  self.bIsOwnedHouse = nil
end

function c_UMG_RealtySystem_Item_Traveling_Salon:BindEvent_UniFallView_Avatar_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  if not Widget then
    return
  end
  local SlotIndex = Index + 1
  local CharacterInstID = self.CurrDispatchedCharacterList and self.CurrDispatchedCharacterList[SlotIndex] or nil
  Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
  if CharacterInstID then
    local PlayerDetailDataModule = self:_GetPlayerDetailDataModule()
    local HeadIconPath = PlayerDetailDataModule and PlayerDetailDataModule:GetCharacterHeadIcon(CharacterInstID) or nil
    if HeadIconPath then
      self:LoadIcon(HeadIconPath, self, self.OnLoadAvatar, Widget.Icon_Avatar)
    end
  end
end

function c_UMG_RealtySystem_Item_Traveling_Salon:BindEvent_UniFallView_Avatar_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  if Widget and Widget.Icon_Avatar then
    Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_RealtySystem_Item_Traveling_Salon:OnLoadAvatar(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_RealtySystem_Item_Traveling_Salon:BindEvent_Btn_Add_ButtonClickedEvent()
  self:OnBtnAddClicked()
end

function c_UMG_RealtySystem_Item_Traveling_Salon:_GetRealtyMainSystem()
  if not self._RealtyMainUISystem then
    self._RealtyMainUISystem = self.ParentSubModule:GetSubModuleSystem("RealtyMainUI")
  end
  return self._RealtyMainUISystem
end

function c_UMG_RealtySystem_Item_Traveling_Salon:_GetHouseModule()
  if not self._HouseModule then
    self._HouseModule = self:GetOtherSubModule("House")
  end
  return self._HouseModule
end

function c_UMG_RealtySystem_Item_Traveling_Salon:_GetIntelCenterModule()
  if not self._IntelCenterModule then
    self._IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  end
  return self._IntelCenterModule
end

function c_UMG_RealtySystem_Item_Traveling_Salon:_GetPlayerDetailDataModule()
  if not self._PlayerDetailDataModule then
    self._PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  end
  return self._PlayerDetailDataModule
end

return c_UMG_RealtySystem_Item_Traveling_Salon
