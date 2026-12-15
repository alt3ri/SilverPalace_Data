local c_UMG_BigMap_Side_GoTrack = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")
local TrackSubModuleByTagType = {
  [_SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose] = "IntelMonsterExpose"
}

function c_UMG_BigMap_Side_GoTrack:OnInitialize_SubClass()
end

function c_UMG_BigMap_Side_GoTrack:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_GoTrack:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_GoTrack:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetTitleIcon(self.TagInfo)
  self:SetTitleText(self.TagInfo)
  local BigMapSys = self.ParentSubModule.SubSystems.BigMap
  local Desc = BigMapSys and BigMapSys:GetTipsDescByTag(self.TagInfo.TagType, self.TagInfo.TagID) or ""
  self:SetWidgetLuaBindingValue("RichTxt_describe_Text", Desc)
  if self.TagInfo.SubRegionID then
    self:SetPositionText(self.TagInfo.SubRegionID)
  else
    self:SetWidgetLuaBindingValue("Overlay_Position_Visibility", UE.ESlateVisibility.Collapsed)
  end
  local GoTrackModule = self:GetOtherSubModule("GoTrack")
  if GoTrackModule then
    local NavType = GoTrackModule:GetNavTypeByTagType(self.TagInfo.TagType)
    if NavType then
      self.BigMapUtils:SetTrackButtonText(self, NavType, self.TagInfo.TagID)
      self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
    end
  end
end

function c_UMG_BigMap_Side_GoTrack:OnHidden_SubClass()
end

function c_UMG_BigMap_Side_GoTrack:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  local GoTrackModule = self:GetOtherSubModule("GoTrack")
  if not GoTrackModule then
    return
  end
  local GoTrackType = GoTrackModule:GetGoTrackTypeByTagType(self.TagInfo.TagType)
  local NavType = GoTrackModule:GetNavTypeByTagType(self.TagInfo.TagType)
  if not GoTrackType or not NavType then
    return
  end
  local TagID = self.TagInfo.TagID
  local bIsTracking = self:IsTargetTracking(GoTrackModule, NavType, TagID)
  if bIsTracking then
    GoTrackModule:RemoveNavPointForTarget(GoTrackType, self.TagInfo.TagType, TagID)
  else
    GoTrackModule:SetNavPointForTarget(GoTrackType, self.TagInfo.TagType, TagID)
    local TrackModule = self:_GetTrackModule()
    if TrackModule then
      TrackModule:ReportTargetMapPoint(TagID, _SP.TrackSystem.Config.Event_ID.Click)
    end
  end
  self:RefreshTrackButton(GoTrackModule, NavType, TagID)
end

function c_UMG_BigMap_Side_GoTrack:BindEvent_Btn_Left_Button_OnClicked()
  if not self.TagInfo then
    c_UMG_BigMap_Side_GoTrack.Super.BindEvent_Btn_Left_Button_OnClicked(self)
    return
  end
  local TrackModule = self:_GetTrackModule()
  if TrackModule then
    TrackModule:ReportGotoMapPoint(self.TagInfo.TagID, _SP.TrackSystem.Config.Event_ID.Click)
  end
  c_UMG_BigMap_Side_GoTrack.Super.BindEvent_Btn_Left_Button_OnClicked(self)
end

function c_UMG_BigMap_Side_GoTrack:_GetTrackModule()
  if not self.TagInfo then
    return nil
  end
  local SubModuleName = TrackSubModuleByTagType[self.TagInfo.TagType]
  return SubModuleName and self:GetOtherSubModule(SubModuleName)
end

function c_UMG_BigMap_Side_GoTrack:IsTargetTracking(GoTrackModule, NavType, TagID)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    return false
  end
  return NavModule:GetNavPointInfo(NavType, TagID) ~= nil
end

function c_UMG_BigMap_Side_GoTrack:RefreshTrackButton(GoTrackModule, NavType, TagID)
  self.BigMapUtils:SetTrackButtonText(self, NavType, TagID)
end

function c_UMG_BigMap_Side_GoTrack:OnInput_Gamepad_Y()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_GoTrack:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_GoTrack:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_GoTrack
