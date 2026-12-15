local lt_MUI_Icon_Landmark = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_Icon_Landmark:InitWidget()
  local TagID = self.TagID
  local LandmarkCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapLandmark, TagID)
  if not LandmarkCfg then
    _SP.Logger.LogWarn("lt_MUI_Icon_Landmark:InitWidget, LandmarkCfg is nil, TagID: %q", TagID)
    return
  end
  local Name = _SP.MultiLanguageManager:GetLanguageTransData(LandmarkCfg.TextID)
  self.Widget.Txt_NavPoint:SetText(Name)
  SPUILib.SetRenderTransformAngle(self.Widget, LandmarkCfg.Angle)
  self:PlayIn(true)
end

function lt_MUI_Icon_Landmark:RefreshWidget()
  SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
end

function lt_MUI_Icon_Landmark:OnDestroy()
  self.MapViewMgr:SetTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
end

return lt_MUI_Icon_Landmark
