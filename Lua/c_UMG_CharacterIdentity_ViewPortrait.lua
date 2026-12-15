local c_UMG_CharacterIdentity_ViewPortrait = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local AnimNameTab = {
  "Switch_L",
  "Switch_R",
  "Zoom_Out",
  "Zoom_In"
}

function c_UMG_CharacterIdentity_ViewPortrait:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TopOnlyCloseBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_UI_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_OnlyOne_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ol_ScaleBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Previous_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Next_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScaleBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PortraitsInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.PaginationIndicator.UniFallView.BP_OnEntryInitialized, self, self.OnPortraitsInitialized)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.WidgetBP and self.WidgetBP.PaginationIndicator then
    self.PaginationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.PaginationIndicator)
  end
  if not self.PaginationController then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait:OnInitialize() PaginationController is nil")
  end
  self.IsUpScale = false
  self.OnlyOneImage = true
  self.PageNum = 1
  self.WidgetBinding.Btn_Previous_bDisable = false
  self.WidgetBinding.Btn_Next_bDisable = false
  self.WidgetBP.Btn_Previous.Key_Console:WBPSetText("<img id=\"Gamepad_LeftShoulder\"/>")
  self.WidgetBP.Btn_Next.Key_Console:WBPSetText("<img id=\"Gamepad_RightShoulder\"/>")
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_ZoomIn, 1)
  self.OnMouseClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragPanel.OnMouseClick, self, self.Btn_Reset_OnClicked)
end

function c_UMG_CharacterIdentity_ViewPortrait:OnUnInitialize()
  if self.PortraitsInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PortraitsInitHandle)
    self.PortraitsInitHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.OnMouseClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnMouseClickHandle)
    self.OnMouseClickHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterIdentity_ViewPortrait:OnShow()
  local IconPath = self.CharacterImages[self.PageNum]
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.CharIdentity_PortraitItem.Img_Portrait)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Portrait)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Portrait_Next)
  if not self.OnlyOneImage then
    self.WidgetBinding.CP_OnlyOne_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.CP_OnlyOne_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.WidgetBP.DragPanel:ResetView()
end

function c_UMG_CharacterIdentity_ViewPortrait:OnHidden()
end

function c_UMG_CharacterIdentity_ViewPortrait:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture, true)
end

function c_UMG_CharacterIdentity_ViewPortrait:OnPortraitsInitialized(DelegateID, Index, Widget)
  Widget.SizeBox_Light:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.SizeBox_Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterIdentity_ViewPortrait:PreparePortraitData(CharacterID, SkinIDList, CurSkinID)
  self.CharacterImages = {}
  local DefaultPageNum = 1
  if self.PlayerDetailDataModule ~= nil then
    if CharacterID then
      local card_illustration_path = self.PlayerDetailDataModule:GetCharacterCardIllustrationFromTable(CharacterID)
      local character_img_path = self.PlayerDetailDataModule:GetCharacterImgFromTable(CharacterID)
      if nil ~= card_illustration_path then
        self.CharacterImages[#self.CharacterImages + 1] = card_illustration_path
      end
      if nil ~= character_img_path and card_illustration_path ~= character_img_path then
        self.CharacterImages[#self.CharacterImages + 1] = character_img_path
      end
    end
    if SkinIDList then
      for _, SkinID in pairs(SkinIDList) do
        if SkinID > 0 then
          local skin_illustration_path = self.PlayerDetailDataModule:GetCharacterSkinUnlockIllustrationPath(SkinID)
          if nil ~= skin_illustration_path then
            self.CharacterImages[#self.CharacterImages + 1] = skin_illustration_path
            if SkinID == CurSkinID then
              DefaultPageNum = #self.CharacterImages
            end
          end
        end
      end
    end
  end
  if self.PaginationController then
    self.PaginationController:InitPointWidget(#self.CharacterImages, DefaultPageNum)
  end
  self.IsUpScale = false
  self.PageNum = DefaultPageNum
  self.OnlyOneImage = 1 == #self.CharacterImages and true or false
end

function c_UMG_CharacterIdentity_ViewPortrait:ResetDefaultState()
  self.WidgetBinding.CP_UI_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Ol_ScaleBox_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.IsUpScale = false
end

function c_UMG_CharacterIdentity_ViewPortrait:UpScalePortrait()
  if self:CheckIsPlayingAnim() then
    return
  end
  self.WidgetBinding.TopOnlyCloseBar_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.DragPanel_Visibility = UE.ESlateVisibility.Visible
  self.WidgetBP.DragPanel:SetAllowPlayerDrag(false)
  self.IsUpScale = true
  self:PlayAnimation("Zoom_In")
end

function c_UMG_CharacterIdentity_ViewPortrait:OnShowPageInfo()
  local IconPath = self.CharacterImages[self.PageNum]
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.CharIdentity_PortraitItem.Img_Portrait)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Portrait_Next)
end

function c_UMG_CharacterIdentity_ViewPortrait:Zoom_In_OnAnimationEnd()
  self.WidgetBinding.CP_UI_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Ol_ScaleBox_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.DragPanel:SetAllowPlayerDrag(true)
end

function c_UMG_CharacterIdentity_ViewPortrait:Zoom_Out_OnAnimationEnd()
  self.WidgetBinding.TopOnlyCloseBar_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.DragPanel_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterIdentity_ViewPortrait:CheckIsPlayingAnim()
  for _, AnimName in pairs(AnimNameTab) do
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[AnimName])
    if IsPlaying then
      return true
    end
  end
  return false
end

function c_UMG_CharacterIdentity_ViewPortrait:OnExitKeyExecute()
  self.bExitFromKey = true
  if self:CheckIsPlayingAnim() then
    return
  end
  if self.IsUpScale then
    self:Btn_Reset_OnClicked()
    return
  end
  self:Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_CharacterIdentity_ViewPortrait:Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_CharacterIdentity_ViewPortrait:Btn_Previous_ButtonClickedEvent()
  local IconPath = self.CharacterImages[self.PageNum]
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Portrait)
  self.PageNum = 1 == self.PageNum and #self.CharacterImages or self.PageNum - 1
  if self.PaginationController then
    self.PaginationController:SetNewIndex(self.PageNum)
  end
  self:PlayAnimation("Switch_L")
  self:OnShowPageInfo()
end

function c_UMG_CharacterIdentity_ViewPortrait:Btn_Next_ButtonClickedEvent()
  local IconPath = self.CharacterImages[self.PageNum]
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.Img_Portrait)
  self.PageNum = self.PageNum == #self.CharacterImages and 1 or self.PageNum + 1
  if self.PaginationController then
    self.PaginationController:SetNewIndex(self.PageNum)
  end
  self:PlayAnimation("Switch_R")
  self:OnShowPageInfo()
end

function c_UMG_CharacterIdentity_ViewPortrait:ZoomIn_ButtonClickedEvent()
  self:UpScalePortrait()
end

function c_UMG_CharacterIdentity_ViewPortrait:Btn_ClicktoZoom_OnClicked()
  self:UpScalePortrait()
end

function c_UMG_CharacterIdentity_ViewPortrait:Btn_Reset_OnClicked()
  if self:CheckIsPlayingAnim() then
    return
  end
  self:ResetDefaultState()
  self.WidgetBP.DragPanel:SetAllowPlayerDrag(false)
  self:PlayAnimation("Zoom_Out")
end

function c_UMG_CharacterIdentity_ViewPortrait:OnInputDeviceChanged(InputDevice)
  if 2 == InputDevice then
    self.WidgetBP.DragPanel:SetInputMode(UE.EDragPanelInputMode.MouseAndGamepad)
  else
    self.WidgetBP.DragPanel:SetInputMode(UE.EDragPanelInputMode.MouseOnly)
  end
end

return c_UMG_CharacterIdentity_ViewPortrait
