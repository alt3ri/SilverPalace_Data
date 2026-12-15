local c_UMG_FollowReward_QRCode = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FollowReward_QRCode:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichText_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_FollowReward_QRCode:OnUnInitialize()
  self.ChannelConfig = nil
end

function c_UMG_FollowReward_QRCode:SetChannelConfig(ChannelConfig)
  self.ChannelConfig = ChannelConfig
end

function c_UMG_FollowReward_QRCode:OnShow()
  local ChannelConfig = self.ChannelConfig
  if not ChannelConfig then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", ChannelConfig.NameID)
  self:SetWidgetLuaBindingLocalizedText("SPRichText_Des_Text", 1012310006, nil, _SP.MultiLanguageManager:GetLanguageTransData(ChannelConfig.NameID))
  self:LoadIcon(ChannelConfig.QRCodePicture, self, self.OnLoadQRCode, self.WidgetBP.Img_QRCode)
end

function c_UMG_FollowReward_QRCode:OnHidden()
  self.ChannelConfig = nil
end

function c_UMG_FollowReward_QRCode:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_FollowReward_QRCode:OnLoadQRCode(Texture, ImgWidget)
  if Texture and ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

return c_UMG_FollowReward_QRCode
