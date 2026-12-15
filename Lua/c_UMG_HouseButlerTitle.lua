local c_UMG_HouseButlerTitle = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_HouseButlerTitle:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    NavText_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NavPointText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NavPoint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NavText_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetSystem = self.ParentSubModule:GetSubModuleSystem("HomesteadButlerNPCIcon")
  if self.WidgetSystem then
    self.WidgetSystem:RegisterController(self.SceneWidgetComponentID, self)
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader("SceneWidgetManager_UMG_HouseButlerTitle")
  self:UpdateIcon(self.ParentSubModule.SubModuleConfig.HomesteadButlerNPCIcon)
  self:SetWidgetLuaBindingValue("NavPointText_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("NavText_Title_Text", 1925100133)
  local HomesteadSubModule = self.ParentSubModule:GetOtherSubModule("Homestead")
  if HomesteadSubModule then
    self.GuestCameraChangeRegisterID = HomesteadSubModule:RegisterOnGuestCameraChangeDelegateDelegate(self, self.OnGuestCameraChange)
    self:OnGuestCameraChange(HomesteadSubModule:IsGuestCameraInit())
  end
end

function c_UMG_HouseButlerTitle:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.WidgetSystem then
    self.WidgetSystem:UnregisterController(self.SceneWidgetComponentID)
    self.WidgetSystem = nil
  end
  local HomesteadSubModule = self.ParentSubModule:GetOtherSubModule("Homestead")
  if HomesteadSubModule and self.GuestCameraChangeRegisterID then
    HomesteadSubModule:UnRegisterOnGuestCameraChangeDelegate(self.GuestCameraChangeRegisterID)
  end
end

function c_UMG_HouseButlerTitle:UpdateIcon(IconPath)
  if not IconPath then
    return
  end
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP, "NavPoint")
end

function c_UMG_HouseButlerTitle:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not self.WidgetBP or not IconObject then
    return
  end
  local ShowImage = ImgWidget and ImgWidget[ImgWidgetIconName]
  if nil == ShowImage then
    return
  end
  ShowImage:SetBrushFromTexture(IconObject, false)
  ShowImage:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_HouseButlerTitle:OnGuestCameraChange(bCameraInit)
  self:SetIconAndTextVisible(not bCameraInit)
  if not bCameraInit then
    self:PlayAnimation("Anim_NavigationNPC_IconText_In", 0, 1, 0)
  end
end

function c_UMG_HouseButlerTitle:SetIconAndTextVisible(bVisible)
  if bVisible then
    self:SetWidgetLuaBindingValue("NavText_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("NavPoint_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("NavText_Title_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("NavPoint_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_HouseButlerTitle
