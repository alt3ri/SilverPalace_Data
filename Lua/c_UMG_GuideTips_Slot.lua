local c_UMG_GuideTips_Slot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideTips_Slot:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Img_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.GuidePageIndex = 1
end

function c_UMG_GuideTips_Slot:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_GuideTips_Slot:OnShow()
end

function c_UMG_GuideTips_Slot:OnHidden()
  self.GuidePageIndex = 1
end

function c_UMG_GuideTips_Slot:UpdateGuideInfo(Index, CurrentPageData)
  self.GuidePageIndex = Index
  local GuideIcon = CurrentPageData.GuideIcon
  self.GuideIcon = GuideIcon
  if nil == GuideIcon or "" == GuideIcon then
    _SP.Logger.LogWarn("[GuideTips][Res] \229\155\190\231\137\135\232\183\175\229\190\132\228\184\186\231\169\186 page=%s", tostring(Index))
  end
  self.WidgetBinding.Switcher_Img_ActiveWidgetIndex = 1
  self.IconLoader:LoadIcon(GuideIcon, self, self.OnLoadIcon)
end

function c_UMG_GuideTips_Slot:OnLoadIcon(Texture)
  if not Texture then
    _SP.Logger.LogWarn("[GuideTips][Res] \229\155\190\231\137\135\229\138\160\232\189\189\229\164\177\232\180\165 page=%s icon=%s", tostring(self.GuidePageIndex), tostring(self.GuideIcon))
    return
  end
  local ImgMaterial = self.WidgetBP.Guide_Img:GetDynamicMaterial()
  if ImgMaterial then
    ImgMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
  end
  self.WidgetBinding.Switcher_Img_ActiveWidgetIndex = 0
  self:CheckDiagLayout()
end

function c_UMG_GuideTips_Slot:CheckDiagLayout()
  local Img = self.WidgetBP.Guide_Img
  local Size = UE.USlateBlueprintLibrary.GetLocalSize(Img:GetCachedGeometry())
  if Size.X > 0 and Size.Y > 0 then
    return
  end
  _SP.Logger.LogWarn("[GuideTips][Res] \229\155\190\231\137\135\230\142\167\228\187\182\229\176\186\229\175\184\228\184\1860 page=%s size=(%.1f,%.1f) vis=%s", tostring(self.GuidePageIndex), Size.X, Size.Y, tostring(Img:GetVisibility()))
end

function c_UMG_GuideTips_Slot:SetActive(bActive)
end

return c_UMG_GuideTips_Slot
