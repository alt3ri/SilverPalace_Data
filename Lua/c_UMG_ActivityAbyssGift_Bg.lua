local c_UMG_ActivityAbyssGift_Bg = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_ActivityAbyssGift_Bg:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Role_Shadow_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.ActivityExposureSystem = self:GetSubModuleSystem("ActivityExposureSystem")
  if not self.ActivityExposureSystem then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg:OnInitialize() ActivityExposureSystem is nil")
  end
  self.CharacterInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_CharacterInfo)
  if not self.CharacterInfoController then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg:OnInitialize() CharacterInfoController is nil")
    return
  end
  self.PortraitSlotBasePosition = {}
end

function c_UMG_ActivityAbyssGift_Bg:OnUnInitialize()
end

function c_UMG_ActivityAbyssGift_Bg:OnShow()
end

function c_UMG_ActivityAbyssGift_Bg:OnHidden()
  self:ResetParam()
end

function c_UMG_ActivityAbyssGift_Bg:ResetParam()
  self.CurrentCharacterID = nil
  self.CurrentPortraitOffset = nil
end

function c_UMG_ActivityAbyssGift_Bg:UpdateActivityAbyssGiftUIInfo()
  if not self.ActivityExposureSystem then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg:UpdateActivityAbyssGiftUIInfo() ActivityExposureSystem is nil")
    return
  end
  self.ActivityUIData = self.ActivityExposureSystem.CurrentActivityUIData
  if not self.ActivityUIData then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg:UpdateActivityAbyssGiftUIInfo() ActivityUIData is nil")
    return
  end
  self.MissionTab = self.ActivityUIData.MissionTabs and self.ActivityUIData.MissionTabs[1] or nil
  if not self.MissionTab then
    _SP.Logger.LogWarn("c_UMG_ActivityAbyssGift_Bg:UpdateActivityAbyssGiftUIInfo() MissionTab is nil")
    return
  end
  local CharacterID = self.MissionTab.CharacterID
  local PreviewCharacterIDList = {}
  for _, MissionTab in ipairs(self.ActivityUIData.MissionTabs or {}) do
    PreviewCharacterIDList[#PreviewCharacterIDList + 1] = MissionTab.CharacterID
  end
  self.CharacterInfoController:DisPlayCharacter(CharacterID, PreviewCharacterIDList)
  self.CurrentPortraitOffset = self.MissionTab.PortraitOffset
  local ShadowWidget = self.WidgetBP.Img_Role_Shadow
  local RoleWidget = self.WidgetBP.Img_Role
  if self.CurrentCharacterID ~= CharacterID then
    self.CurrentCharacterID = CharacterID
    _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, ShadowWidget, RoleWidget, nil)
    _SP.UIManager.UIIconManager:LoadCharacterTrialImg(CharacterID, self, self.OnLoadCharacterTrialImg)
  else
    _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, ShadowWidget, RoleWidget, self.CurrentPortraitOffset)
  end
end

function c_UMG_ActivityAbyssGift_Bg:OnLoadCharacterTrialImg(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Role_Shadow_SetBrushFromTexture", Texture)
  self:SetWidgetLuaBindingValue("Img_Role_SetBrushFromTexture", Texture)
  _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, self.WidgetBP.Img_Role_Shadow, self.WidgetBP.Img_Role, self.CurrentPortraitOffset)
end

return c_UMG_ActivityAbyssGift_Bg
