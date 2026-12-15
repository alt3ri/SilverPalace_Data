local lt_MUI_Icon_Default = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local RangeImagePath = "/Game/UI/Common/Atlas/Icon/BigMap/bg_map_prompt_03.bg_map_prompt_03"
local CircleImageNameList = {
  "Img_Circle_1",
  "Img_Circle_Inner",
  "Img_Circle_Outer"
}
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_Icon_Default:InitWidget(bIsTrack, bNeedAnim)
  self:ResetWidget()
  self.IconState = self.MapViewMgr:CreateIconState(self.TagType, self)
  self:HandleIconPath()
  self:AddIndoorTag()
  self.bIsTrack = bIsTrack
  if self.bIsTrack then
    SPUILib.SetWidgetVisibility(self.Widget.Panel_Track, UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget:PlayAnimation(self.Widget.Map_Loop, 0, 0)
    if self.MapViewMgr.MapType == BigMapEnum then
      SPUILib.SetWidgetVisibility(self.Widget.Button_Track, UE.ESlateVisibility.Visible)
      local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.Button_Track.OnClicked, self.MapViewMgr, self.MapViewMgr.TrackTagOnClick, self.Widget, self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID)
      self.BindID = BindID
    else
      SPUILib.SetWidgetVisibility(self.Widget.Button_Track, UE.ESlateVisibility.Collapsed)
    end
  else
    SPUILib.SetWidgetVisibility(self.Widget.Panel_Track, UE.ESlateVisibility.Collapsed)
    if self.MapViewMgr.MapType == BigMapEnum then
      SPUILib.SetWidgetVisibility(self.Widget.Button_Track, UE.ESlateVisibility.Visible)
      local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.Button_Track.OnClicked, self.MapViewMgr, self.MapViewMgr.TagOnClick, self.Widget, self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID)
      self.BindID = BindID
    else
      SPUILib.SetWidgetVisibility(self.Widget.Button_Track, UE.ESlateVisibility.Collapsed)
    end
  end
  self:PlayIn(bNeedAnim)
  self:HandleScale()
  if self.MapType == MiniMapEnum then
    SPUILib.SetRenderTransformAngle(self.Widget, self.MapViewMgr:GetTargetRotation())
  else
    SPUILib.SetRenderTransformAngle(self.Widget, 0)
  end
end

function lt_MUI_Icon_Default:RefreshWidget(bIsTrack)
  if bIsTrack then
    local InEllipse = self:HandleTrackIndicator()
    self:HandTrackRangeSize(InEllipse)
  else
    self:HandRangeSize()
    SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
  end
end

function lt_MUI_Icon_Default:OnDestroy()
  if self.MapType == BigMapEnum and self.BindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindID)
  end
  if self.IconState then
    self.IconState:OnDestroy()
  end
  if self.TagInfoWrap.TagInfo.IndoorID then
    self.MapViewMgr.IndoorUIMgr:RemoveTagInFloor(self.TagInfoWrap.TagInfo.IndoorID, self)
  end
  if self.bIsTrack then
    self.MapViewMgr:SetTrackTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
  else
    self.MapViewMgr:SetTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
  end
  self.Widget = nil
end

function lt_MUI_Icon_Default:ResetWidget()
  self.Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:ResetRange()
  self:ResetNum()
end

function lt_MUI_Icon_Default:ResetNum()
  if not self.Widget then
    return
  end
  if self.Widget.Panel_Num then
    SPUILib.SetWidgetVisibility(self.Widget.Panel_Num, UE.ESlateVisibility.Collapsed)
  end
  if self.Widget.Txt_Num then
    self.Widget.Txt_Num:SetText("")
  end
end

function lt_MUI_Icon_Default:OnIconSelected()
  if self.IconState then
    self.IconState:OnIconSelected()
  end
end

function lt_MUI_Icon_Default:OnIconUnSelected()
  if self.IconState then
    self.IconState:OnIconUnSelected()
  end
end

function lt_MUI_Icon_Default:HandleScale()
  local ScaleValue = 1
  if self.MapType == BigMapEnum then
    ScaleValue = self.MapSys:GetTagTypeConfig(self.TagType).ScaleInBigMap
  else
    ScaleValue = self.MapSys:GetTagTypeConfig(self.TagType).ScaleInMiniMap
  end
  ScaleValue = ScaleValue or 1
  SPUILib.SetScaleBoxUserSpecifiedScale(self.Widget.IconScaleBox, ScaleValue)
end

function lt_MUI_Icon_Default:IsCircleRangeStyle()
  local Cfg = self.MapSys:GetTagTypeConfig(self.TagType)
  local MapRangeStyle = Cfg and Cfg.RangeStyle or nil
  MapRangeStyle = MapRangeStyle or _SP.DataManager.DataEnumTypeConfig.MapRangeStyle.Default
  return MapRangeStyle ~= _SP.DataManager.DataEnumTypeConfig.MapRangeStyle.Default
end

function lt_MUI_Icon_Default:SetRangePanelVisibility(bShow)
  if not self.Widget or not self.Widget.Panel_Range then
    return
  end
  local Visibility = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  SPUILib.SetWidgetVisibility(self.Widget.Panel_Range, Visibility)
  if not bShow then
    return
  end
  local bUseCircle = self:IsCircleRangeStyle()
  if bUseCircle then
    self:SetRangeImageVisibility(false)
    self:SetCircleRangeVisibility(true)
    if (self.CacheRangeX or 0) > 0 and (self.CacheRangeY or 0) > 0 then
      self:SetCircleRangeSize()
    end
  else
    self:SetCircleRangeVisibility(false)
    self:SetRangeImageVisibility(true)
    SPUILib.SetCanvasSlotSize(self.Widget.Image_Range, self.CacheRangeX, self.CacheRangeY)
  end
end

function lt_MUI_Icon_Default:SetCircleRangeVisibility(bShow)
  if not self.Widget then
    return
  end
  local Visibility = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  for _, ImageName in ipairs(CircleImageNameList) do
    local ImageWidget = self.Widget[ImageName]
    if ImageWidget then
      SPUILib.SetWidgetVisibility(ImageWidget, Visibility)
    end
  end
end

function lt_MUI_Icon_Default:SetRangeImageVisibility(bShow)
  if not self.Widget or not self.Widget.Image_Range then
    return
  end
  SPUILib.SetWidgetVisibility(self.Widget.Image_Range, bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function lt_MUI_Icon_Default:SetCircleRangeSize()
  if not self.Widget then
    return
  end
  for _, ImageName in ipairs(CircleImageNameList) do
    local ImageWidget = self.Widget[ImageName]
    if ImageWidget then
      SPUILib.SetCanvasSlotSize(ImageWidget, self.CacheRangeX, self.CacheRangeY)
    end
  end
end

function lt_MUI_Icon_Default:HandRangeSize()
  local bNeedShowRange = self.TagInfoWrap.TagInfo.bNeedShowRange
  if nil == bNeedShowRange or false == bNeedShowRange or 0 == self.TagInfoWrap.RangeX and 0 == self.TagInfoWrap.RangeY then
    self:ResetRange()
    self.CacheRangeX = 0
    self.CacheRangeY = 0
    return
  end
  if not self.CacheRangeX then
    self.CacheRangeX = 0
    self.CacheRangeY = 0
  end
  local RangeX = self.TagInfoWrap.RangeX
  local RangeY = self.TagInfoWrap.RangeY
  if self.CacheRangeX == RangeX and self.CacheRangeY == RangeY then
    return
  end
  self.CacheRangeX = RangeX
  self.CacheRangeY = RangeY
  self:SetRangePanelVisibility(true)
  SPUILib.SetWidgetVisibility(self.Widget.Panel_IconWrap, self.MapType == BigMapEnum and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.MapViewMgr.MapUISys:HandleRangeByTagType(self.TagType, self)
end

function lt_MUI_Icon_Default:HandTrackRangeSize(InEllipse)
  local bNeedShowRange = self.TagInfoWrap.TagInfo.bNeedShowRange
  if nil == bNeedShowRange or false == bNeedShowRange or 0 == self.TagInfoWrap.RangeX and 0 == self.TagInfoWrap.RangeY then
    self:ResetRange()
    self.CacheRangeX = 0
    self.CacheRangeY = 0
    self.CacheInEllipse = nil
    self.CacheNeedCloseTrack = nil
    return
  end
  if not self.CacheRangeX then
    self.CacheRangeX = 0
    self.CacheRangeY = 0
    self.CacheInEllipse = nil
    self.CacheNeedCloseTrack = nil
  end
  local RangeX = self.TagInfoWrap.RangeX
  local RangeY = self.TagInfoWrap.RangeY
  if self.CacheRangeX == RangeX and self.CacheRangeY == RangeY and self.CacheInEllipse == InEllipse and self.CacheNeedCloseTrack == self.TagInfo.bNeedCloseTrack then
    return
  end
  self.CacheRangeX = RangeX
  self.CacheRangeY = RangeY
  self.CacheInEllipse = InEllipse
  self.CacheNeedCloseTrack = self.TagInfo.bNeedCloseTrack
  if self.MapType == BigMapEnum then
    if InEllipse then
      self:SetRangePanelVisibility(true)
      SPUILib.SetWidgetVisibility(self.Widget.Panel_IconWrap, UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetRangePanelVisibility(false)
      SPUILib.SetWidgetVisibility(self.Widget.Panel_IconWrap, UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self:SetRangePanelVisibility(false)
    SPUILib.SetWidgetVisibility(self.Widget.Panel_IconWrap, self.TagInfo.bNeedCloseTrack and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.MapViewMgr.MapUISys:HandleRangeByTagType(self.TagType, self)
end

function lt_MUI_Icon_Default:ResetRange()
  if self.Widget.Panel_IconWrap then
    SPUILib.SetWidgetVisibility(self.Widget.Panel_IconWrap, UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.Widget.Panel_Range then
    SPUILib.SetWidgetVisibility(self.Widget.Panel_Range, UE.ESlateVisibility.Collapsed)
  end
end

function lt_MUI_Icon_Default:AddIndoorTag()
  if self.TagInfoWrap.TagInfo.IndoorID then
    self.MapViewMgr.IndoorUIMgr:AddTagInFloor(self.TagInfoWrap.TagInfo.IndoorID, self)
  end
end

function lt_MUI_Icon_Default:HandleTrackIndicator()
  local PosX, PosY
  local TagInfo = self.TagInfoWrap.TagInfo
  if self.MapType == MiniMapEnum then
    self.TrackInEllipse, self.TrackTargetAngle, PosX, PosY = self.MapViewMgr.MapView:CalcEllipseIndicator(TagInfo.LocationX, TagInfo.LocationY)
  elseif self.MapType == BigMapEnum then
    self.TrackInEllipse, PosX, PosY, self.TrackTargetAngle = self.MapViewMgr.MapView:CalcRectIndicator(TagInfo.LocationX, TagInfo.LocationY)
  end
  self.TrackTargetAngle = self.TrackTargetAngle or 0
  SPUILib.SetWidgetVisibility(self.Widget.Panel_Arrow, (self.TrackInEllipse or self.MapType == MiniMapEnum) and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  SPUILib.SetWidgetVisibility(self.Widget.Panel_Track, UE.ESlateVisibility.SelfHitTestInvisible)
  if self.TrackInEllipse then
    SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
  else
    SPUILib.SetCanvasSlotPosition(self.Widget, PosX, PosY)
  end
  SPUILib.SetRenderTransformAngle(self.Widget.Panel_Arrow, self.TrackTargetAngle - 90)
  return self.TrackInEllipse
end

function lt_MUI_Icon_Default:HandleIconPath()
  SPUILib.SetWidgetVisibility(self.Widget, UE.ESlateVisibility.Collapsed)
  self.IconState:InitState()
end

function lt_MUI_Icon_Default:OnIconStateIconLoaded()
  SPUILib.SetWidgetVisibility(self.Widget, UE.ESlateVisibility.SelfHitTestInvisible)
end

function lt_MUI_Icon_Default:OnLoadRange(IconObject)
  self:SetRangeImage(IconObject)
end

function lt_MUI_Icon_Default:SetRangeImage(IconObject)
  if not self.Widget or not self.Widget:IsValid() then
    return
  end
  self.Widget.Image_Range:SetBrushFromTexture(IconObject)
  SPUILib.SetCanvasSlotSize(self.Widget.Image_Range, self.CacheRangeX, self.CacheRangeY)
end

function lt_MUI_Icon_Default:OnStartPlayOut()
  if self.IconState and self.IconState.OnIconStartPlayOut then
    self.IconState:OnIconStartPlayOut()
  end
end

return lt_MUI_Icon_Default
