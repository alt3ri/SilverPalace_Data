local c_UMG_ActivityExpose_Character_Bg = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityExpose_Character_Bg:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.CharacterInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_CharacterInfo)
  if not self.CharacterInfoController then
    _SP.Logger.LogWarn("c_UMG_ActivityExpose_Character_Bg:OnInitialize() CharacterInfoController is nil")
  end
  self.PortraitSlotBasePosition = {}
  self.CurrentCharacterID = nil
  self.CurrentPortraitOffset = nil
end

function c_UMG_ActivityExpose_Character_Bg:OnUnInitialize()
end

function c_UMG_ActivityExpose_Character_Bg:OnShow()
end

function c_UMG_ActivityExpose_Character_Bg:OnHidden()
  self.CurrentCharacterID = nil
  self.CurrentPortraitOffset = nil
end

function c_UMG_ActivityExpose_Character_Bg:SwitchCharacterDisplay(CharacterID, PortraitOffset, PreviewCharacterIDList)
  if self.CharacterInfoController and self.CharacterInfoController.DisPlayCharacter then
    self.CharacterInfoController:DisPlayCharacter(CharacterID, PreviewCharacterIDList)
  end
  self.CurrentPortraitOffset = PortraitOffset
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

function c_UMG_ActivityExpose_Character_Bg:OnLoadCharacterTrialImg(Texture)
  if not Texture then
    return
  end
  local ShadowWidget = self.WidgetBP.Img_Role_Shadow
  local RoleWidget = self.WidgetBP.Img_Role
  if ShadowWidget then
    ShadowWidget:SetBrushFromTexture(Texture)
  end
  if RoleWidget then
    RoleWidget:SetBrushFromTexture(Texture)
  end
  _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, ShadowWidget, RoleWidget, self.CurrentPortraitOffset)
end

function c_UMG_ActivityExpose_Character_Bg:RefreshShowRoleCard()
end

return c_UMG_ActivityExpose_Character_Bg
