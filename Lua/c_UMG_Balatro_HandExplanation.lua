local c_UMG_Balatro_HandExplanation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SuspensionPrompt_ItemBase)

function c_UMG_Balatro_HandExplanation:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Balatro_HandExplanation:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Balatro_HandExplanation:OnShow()
  self.IsClaimed = false
  self.Data = false
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_Text_InputPrompt_Text", 1000002003)
end

function c_UMG_Balatro_HandExplanation:OnHidden()
end

function c_UMG_Balatro_HandExplanation:SetShowData(...)
  local data = (...)
  if type(data) ~= "table" then
    return
  end
  self.Data = data
  local DescID = data.DescID
  local DescImgPath = data.DescImgPath
  self.IconLoader:LoadIcon(DescImgPath, self, self.OnLoadIcon)
  self.WidgetBP.Text_HandExplanation:SetText(_SP.MultiLanguageManager:GetLanguageTransData(DescID))
end

function c_UMG_Balatro_HandExplanation:OnLoadIcon(TextureAsset)
  if not TextureAsset then
    return
  end
  self.WidgetBP.Img_HandExplanation:SetBrushFromTexture(TextureAsset)
end

return c_UMG_Balatro_HandExplanation
