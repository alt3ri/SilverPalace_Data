local c_UMG_RealtySystem_HUD_FuncEntry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_HUD_FuncEntry:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HomesteadButlerModule = self:GetOtherSubModule("HomesteadButler")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.RedDotWidgetRegisterIDList = {}
  self.Homestead = self:GetOtherSubModule("Homestead")
  self.HouseID = self.Homestead and self.Homestead:GetCurrentInteriorHouseID() or 0
  self.AvatarItemsListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Avatar.BP_OnEntryInitialized, self, self.OnAvatarItemsListInitialized, true)
  self.AvatarItemsListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Avatar.BP_OnEntryReleased, self, self.OnAvatarItemsListReleased, true)
  self:RegisterRedDot()
end

function c_UMG_RealtySystem_HUD_FuncEntry:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.AvatarItemsListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AvatarItemsListInitHandle)
    self.AvatarItemsListInitHandle = nil
  end
  if nil ~= self.AvatarItemsListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AvatarItemsListReleasedHandle)
    self.AvatarItemsListReleasedHandle = nil
  end
  self:UnRegisterRedDot()
end

function c_UMG_RealtySystem_HUD_FuncEntry:OnShow()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.ResidentCharacterIDList = self.HomesteadButlerModule:GetHouseResidentCharacterIDListByHouseID(self.HouseID)
  self.ResidentCharacterUIDList = self.HomesteadButlerModule:GetHouseResidentCharacterUIDListByHouseID(self.HouseID)
  self.WidgetBP.UniFallView_Avatar:BP_ResetItems(#self.ResidentCharacterIDList)
  if 0 == #self.ResidentCharacterIDList then
    self.WidgetBP.Img_Bg_2:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.Img_Bg_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_RealtySystem_HUD_FuncEntry:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_RealtySystem_HUD_FuncEntry:OnAvatarItemsListInitialized(DelegateID, Index, Widget)
  local ResidentCharacterID = self.ResidentCharacterIDList[Index + 1]
  local ResidentCharacterUID = self.ResidentCharacterUIDList and self.ResidentCharacterUIDList[Index + 1]
  local iconPath
  if self.PlayerDetailDataModule and ResidentCharacterUID then
    iconPath = self.PlayerDetailDataModule:GetCharacterHeadIcon(ResidentCharacterUID)
  end
  if iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, Widget.Img_Avatar)
  end
  if self.HomesteadButlerModule:IsCharacterButler(ResidentCharacterID) then
    Widget.Img_Steward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Img_Steward:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_HUD_FuncEntry:OnAvatarItemsListReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_HUD_FuncEntry:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_RealtySystem_HUD_FuncEntry:RegisterRedDot()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.HUD_HomesteadHandBook, self.WidgetBP.Btn_DecorationManual.UMG_Common_RedDot)
  self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.HomesteadButler_SkillUnlockUpdateHouseEntry, self.WidgetBP.Btn_Cohabitation.UMG_Common_RedDot, self.HouseID)
  local FurnitureRedDotEnum = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_Furniture_New
  self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = RedDotUIModule:RegisterRedDotWidget(FurnitureRedDotEnum, self.WidgetBP.Btn_Decoration.UMG_Common_RedDot, self.HouseID)
end

function c_UMG_RealtySystem_HUD_FuncEntry:UnRegisterRedDot()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  for i = 1, #self.RedDotWidgetRegisterIDList do
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDList[i])
  end
  self.RedDotWidgetRegisterIDList = {}
end

function c_UMG_RealtySystem_HUD_FuncEntry:OnInputDeviceChanged(InputDeviceType)
  self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Cohabitation.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Decoration.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_DecorationManual.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  if 2 == InputDeviceType then
    self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_InputPrompt.Txt_Key:SetText("<img id=\"Gamepad_LeftShoulder_Press\"/>")
  elseif 1 == InputDeviceType then
    self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_InputPrompt.Txt_Key:SetText("<img id=\"Tab\"/>")
  end
end

function c_UMG_RealtySystem_HUD_FuncEntry:BindEvent_Btn_Cohabitation_Btn_ClickArea_OnClicked()
  local HomesteadSubModule = self:GetOtherSubModule("Homestead")
  if HomesteadSubModule then
    HomesteadSubModule:OpenButlerUI()
  end
end

function c_UMG_RealtySystem_HUD_FuncEntry:BindEvent_Btn_Decoration_Btn_ClickArea_OnClicked()
  local HomesteadSubModule = self:GetOtherSubModule("Homestead")
  if HomesteadSubModule then
    HomesteadSubModule:OpenDecorationUI()
  end
end

function c_UMG_RealtySystem_HUD_FuncEntry:BindEvent_Btn_DecorationManual_Btn_ClickArea_OnClicked()
  local HomesteadSubModule = self:GetOtherSubModule("Homestead")
  if HomesteadSubModule then
    HomesteadSubModule:OpenHandbookUI()
  end
end

function c_UMG_RealtySystem_HUD_FuncEntry:BindEvent_Btn_Photo_Btn_ClickArea_OnClicked()
  _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_Photo", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
end

return c_UMG_RealtySystem_HUD_FuncEntry
