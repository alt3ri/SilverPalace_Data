local lt_CSM_PUI_TabDefaultEntryController = {}

function lt_CSM_PUI_TabDefaultEntryController:OnConstruct(ParentController, WidgetBP, TabInfo)
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.TabName = TabInfo.TabName
  self.bIsSelected = false
  local IconPath = TabInfo.IconPath or ""
  self.NormalIcon_LoadHandle = _SP.UIManager.UIIconManager:SetImageTextureByIconPath(self.WidgetBP.Img_Icon, IconPath)
  self.SelectIcon_LoadHandle = _SP.UIManager.UIIconManager:SetImageTextureByIconPath(self.WidgetBP.Img_Icon_Select, IconPath)
  self.OnClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_Select.OnClicked, self, self.OnClicked)
  self.OnHoveredHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_Select.OnHovered, self, self.OnHovered)
  self.OnUnhoveredHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_Select.OnUnhovered, self, self.OnUnhovered)
  self:InitView()
end

function lt_CSM_PUI_TabDefaultEntryController:OnDestruct()
  _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.NormalIcon_LoadHandle)
  _SP.UIManager.UIIconManager:ReleaseLoadHandle(self.SelectIcon_LoadHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnClickedHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnHoveredHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnUnhoveredHandle)
end

function lt_CSM_PUI_TabDefaultEntryController:InitView()
  self.WidgetBP.Switcher_Select:SetActiveWidgetIndex(0)
  if self.WidgetBP.Img_Bg_Select_1 then
    self.WidgetBP.Img_Bg_Select_1:SetRenderOpacity(0)
  end
  local LinearColor = UE.FLinearColor(0.937255, 0.937255, 0.937255, 0.3)
  self.WidgetBP.Img_Icon:SetColorAndOpacity(LinearColor)
  if self.TabName == self.ParentController.CurSelectTabName then
    self:SelectEntry(true)
  end
end

function lt_CSM_PUI_TabDefaultEntryController:SelectEntry(bIsSelected)
  self.bIsSelected = bIsSelected
  if bIsSelected then
    self.WidgetBP.Switcher_Select:SetActiveWidgetIndex(1)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Tab_Panel_Select)
    if self.WidgetBP.Img_Bg_Select_1 then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Tab_Panel_Focus)
      self.WidgetBP.Img_Bg_Select_1:SetRenderOpacity(0)
    end
  else
    self.WidgetBP.Switcher_Select:SetActiveWidgetIndex(0)
    if self.WidgetBP.Img_Bg_Select_1 then
      self.WidgetBP.Img_Bg_Select_1:SetRenderOpacity(0)
    end
    local LinearColor = UE.FLinearColor(0.937255, 0.937255, 0.937255, 0.3)
    self.WidgetBP.Img_Icon:SetColorAndOpacity(LinearColor)
  end
end

function lt_CSM_PUI_TabDefaultEntryController:OnClicked()
  if self.WidgetBP.Anim_Tab_Panel_Click then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Tab_Panel_Click)
  end
  if self.ParentController:SelectTab(self.TabName) then
    _SP.AudioUtil.PlayAudioAt2DSync(14001)
  end
end

function lt_CSM_PUI_TabDefaultEntryController:OnHovered()
  if not self.bIsSelected and self.WidgetBP.Anim_Tab_Panel_Focus then
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Tab_Panel_Disperse)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Tab_Panel_Focus)
  end
end

function lt_CSM_PUI_TabDefaultEntryController:OnUnhovered()
  if not self.bIsSelected and self.WidgetBP.Anim_Tab_Panel_Disperse then
    self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Tab_Panel_Focus)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Tab_Panel_Disperse)
  end
end

return lt_CSM_PUI_TabDefaultEntryController
