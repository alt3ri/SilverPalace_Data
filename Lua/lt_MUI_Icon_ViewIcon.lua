local lt_MUI_Icon_ViewIcon = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_Icon_ViewIcon:GetIconImage()
  if not self.Widget or not self.Widget.Icon_View then
    return nil
  end
  return self.Widget.Icon_View
end

function lt_MUI_Icon_ViewIcon:InitWidget(bIsTrack, bNeedAnim)
  self:ResetWidget()
  self.IconState = self.MapViewMgr.MapUISys.SubModuleConfig.ViewIconStateClass.New(self)
  self:HandleIconPath()
  self.bIsTrack = bIsTrack
  self:HandleScale()
  self:PlayIn(bNeedAnim)
end

function lt_MUI_Icon_ViewIcon:ResetWidget()
  if self.MapType == MiniMapEnum then
    SPUILib.SetRenderTransformAngle(self.Widget, self.MapViewMgr:GetTargetRotation())
  else
    SPUILib.SetRenderTransformAngle(self.Widget, 0)
  end
end

function lt_MUI_Icon_ViewIcon:RefreshWidget(bIsTrack)
  SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
end

function lt_MUI_Icon_ViewIcon:OnDestroy()
  if self.IconState then
    self.IconState:OnDestroy()
    self.IconState = nil
  end
  if self.bIsTrack then
    self.MapViewMgr:SetTrackTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
  else
    self.MapViewMgr:SetTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
  end
  self.Widget = nil
end

function lt_MUI_Icon_ViewIcon:HandleIconPath()
  SPUILib.SetWidgetVisibility(self.Widget, UE.ESlateVisibility.Collapsed)
  self.IconState:InitState()
end

function lt_MUI_Icon_ViewIcon:OnIconStateIconLoaded()
  SPUILib.SetWidgetVisibility(self.Widget, UE.ESlateVisibility.SelfHitTestInvisible)
end

function lt_MUI_Icon_ViewIcon:HandleScale()
  local ScaleValue = 1
  if self.MapType == BigMapEnum then
    ScaleValue = self.MapSys:GetTagTypeConfig(self.TagType).ScaleInBigMap
  else
    ScaleValue = self.MapSys:GetTagTypeConfig(self.TagType).ScaleInMiniMap
  end
  ScaleValue = ScaleValue or 1
  SPUILib.SetScaleBoxUserSpecifiedScale(self.Widget.IconScaleBox, ScaleValue)
end

return lt_MUI_Icon_ViewIcon
