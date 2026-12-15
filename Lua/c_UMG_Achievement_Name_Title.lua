local c_UMG_Achievement_Name_Title = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Achievement_Name_Title:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Name_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RhTxt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RhTxt_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BottomPopupSystem = self:GetSubModuleSystem("BottomPopup")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.FinishAnimName = nil
end

function c_UMG_Achievement_Name_Title:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Achievement_Name_Title:OnShow()
  self:SetWidgetLuaBindingLocalizedText("RhTxt_Name_Text", 1010202004)
  self:PlayFinishAnim()
end

function c_UMG_Achievement_Name_Title:OnHidden()
end

function c_UMG_Achievement_Name_Title:OnLoadData(TipInfo)
  self.Info = TipInfo
  local P_AchievementTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AchievementTable, TipInfo.Data.AchievementID)
  if not P_AchievementTableInfo then
    return
  end
  self:SetColorByRare(P_AchievementTableInfo.Rare)
  local C_AchievementGroupTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AchievementGroupTable, P_AchievementTableInfo.GroupID)
  if C_AchievementGroupTableInfo and self.IconLoader and C_AchievementGroupTableInfo.Icon then
    self.IconLoader:LoadIcon(C_AchievementGroupTableInfo.Icon, self, self.OnImageLoadedFinish)
  end
  local C_AchievementTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AchievementTable, TipInfo.Data.AchievementID)
  if C_AchievementTableInfo and C_AchievementTableInfo.Name then
    self:SetWidgetLuaBindingLocalizedText("RhTxt_Desc_Text", C_AchievementTableInfo.Name)
  end
  local CheckKey = "LowBarTileRareAchievementIcon"
  if P_AchievementTableInfo.Rare == _SP.DataManager.DataEnumTypeConfig.AchievementRare.High then
    CheckKey = "HighBarTileRareAchievementIcon"
  elseif P_AchievementTableInfo.Rare == _SP.DataManager.DataEnumTypeConfig.AchievementRare.Middle then
    CheckKey = "MiddleBarTileRareAchievementIcon"
  end
  local IconPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AchievementConfigTable, CheckKey) or ""
  if self.IconLoader and IconPath and "" ~= IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnImageBarFinish)
  end
end

function c_UMG_Achievement_Name_Title:OnImageBarFinish(ImageTexture)
  local ImgBarMaterial = self.WidgetBP.Img_Bar:GetDynamicMaterial()
  if ImgBarMaterial then
    ImgBarMaterial:SetTextureParameterValue("BaseColorTexture", ImageTexture)
  end
end

function c_UMG_Achievement_Name_Title:OnImageLoadedFinish(ImageTexture)
  if not ImageTexture then
    return
  end
  if self.WidgetBP.Img_Name_Icon then
    self:SetWidgetLuaBindingValue("Img_Name_Icon_SetBrushFromTexture", ImageTexture)
  end
  self.BottomPopupSystem:OnLoadDataFinished()
end

function c_UMG_Achievement_Name_Title:SetColorByRare(RareVal)
  self.FinishAnimName = nil
  if not RareVal then
    local AchievementID = self.Info and self.Info.Data and self.Info.Data.AchievementID
    _SP.Logger.LogWarn("c_UMG_Achievement_Name_Title:SetColorByRare Rare is nil, AchievementID:" .. tostring(AchievementID))
    return
  end
  if RareVal == _SP.DataManager.DataEnumTypeConfig.AchievementRare.High then
    self.FinishAnimName = "Finish_A"
  elseif RareVal == _SP.DataManager.DataEnumTypeConfig.AchievementRare.Middle then
    self.FinishAnimName = "Finish_B"
  else
    self.FinishAnimName = "Finish_C"
  end
end

function c_UMG_Achievement_Name_Title:PlayFinishAnim()
  if not self.FinishAnimName then
    local AchievementID = self.Info and self.Info.Data and self.Info.Data.AchievementID
    _SP.Logger.LogWarn("c_UMG_Achievement_Name_Title:PlayFinishAnim FinishAnimName is nil, AchievementID:" .. tostring(AchievementID))
    return
  end
  self:PlayAnimation(self.FinishAnimName)
end

return c_UMG_Achievement_Name_Title
