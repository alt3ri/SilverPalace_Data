local c_UMG_GetPhysicalEvidenceSide = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GetPhysicalEvidenceSide:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CaseStaticText_Evidence = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EvidenceDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Evidence_Vis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EvidenceName = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self.Info = {}
  self:SetWidgetLuaBindingValue("Evidence_Vis", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("CaseStaticText_Evidence", 1101200025)
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_GetPhysicalEvidenceSide:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
end

function c_UMG_GetPhysicalEvidenceSide:SetInfo(Info)
  self.Info = Info
  self:SetWidgetLuaBindingLocalizedText("EvidenceName", Info.Name)
  self:SetWidgetLuaBindingLocalizedText("EvidenceDesc", Info.Desc)
  self:SetWidgetLuaBindingValue("Evidence_Vis", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Image_Evidence:SetBrushFromTexture(Info.Image)
end

function c_UMG_GetPhysicalEvidenceSide:OnShow()
  self:SetInfo(self.Info)
end

function c_UMG_GetPhysicalEvidenceSide:OnLoadData(TipInfo)
  self.EvidenceCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseEvidenceUITable)
  local CardData = self.EvidenceCfgMap[TipInfo.id]
  local Info = {}
  Info.ItemID = CardData.ID
  Info.Name = CardData.NameID
  Info.Desc = CardData.NameDesc
  self.Info = Info
  local ImagePath = CardData.ImagePath
  self.IconLoad:LoadIcon(ImagePath, self, self.OnImageLoadedFinish_ClueEvidence)
end

function c_UMG_GetPhysicalEvidenceSide:OnImageLoadedFinish_ClueEvidence(Image)
  self.Info.Image = Image
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

function c_UMG_GetPhysicalEvidenceSide:OnHidden()
end

return c_UMG_GetPhysicalEvidenceSide
