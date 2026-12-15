local c_UMG_MiniMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SPUILib = UE.USPUIFunctionLibrary

function c_UMG_MiniMap:OnInitialize(WaitingList)
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_TimePointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Hero_Button_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.SmallMapSys = self:GetSubModuleSystem("SmallMap")
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  self.LiquidSilverRadarModule = self:GetOtherSubModule("LiquidSilverRadarModule")
  if self.LiquidSilverRadarModule then
    self:BuildSilverRadarAnimNamePool()
  end
  self.MonsterRadarKindConfig = self.SmallMapSys:GetRadarKindConfig(_SP.DataManager.DataEnumTypeConfig.SilverRadarKind.Monster)
  self.CollectionRadarKindConfig = self.SmallMapSys:GetRadarKindConfig(_SP.DataManager.DataEnumTypeConfig.SilverRadarKind.Collection)
  self.ViewSize = self.WidgetBP.RetainerBox_Map.Slot:GetSize()
  self.ViewPos = self.ViewSize / 2
  self.WorldID = self.WorldRegion:GetCurrentWorldID()
  self.MapView = self.WidgetBP.UMG_MapView
  self.TrackTagInfo = {}
  self:InitMapViewMgr()
  self.MapMode = self.ParentSubModule.MapMode
  self.BindID_MapModeChange = self.ParentSubModule.MapModeChange:Register(self, self.ChangeMapMode)
  self:ChangeMapMode(self.MapMode)
  self:InitWeatherTime()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RotationTarget_MonsterRadar = self.WidgetBP.FX_SilverRadar_MainWave
  self.RotationTarget_CollectionRadar = self.WidgetBP.FX_SilverRadar_ViceWave
  self._monsterOldAnimName = nil
  self._collectionOldAnimName = nil
  self.MapMgrInited = false
end

function c_UMG_MiniMap:InitMapViewMgr()
  self.MapUISubModule = self:GetOtherSubModule("MapUISubModule")
  if not self.MapUISubModule then
    _SP.Logger.LogError("s_BW_SM_SmallMap:OnInitialize MapUISubModule is nil")
    return
  end
  self.MapSubModule = self:GetOtherSubModule("MapSubModule")
  if not self.MapSubModule then
    _SP.Logger.LogError("s_BW_SM_SmallMap:OnInitialize MapSubModule is nil")
    return
  end
  self.MapUISys = self.MapUISubModule:GetSubModuleSystem("MapUI")
  self.MapSys = self.MapSubModule:GetSubModuleSystem("Map")
  self.MapConfig = self.MapSys:GetMapConfigByMapID(self.WorldID)
  if self.MapConfig then
    self.MapViewMgr = self.MapUISys:CreateMapViewMgr(self.WorldID, _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap, self.MapView)
    self.MapViewMgr:SetTagParent(self.WidgetBP.CanvasPanel_TagPool)
    self.MapViewMgr:SetTrackTagParent(self.WidgetBP.CanvasPanel_TrackTagPool)
    self.MapViewMgr:SetIndoorMaskImage(self.WidgetBP.Img_IndoorMask)
    self.MapView:SetSpecifyMapWidgetSize(self.ViewSize)
    self.MiniMapMgr = self.MapUISys:CreateMiniMapMgr()
  else
    _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMapPanel, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.NoMapConfig)
  end
  self.BindID_MapViewUpdate = self.MapUISys:RegisterNotifyUpdateMapView(self, self.OnNeedUpdateMapView)
  if self.MapViewMgr then
    local TagCfg = self.MapSys:GetTagTypeConfig(_SP.DataManager.DataEnumTypeConfig.MapTagType.Hero)
    local ScaleValue = TagCfg.ScaleInMiniMap
    SPUILib.SetRenderScale(self.WidgetBP.Pointer, ScaleValue, ScaleValue)
  end
end

function c_UMG_MiniMap:InitAndLoadMapData(WaitingList)
  if self.MiniMapMgr then
    self.MiniMapMgr:InitNormalMiniMap(self.MapViewMgr, self.ViewSize, self.ViewPos, WaitingList)
    self.MapMgrInited = true
  end
end

function c_UMG_MiniMap:OnShow()
  self.MapUISys:SwitchToMiniMapDataMode(self.MapUISys.SubModuleConfig.MiniMapDataMode.NormalMiniMap)
  self.ParentSubModule:SyncMapMode()
  self.MapMode = self.ParentSubModule.MapMode
  self:ChangeMapMode(self.MapMode)
  if self.LiquidSilverRadarModule then
    self.LiquidSilverRadarModule.UpdateMonsterOrientation:Bind(self, self.UpdateMonsterOrientation)
    self.LiquidSilverRadarModule.UpdateCollectingOrientation:Bind(self, self.UpdateCollectingOrientation)
    self:_SyncRadarStateOnShow()
  end
  self:SetWidgetLuaBindingValue("Hero_Button_Track_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if self.GameBigWorldTimeModule then
    self.TimePeriod = self.GameBigWorldTimeModule:GetCurrentGameTimePeriod()
    self.Weather = self.GameBigWorldTimeModule:GetCurrentGameWeather()
  end
  self:UpdateWeather()
  self:UpdateTimePointer()
end

function c_UMG_MiniMap:BuildSilverRadarAnimNamePool()
  self.RadarAnimNamePool = {}
  for Level_1 = 0, 3 do
    self.RadarAnimNamePool[Level_1] = {}
    for Level_2 = 0, 3 do
      local AnimName = table.concat({
        "Anim_",
        tostring(Level_1),
        "_To_",
        tostring(Level_2)
      })
      self.RadarAnimNamePool[Level_1][Level_2] = AnimName
    end
  end
end

function c_UMG_MiniMap:GetRadarAnimName(Level_1, Level_2)
  if not self.RadarAnimNamePool then
    _SP.Logger.LogWarn("c_UMG_MiniMap:GetRadarAnimName RadarAnimNamePool is nil")
    return
  end
  local AnimName = self.RadarAnimNamePool[Level_1] and self.RadarAnimNamePool[Level_1][Level_2] or nil
  if not AnimName then
    _SP.Logger.LogWarn("c_UMG_MiniMap:GetRadarAnimName AnimName is nil, Level_1: %d, Level_2: %d", Level_1, Level_2)
    return
  end
  return AnimName
end

function c_UMG_MiniMap:UpdateMonsterOrientation(rotation, oldLevel, curLevel)
  self:UpdateRadarOrientation(_SP.DataManager.DataEnumTypeConfig.SilverRadarKind.Monster, rotation, oldLevel, curLevel)
end

function c_UMG_MiniMap:UpdateCollectingOrientation(rotation, oldLevel, curLevel)
  self:UpdateRadarOrientation(_SP.DataManager.DataEnumTypeConfig.SilverRadarKind.Collection, rotation, oldLevel, curLevel)
end

function c_UMG_MiniMap:_SyncRadarStateOnShow()
  if not self.LiquidSilverRadarModule then
    return
  end
  local npcRotation, npcCurLevel, collectionRotation, collectionCurLevel = self.LiquidSilverRadarModule:GetRadarCurrentState()
  self:_StopLastRadarAnim()
  self:UpdateRadarOrientation(_SP.DataManager.DataEnumTypeConfig.SilverRadarKind.Monster, npcRotation, 0, npcCurLevel)
  self:UpdateRadarOrientation(_SP.DataManager.DataEnumTypeConfig.SilverRadarKind.Collection, collectionRotation, 0, collectionCurLevel)
end

function c_UMG_MiniMap:_StopRadarOldAnim(radarKindConfig, oldAnimName)
  if radarKindConfig and oldAnimName and radarKindConfig[oldAnimName] then
    self:StopAnimation(radarKindConfig[oldAnimName])
  end
end

function c_UMG_MiniMap:_StopLastRadarAnim()
  local monsterOldAnimName = self._monsterOldAnimName
  local collectionOldAnimName = self._collectionOldAnimName
  self._monsterOldAnimName = nil
  self._collectionOldAnimName = nil
  self:_StopRadarOldAnim(self.MonsterRadarKindConfig, monsterOldAnimName)
  self:_StopRadarOldAnim(self.CollectionRadarKindConfig, collectionOldAnimName)
end

function c_UMG_MiniMap:UpdateRadarOrientation(radarType, rotation, oldLevel, curLevel)
  local CurRadarKind, RotationTarget, oldAnimName
  local bIsMonsterRadar = radarType == _SP.DataManager.DataEnumTypeConfig.SilverRadarKind.Monster
  if bIsMonsterRadar then
    RotationTarget = self.RotationTarget_MonsterRadar
    CurRadarKind = self.MonsterRadarKindConfig
    oldAnimName = self._monsterOldAnimName
  else
    RotationTarget = self.RotationTarget_CollectionRadar
    CurRadarKind = self.CollectionRadarKindConfig
    oldAnimName = self._collectionOldAnimName
  end
  if RotationTarget then
    RotationTarget:SetRenderTransformAngle(rotation + 90)
  end
  if oldLevel == curLevel then
    return
  end
  local AnimName
  if oldLevel < curLevel or 3 == oldLevel and 2 == curLevel then
    AnimName = self:GetRadarAnimName(oldLevel, curLevel)
  else
    AnimName = self:GetRadarAnimName(curLevel, oldLevel)
  end
  if 3 == oldLevel and 0 == curLevel then
    AnimName = "Anim_0"
  end
  if not AnimName then
    _SP.Logger.LogFormat("c_UMG_MiniMap:UpdateRadarOrientation AnimName is nil, radarType=%s, oldLevel=%s, curLevel=%s", radarType, oldLevel, curLevel)
    return
  end
  if not CurRadarKind[AnimName] then
    _SP.Logger.LogFormat("c_UMG_MiniMap:UpdateRadarOrientation CurRadarKind[AnimName] is nil, radarType=%s, AnimName=%s", radarType, AnimName)
    return
  end
  if oldLevel < curLevel or 3 == oldLevel and 2 == curLevel or 3 == oldLevel and 0 == curLevel then
    if oldAnimName and oldAnimName ~= AnimName then
      self:_StopRadarOldAnim(CurRadarKind, oldAnimName)
    end
    _SP.Logger.LogFormat("c_UMG_MiniMap:UpdateRadarOrientation PlayAnimation radarType=%s, AnimName=%s", radarType, AnimName)
    self:PlayAnimation(CurRadarKind[AnimName])
  else
    if oldAnimName and oldAnimName ~= AnimName then
      self:_StopRadarOldAnim(CurRadarKind, oldAnimName)
    end
    _SP.Logger.LogFormat("c_UMG_MiniMap:UpdateRadarOrientation PlayAnimationReverse radarType=%s, AnimName=%s", radarType, AnimName)
    self:PlayAnimation(CurRadarKind[AnimName], 0, 1, 1)
  end
  if bIsMonsterRadar then
    self._monsterOldAnimName = AnimName
  else
    self._collectionOldAnimName = AnimName
  end
end

function c_UMG_MiniMap:ChangeMapMode(MapMode)
  if self.MiniMapMgr then
    self.MiniMapMgr:UpdateMapRotateMode(self.WidgetBP, MapMode)
  end
end

function c_UMG_MiniMap:UpdateMap(DeltaTime)
  if self.MiniMapMgr and self.MiniMapMgr.WaitInitHandle then
    self.MiniMapMgr:TickInit(DeltaTime)
  end
  if not self.bIsShow then
    return
  end
  if self.MapMgrInited then
    self:ChangeMapMode(self.MapMode)
    self.MapMgrInited = nil
  end
  if self.GameTimeUpdateTimer then
    self.GameTimeUpdateTimer:TickEvent(DeltaTime)
  end
  if self.MiniMapMgr then
    self.MiniMapMgr:UpdateIconRotate(self.WidgetBP)
    self.MiniMapMgr:UpdateMapTags(DeltaTime)
  end
  self:UpdateMapName()
end

function c_UMG_MiniMap:OnNeedUpdateMapView(DeltaTime)
  if not self.bIsShow then
    return
  end
  if self.MiniMapMgr then
    self.MiniMapMgr:UpdateMapView(DeltaTime)
  end
end

function c_UMG_MiniMap:UpdateMapName()
  self.TempNewMapID = self.WorldRegion:GetCurrentMapID()
  if self.MapID == self.TempNewMapID then
    return
  end
  self.MapID = self.TempNewMapID
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, self.MapID)
  if Cfg then
  end
end

function c_UMG_MiniMap:IsTrackTag(TagInfoWrap)
  for k, v in pairs(self.TrackTagInfo) do
    if v.TagID == TagInfoWrap.TagInfo.TagID and v.TagID == TagInfoWrap.TagInfo.TagType then
      return true
    end
  end
  return false
end

function c_UMG_MiniMap:OnHidden()
  _SP.Logger.LogFormat("c_UMG_MiniMap:OnHidden")
  if self.LiquidSilverRadarModule then
    self.LiquidSilverRadarModule.UpdateMonsterOrientation:UnBind()
    self.LiquidSilverRadarModule.UpdateCollectingOrientation:UnBind()
    self.LiquidSilverRadarModule:ResetRadarLevel()
  end
  self:_StopLastRadarAnim()
  if self.MonsterRadarKindConfig and self.MonsterRadarKindConfig.Anim_0 then
    self:PlayAnimation(self.MonsterRadarKindConfig.Anim_0)
  end
  if self.CollectionRadarKindConfig and self.CollectionRadarKindConfig.Anim_0 then
    self:PlayAnimation(self.CollectionRadarKindConfig.Anim_0)
  end
end

function c_UMG_MiniMap:BindEvent_Button_MiniMap_OnClicked()
  if self.MapConfig then
    if _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
      _SP.SystemFunctionController:SwitchMutexGroup("WantedPoster_ViewBuildEntry", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenViewBuild", {Page = 1}, false)
    else
      _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "BigMapPanel", {}, false)
    end
  end
end

function c_UMG_MiniMap:RadarLevel_3_OnAnimationEnd()
  if self.StopAniFlag then
    self:StopAnimation("RadarLevel_3")
    self.StopAniFlag = false
    self.FindedAniIsPlay = false
  end
end

function c_UMG_MiniMap:UpdateTimePointer()
  if self.GameBigWorldTimeModule then
    local CurrentTime = self.GameBigWorldTimeModule:GetCurrentGameTime()
    local Angle = math.floor(CurrentTime % 1440) / 1440 * 360 - 135
    self:SetWidgetLuaBindingValue("Img_TimePointer_SetRenderTransformAngle", Angle)
  end
end

function c_UMG_MiniMap:OnGameTimePeriodChange(NewGameTimePeriod, NewGameWeather)
  _SP.Logger.LogFormat("c_UMG_MiniMap:OnGameTimePeriodChange: NewGameTimePeriod:%d, NewGameWeather:%d", NewGameTimePeriod, NewGameWeather)
  self:UpdateWeather()
  self:UpdateTimePointer()
end

function c_UMG_MiniMap:OnGameWeatherChange(NewGameWeather)
  _SP.Logger.LogFormat("c_UMG_MiniMap:OnGameTimePeriodChange: NewGameWeather:%d", NewGameWeather)
  self:UpdateWeather()
end

function c_UMG_MiniMap:UpdateWeather()
  if not self.GameBigWorldTimeModule then
    return
  end
  self.TimePeriod = self.GameBigWorldTimeModule:GetCurrentGameTimePeriod()
  self.Weather = self.GameBigWorldTimeModule:GetCurrentGameWeather()
  local Path = "/Game/UI/Common/Atlas/Icon/Weather/icon_hud_time_weather_sunrise.icon_hud_time_weather_sunrise"
  for key, value in pairs(self.WeatherTable) do
    if value.PeriodID == self.TimePeriod and value.Weather_Type == self.Weather then
      Path = value.Icon
      break
    end
  end
  self.IconLoader:LoadIcon(Path, self, self.OnLoadIcon, self.WidgetBP.Weather, "BigWorld")
end

function c_UMG_MiniMap:OnLoadIcon(LoadedObject)
  if LoadedObject then
    self.WidgetBP.Weather:SetBrushFromTexture(LoadedObject)
  end
end

function c_UMG_MiniMap:InitWeatherTime(DelegateID, LoadedObject)
  self.WeatherTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)
  self.GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if self.GameBigWorldTimeModule then
    self.TimePeriodChangeListener = self.GameBigWorldTimeModule:RegisterGameTimePeriodChange(self, self.OnGameTimePeriodChange)
    self.WeatherChangeListener = self.GameBigWorldTimeModule:RegisterGameWeatherChange(self, self.OnGameWeatherChange)
    if not self.GameTimeUpdateTimer then
      self.GameTimeUpdateTimer = _SP.DeclarationUtil.LuaTimerEvent()
      self.GameTimeUpdateTimer:Bind(self, self.UpdateTimePointer)
      self.GameTimeUpdateTimer:Start(true, 300)
    end
  end
  self.TodObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance)
  if self.TodObserverHandle then
    self.TodLockHandle = self.TodObserverHandle:RegisterOnSystemFunctionLock(self, self.TodLock)
    self.TodUnlockHandle = self.TodObserverHandle:RegisterOnSystemFunctionUnLock(self, self.TodUnlock)
  end
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance) then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Vis_WeatherTime", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Vis_WeatherTime", UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_MiniMap:TodLock(SystemFunctionType, params)
  if SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Vis_WeatherTime", UE.ESlateVisibility.Hidden)
  else
    _SP.Logger:LogWarn("c_UMG_MiniMap:TodLock() SystemFunctionType is Error")
  end
end

function c_UMG_MiniMap:TodUnlock(SystemFunctionType, params)
  if SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Vis_WeatherTime", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    _SP.Logger:LogWarn("c_UMG_MiniMap:TodUnlock() SystemFunctionType is Error")
  end
end

function c_UMG_MiniMap:OnUnInitialize()
  if self.MapSubModule then
    self.MapSubModule:DisableMiniMapStream()
  end
  if self.MapViewMgr then
    self.MapViewMgr:OnDestroy()
  end
  if self.BindID_MapViewUpdate then
    self.MapUISys:UnRegisterNotifyUpdateMapView(self.BindID_MapViewUpdate)
    self.BindID_MapViewUpdate = nil
  end
  if self.BindID_MapModeChange then
    self.ParentSubModule.MapModeChange:UnRegister(self.BindID_MapModeChange)
  end
  if self.GameBigWorldTimeModule then
    if self.TimePeriodChangeListener then
      self.GameBigWorldTimeModule:UnregisterGameTimePeriodChange(self.TimePeriodChangeListener)
      self.TimePeriodChangeListener = nil
    end
    if self.WeatherChangeListener then
      self.GameBigWorldTimeModule:UnregisterGameWeatherChange(self.WeatherChangeListener)
      self.WeatherChangeListener = nil
    end
    self.GameTimeUpdateTimer = nil
  end
  if self.TodObserverHandle then
    self.TodObserverHandle:UnRegisterOnSystemFunctionLock(self.TodLockHandle)
    self.TodObserverHandle:UnRegisterOnSystemFunctionUnLock(self.TodUnlockHandle)
  end
  self.TodObserverHandle = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_MiniMap:BindEvent_Btn_Weather_OnClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("GameTimeControlUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
end

function c_UMG_MiniMap:BindEvent_Btn_Weather_OnPressed()
  self:PlayAnimation("Weather_Pressed")
end

function c_UMG_MiniMap:BindEvent_Btn_Weather_OnReleased()
  self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Weather_Pressed)
end

function c_UMG_MiniMap:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    local SFT = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MiniMap
    local DisbaleInfo = _SP.SystemFunctionController:GetSystemFunctionDisableInfo(SFT)
    if DisbaleInfo and next(DisbaleInfo) then
      return false
    end
    self:BindEvent_Button_MiniMap_OnClicked()
    return true
  end
  return false
end

return c_UMG_MiniMap
