local c_UMG_BillboardInfo = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_BillboardInfo:OnInitialize()
  self.BillboardInfoWidgetSystem = self:GetSubModuleSystem("BillboardInfoWidgetSystem")
  if not self.BillboardInfoWidgetSystem or not self.WidgetBP then
    return
  end
  local Config = self.BillboardInfoWidgetSystem:GetInfo(self.SceneWidgetComponentID)
  self.Config = Config
  self:UpdateContent()
end

function c_UMG_BillboardInfo:OnUnInitialize()
end

function c_UMG_BillboardInfo:UpdateContent()
  if not self.Config then
    return
  end
  if self.Config.Style == _SP.DataManager.DataEnumTypeConfig.BillboardStyle.Newspaper then
    _SP.AudioUtil.PlayAudioAt2DSync(14271)
    self:UpdateTextOnBillboard()
  elseif self.Config.Style == _SP.DataManager.DataEnumTypeConfig.BillboardStyle.Item then
    _SP.AudioUtil.PlayAudioAt2DSync(14271)
    self:UpdateTextOnBillboard()
  elseif self.Config.Style == _SP.DataManager.DataEnumTypeConfig.BillboardStyle.Street then
    _SP.AudioUtil.PlayAudioAt2DSync(14273)
    if self.WidgetBP.SPTextBlock_Name then
      local Text = ""
      if self.Config.Title1 and type(self.Config.Title1) == "number" then
        Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.Title1)
      end
      self.WidgetBP.SPTextBlock_Name:SetText(Text)
    end
  end
  self.WidgetBP:StopAllAnimations()
  if self.WidgetBP.Common_In then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_BillboardInfo:OnShow()
end

function c_UMG_BillboardInfo:OnHidden()
end

function c_UMG_BillboardInfo:PrepareExit()
  if self.Config.Style == _SP.DataManager.DataEnumTypeConfig.BillboardStyle.Newspaper or self.Config.Style == _SP.DataManager.DataEnumTypeConfig.BillboardStyle.Item then
    _SP.AudioUtil.PlayAudioAt2DSync(14272)
  elseif self.Config.Style == _SP.DataManager.DataEnumTypeConfig.BillboardStyle.Street then
    _SP.AudioUtil.PlayAudioAt2DSync(14274)
  end
end

function c_UMG_BillboardInfo:UpdateTextOnBillboard()
  if self.WidgetBP.Txt_Title_1 then
    local Text = ""
    if self.Config.Title1 and type(self.Config.Title1) == "number" then
      self.WidgetBP.Txt_Title_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.Title1)
    else
      self.WidgetBP.Txt_Title_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.Txt_Title_1:SetText(Text)
  end
  if self.WidgetBP.Txt_Title_2 then
    local Text = ""
    if self.Config.Title2 and "number" == type(self.Config.Title2) then
      self.WidgetBP.Txt_Title_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.Title2)
    else
      self.WidgetBP.Txt_Title_2:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.Txt_Title_2:SetText(Text)
  end
  if self.WidgetBP.Txt_Describe then
    local Text = ""
    if self.Config.Content and "number" == type(self.Config.Content) then
      self.WidgetBP.Txt_Describe:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.Content)
    else
      self.WidgetBP.Txt_Describe:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.Txt_Describe:SetText(Text)
  end
end

function c_UMG_BillboardInfo:OnLanguageChanged()
  self:UpdateContent()
end

return c_UMG_BillboardInfo
