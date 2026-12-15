local lt_MUI_IconState_Base = {}

function lt_MUI_IconState_Base:OnConstruct(IconObject)
  self.IconObject = IconObject
  self.TagInfo = self.IconObject.TagInfoWrap.TagInfo
  self.Widget = IconObject.Widget
  self.MapViewMgr = IconObject.MapViewMgr
  self.IconPath = nil
  self.TopIconPath = nil
end

function lt_MUI_IconState_Base:InitState()
end

function lt_MUI_IconState_Base:OnDestroy()
end

function lt_MUI_IconState_Base:OnIconSelected()
end

function lt_MUI_IconState_Base:OnIconUnSelected()
end

function lt_MUI_IconState_Base:GetIconPath()
  return self.IconPath
end

function lt_MUI_IconState_Base:GetTopIconPath()
  return self.TopIconPath
end

function lt_MUI_IconState_Base:SetAndLoadIcon(Widget, IconID)
  if IconID then
    self.IconPath = self.MapViewMgr.MapUIModule:GetIconPath(IconID)
    self.TopIconPath = self.MapViewMgr.MapUIModule:GetTopIconPath(IconID)
    self.TagInfo.IconID = IconID
  else
    self.IconPath = self.MapViewMgr.MapUIModule:GetIconPathByTagInfo(self.TagInfo)
    self.TopIconPath = self.MapViewMgr.MapUIModule:GetTopIconPathByTagInfo(self.TagInfo)
    self.TagInfo.IconPath = self.IconPath
    self.TagInfo.TopIconPath = self.TopIconPath
  end
  if not self.IconPath then
    _SP.Logger.LogError("lt_MUI_IconState_Base:SetAndLoadIcon IconPath is nil, TagType: %q, TagID: %q", self.TagInfo.TagType, self.TagInfo.TagID)
    return
  end
  self.MapViewMgr.IconLoader:LoadIcon(self.IconPath, self, self.OnLoadIcon, Widget)
end

function lt_MUI_IconState_Base:LoadIcon(Widget, IconPath)
  self.MapViewMgr.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget)
end

function lt_MUI_IconState_Base:OnLoadIcon(IconObject, Widget)
  if Widget and Widget:IsValid() then
    UE.USPUIFunctionLibrary.SetImageBrushFromTexture(Widget, IconObject, false)
    if self.IconObject and self.IconObject.OnIconStateIconLoaded then
      self.IconObject:OnIconStateIconLoaded(IconObject, Widget)
    end
  end
end

return lt_MUI_IconState_Base
