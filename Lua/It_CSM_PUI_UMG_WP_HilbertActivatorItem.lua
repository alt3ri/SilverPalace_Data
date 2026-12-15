local It_CSM_PUI_UMG_WP_HilbertActivatorItem = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:SetGemID(GemID)
  if self.GemID == GemID then
    return
  end
  self.GemID = GemID
  self:UpdateGemIDView()
  self:UpdateMainCharacterView()
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:SetIsMainCharacter(bIsMainCharacter)
  self.bIsMainCharacter = bIsMainCharacter
  self:UpdateMainCharacterView()
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:BindClickedEvent(LuaObject, Callback, ...)
  self.Delegate_Clicked:Bind(LuaObject, Callback, ...)
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:UnBindClickedEvent()
  self.Delegate_Clicked:UnBind()
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:OnConstruct_Extend()
  self.bIsMainCharacter = false
  self.GemID = nil
  self:UpdateGemIDView()
  self:UpdateMainCharacterView()
  self.Delegate_Clicked = _SP.DeclarationUtil.LuaDelegate()
  if self.WidgetBP.Btn_ClickArea then
    self.OnClickedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea.OnClicked, self, self.OnClicked)
  end
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:OnDestruct_Extend()
  self:UnBindClickedEvent()
  if self.OnClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnClickedHandle)
    self.OnClickedHandle = nil
  end
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:UpdateGemIDView()
  if not self.WidgetBP.Img_Activator then
    return
  end
  if self.GemID then
    local GemImagePath = _SP.UIManager.UIIconManager:GetWantedPosterGemImagePath(self.GemID)
    self:LoadIcon(GemImagePath, self, self.OnLoadIcon)
    self.WidgetBP.Img_Activator:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Img_Activator:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:UpdateMainCharacterView()
  if self.WidgetBP.Sw_Bg then
    local LinearColor = self.WidgetBP.BgColor[self.GemID and 1 or 2]
    if self.bIsMainCharacter then
      self.WidgetBP.Sw_Bg:SetActiveWidgetIndex(0)
      self.WidgetBP.Img_Oneself_Bg:SetColorAndOpacity(LinearColor)
    else
      self.WidgetBP.Sw_Bg:SetActiveWidgetIndex(1)
      self.WidgetBP.Img_Teammate_BG:SetColorAndOpacity(LinearColor)
    end
  end
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:OnLoadIcon(Texture)
  if Texture and self.WidgetBP.Img_Activator then
    self.WidgetBP.Img_Activator:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_Activator:SetBrushFromTexture(Texture)
  end
end

function It_CSM_PUI_UMG_WP_HilbertActivatorItem:OnClicked()
  self.Delegate_Clicked:ExecuteIfBind()
end

return It_CSM_PUI_UMG_WP_HilbertActivatorItem
