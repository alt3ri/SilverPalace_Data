local lt_MUI_Icon_CircleRange = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local SPUILib = UE.USPUIFunctionLibrary
local MathCeil = math.ceil
local RangeImagePath = "/Game/UI/Common/Atlas/Icon/BigMap/bg_map_prompt_03.bg_map_prompt_03"

function lt_MUI_Icon_CircleRange:InitWidget()
  SPUILib.SetWidgetVisibility(self.Widget.Panel_Range, UE.ESlateVisibility.Collapsed)
  self:HandRangeSize()
end

function lt_MUI_Icon_CircleRange:OnDestroy()
  self.MapViewMgr:SetTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
end

function lt_MUI_Icon_CircleRange:HandRangeSize()
  local TagInfo = self.TagInfoWrap.TagInfo
  local RangeMapSizeX, RangeMapSizeY = self.MapViewMgr.MapStatus:SizeWorldToMap(TagInfo.SizeX, TagInfo.SizeY)
  RangeMapSizeX, RangeMapSizeY = MathCeil(RangeMapSizeX), MathCeil(RangeMapSizeY)
  if RangeMapSizeX == self.CacheRangeX and RangeMapSizeY == self.CacheRangeY then
    return
  end
  self.CacheRangeX = RangeMapSizeX
  self.CacheRangeY = RangeMapSizeY
  self.MapViewMgr.IconLoader:LoadIcon(RangeImagePath, self, self.OnLoadIcon)
end

function lt_MUI_Icon_CircleRange:OnLoadIcon(IconObject)
  if not self.Widget or not self.Widget:IsValid() then
    return
  end
  self.Widget.Image_Range:SetBrushFromTexture(IconObject)
  SPUILib.SetWidgetVisibility(self.Widget.Panel_Range, UE.ESlateVisibility.SelfHitTestInvisible)
  SPUILib.SetCanvasSlotSize(self.Widget.Image_Range, self.CacheRangeX, self.CacheRangeY)
end

function lt_MUI_Icon_CircleRange:RefreshWidget()
  SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
  self:HandRangeSize()
end

return lt_MUI_Icon_CircleRange
