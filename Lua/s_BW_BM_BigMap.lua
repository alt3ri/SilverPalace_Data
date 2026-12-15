local s_BW_BM_BigMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_BM_BigMap:OnConstruct(waitingList)
  self.CurrentSelectTagInfo = nil
  self.BigMapActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BigMapUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnViewSubRegionChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurViewSubRegionID = nil
  self.Delegate_UpdateZoom = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TagInfoOpenEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TagInfoCloseEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GamepadTrackListShowChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LowLayerOpenEvent = _SP.DeclarationUtil.LuaDelegate()
  self.LowLayerCloseEvent = _SP.DeclarationUtil.LuaDelegate()
  self.SetOverlapTagListEvent = _SP.DeclarationUtil.LuaDelegate()
  self.PlayerClickEvent = _SP.DeclarationUtil.LuaDelegate()
  self.PlayTagListCloseAnimationEvent = _SP.DeclarationUtil.LuaDelegate()
  self.TagListSelectBoxOpenEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TagListSelectBoxCloseEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TagUIType2GetName = {
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.NPC] = self.GetNPCName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Task] = self.GetTaskName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Boss] = self.GetBossName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Teleport] = self.GetNPCName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.ZombieWave] = self.GetNPCName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.House] = self.GetHouseName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Shop] = self.GetNPCName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.POITask] = self.GetPOIName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.HorseNpc] = self.GetNPCName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.UrbanMemory] = self.GetUrbanMemoryName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Duct] = self.GetDuctName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.IntelGame] = self.GetNPCName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.CoreCollectionTrack] = self.GetCoreCollectionTrackName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Abyss] = self.GetAbyssName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.GoTrack] = self.GetGoTrackName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.WantedEntrance] = self.GetNPCName,
    [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Hunt] = self.GetHuntName
  }
  self.TagType2Desc = {
    [_SP.DataManager.DataEnumTypeConfig.MapTagType.CollectionRegion] = self.GetCollectionRegionDesc,
    [_SP.DataManager.DataEnumTypeConfig.MapTagType.BigWorldEnemy] = self.GetBigWorldEnemyDesc,
    [_SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose] = self.GetIntelExposeDesc
  }
  self.AudioIdTab = {
    14045,
    14031,
    14058,
    14059
  }
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_BW_BM_BigMap:OnInitialize(waitingList)
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule then
    self.TaskNavSystem = TaskNavModule.SubSystems.TaskNavSystem
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.CurViewSubRegionID = self.WorldRegionModule:GetCurrentMapID()
  self.MapModule = self:GetOtherSubModule("MapSubModule")
  self:InitMapTagTable()
  self.CurrentSelectTags = {}
  self.bStartCheckMapViewUpdate = false
  self.IsInAnimation = false
  self.AnimationTimer = 0
  self.AnimationDuration = 0
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self.SewerWorldID2GroundMapID = {}
  local Sewer2GroudConfigs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SewerToGround)
  if Sewer2GroudConfigs then
    for _, Cfg in pairs(Sewer2GroudConfigs) do
      local WorldID = self.WorldRegionModule:GetWorldID(Cfg.ID)
      self.SewerWorldID2GroundMapID[WorldID] = Cfg.GroundID
    end
  else
    _SP.LogError("s_BW_BM_BigMap:OnInitialize C_SewerToGround is nil")
  end
end

function s_BW_BM_BigMap:OnUnInitialize()
  if self.TagDelegateBindID then
    self.MapViewMgr.TagDelegate:UnRegister(self.TagDelegateBindID)
    self.TagDelegateBindID = nil
  end
  if self.TrackTagDelegateBindID then
    self.MapViewMgr.TrackTagDelegate:UnRegister(self.TrackTagDelegateBindID)
    self.TrackTagDelegateBindID = nil
  end
  if self.WaitingEndBindID then
    self.MapViewMgr.Delegate_OnWaitingHandleOver:UnRegister(self.WaitingEndBindID)
    self.WaitingEndBindID = nil
  end
  if self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_BW_BM_BigMap:InitMapTagTable()
  self.TagType2Config = {}
  local TagTables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapTagTable)
  for _, TagTable in pairs(TagTables) do
    self.TagType2Config[TagTable.TagType] = TagTable
  end
end

function s_BW_BM_BigMap:OnActive(WaitingList)
end

function s_BW_BM_BigMap:OnFastCoreTick(DeltaTime)
  self.BigMapUpdate:Broadcast(DeltaTime)
end

function s_BW_BM_BigMap:OnCoreTick(DeltaTime)
  self:HandleLogicAfterMapViewUpdate(DeltaTime)
  if self.IsInAnimation then
    self.AnimationTimer = self.AnimationTimer + DeltaTime
    if self.AnimationTimer > self.AnimationDuration then
      for _, v in ipairs(self.CurrentSelectTags) do
        if v.Click_Loop then
          v:PlayAnimation(v.Click_Loop, 0, 0)
        end
      end
      self.IsInAnimation = false
      self.AnimationTimer = 0
    end
  end
end

function s_BW_BM_BigMap:HandleLogicAfterMapViewUpdate(DeltaTime)
  if not self.MapViewMgr then
    return
  end
  if not self.bStartCheckMapViewUpdate then
    return
  end
  if not self.MapViewMgr.bMapViewLastUpdate then
    return
  end
  if not self.bUpdateDelayStarted then
    self.UpdateDelayAccTime = 0
    self.bUpdateDelayStarted = true
  end
  self.UpdateDelayAccTime = self.UpdateDelayAccTime + DeltaTime
  if self.UpdateDelayAccTime > self.SubModuleConfig.UpdateDelayTime then
    self:UpdateCurViewSubRegionID()
    self.MapViewMgr.bMapViewLastUpdate = false
    self.UpdateDelayAccTime = 0
    self.bUpdateDelayStarted = false
  end
end

function s_BW_BM_BigMap:UpdateCurViewSubRegionID()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not WorldRegionModule then
    return
  end
  local WorldID = self.MapViewMgr:GetQueryWorldID()
  if not WorldID then
    return
  end
  local SubRegionID
  local GroundMapID = self.SewerWorldID2GroundMapID[WorldID]
  if GroundMapID then
    SubRegionID = GroundMapID
  else
    local WorldPosition = self:GetViewPosWorldPosition()
    SubRegionID = WorldRegionModule:QueryMapIDByWorldPosition(WorldID, WorldPosition)
  end
  if SubRegionID and SubRegionID ~= self.CurViewSubRegionID then
    self.CurViewSubRegionID = SubRegionID
    self.Delegate_OnViewSubRegionChange:Broadcast(SubRegionID)
  end
end

function s_BW_BM_BigMap:GetCurViewSubRegionID()
  return self.CurViewSubRegionID
end

function s_BW_BM_BigMap:GetViewPosWorldPosition()
  if not self.MapViewMgr or not self.MapViewMgr.MapStatus then
    return _SP.BaseType.FVector:new(0, 0, 0)
  end
  if not self.MapViewMgr.ViewSize then
    return _SP.BaseType.FVector:new(0, 0, 0)
  end
  local ViewPos = self.MapViewMgr.ViewSize * 0.5
  local WX, WY = self.MapViewMgr.MapStatus:PosMapToWorld(ViewPos.X, ViewPos.Y)
  return _SP.BaseType.FVector:new(WX, WY, 0)
end

function s_BW_BM_BigMap:OpenTagInfoPanel(widgetName, tagInfo)
  if not widgetName then
    return
  end
  if self.CurrentSelectTagInfo then
    self:CloseTagInfoPanel(widgetName, tagInfo)
  else
    self.TagInfoOpenEvent:Broadcast(widgetName, tagInfo)
  end
end

function s_BW_BM_BigMap:CloseTagInfoPanel(nextOpenWidgetName, nextOpenTagInfo)
  if not self.CurrentSelectTagInfo then
    return
  end
  self.TagInfoCloseEvent:Broadcast(nextOpenWidgetName, nextOpenTagInfo)
end

function s_BW_BM_BigMap:OnClear(waitingList)
  self:ResetSelectTag()
end

function s_BW_BM_BigMap:TryJumpToTag(JumpWorldID, JumpTagType, JumpTagID)
  local ViewModel = self.ParentSubModule:GetViewModel()
  if not ViewModel then
    _SP.Logger.LogError("s_BW_BM_BigMap:TryJumpToTag failed to get ViewModel")
    return
  end
  local Controller = ViewModel:GetWidgetLuaObject("UMG_BigMap_Main")
  if not Controller then
    _SP.Logger.LogError("s_BW_BM_BigMap:TryJumpToTag failed to get UMG_BigMap_Main Controller")
    return
  end
  Controller:TryJumpToTag(JumpWorldID, JumpTagType, JumpTagID)
end

function s_BW_BM_BigMap:OpenBigMap()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_BigMap_Main")
end

function s_BW_BM_BigMap:GetTipsTypeByTag(TagInfo)
  if TagInfo.ExtraTipsType then
    return TagInfo.ExtraTipsType
  end
  local TagTable = self.TagType2Config[TagInfo.TagType]
  if TagTable then
    return TagTable.TagTipsType
  end
  return nil
end

function s_BW_BM_BigMap:CanTagClick(TagInfo)
  local UIType = self.TagType2Config[TagInfo.TagType].TagTipsType
  local WidgetName = self.SubModuleConfig.TipsType2WidgetName[UIType]
  if self.CurrentSelectTagInfo and self.CurrentSelectTagInfo.TagType == TagInfo.TagType and self.CurrentSelectTagInfo.TagID == TagInfo.TagID then
    return false
  end
  if not WidgetName then
    return false
  end
  return true
end

function s_BW_BM_BigMap:OnClickTag(TagInfo)
  self:CloseTagList(true)
  local TagTipsType = self.TagType2Config[TagInfo.TagType].TagTipsType
  if not TagTipsType then
    _SP.Logger.LogWarn("s_BW_BM_BigMap:OnClickTag WidgetName not found TagType, TagType: %d", TagInfo.TagType)
    return
  end
  local TagIconObject = self.MapViewMgr:GetTagIconObject(TagInfo.TagType, TagInfo.TagID)
  if not TagIconObject then
    return
  end
  local WidgetName = self.SubModuleConfig.TipsType2WidgetName[TagTipsType]
  if not WidgetName then
    _SP.Logger.LogWarn("s_BW_BM_BigMap:OnClickTag WidgetName not found, TagTipsType: %d", TagTipsType)
    return
  end
  self:OpenTagInfoPanel(WidgetName, TagInfo)
  _SP.Logger.LogFormat("s_BW_BM_BigMap:OnClickTag WorldID: %d, TagType: %s, TagID: %d, TagSign: %d, SubRegionID: %q, TipsWidget: %s, IconWidget: %s", TagInfo.MapID, self.MapModule:GetTagTypeName(TagInfo.TagType), TagInfo.TagID, TagInfo.TagSign, TagInfo.SubRegionID, WidgetName, UE.UKismetSystemLibrary.GetObjectName(TagIconObject.Widget))
  self:ClearCurrentSelectTags()
  table.insert(self.CurrentSelectTags, TagIconObject)
  self:PlaySelectTagAnimation()
end

function s_BW_BM_BigMap:ClearCurrentSelectTags()
  self:StopTagAnimation()
  self.CurrentSelectTags = {}
end

function s_BW_BM_BigMap:StopTagAnimation()
  for _, IconObject in ipairs(self.CurrentSelectTags) do
    local Widget = IconObject.Widget
    if Widget then
      IconObject:OnIconUnSelected()
      if Widget.Click_Loop then
        Widget:StopAnimation(Widget.Click_Loop)
      end
      if Widget.Click_Out then
        Widget:PlayAnimation(Widget.Click_Out)
      end
    end
  end
  self.IsInAnimation = false
end

function s_BW_BM_BigMap:PlaySelectTagAnimation()
  if 0 == #self.CurrentSelectTags then
    return
  end
  for _, IconObject in ipairs(self.CurrentSelectTags) do
    local Widget = IconObject.Widget
    if Widget and Widget.Map_Click then
      IconObject:OnIconSelected()
      Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if Widget.Click_Loop then
        Widget:StopAnimation(Widget.Click_Loop)
      end
      if Widget.Click_Out then
        Widget:StopAnimation(Widget.Click_Out)
      end
      Widget:PlayAnimation(Widget.Map_Click)
    end
  end
  local Widget = self.CurrentSelectTags[1].Widget
  if not Widget then
    return
  end
  self.AnimationDuration = Widget.Map_Click:GetEndTime() + 0.2
  self.IsInAnimation = true
  self.AnimationTimer = 0
end

function s_BW_BM_BigMap:OpenTagList(OverlapTagList, MapPosX, MapPosY)
  self:CloseTagInfoPanel()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_BigMap_TaskList")
  self.SetOverlapTagListEvent:ExecuteIfBind(OverlapTagList)
  self.IsOpenTagList = true
  self.TagListSelectBoxOpenEvent:Broadcast(MapPosX, MapPosY)
end

function s_BW_BM_BigMap:CloseTagList(isFast)
  if self.IsOpenTagList then
    self.IsOpenTagList = false
    self.PlayTagListCloseAnimationEvent:ExecuteIfBind(isFast)
  end
  self.TagListSelectBoxCloseEvent:Broadcast(isFast)
end

function s_BW_BM_BigMap:OpenTaskGamePadList()
  self:CloseTagInfoPanel()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:OpenWidget("UMG_BigMap_Task_GamePad_List")
  self.IsOpenGamepadTrackList = true
end

function s_BW_BM_BigMap:CloseTaskGamePadList()
  local viewModel = self.ParentSubModule:GetViewModel()
  viewModel:CloseWidget("UMG_BigMap_Task_GamePad_List")
  self.IsOpenGamepadTrackList = false
end

function s_BW_BM_BigMap:ResetModalListState()
  self.IsOpenTagList = false
  self.IsOpenGamepadTrackList = false
end

function s_BW_BM_BigMap:GetTrackTagAndPlayerIsInEllipse()
  if self.MapViewMgr then
    return self.MapViewMgr:GetTrackTagAndPlayerIsInEllipse()
  end
  return true
end

function s_BW_BM_BigMap:CheckMultiSelect(MapLocX, MapLocY)
  if self.CurrentSelectTags and #self.CurrentSelectTags >= 1 then
    return
  end
  local MapPosX, MapPosY = self.MapView:MapLocationToMapPos(MapLocX, MapLocY)
  local OverlapTagList = self.MapViewMgr:GetOverlapTagList(MapPosX, MapPosY, self.MapViewMgr.MapSys.ClickDetectRadius)
  if 0 == #OverlapTagList then
    return
  end
  if #OverlapTagList <= 1 then
    local IconObject = OverlapTagList[1]
    self:OnClickTag(IconObject.TagInfoWrap.TagInfo)
  else
    self:ClearCurrentSelectTags()
    self:PlaySelectTagAnimation()
    self:OpenTagList(OverlapTagList, MapPosX, MapPosY)
  end
end

function s_BW_BM_BigMap:TagOnClick(ID, TagWidget, TagType, TagID)
  local TagIconObject = self.MapViewMgr:GetTagIconObject(TagType, TagID)
  if not TagIconObject then
    _SP.Logger.LogError("TagOnClick TagIconObject not exist, TagType: %d, TagID: %d", TagType, TagID)
    return
  end
  local TagInfoWrap = TagIconObject.TagInfoWrap
  if not TagInfoWrap then
    _SP.Logger.LogError("TagOnClick TagInfoWrap not exist, TagType: %d, TagID: %d", TagType, TagID)
    return
  end
  _SP.Logger.LogFormat("s_BW_BM_BigMap:TagOnClick before _SP.AudioUtil.PlayAudioAt2DSync(14058)")
  _SP.AudioUtil.PlayAudioAt2DSync(14058)
  _SP.Logger.LogFormat("s_BW_BM_BigMap:TagOnClick after _SP.AudioUtil.PlayAudioAt2DSync(14058)")
  if not self:CanTagClick(TagInfoWrap.TagInfo) then
    return
  end
  if TagInfoWrap.TagInfo.IndoorID and TagInfoWrap.TagInfo.FloorID then
    self.IndoorUIMgr:AddIndoorIDToTab(TagInfoWrap.TagInfo.IndoorID, TagInfoWrap.TagInfo.FloorID)
  end
  local OverlapTagList = self.MapViewMgr:GetOverlapTag(TagType, TagID)
  if #OverlapTagList <= 1 then
    self:OnClickTag(TagInfoWrap.TagInfo)
  else
    self:ClearCurrentSelectTags()
    self:PlaySelectTagAnimation()
    self:OpenTagList(OverlapTagList, TagInfoWrap.MapPosX, TagInfoWrap.MapPosY)
  end
end

function s_BW_BM_BigMap:TrackTagOnClick(ID, TagWidget, TagType, TagID)
  _SP.Logger.LogFormat("s_BW_BM_BigMap:TrackTagOnClick TagClick, TagType: %d, TagID: %d", TagType, TagID)
  local TagIconObject = self.MapViewMgr:GetTagIconObject(TagType, TagID)
  if not TagIconObject then
    _SP.Logger.LogError("TrackTagOnClick TagIconObject not exist, TagType: %d, TagID: %d", TagType, TagID)
    return
  end
  local TagInfoWrap = TagIconObject.TagInfoWrap
  if not TagInfoWrap then
    _SP.Logger.LogError("TrackTagOnClick TagInfoWrap not exist, TagType: %d, TagID: %d", TagType, TagID)
    return
  end
  if not self:CanTagClick(TagInfoWrap.TagInfo) then
    return
  end
  local InEllipse = self.MapView:CalcRectIndicator(TagInfoWrap.TagInfo.LocationX, TagInfoWrap.TagInfo.LocationY)
  if InEllipse then
    self:TagOnClick(ID, TagWidget, TagType, TagID)
  else
    if TagInfoWrap.TagInfo.IndoorID and TagInfoWrap.TagInfo.FloorID then
      self.IndoorUIMgr:AddIndoorIDToTab(TagInfoWrap.TagInfo.IndoorID, TagInfoWrap.TagInfo.FloorID)
    else
      self.IndoorUIMgr:CloseIndoor(false)
    end
    _SP.Logger.LogFormat("s_BW_BM_BigMap:TrackTagOnClick before _SP.AudioUtil.PlayAudioAt2DSync(14058)")
    _SP.AudioUtil.PlayAudioAt2DSync(14058)
    _SP.Logger.LogFormat("s_BW_BM_BigMap:TrackTagOnClick after _SP.AudioUtil.PlayAudioAt2DSync(14058)")
    self.MapViewMgr.MapTileMgr:MoveToCenterPos(TagInfoWrap.TagInfo.LocationX, TagInfoWrap.TagInfo.LocationY, self.MapViewMgr.ViewSize, self.MapViewMgr.ViewSize / 2, true)
    self:OnClickTag(TagInfoWrap.TagInfo)
  end
end

function s_BW_BM_BigMap:SetMapViewMgr(MapViewMgr)
  self.MapViewMgr = MapViewMgr
  self.IndoorUIMgr = self.MapViewMgr.IndoorUIMgr
  self.MapView = self.MapViewMgr.MapView
  self.TagDelegateBindID = self.MapViewMgr.TagDelegate:Register(self, self.TagOnClick)
  self.TrackTagDelegateBindID = self.MapViewMgr.TrackTagDelegate:Register(self, self.TrackTagOnClick)
  self.WaitingEndBindID = self.MapViewMgr.Delegate_OnWaitingHandleOver:Register(self, self.OnMapWaitingHandleOver)
end

function s_BW_BM_BigMap:OnMapWaitingHandleOver()
  self.bStartCheckMapViewUpdate = true
  self:UpdateCurViewSubRegionID()
end

function s_BW_BM_BigMap:GetMapViewMgr()
  return self.MapViewMgr
end

function s_BW_BM_BigMap:ResetSelectTag()
  self.CurrentSelectTagInfo = nil
end

function s_BW_BM_BigMap:GetTagName(TagType, TagID)
  local TagUIType = self.TagType2Config[TagType].TagTipsType
  if not TagUIType or not self.TagUIType2GetName[TagUIType] then
    _SP.Logger.LogWarn("s_BW_BM_BigMap:GetTagName TagUIType not found TagType: %d", TagType)
    return ""
  end
  local Func = self.TagUIType2GetName[TagUIType]
  if TagUIType == _SP.DataManager.DataEnumTypeConfig.TagTipsType.GoTrack then
    return Func(self, TagType, TagID)
  end
  return Func(self, TagID)
end

function s_BW_BM_BigMap:GetTaskName(TagID)
  if self.TaskNavSystem then
    self.TaskInfo = self.TaskNavSystem:GetTaskInfoByTagID(TagID)
    return _SP.MultiLanguageManager:GetLanguageTransData(self.TaskInfo.TaskName)
  end
end

function s_BW_BM_BigMap:GetPOIName(TagID)
  local TaskInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI, TagID)
  if TaskInfo then
    local POITaskModule = self:GetOtherSubModule("POITaskModule")
    if POITaskModule and POITaskModule:IsPOITaskTriggered(TagID) then
      return _SP.MultiLanguageManager:GetLanguageTransData(TaskInfo.task_name)
    else
      return _SP.MultiLanguageManager:GetLanguageTransData(1820100028)
    end
  end
end

function s_BW_BM_BigMap:GetNPCName(TagID)
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
  if not FuncNpcInfoSystem then
    return ""
  end
  local NPCInfo = FuncNpcInfoSystem:GetFunctionalNPCTrackIconInfoByNPCInstanceID(TagID)
  if NPCInfo and NPCInfo.NameID then
    return _SP.MultiLanguageManager:GetLanguageTransData(NPCInfo.NameID)
  end
  return ""
end

function s_BW_BM_BigMap:GetBossName(TagID)
  return self:GetNPCName(TagID)
end

function s_BW_BM_BigMap:GetHouseName(TagID)
  local HouseModule = self:GetOtherSubModule("House")
  if not HouseModule then
    _SP.Logger.LogWarn("s_BW_BM_BigMap:GetHouseName HouseModule is nil, TagID:%s", TagID)
    return ""
  end
  local HouseName = HouseModule:GetHouseBusinessName(TagID)
  if nil == HouseName or "" == HouseName then
    _SP.Logger.LogWarn("s_BW_BM_BigMap:GetHouseName HouseBusinessName is empty, TagID:%s", TagID)
    return ""
  end
  return HouseName
end

function s_BW_BM_BigMap:GetUrbanMemoryName(TagID)
  local NPCCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, TagID)
  if not NPCCfg then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", TagID, nil, "s_BW_BM_BigMap:GetUrbanMemoryName: Config error, NPCID: %d", TagID)
    return
  end
  local UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("s_BW_BM_BigMap:OnShow_SubClass:GetUrbanMemoryName UrbanMemoryModule is nil")
    return
  end
  local IconState = UrbanMemoryModule:GetObserveCollectionStateByID(NPCCfg.TemplateID)
  local IsUnLock = UrbanMemoryModule:GetUrbanMemoryTagIsLockState(IconState, NPCCfg.TemplateID)
  local C_ObserveboardTemplate = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ObserveboardTable)
  local UrbanMemoryInfo = C_ObserveboardTemplate[NPCCfg.TemplateID]
  if not UrbanMemoryInfo then
    return "\230\156\170\233\133\141\231\189\174"
  end
  local NameID
  if not IsUnLock then
    NameID = UrbanMemoryInfo.LockedTitle1
  else
    NameID = UrbanMemoryInfo.UnlockedTitle1
  end
  if not NameID then
    return "\230\156\170\233\133\141\231\189\174"
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(NameID)
end

function s_BW_BM_BigMap:GetDuctName(TagID)
  local DuctModule = self:GetOtherSubModule("Duct")
  local Info = DuctModule:GetDuctIconInfo(TagID)
  return _SP.MultiLanguageManager:GetLanguageTransData(Info.NameID)
end

function s_BW_BM_BigMap:GetCoreCollectionTrackName(TagID)
  local UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    return ""
  end
  return UrbanMemoryModule:GetCoreCollectionTrackTagName(TagID)
end

function s_BW_BM_BigMap:GetAbyssName(TagID)
  return _SP.MultiLanguageManager:GetLanguageTransData(1880000171)
end

function s_BW_BM_BigMap:GetGoTrackName(TagType, TagID)
  if TagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.CollectionRegion then
    local CollectionObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
    if CollectionObjectModule then
      local NameID = CollectionObjectModule:GetEnrichmentAreaNameID(TagID)
      if NameID then
        return _SP.MultiLanguageManager:GetLanguageTransData(NameID) or ""
      end
    end
    return ""
  elseif TagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.BigWorldEnemy then
    local BigWorldEnemyModule = _SP.ModuleManager.CurrentModule:GetSubModule("BigWorldEnemyTrack")
    if BigWorldEnemyModule then
      local Info = BigWorldEnemyModule:GetBigWorldEnemyInfoByTagID(TagID)
      if Info and Info.Name then
        return _SP.MultiLanguageManager:GetLanguageTransData(Info.Name) or ""
      end
    end
    return ""
  elseif TagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose then
    local IntelExposeModule = self:GetOtherSubModule("IntelMonsterExpose")
    if IntelExposeModule then
      local NameTrans = IntelExposeModule:GetManualName(TagID)
      if NameTrans then
        return _SP.MultiLanguageManager:GetLanguageTransData(NameTrans) or ""
      end
    end
    return ""
  end
  return ""
end

function s_BW_BM_BigMap:GetHuntName(TagID)
  local MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not MonsterHuntModule then
    return ""
  end
  return MonsterHuntModule:GetHuntNodeNameByTagID(TagID)
end

function s_BW_BM_BigMap:IsCurrentSelect(TagIconObject)
  for _, v in ipairs(self.CurrentSelectTags) do
    if v == TagIconObject then
      return true
    end
  end
  return false
end

function s_BW_BM_BigMap:GetTipsDescByTag(TagType, TagID)
  local TagDescFunc = self.TagType2Desc[TagType]
  if not TagDescFunc then
    return ""
  end
  return TagDescFunc(self, TagID)
end

function s_BW_BM_BigMap:GetCollectionRegionDesc(TagID)
  local CollectionObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if not CollectionObjectModule then
    return ""
  end
  local DescID = CollectionObjectModule:GetEnrichmentAreaDescID(TagID)
  if not DescID then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(DescID) or ""
end

function s_BW_BM_BigMap:GetBigWorldEnemyDesc(TagID)
  local BigWorldEnemyModule = _SP.ModuleManager.CurrentModule:GetSubModule("BigWorldEnemyTrack")
  if not BigWorldEnemyModule then
    return ""
  end
  local Info = BigWorldEnemyModule:GetBigWorldEnemyInfoByTagID(TagID)
  if not Info or not Info.Desc then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(Info.Desc) or ""
end

function s_BW_BM_BigMap:GetIntelExposeDesc(TagID)
  local IntelExposeModule = self:GetOtherSubModule("IntelMonsterExpose")
  if not IntelExposeModule then
    return ""
  end
  local InfoTrans = IntelExposeModule:GetManualInfo(TagID)
  if not InfoTrans then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(InfoTrans) or ""
end

return s_BW_BM_BigMap
