local lt_MUI_Icon_SubRegion = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_Icon_SubRegion:InitWidget()
  if self.TagInfoWrap.TagInfo.NameID then
    self.Widget.Txt_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.TagInfoWrap.TagInfo.NameID))
  end
  if self.TagInfoWrap.TagInfo.SubNameID then
    self.Widget.Text_Explore:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.TagInfoWrap.TagInfo.SubNameID))
  end
  self:PlayIn(true)
end

function lt_MUI_Icon_SubRegion:RefreshWidget()
  SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
end

function lt_MUI_Icon_SubRegion:OnDestroy()
  self.MapViewMgr:SetTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
end

return lt_MUI_Icon_SubRegion
