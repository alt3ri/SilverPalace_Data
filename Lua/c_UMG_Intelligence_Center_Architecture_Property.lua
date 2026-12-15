local c_UMG_Intelligence_Center_Architecture_Property = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Architecture_Property:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_RS_Show_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Show_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Require_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Price_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Show_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Require_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HouseModule = self:GetOtherSubModule("House")
  self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  self.ArchitectureUISystem = self:GetSubModuleSystem("ArchitectureUISystem")
  self.HouseRegionModule = self:GetOtherSubModule("HouseRegion")
  self.MapSubModule = self:GetOtherSubModule("MapSubModule")
  self.RightPanelWidgetList = self.ParentSubModule.SubModuleConfig.RightPanelWidgetList
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RequiredAttrList = self.WidgetBP.UMG_RS_Item_Require.UniFallView_Require
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.House
  self:InitListHandle()
  self:RegisterDelegateEvents()
end

function c_UMG_Intelligence_Center_Architecture_Property:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  self:UnInitListHandle()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Intelligence_Center_Architecture_Property:OnShow()
  self:RefreshBaseInfo()
  self:RefreshPanel()
end

function c_UMG_Intelligence_Center_Architecture_Property:OnHidden()
end

function c_UMG_Intelligence_Center_Architecture_Property:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_Intelligence_Center_Architecture_Property:RegisterDelegateEvents()
  self.OnHouseItemClickedDelegateEventID = self.ArchitectureUISystem:RegisterOnHouseItemClicked(self, self.OnHouseItemClicked)
end

function c_UMG_Intelligence_Center_Architecture_Property:UnRegisterDelegateEvents()
  if self.OnHouseItemClickedDelegateEventID then
    self.ArchitectureUISystem:UnRegisterOnHouseItemClicked(self.OnHouseItemClickedDelegateEventID)
    self.OnHouseItemClickedDelegateEventID = nil
  end
end

function c_UMG_Intelligence_Center_Architecture_Property:OnHouseItemClicked()
  self:RefreshPanel()
end

function c_UMG_Intelligence_Center_Architecture_Property:InitListHandle()
  self.RequiredAttrListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RequiredAttrList.BP_OnEntryInitialized, self, self.OnRequiredAttrListInitialized)
  self.RequiredAttrListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RequiredAttrList.BP_OnEntryReleased, self, self.OnRequiredAttrListReleased)
end

function c_UMG_Intelligence_Center_Architecture_Property:UnInitListHandle()
  if self.RequiredAttrListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RequiredAttrListInitHandle)
    self.RequiredAttrListInitHandle = nil
  end
  if nil ~= self.RequiredAttrListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RequiredAttrListReleaseHandle)
    self.RequiredAttrListReleaseHandle = nil
  end
end

function c_UMG_Intelligence_Center_Architecture_Property:OnRequiredAttrListInitialized(DelegateID, Index, Widget)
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

function c_UMG_Intelligence_Center_Architecture_Property:OnRequiredAttrListReleased(DelegateID, Index, Widget)
end

function c_UMG_Intelligence_Center_Architecture_Property:RefreshBaseInfo()
  local SMC = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Text_Info_Text", SMC.TextID_Track)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Item_Price_UMG_Common_Label_Text_Title_Text", SMC.TextID_Price)
  self:SetWidgetLuaBindingLocalizedText("UMG_RS_Item_Require_UMG_Common_Label_Text_Title_Text", SMC.TextID_BuyRequirement)
end

function c_UMG_Intelligence_Center_Architecture_Property:RefreshPanel()
  local HouseItemInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo()
  local bAttrRequired = false
  if HouseItemInfo then
    local HouseID = HouseItemInfo.HouseID
    local HouseIconID = self.HouseModule:GetHouseIconID(HouseID) or -1
    local MapIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, HouseIconID) or {}
    local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID) or {}
    local IconPath = MapIconConfig.IconPath
    if IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_RS_Show.Icon_Realty)
    end
    self:SetWidgetLuaBindingValue("UMG_RS_Show_Text_Name_Text", HouseItemInfo.BusinessName)
    local PropertyNameID = self.HouseModule:GetHousePropertyOwnerName(HouseID)
    local PropertyNameStr = _SP.MultiLanguageManager:GetLanguageTransData(PropertyNameID)
    self:SetWidgetLuaBindingValue("UMG_RS_Show_Text_Property_Text", PropertyNameStr)
    self:SetWidgetLuaBindingValue("UMG_RS_Item_Price_Text_Price_Text", HouseV2Data.Price or 0)
    self.WidgetBP.UMG_RS_Item_Require.UniFallView_Require:BP_ResetItems(_SP.SPUtil.CountTableNum(HouseItemInfo.AttrRequired))
    bAttrRequired = HouseItemInfo.AttrRequired and true or false
  end
  self:SetWidgetLuaBindingValue("UMG_RS_Item_Require_Visibility", bAttrRequired and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Intelligence_Center_Architecture_Property:BindEvent_Btn_Go_ButtonClickedEvent()
  local CurrHouseItemInfo = self.ArchitectureUISystem:GetCurrHouseItemInfo()
  if not CurrHouseItemInfo or not CurrHouseItemInfo.HouseID then
    return
  end
  local BlockInfo = self.HouseModule:GetBlockInfoByHouseID(CurrHouseItemInfo.HouseID)
  if not BlockInfo then
    _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_Property:Btn_Go BlockInfo not found for HouseID=%s", CurrHouseItemInfo.HouseID)
    return
  end
  local HouseID = CurrHouseItemInfo.HouseID
  local RealtySystemType = _SP.SystemFunctionController.Config.SystemFunctionType.RealtySystem
  local bIsRealtySystemUnlocked = _SP.SystemFunctionController:IsSystemFunctionUnlock(RealtySystemType)
  if not bIsRealtySystemUnlocked then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.TextID_RealtySystemLocked)
    end
    return
  end
  _SP.SystemFunctionController:SwitchMutexGroup("RealtySystem", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "RealtySystem", {
    TargetZoneID = BlockInfo.ZoneID,
    TargetHouseID = HouseID
  }, false)
end

return c_UMG_Intelligence_Center_Architecture_Property
