local c_UMG_Navigation_Poi = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Navigation_Poi:OnInitialize()
  self.WidgetSystem = self.ParentSubModule:GetSubModuleSystem("NavigationPOIWidgetSystem")
  self.WidgetSystem:RegisterController(self.SceneWidgetComponentID, self)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local IconPath = self.WidgetSystem:GetIconPath(self.SceneWidgetComponentID)
  if IconPath then
    self:SetIcon(IconPath)
  end
  self.bVisible = false
  self.bIsShow = true
  self.bHideAfterCreate = true
end

function c_UMG_Navigation_Poi:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Navigation_Poi:OnShow()
  self.bVisible = true
end

function c_UMG_Navigation_Poi:OnHidden()
  self.bVisible = false
end

function c_UMG_Navigation_Poi:SetIcon(IconPath)
  if self.IconLoader then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIconFinish)
  end
end

function c_UMG_Navigation_Poi:OnLoadIconFinish(TextureAsset)
  if self.WidgetBP then
    self.WidgetBP.Img_Icon:SetBrushFromTexture(TextureAsset)
  end
end

function c_UMG_Navigation_Poi:SetVisibleByAnimation(bVisible)
  if self.bVisible == bVisible then
    return
  end
  self.bVisible = bVisible
  if bVisible then
    self:OnShow_ControllerBase()
  else
    self:OnHide_ControllerBase()
  end
end

return c_UMG_Navigation_Poi
