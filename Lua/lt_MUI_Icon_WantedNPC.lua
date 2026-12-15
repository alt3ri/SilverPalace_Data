local lt_MUI_Icon_WantedNPC = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")
local RangeImagePath = "/Game/UI/Common/Atlas/Icon/BigMap/bg_map_prompt_03.bg_map_prompt_03"
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_Icon_WantedNPC:InitWidget(bIsTrack, bNeedAnim)
  self.IconState = self.MapViewMgr:CreateIconState(self.TagType, self)
  self.IconState:InitState()
  self.bIsTrack = bIsTrack
  if self.bIsTrack then
    SPUILib.SetWidgetVisibility(self.Widget.Panel_Track, UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget:PlayAnimation(self.Widget.Map_Loop, 0, 0)
  else
    SPUILib.SetWidgetVisibility(self.Widget.Panel_Track, UE.ESlateVisibility.Collapsed)
  end
  self.WantedMap = _SP.ModuleManager.CurrentModule:GetSubModule("WantedMap")
  if not self.WantedMap then
    _SP.Logger:LogError("WantedMap is nil")
    return
  end
  self.WantedMapUI = _SP.ModuleManager.CurrentModule:GetSubModule("WantedPosterMapUI")
  if not self.WantedMapUI then
    _SP.Logger:LogError("WantedMapUI is nil")
    return
  end
  self.EventType = self.WantedMapUI:GetEventType(self.TagInfoWrap.TagInfo.TagID)
  self.ProcessID = self.WantedMapUI:GetEventProcessID(self.TagInfoWrap.TagInfo.TagID)
  local EventConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable, self.ProcessID)
  if EventConfig then
    self.AwardType = EventConfig.AwardType
  end
  if self.AwardType or 0 == self.AwardType then
    self.Widget.Panel_Details:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local AwardConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterMapAwardType, self.AwardType)
    if AwardConfig then
      self.TagText = AwardConfig.TextID
      self.Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.TagText))
      if self.BindID_Icon and self.BindID_Icon > 0 then
        _SP.LoadManager:ReleaseLoadHandle(self.BindID_Icon)
      end
      self.BindID_Icon = _SP.LoadManager:AsyncLoadAsset(AwardConfig.IconPath, self, self.OnLoadIcon, {}, "WantedPosterMapUI")
    end
  else
    self.Widget.Panel_Details:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.Btn_Click.OnClicked, self.MapViewMgr, self.MapViewMgr.TagOnClick, self.Widget, self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID)
  if self.MapViewMgr.MapType == BigMapEnum then
    self.Widget.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  else
    self.Widget.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:HandleScale()
  if self.MapType == MiniMapEnum then
    SPUILib.SetRenderTransformAngle(self.Widget, self.MapViewMgr:GetTargetRotation())
  end
  self.Widget:PlayAnimation(self.Widget.Reset)
end

function lt_MUI_Icon_WantedNPC:RefreshWidget(bIsTrack)
  if bIsTrack then
    local InEllipse = self:HandleTrackIndicator()
  else
    SPUILib.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
  end
end

function lt_MUI_Icon_WantedNPC:HandleTrackIndicator()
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
  SPUILib.SetCanvasSlotPosition(self.Widget, PosX, PosY)
  SPUILib.SetRenderTransformAngle(self.Widget.Panel_Arrow, self.TrackTargetAngle - 90)
  return self.TrackInEllipse
end

function lt_MUI_Icon_WantedNPC:OnLoadIcon(Handle, LoadedObject, ErrorCode)
  if self.BindID_Icon == Handle then
    self.BindID_Icon = nil
  end
  _SP.LoadManager:ReleaseLoadHandle(Handle)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("lt_MUI_Icon_WantedNPC:OnLoadIcon load failed, Handle=%s, ErrorCode=%s", tostring(Handle), tostring(ErrorCode))
    return
  end
  if nil == LoadedObject then
    _SP.Logger.LogError("lt_MUI_Icon_WantedNPC:OnLoadIcon LoadedObject is nil, Handle=%s", tostring(Handle))
    return
  end
  if self.Widget.Img_Icon_Tab then
    self.Widget.Img_Icon_Tab:SetBrushFromTexture(LoadedObject, false)
  end
end

function lt_MUI_Icon_WantedNPC:HandleScale()
  local ScaleValue = 1
  if self.MapType == BigMapEnum then
    ScaleValue = self.MapSys:GetTagTypeConfig(self.TagType).ScaleInBigMap
  else
    ScaleValue = self.MapSys:GetTagTypeConfig(self.TagType).ScaleInMiniMap
  end
  ScaleValue = ScaleValue or 1
  SPUILib.SetScaleBoxUserSpecifiedScale(self.Widget.IconScaleBox, ScaleValue)
end

function lt_MUI_Icon_WantedNPC:OnDestroy()
  if self.BindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID)
    self.BindID = nil
  end
  if self.BindID_Icon and self.BindID_Icon > 0 then
    _SP.LoadManager:ReleaseLoadHandle(self.BindID_Icon)
    self.BindID_Icon = nil
  end
  if self.IconState then
    self.IconState:OnDestroy()
  end
  if self.bIsTrack then
    self.MapViewMgr:SetTrackTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
  else
    self.MapViewMgr:SetTagWidget(self.TagInfoWrap.TagInfo.TagType, self.TagInfoWrap.TagInfo.TagID, nil)
  end
  SPUILib.SetRenderTransformAngle(self.Widget, 0)
end

return lt_MUI_Icon_WantedNPC
