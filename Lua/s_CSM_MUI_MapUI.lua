local s_CSM_MUI_MapUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local BattleRadarEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BattleRadar
local AttackWarningNone = UE.ESPAttackWarningType.None
local AttackWarningYellow = UE.ESPAttackWarningType.AttackWarningYellow
local AttackWarningRed = UE.ESPAttackWarningType.AttackWarningRed
local ResetTable = _SP.SPUtil.ResetTable
local RangeImagePath = "/Game/UI/Common/Atlas/Icon/BigMap/bg_map_prompt_03.bg_map_prompt_03"

function s_CSM_MUI_MapUI:OnConstruct()
  self.MiniMapTagCache = {}
  self.MiniMapTrackTagCache = {}
  self.Delegate_NotifyUpdateMapView = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BigMapOpenCheckMap = {}
  self.MapDataModeParamMap = {}
  self.CurMapDataMode = self.SubModuleConfig.MiniMapDataMode.NormalMiniMap
  self.BigMapPanelEnum = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMapPanel
  self.MonsterIconColorMap = {
    [AttackWarningRed] = {},
    [AttackWarningYellow] = {},
    [AttackWarningNone] = {}
  }
  self.bSetMonsterIconColor = false
  self.MapRangeFuncMap = {
    [_SP.DataManager.DataEnumTypeConfig.MapRangeStyle.Default] = self.HandleRangeDefault,
    [_SP.DataManager.DataEnumTypeConfig.MapRangeStyle.Blue] = self.HandleRangeBlue,
    [_SP.DataManager.DataEnumTypeConfig.MapRangeStyle.Orange] = self.HandleRangeOrange
  }
end

function s_CSM_MUI_MapUI:OnInitialize()
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.BigMapPanel, self, self.OnOpenBigMapPanelCheck)
  local MapModule = self:GetOtherSubModule("MapSubModule")
  if MapModule then
    self.MapSystem = MapModule:GetSubModuleSystem("Map")
  end
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  self.CurWorldID = self.WorldRegion:GetCurrentWorldID()
  self.QueryWorldID = self.CurWorldID
  self.MapIDChangeHandle = self.WorldRegion:RegisterMapIDChange(self, self.OnMapIDChanged)
  self.MapUIModule = self.ParentSubModule
  self.MiniMapIndoorChangeHandle = self.MapUIModule.Delegate_MiniMapIndoorChange:Register(self, self.OnMiniMapIndoorChange)
  self:InitBigMapPanelEnable()
end

function s_CSM_MUI_MapUI:OnUnInitialize()
  for _, Delegate in pairs(self.BigMapOpenCheckMap) do
    Delegate:RemoveAll()
  end
  self.BigMapOpenCheckMap = {}
  if self.MapIDChangeHandle then
    self.WorldRegion:UnregisterMapIDChange(self.MapIDChangeHandle)
    self.MapIDChangeHandle = nil
  end
  if self.MiniMapIndoorChangeHandle then
    self.MapUIModule.Delegate_MiniMapIndoorChange:UnRegister(self.MiniMapIndoorChangeHandle)
    self.MiniMapIndoorChangeHandle = nil
  end
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.BigMapPanel)
end

function s_CSM_MUI_MapUI:OnMiniMapIndoorChange(bEnter, IndoorID, ShowIconWorldID)
  self.IndoorWorldID = bEnter and ShowIconWorldID or nil
  self.MapSystem.bNeedUpdate = true
  self:UpdateWorldID(self.IndoorWorldID or self.CurWorldID)
end

function s_CSM_MUI_MapUI:OnMapIDChanged(MapID)
  self.CurWorldID = self.WorldRegion:GetWorldID(MapID)
  self.MapSystem.bNeedUpdate = true
  self:UpdateWorldID(self.IndoorWorldID or self.CurWorldID)
end

function s_CSM_MUI_MapUI:UpdateWorldID(WorldID)
  if self.QueryWorldID == WorldID then
    return
  end
  self.QueryWorldID = WorldID
  for _, ModeParam in pairs(self.MapDataModeParamMap) do
    ModeParam.MapID = WorldID
  end
  self:RefreshMiniMapCache(0.1)
  local MapCfgID = self.MapSystem:GetMapCfgIDByMapID(WorldID)
  if not MapCfgID then
    _SP.Logger.LogWithGFrameNumber("s_CSM_MUI_MapUI:UpdateWorldID no MapCfgID, WorldID: %s", tostring(WorldID))
    _SP.SystemFunctionController:SetSystemFunctionDisable(self.BigMapPanelEnum, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.NoMapConfig)
  else
    _SP.Logger.LogWithGFrameNumber("s_CSM_MUI_MapUI:UpdateWorldID new MapCfgID, WorldID: %s, MapCfgID: %s", tostring(WorldID), tostring(MapCfgID))
    _SP.SystemFunctionController:StopSystemFunctionDisable(self.BigMapPanelEnum, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.NoMapConfig)
  end
end

function s_CSM_MUI_MapUI:InitBigMapPanelEnable()
  local MapCfgID = self.MapSystem:GetMapCfgIDByMapID(self.QueryWorldID)
  if not MapCfgID then
    _SP.Logger.LogWithGFrameNumber("s_CSM_MUI_MapUI:InitBigMapPanelEnable no MapCfgID, QueryWorldID: %s", tostring(self.QueryWorldID))
    _SP.SystemFunctionController:SetSystemFunctionDisable(self.BigMapPanelEnum, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.NoMapConfig)
  end
end

function s_CSM_MUI_MapUI:SetMiniMapDataModeCacheParam(MapDataMode, MapID, MapType, MapPos, ViewSize)
  self.MapDataModeParamMap[MapDataMode] = {
    MapID = MapID,
    MapType = MapType,
    MapPos = MapPos,
    ViewSize = ViewSize
  }
end

function s_CSM_MUI_MapUI:SwitchToMiniMapDataMode(MapDataMode)
  self.CurMapDataMode = MapDataMode
  ResetTable(self.MiniMapTrackTagCache)
  ResetTable(self.MiniMapTagCache)
end

function s_CSM_MUI_MapUI:CreateTagIconPools(TagIconTypeNumTable, LuaObject, Callback)
  local HandleList = {}
  for TagIconType, Num in pairs(TagIconTypeNumTable) do
    local BPPath = self:GetBPPathByIconType(TagIconType)
    local handle = _SP.UIManager:CreateUIPool(BPPath, Num, self.ParentSubModule, nil, LuaObject, Callback, TagIconType)
    if handle then
      HandleList[#HandleList + 1] = handle
    else
      _SP.Logger.LogError("s_CSM_MUI_MapUI:CreateTagIconPools CreateUIPool failed, TagIconType: %s path=%s", tostring(TagIconType), tostring(BPPath))
    end
  end
  return HandleList
end

function s_CSM_MUI_MapUI:GetBPPathByIconType(IconType)
  local BPPath = self.SubModuleConfig.IconType2BPPath[IconType]
  if not BPPath then
    _SP.Logger.LogError("s_CSM_MUI_MapUI:GetBPPathByIconType IconType is not exist: " .. tostring(IconType))
    return self.SubModuleConfig.TagWidgetPath
  end
  return BPPath
end

function s_CSM_MUI_MapUI:OnCoreTick(DeltaTime)
  self:RefreshMiniMapCache(DeltaTime)
end

function s_CSM_MUI_MapUI:RefreshMiniMapCache(DeltaTime)
  if not self.MapSystem then
    return
  end
  local ModeParam = self.MapDataModeParamMap[self.CurMapDataMode]
  if not ModeParam then
    return
  end
  self.Delegate_NotifyUpdateMapView:Broadcast(DeltaTime)
  if ModeParam.MapType == BattleRadarEnum then
    ResetTable(self.MiniMapTagCache)
    self.MapSystem:QueryMonsterTagData(ModeParam.MapID, ModeParam.MapType, self.MiniMapTagCache)
  else
    ResetTable(self.MiniMapTrackTagCache)
    self.MapSystem:QueryTrackTagsData(ModeParam.MapType, self.MiniMapTrackTagCache)
    ResetTable(self.MiniMapTagCache)
    self.MapSystem:QueryMiniMapTagData(ModeParam.MapID, ModeParam.MapType, ModeParam.MapPos, ModeParam.ViewSize, self.MiniMapTagCache)
  end
end

function s_CSM_MUI_MapUI:GetScaleByTagType(TagType)
  local ZoomCfg = self.MapSystem:GetZoomCfgByTagType(TagType)
  local ZoomLevel = ZoomCfg.ZoomLevels[1]
  local Scale = self.MapSystem.JumpScales[ZoomLevel]
  return Scale
end

function s_CSM_MUI_MapUI:GetIconTypePoolNumTable(MapType)
  local ModuleTypeTable
  if MapType == MiniMapEnum then
    ModuleTypeTable = self.SubModuleConfig.ModuleType2IconPoolNumTable_MiniMap
  elseif MapType == BattleRadarEnum then
    ModuleTypeTable = self.SubModuleConfig.ModuleType2IconPoolNumTable_BattleRadar
  elseif MapType == BigMapEnum then
    ModuleTypeTable = self.SubModuleConfig.ModuleType2IconPoolNumTable_BigMap
  else
    ModuleTypeTable = self.SubModuleConfig.ModuleType2IconPoolNumTable_MiniMap
    _SP.Logger.LogWarn("s_CSM_MUI_MapUI:GetIconTypePoolNumTable MapType is not exist, MapType: %s", tostring(MapType))
  end
  local CurModuleType = _SP.ModuleManager.CurrentModuleType
  local CreatePoolsNumTable = ModuleTypeTable[CurModuleType]
  if not CreatePoolsNumTable then
    return ModuleTypeTable[_SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.BigWorld]
  end
  return CreatePoolsNumTable
end

function s_CSM_MUI_MapUI:CreateMiniMapMgr()
  return self.SubModuleConfig.MiniMapMgrClass.New()
end

function s_CSM_MUI_MapUI:CreateMapViewMgr(WorldID, MapType, MapView, MapConfig)
  return self.SubModuleConfig.MapViewMgrClass.New(WorldID, MapType, MapView, MapConfig)
end

function s_CSM_MUI_MapUI:RegisterNotifyUpdateMapView(LuaObject, CallBack)
  return self.Delegate_NotifyUpdateMapView:Register(LuaObject, CallBack)
end

function s_CSM_MUI_MapUI:UnRegisterNotifyUpdateMapView(BindID)
  self.Delegate_NotifyUpdateMapView:UnRegister(BindID)
end

function s_CSM_MUI_MapUI:TrySetMonsterIconColors(WidgetImageColor)
  if self.bSetMonsterIconColor then
    return self.MonsterIconColorMap
  end
  local RedColorList = self.MonsterIconColorMap[AttackWarningRed]
  RedColorList[1] = WidgetImageColor[1].R
  RedColorList[2] = WidgetImageColor[1].G
  RedColorList[3] = WidgetImageColor[1].B
  RedColorList[4] = WidgetImageColor[1].A
  local YellowColorList = self.MonsterIconColorMap[AttackWarningYellow]
  YellowColorList[1] = WidgetImageColor[2].R
  YellowColorList[2] = WidgetImageColor[2].G
  YellowColorList[3] = WidgetImageColor[2].B
  YellowColorList[4] = WidgetImageColor[2].A
  local NoneColorList = self.MonsterIconColorMap[AttackWarningNone]
  NoneColorList[1] = WidgetImageColor[3].R
  NoneColorList[2] = WidgetImageColor[3].G
  NoneColorList[3] = WidgetImageColor[3].B
  NoneColorList[4] = WidgetImageColor[3].A
  self.bSetMonsterIconColor = true
  return self.MonsterIconColorMap
end

function s_CSM_MUI_MapUI:OnOpenBigMapPanelCheck(Params, SwitchSource)
  if not Params then
    return true
  end
  local SwitcherParams = Params.ActiveParams
  local SystemJumpParams = SwitcherParams and SwitcherParams.SystemJump
  local IntArgs = SystemJumpParams and SystemJumpParams.IntArgs
  if IntArgs then
    local TagType = IntArgs[2]
    local TagID = IntArgs[3]
    local Delegate = self.BigMapOpenCheckMap[TagType]
    if Delegate then
      local Context = {
        ValidMap = {}
      }
      Delegate:Broadcast(TagType, TagID, Context)
      for Reason, bValid in pairs(Context.ValidMap) do
        if false == bValid then
          _SP.Logger.LogWithGFrameNumber("s_CSM_MUI_MapUI:OnOpenBigMapPanelCheck blocked, TagType: %s, TagID: %s, Reason: %s", tostring(TagType), tostring(TagID), tostring(Reason))
          return false
        end
      end
    end
  end
  if SwitcherParams.GoTrack and SwitchSource ~= _SP.SystemFunctionController.Config.SwitchSource.None then
    return self:CheckGoTrack(SwitcherParams.GoTrack)
  end
  return true
end

function s_CSM_MUI_MapUI:RegisterOpenBigMapCheck(TagTypeList, LuaObject, Callback)
  local BindInfoList = {}
  for _, TagType in ipairs(TagTypeList) do
    local Delegate = self.BigMapOpenCheckMap[TagType]
    if nil == Delegate then
      Delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
      self.BigMapOpenCheckMap[TagType] = Delegate
    end
    local BindID = Delegate:Register(LuaObject, Callback)
    BindInfoList[#BindInfoList + 1] = {TagType = TagType, BindID = BindID}
  end
  return BindInfoList
end

function s_CSM_MUI_MapUI:UnRegisterOpenBigMapCheck(BindInfoList)
  for _, BindInfo in ipairs(BindInfoList) do
    local Delegate = self.BigMapOpenCheckMap[BindInfo.TagType]
    if nil ~= Delegate then
      Delegate:UnRegister(BindInfo.BindID)
    end
  end
end

function s_CSM_MUI_MapUI:CheckGoTrack(GoTrackParams)
  local IntArgs = GoTrackParams and GoTrackParams.IntArgs or nil
  if not IntArgs then
    _SP.Logger.LogError("s_CSM_MUI_MapUI:HandleGoTrack failed, IntArgs is nil")
    return
  end
  local GoTrackType = IntArgs[1]
  if not GoTrackType then
    _SP.Logger.LogError("s_CSM_MUI_MapUI:HandleGoTrack failed, GoTrackType is nil")
    return
  end
  local ParamList = {}
  for i = 2, #IntArgs do
    table.insert(ParamList, IntArgs[i])
  end
  local GoTrackModule = self:GetOtherSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("s_CSM_MUI_MapUI:HandleGoTrack failed to get GoTrackModule")
    return
  end
  local Ok = GoTrackModule:PreCheckCanTrack(GoTrackType, ParamList)
  if not Ok then
    _SP.Logger.LogWithGFrameNumber("s_CSM_MUI_MapUI:CheckGoTrack PreCheckCanTrack block, GoTrackType: %s", GoTrackModule:GetGoTrackName(GoTrackType))
  end
  return Ok
end

function s_CSM_MUI_MapUI:HandleRangeByTagType(TagType, IconObject)
  local Cfg = self.MapSystem:GetTagTypeConfig(TagType)
  local MapRangeStyle = Cfg and Cfg.RangeStyle or nil
  MapRangeStyle = MapRangeStyle or _SP.DataManager.DataEnumTypeConfig.MapRangeStyle.Default
  local HandleFunc = self.MapRangeFuncMap[MapRangeStyle]
  if not HandleFunc then
    _SP.Logger.LogWarn("s_CSM_MUI_MapUI:HandleRangeByTagType MapRangeStyle is not exist, TagType: %s, MapRangeStyle: %s", tostring(TagType), tostring(MapRangeStyle))
    HandleFunc = self.HandleRangeDefault
  end
  HandleFunc(self, IconObject)
end

function s_CSM_MUI_MapUI:HandleRangeDefault(IconObject)
  IconObject.MapViewMgr.IconLoader:LoadIcon(RangeImagePath, IconObject, IconObject.OnLoadRange)
end

function s_CSM_MUI_MapUI:HandleRangeBlue(IconObject)
  local Widget = IconObject.Widget
  if not Widget or not Widget.RangeBlue then
    return
  end
  self:ApplyCircleRangeColor(Widget, Widget.RangeBlue)
end

function s_CSM_MUI_MapUI:HandleRangeOrange(IconObject)
  local Widget = IconObject.Widget
  if not Widget or not Widget.RangeOrange then
    return
  end
  self:ApplyCircleRangeColor(Widget, Widget.RangeOrange)
end

function s_CSM_MUI_MapUI:ApplyCircleRangeColor(Widget, ColorList)
  local InnerColor = ColorList[1]
  local OuterColor = ColorList[2]
  if Widget.Img_Circle_Inner and InnerColor then
    UE.USPUIFunctionLibrary.SetImageColorAndOpacity(Widget.Img_Circle_Inner, InnerColor.R, InnerColor.G, InnerColor.B, InnerColor.A)
  end
  if Widget.Img_Circle_Outer and OuterColor then
    UE.USPUIFunctionLibrary.SetImageColorAndOpacity(Widget.Img_Circle_Outer, OuterColor.R, OuterColor.G, OuterColor.B, OuterColor.A)
  end
end

return s_CSM_MUI_MapUI
