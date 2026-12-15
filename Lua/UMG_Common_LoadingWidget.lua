local UMG_Common_LoadingWidget = UnLua.Class()
local MusicEvent = require("Global/GlobalSystem/MusicManager/MusicDefine").Event
local VideoOpenTimeoutSeconds = 5
local VideoHandoffSeconds = 0.2

function UMG_Common_LoadingWidget:Construct()
  self.BackgroundMode = "Hidden"
  self:RefreshLoadingVideoVisibility()
end

function UMG_Common_LoadingWidget:SetLoadingUIStyle(UIStyle)
  local Styles = _SP.DataManager.DataEnumTypeConfig.LoadingUIStyle or {Normal = 1, None = 2}
  if nil == UIStyle or "" == UIStyle then
    UIStyle = Styles.Normal
  elseif UIStyle ~= Styles.Normal and UIStyle ~= Styles.None then
    _SP.Logger.LogWarn("UMG_Common_LoadingWidget: unknown UIStyle=%s, RowID=%s, use Normal", tostring(UIStyle), tostring(self.LoadingDataRowID))
    UIStyle = Styles.Normal
  end
  self.LoadingUIStyle = UIStyle
  self.HideLoadingPlayerUI = UIStyle == Styles.None
  local Visibility = self.HideLoadingPlayerUI and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  if self.Overlay_Text then
    self.Overlay_Text:SetVisibility(Visibility)
  end
  if self.Overlay_Perent then
    self.Overlay_Perent:SetVisibility(Visibility)
  end
end

function UMG_Common_LoadingWidget:RefreshLoadingVideoVisibility()
  local HasLoadingImage = self.ImageInfos ~= nil and #self.ImageInfos > 0
  local IsVideo = self.BackgroundMode == "Video"
  local ShowVideoLayer = IsVideo or (self.BackgroundMode == "Black" or self.BackgroundMode == "OpeningVideo") and not HasLoadingImage
  if self.Overlay_LoadingVideo then
    self.Overlay_LoadingVideo:SetVisibility(ShowVideoLayer and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if self.MoviePlayerPanel_LoadingMovie then
    self.MoviePlayerPanel_LoadingMovie:SetVisibility(IsVideo and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function UMG_Common_LoadingWidget:ShowLoading(LoadingType, MapID, StartPercent)
  self:CleanupLoadingResources()
  self.LoadingStartPercent = StartPercent or 0
  self.IsLoadingActive = true
  self.BackgroundMode = "Image"
  self:SetLoadingUIStyle(nil)
  if self._In then
    self:PlayAnimation(self._In)
  end
  local targettbl = {
    [_SP.CommonDefine.CommonLoadingType.SwitchModule] = "Global/GlobalSystem/UIManager/LoadingPercentCollecter/LoadingPercentCollecter_SwitchMainLevel"
  }
  if nil ~= targettbl[LoadingType] then
    self.LoadingPercentCollector = require(targettbl[LoadingType])
    self.LoadingPercentCollector:OnInitialize()
    self.LoadingPercentCollector.LoadingInfoCallback:Bind(self, self.RefreshLoading)
  end
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if WorldRegionModule then
    self.TravelToMapID = WorldRegionModule:ResolveLoadingMapID(MapID)
  else
    self.TravelToMapID = MapID
  end
  self.CurMapID = nil
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if WorldRegionModule then
    local RegionTransition = WorldRegionModule:GetSubModuleSystem("RegionTransition")
    if RegionTransition then
      self.CurMapID = WorldRegionModule:ResolveLoadingMapID(RegionTransition:GetCurrentMapID())
    end
  end
  _SP.Logger.Log(string.format("UMG_Common_LoadingWidget:ShowLoading, OriginMapID=%s, LoadingMapID=%s\239\188\140 CurMapID=%s", tostring(MapID), tostring(self.TravelToMapID), tostring(self.CurMapID)))
  self.CurrentShopTipIndex = -1
  self.CurrentShopTipTimer = -1
  self.LoadingStayTime = 0
  self.LoadingTextureTable = {}
  self.ImageInfos = {}
  self.ImageInfos_Copy = {}
  self.TextInfos = {}
  self.TextInfos_Copy = {}
  self.RandomCount = 0
  self.RandomTextCount = 0
  self.ImageHandlers = {}
  self.IsAllBlack = false
  self.LoadingVideoID = nil
  self.LoadingVideoPath = nil
  self.LoadingDataRowID = nil
  self.IsVideoLoading = false
  self.CurrentImageIndex = -1
  self.CurrentImageTimer = -1
  self.GameTimePeriod = {}
  self:InitDataTable()
  self:LoadImagesAndGetTexts()
  self:RegisterLanguageTableListener()
  _SP.MusicManager:BeginLoading()
  _SP.AudioUtil.PlayAudioAt2DSync(MusicEvent.AKE_Stop_Sys_Login_Gen_Update_LP)
  self:RefreshLoading({}, 0, 0)
  self:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:StartLoadingVideo()
end

function UMG_Common_LoadingWidget:StopLoadingVideo()
  if self.Overlay_LoadingVideo then
    self.Overlay_LoadingVideo:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.MovieLoadFinishBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MovieLoadFinishBindID)
    self.MovieLoadFinishBindID = nil
  end
  if self.VideoOpenTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.VideoOpenTickHandle)
    self.VideoOpenTickHandle = nil
  end
  if self.MoviePlayerPanel_LoadingMovie then
    self.MoviePlayerPanel_LoadingMovie:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.MoviePlayerPanel_LoadingMovie:Close()
  end
  self.VideoOpenElapsed = nil
  self.VideoHandoffElapsed = nil
end

function UMG_Common_LoadingWidget:StartLoadingVideo()
  if not self.IsLoadingActive or self.IsAllBlack or self.LoadingVideoPath == nil or self.LoadingVideoPath == "" then
    return
  end
  local MoviePanel = self.MoviePlayerPanel_LoadingMovie
  if not (type(self.LoadingVideoPath) == "string" and MoviePanel) or not self.Overlay_LoadingVideo then
    self:FallbackToLoadingBlack("invalid path or missing video widget")
    return
  end
  self.BackgroundMode = "OpeningVideo"
  self:RefreshLoadingVideoVisibility()
  self.VideoOpenElapsed = 0
  self.MovieLoadFinishBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(MoviePanel.OnMovieLoadFinish, self, self.OnLoadingVideoOpened, self.LoadingSessionID)
  if not self.MovieLoadFinishBindID then
    self:FallbackToLoadingBlack("delegate registration failed")
    return
  end
  local SessionID = self.LoadingSessionID
  self.VideoOpenTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, function(Widget, DeltaTime)
    if Widget.LoadingSessionID == SessionID then
      Widget:OnLoadingVideoTick(DeltaTime)
    end
  end)
  if not self.VideoOpenTickHandle then
    self:FallbackToLoadingBlack("ticker registration failed")
    return
  end
  MoviePanel:SetLooping(true)
  MoviePanel:SetPlayAudio(true)
  MoviePanel:SetAutoClearTexture(true)
  if not MoviePanel:OpenSourceByPath(self.LoadingVideoPath, true) then
    self:FallbackToLoadingBlack("OpenSourceByPath returned false")
  end
end

function UMG_Common_LoadingWidget:InitLoadingVideo(VideoID)
  self.LoadingVideoID = VideoID
  self.LoadingVideoPath = nil
  self.IsVideoLoading = false
  if nil == VideoID or "" == VideoID or 0 == VideoID then
    return
  end
  local ID = tonumber(VideoID)
  if 0 == ID then
    return
  end
  self.IsVideoLoading = true
  self.BackgroundMode = "Black"
  self:RefreshLoadingVideoVisibility()
  if nil == ID or ID <= 0 or 0 ~= ID % 1 then
    self:FallbackToLoadingBlack("invalid VideoID")
    return
  end
  local VideoInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_LoadingVideoConfig, ID)
  if nil == VideoInfo then
    self:FallbackToLoadingBlack("C_LoadingVideoConfig row not found")
    return
  end
  local RelativePath = VideoInfo.LoadingVideoPath
  if type(RelativePath) ~= "string" or "" == RelativePath then
    self:FallbackToLoadingBlack("empty or invalid video path")
    return
  end
  local MoviePath = _SP.PathUtil.GetMoviePath(RelativePath)
  if nil == MoviePath or "" == MoviePath then
    self:FallbackToLoadingBlack("video path resolution failed: " .. RelativePath)
    return
  end
  self.LoadingVideoPath = MoviePath
end

function UMG_Common_LoadingWidget:OnLoadingVideoOpened(DelegateID, SessionID)
  if not self.IsLoadingActive or self.IsAllBlack or SessionID ~= self.LoadingSessionID or DelegateID ~= self.MovieLoadFinishBindID or self.BackgroundMode ~= "OpeningVideo" then
    return
  end
  if self.CurrentImageIndex ~= nil and self.CurrentImageIndex >= 0 then
    self.BackgroundMode = "VideoHandoff"
    self.VideoHandoffElapsed = 0
  else
    self.BackgroundMode = "Video"
  end
  self:RefreshLoadingVideoVisibility()
  if self.BackgroundMode ~= "VideoHandoff" and self.VideoOpenTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.VideoOpenTickHandle)
    self.VideoOpenTickHandle = nil
  end
  self.VideoOpenElapsed = nil
end

function UMG_Common_LoadingWidget:OnLoadingVideoTick(DeltaTime)
  if not self.IsLoadingActive then
    return
  end
  local Delta = math.max(DeltaTime or 0, 0)
  if self.BackgroundMode == "OpeningVideo" then
    self.VideoOpenElapsed = self.VideoOpenElapsed + Delta
    if self.VideoOpenElapsed >= VideoOpenTimeoutSeconds then
      self:FallbackToLoadingBlack("video open timeout")
    end
    return
  end
  if self.BackgroundMode == "VideoHandoff" then
    self.VideoHandoffElapsed = self.VideoHandoffElapsed + math.min(Delta, 0.05)
    if self.VideoHandoffElapsed >= VideoHandoffSeconds then
      self.BackgroundMode = "Video"
      self.VideoHandoffElapsed = nil
      self:RefreshLoadingVideoVisibility()
      if self.VideoOpenTickHandle then
        _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.VideoOpenTickHandle)
        self.VideoOpenTickHandle = nil
      end
    end
  end
end

function UMG_Common_LoadingWidget:FallbackToLoadingBlack(Reason)
  _SP.Logger.LogWarn("UMG_Common_LoadingWidget: video fallback, RowID=%s, VideoID=%s, Path=%s, Reason=%s", tostring(self.LoadingDataRowID), tostring(self.LoadingVideoID), tostring(self.LoadingVideoPath), tostring(Reason))
  self.BackgroundMode = self.IsLoadingActive and "Black" or "Hidden"
  self:StopLoadingVideo()
  self:RefreshLoadingVideoVisibility()
end

function UMG_Common_LoadingWidget:InitDataTable()
  local RawGameTimeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GameTimeTable)
  for _, v in pairs(RawGameTimeTable) do
    if self:HHMMToMinutes(v.Start) > self:HHMMToMinutes(v.End) then
      local TimePeriodData = {
        ID = v.ID,
        StartTime = self:HHMMToMinutes(v.Start),
        EndTime = self:HHMMToMinutes("23:59"),
        WeatherList = {}
      }
      local TimePeriodData1 = {
        ID = v.ID,
        StartTime = 0,
        EndTime = self:HHMMToMinutes(v.End),
        WeatherList = {}
      }
      for _, v2 in pairs(v.Weather or {}) do
        local Weather = string.match(v2, "^(%d+):(%d+)$")
        if nil ~= Weather then
          Weather = tonumber(Weather)
          table.insert(TimePeriodData.WeatherList, Weather)
          table.insert(TimePeriodData1.WeatherList, Weather)
        end
      end
      table.insert(self.GameTimePeriod, TimePeriodData)
      table.insert(self.GameTimePeriod, TimePeriodData1)
    else
      local TimePeriodData = {
        ID = v.ID,
        StartTime = self:HHMMToMinutes(v.Start),
        EndTime = self:HHMMToMinutes(v.End),
        WeatherList = {}
      }
      for _, v2 in pairs(v.Weather or {}) do
        local Weather = string.match(v2, "^(%d+):(%d+)$")
        if nil ~= Weather then
          Weather = tonumber(Weather)
          table.insert(TimePeriodData.WeatherList, Weather)
        end
      end
      table.insert(self.GameTimePeriod, TimePeriodData)
    end
  end
end

function UMG_Common_LoadingWidget:HHMMToMinutes(TimeStr)
  if nil == TimeStr then
    _SP.Logger.LogWarn("UMG_Common_LoadingWidget:HHMMToMinutes Param is nil")
    return 0
  end
  local Hour, Minute = TimeStr:match("^(%d+):(%d+)$")
  if not Hour or not Minute then
    _SP.Logger.LogWarn("UMG_Common_LoadingWidget:Param Hour or Minute not found in TimeStr:%s", TimeStr)
    return 0
  end
  return tonumber(Hour) * 60 + tonumber(Minute)
end

function UMG_Common_LoadingWidget:CalcTimePeriod(Time)
  if nil == Time then
    _SP.Logger.LogWarn("s_BW_GBWT_GameBigWorldTime:CalcTimePeriod, Time is nil")
    return nil
  end
  Time = Time % 1440
  if nil == self.GameTimePeriod then
    _SP.Logger.LogWarn("s_BW_GBWT_GameBigWorldTime:CalcTimePeriod, self.GameTimePeriod is nil")
    return nil
  end
  for _, v in pairs(self.GameTimePeriod) do
    if Time >= v.StartTime and Time <= v.EndTime then
      return v.ID
    end
  end
  _SP.Logger.LogWarn("s_BW_GBWT_GameBigWorldTime:CalcTimePeriod, TimePeriod not found, Time = %q", Time)
  return nil
end

function UMG_Common_LoadingWidget:LoadImagesAndGetTexts()
  self.TOD = -1
  local WorldRegion = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if WorldRegion then
    local CurrentEnterMapMsg = WorldRegion:GetCurrentEnterMapMsg()
    if CurrentEnterMapMsg then
      local MapInfo = CurrentEnterMapMsg.map_info
      if MapInfo then
        local CurTODPeriod = self:CalcTimePeriod(MapInfo.current_gametime)
        local CurTODWeather = MapInfo.current_weather
        local TODTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)
        if TODTable then
          for k, v in pairs(TODTable) do
            if v.PeriodID == CurTODPeriod and v.Weather_Type == CurTODWeather then
              self.TOD = v.ID
              break
            end
          end
        end
      else
        _SP.Logger.LogWarn("UMG_Common_LoadingWidget : MapInfo is nil")
      end
    else
      _SP.Logger.LogWarn("UMG_Common_LoadingWidget : GerCurrentEnterMapMsg is nil")
    end
  else
    _SP.Logger.LogWarn("UMG_Common_LoadingWidget : WorldRegion is nil")
  end
  self.UnloadingGroupID = self:GetUnloadGroupID()
  self.IsUnload = false
  self.LoadingGroupID = self:GetLoadingGroupID()
  if -1 ~= self.UnloadingGroupID then
    self.LoadingGroupID = self.UnloadingGroupID
    self.IsUnload = true
  end
  if -1 == self.LoadingGroupID then
    if self.TravelToMapID == nil then
      self.TravelToMapID = -1
    end
    _SP.Logger.LogWarn("[UMG_Common_LoadingWidget] LoadingGroupID is -1, Mapid is" .. self.TravelToMapID)
    return
  end
  if 111 == self.LoadingGroupID then
    self.IsAllBlack = true
    self:SetLoadingUIStyle((_SP.DataManager.DataEnumTypeConfig.LoadingUIStyle or {None = 2}).None)
    return
  end
  local LoadingGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LoadingGroupConfig)
  if LoadingGroupTable then
    local TargetDataRow, DefaultDataRow, MinDataRowID
    for k, v in pairs(LoadingGroupTable) do
      if v.LoadingGroupID == self.LoadingGroupID and (self.IsUnload == true and (v.LoadingType == _SP.DataManager.DataEnumTypeConfig.LoadingType.Unload or v.LoadingType == _SP.DataManager.DataEnumTypeConfig.LoadingType.All) or self.IsUnload == false and (v.LoadingType == _SP.DataManager.DataEnumTypeConfig.LoadingType.Load or v.LoadingType == _SP.DataManager.DataEnumTypeConfig.LoadingType.All or nil == v.LoadingType)) then
        if nil == MinDataRowID or MinDataRowID > v.ID then
          MinDataRowID = v.ID
        end
        if 1 == v.Default then
          DefaultDataRow = v
        end
        local TODs = v.TODs
        if TODs then
          for i = 1, #TODs do
            if TODs[i] == self.TOD then
              TargetDataRow = v
              break
            end
          end
          if nil ~= TargetDataRow then
            break
          end
        end
      end
    end
    if nil == TargetDataRow then
      if nil == DefaultDataRow then
        if nil == MinDataRowID then
          _SP.Logger.LogWarn("[UMG_Common_LoadingWidget] MinDataRowID is nil")
        else
          TargetDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_LoadingGroupConfig, MinDataRowID)
        end
      else
        TargetDataRow = DefaultDataRow
      end
    end
    if nil == TargetDataRow then
      _SP.Logger.LogWarn("[UMG_Common_LoadingWidget] TargetDataRow is nil")
      return
    end
    self.LoadingDataRowID = TargetDataRow.ID
    self:SetLoadingUIStyle(TargetDataRow.UIStyle)
    self:InitLoadingVideo(TargetDataRow.VideoID)
    local ImageIDs = TargetDataRow.ImageIDs or {}
    for i = 1, #ImageIDs do
      local ImageInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_LoadingImageConfig, ImageIDs[i])
      local ImageInfo_Copy = {}
      _SP.DeepCopyTable(ImageInfo, ImageInfo_Copy)
      self.ImageInfos[#self.ImageInfos + 1] = ImageInfo_Copy
      self.ImageHandlers[#self.ImageHandlers + 1] = _SP.LoadManager:AsyncLoadAsset(ImageInfo_Copy.LoadingImagePath, self, self.OnLoadIamgeFinished, {
        i,
        self.LoadingSessionID
      }, "UIManager")
    end
    local TextIDs = TargetDataRow.TextIDs or {}
    for i = 1, #TextIDs do
      local ImageInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_LoadingTipsInfoConfig, tonumber(TextIDs[i]))
      local ImageInfo_Copy = {}
      _SP.DeepCopyTable(ImageInfo, ImageInfo_Copy)
      self.TextInfos[#self.TextInfos + 1] = ImageInfo_Copy
    end
    self:RefreshLoadingVideoVisibility()
  end
end

function UMG_Common_LoadingWidget:OnLoadIamgeFinished(DelegateID, TargetTexture, Index, SessionID, ErrorCode)
  if not self.IsLoadingActive or SessionID ~= self.LoadingSessionID then
    return
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UMG_Common_LoadingWidget:OnLoadIamgeFinished load failed, DelegateID=%s, Index=%s, ErrorCode=%s", tostring(DelegateID), tostring(Index), tostring(ErrorCode))
    return
  end
  if nil == TargetTexture then
    _SP.Logger.LogError("UMG_Common_LoadingWidget:OnLoadIamgeFinished TargetTexture is nil, DelegateID=%s, Index=%s", tostring(DelegateID), tostring(Index))
    return
  end
  if self.ImageInfos[Index] then
    self.ImageInfos[Index].Texture = TargetTexture
  end
end

function UMG_Common_LoadingWidget:GetLoadingGroupID()
  local TargetMapID = self.TravelToMapID or 0
  local MapValueString = tostring(self.TravelToMapID) or ""
  local SubCount = math.ceil(#MapValueString / 3)
  local MapLoadingConfig
  if SubCount <= 0 then
  else
    for i = 1, SubCount do
      local TrySubCount = SubCount - i + 1
      local SubString = string.sub(MapValueString, 1, TrySubCount * 3) or ""
      MapLoadingConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MapDataTable, math.floor(tonumber(SubString) or 0))
      if nil ~= MapLoadingConfig then
        break
      end
    end
  end
  local RetID = -1
  if nil ~= MapLoadingConfig then
    RetID = MapLoadingConfig.LoadingGroupID or -1
  end
  return RetID
end

function UMG_Common_LoadingWidget:GetUnloadGroupID()
  local MapValueString = tostring(self.CurMapID) or ""
  local SubCount = math.ceil(#MapValueString / 3)
  local MapLoadingConfig
  if SubCount <= 0 then
  else
    for i = 1, SubCount do
      local TrySubCount = SubCount - i + 1
      local SubString = string.sub(MapValueString, 1, TrySubCount * 3) or ""
      MapLoadingConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MapDataTable, math.floor(tonumber(SubString) or 0))
      if nil ~= MapLoadingConfig then
        break
      end
    end
  end
  local RetID = -1
  if nil ~= MapLoadingConfig then
    local GroupID = MapLoadingConfig.LoadingGroupID or -1
    local LoadingGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LoadingGroupConfig)
    if LoadingGroupTable then
      for k, v in pairs(LoadingGroupTable) do
        if v.LoadingGroupID == GroupID and (v.LoadingType == _SP.DataManager.DataEnumTypeConfig.LoadingType.Unload or v.LoadingType == _SP.DataManager.DataEnumTypeConfig.LoadingType.All) then
          return GroupID
        end
      end
    end
  end
  return RetID
end

function UMG_Common_LoadingWidget:HideLoading()
  self:PlayOutAnimationOver()
end

function UMG_Common_LoadingWidget:PlayOutAnimationOver()
  _SP.Logger.Log("FrameNumber:" .. UE.USPGameLuaFunctionLibrary.FrameNumber() .. "Scenario HideLoading")
  self:CleanupLoadingResources()
  self:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function UMG_Common_LoadingWidget:Destruct()
  self:CleanupLoadingResources()
end

function UMG_Common_LoadingWidget:CleanupLoadingResources()
  self.IsLoadingActive = false
  self.LoadingStartPercent = nil
  self.LoadingSessionID = (self.LoadingSessionID or 0) + 1
  self.BackgroundMode = "Hidden"
  self:StopLoadingVideo()
  self:UnregisterLanguageTableListener()
  if nil ~= self.LoadingPercentCollector then
    self.LoadingPercentCollector:OnUnInitialize()
    self.LoadingPercentCollector.LoadingInfoCallback:UnBind()
    self.LoadingPercentCollector = nil
  end
  if self.Image_LoadingBG_1 then
    self.Image_LoadingBG_1:SetBrushFromTexture(nil)
  end
  if self.Image_LoadingBG then
    self.Image_LoadingBG:SetBrushFromTexture(nil)
  end
  for i = 1, #(self.ImageHandlers or {}) do
    _SP.LoadManager:ReleaseLoadHandle(self.ImageHandlers[i])
  end
  self.ImageHandlers = {}
  self.ImageInfos = {}
  self.ImageInfos_Copy = {}
  self.TextInfos = {}
  self.TextInfos_Copy = {}
  self.LoadingVideoID = nil
  self.LoadingVideoPath = nil
  self.LoadingDataRowID = nil
  self.IsVideoLoading = false
  self.LoadingUIStyle = nil
  self.HideLoadingPlayerUI = false
  self.CurrentImageIndex = -1
  self.CurrentImageTimer = -1
  self.CurrentShopTipIndex = -1
  self.CurrentShopTipTimer = -1
  self.IsAllBlack = false
end

function UMG_Common_LoadingWidget:RefreshLoadingInfo(LoadingInfo, DeltaTime)
  self.LoadingStayTime = self.LoadingStayTime + DeltaTime
  if self.EnableShowTopLeftText == nil then
    self.EnableShowTopLeftText = _SP.CPPUtil.GetIniInfo("GMDebug.ini", "DebugPanel", "EnableTopLeftText") == "True"
  end
  if not self.EnableShowTopLeftText then
    self.TextBlock_ModuleName:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.TextBlock_LevelName:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.TextBlock_WaitingList:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.TextBlock_LoadingState:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if nil ~= LoadingInfo.SwitchToModule then
    self.TextBlock_ModuleName:SetText("TargetModule : " .. tostring(LoadingInfo.SwitchToModule))
    self.TextBlock_ModuleName:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.TextBlock_ModuleName:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if nil ~= LoadingInfo.SwitchToMainLevel then
    self.TextBlock_LevelName:SetText("LevelName : " .. tostring(LoadingInfo.SwitchToMainLevel) .. [[

TargetMapID : ]] .. tostring(self.TravelToMapID))
    self.TextBlock_LevelName:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.TextBlock_LevelName:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if nil ~= LoadingInfo.WaitingList then
    local WaitingList = LoadingInfo.WaitingList
    local str = ""
    for key, value in pairs(WaitingList.WaitingItemList) do
      str = str .. key .. "\n"
      if "LuaEventCenter" == key then
        local LuaEventCenter = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.ULuaEventCenter.StaticClass())
        if nil ~= LuaEventCenter then
          local CPPWaitingList = LuaEventCenter.WaitingList
          local CPPWaitingInfo = CPPWaitingList.WaitingList
          for infostr, _ in pairs(CPPWaitingInfo) do
            str = str .. "  " .. tostring(infostr)
          end
        end
      end
    end
    if LoadingInfo.CurrentState == UE.ESPGameMainLevelSwitchState.ConstructMainModule or LoadingInfo.CurrentState == UE.ESPGameMainLevelSwitchState.InitializeMainModule or LoadingInfo.CurrentState == UE.ESPGameMainLevelSwitchState.OnInitNetworkData then
      local CurrentModule = _SP.ModuleManager.CurrentModule
      if nil ~= CurrentModule then
        str = str .. CurrentModule.WaitingList_ConstructSubModule:ToString()
        str = str .. CurrentModule.WaitingList_SubModuleInitialize:ToString()
        str = str .. CurrentModule.WaitingList_OnActiveSubModule:ToString()
        str = str .. CurrentModule.WaitingList_InitializeSubModuleNetworkData:ToString()
        local TaskSubModuleKey = "Module/CommonSubModule/SubModule_TaskSystem/SM_Common_TaskSystemTaskInfoSystem"
        if CurrentModule.WaitingList_SubModuleInitialize:CheckIsHaveKey(TaskSubModuleKey) then
          local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
          if nil ~= TaskSystem and nil ~= TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
            str = str .. TaskSystem:GetSubModuleSystem("TaskInfoSystem"):FormatCurrentLoadingActionInfo() .. "\n"
          end
        elseif CurrentModule.WaitingList_ConstructSubModule:CheckIsHaveKey(TaskSubModuleKey) then
          local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
          if nil ~= TaskSystem and nil ~= TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
            str = str .. TaskSystem:GetSubModuleSystem("TaskInfoSystem"):FormatCurrentLoadingActionInfo() .. "\n"
          end
        elseif CurrentModule.WaitingList_InitializeSubModuleNetworkData:CheckIsHaveKey(TaskSubModuleKey) then
          local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
          if nil ~= TaskSystem and nil ~= TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
            str = str .. TaskSystem:GetSubModuleSystem("TaskInfoSystem"):FormatCurrentLoadingActionInfo() .. "\n"
          end
        end
      end
    end
    str = str .. "\n" .. " LoadingStayTime : " .. string.format("%.2f s", self.LoadingStayTime)
    self.TextBlock_WaitingList:SetText("WaitingList : " .. tostring(str))
    self.TextBlock_WaitingList:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.TextBlock_WaitingList:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if nil ~= LoadingInfo.CurrentState then
    self.TextBlock_LoadingState:SetText("CurrentLoadingState : " .. tostring(UE.ESPGameMainLevelSwitchState:GetNameByValue(LoadingInfo.CurrentState)))
    self.TextBlock_LoadingState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.TextBlock_LoadingState:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function UMG_Common_LoadingWidget:RefreshLoading(LoadingInfo, percent, DeltaTime)
  if not self.IsLoadingActive then
    return
  end
  self.TextBlock_ModuleName:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.TextBlock_LevelName:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.TextBlock_WaitingList:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.TextBlock_LoadingState:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.IsAllBlack == true then
    self.Image_Black:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    return
  else
    self.Image_Black:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if not self.HideLoadingPlayerUI and #self.TextInfos >= 1 then
    self:CheckRefreshLoadingTips(DeltaTime)
  end
  if #self.ImageInfos >= 1 then
    self:CheckRefreshLoadingImages(DeltaTime)
  end
  percent = percent or 1
  if self.LoadingStartPercent > 0 then
    percent = math.floor(math.max(self.LoadingStartPercent, percent))
  end
  if not self.HideLoadingPlayerUI then
    self.TextBlock_Percent_Style2_1:SetText(tostring(percent) .. "%")
  end
end

function UMG_Common_LoadingWidget:CheckRefreshLoadingTips(DeltaTime)
  if self.CurrentShopTipIndex < 0 then
    self:RefreshLoadingTips()
    return
  end
  if 1 == #self.TextInfos then
    return
  end
  self.CurrentShopTipTimer = self.CurrentShopTipTimer - DeltaTime
  if self.CurrentShopTipTimer <= 0 then
    self:RefreshLoadingTips()
    self.AccTextShowTime = 0
  end
end

function UMG_Common_LoadingWidget:CheckRefreshLoadingImages(DeltaTime)
  if self.CurrentImageIndex < 0 then
    self:RefreshLoadingImages()
    return
  end
  if 1 == #self.ImageInfos then
    return
  end
  self.CurrentImageTimer = self.CurrentImageTimer - DeltaTime
  if self.CurrentImageTimer <= 0 then
    self:RefreshLoadingImages()
    self.AccImageShowTime = 0
  end
end

function UMG_Common_LoadingWidget:RefreshLoadingImages()
  if self.ImageInfos then
    if 0 == #self.ImageInfos_Copy then
      _SP.DeepCopyTable(self.ImageInfos, self.ImageInfos_Copy)
    end
    if self.CurrentImageIndex >= 0 and self.ImageInfos_Copy[self.CurrentImageIndex] then
      self.RandomCount = self.RandomCount + 1
      if self.RandomCount >= #self.ImageInfos_Copy then
        for i = 1, #self.ImageInfos_Copy do
          self.ImageInfos_Copy[i].Weight = self.ImageInfos[i].Weight
        end
        self.RandomCount = 1
      end
      self.ImageInfos_Copy[self.CurrentImageIndex].Weight = 0
    end
    local TotalWeight = 0
    for i, v in ipairs(self.ImageInfos_Copy) do
      TotalWeight = TotalWeight + v.Weight
    end
    local Rand = _SP.Random(1, TotalWeight)
    local Current = 0
    local SelectIndex = 1
    for i, v in ipairs(self.ImageInfos_Copy) do
      Current = Current + v.Weight
      if Rand <= Current then
        SelectIndex = i
        break
      end
    end
    if self.CurrentImageIndex < 0 then
      self.Image_LoadingBG:SetRenderOpacity(0)
      self.Image_LoadingBG_1:SetRenderOpacity(1)
    else
      self.Image_LoadingBG:SetBrushFromTexture(self.Image_LoadingBG_1.Brush.ResourceObject, false)
      self:PlayAnimation(self.Loading_Switch)
    end
    self.CurrentImageTimer = (self.ImageInfos[SelectIndex].StayTime or 3000) / 1000
    if self.ImageInfos[SelectIndex].Texture then
      self.Image_LoadingBG_1:SetBrushFromTexture(self.ImageInfos[SelectIndex].Texture, false)
    else
      local DelID, AssetObject = _SP.LoadManager:SyncLoadAsset(self.ImageInfos[SelectIndex].LoadingImagePath, "UIManager")
      self.ImageHandlers[#self.ImageHandlers + 1] = DelID
      self.ImageInfos[SelectIndex].Texture = AssetObject
      self.Image_LoadingBG_1:SetBrushFromTexture(AssetObject, false)
    end
    self.CurrentImageIndex = SelectIndex
  end
end

function UMG_Common_LoadingWidget:GetLoadingTipTransData(TransIndex)
  local TransText = ""
  if _SP.MultiLanguageManager.LanguageTable then
    TransText = _SP.MultiLanguageManager:GetTransData(TransIndex, _SP.MultiLanguageManager.LanguageTable, true, true)
  else
    TransText = _SP.MultiLanguageManager:GetLanguageTransData(TransIndex)
  end
  return _SP.RichTextUtil.TryRichTextConversation(TransText)
end

function UMG_Common_LoadingWidget:RegisterLanguageTableListener()
  self:UnregisterLanguageTableListener()
  if _SP.MultiLanguageManager.IsLoginState() and _SP.MultiLanguageManager.LanguageTable == nil then
    self.AllPakMountedBindID = _SP.VersionUpdateManager:RegisterOnAllPakMounted(self, self.OnLanguageTableReady)
  end
end

function UMG_Common_LoadingWidget:UnregisterLanguageTableListener()
  if self.AllPakMountedBindID then
    _SP.VersionUpdateManager:UnregisterOnAllPakMounted(self.AllPakMountedBindID)
    self.AllPakMountedBindID = nil
  end
end

function UMG_Common_LoadingWidget:OnLanguageTableReady()
  self:UnregisterLanguageTableListener()
  if #self.TextInfos >= 1 and self.CurrentShopTipIndex >= 0 then
    local TipInfo = self.TextInfos[self.CurrentShopTipIndex]
    if TipInfo then
      self.TextBlock_LoadingTitle_1:SetText(self:GetLoadingTipTransData(TipInfo.InfoHead))
      self.TextBlock_LoadingText_1:SetText(self:GetLoadingTipTransData(TipInfo.InfoBody))
    end
  end
end

function UMG_Common_LoadingWidget:RefreshLoadingTips()
  if self.TextInfos ~= nil then
    if 0 == #self.TextInfos_Copy then
      _SP.DeepCopyTable(self.TextInfos, self.TextInfos_Copy)
      for i, v in ipairs(self.TextInfos_Copy) do
        v.Weight = 1
      end
    end
    if self.CurrentShopTipIndex >= 0 and self.TextInfos_Copy[self.CurrentShopTipIndex] then
      self.RandomTextCount = self.RandomTextCount + 1
      if self.RandomTextCount >= #self.TextInfos_Copy then
        for i = 1, #self.TextInfos_Copy do
          self.TextInfos_Copy[i].Weight = 1
        end
        self.RandomTextCount = 1
      end
      self.TextInfos_Copy[self.CurrentShopTipIndex].Weight = 0
    end
    local TotalWeight = 0
    for i, v in ipairs(self.TextInfos_Copy) do
      TotalWeight = TotalWeight + v.Weight
    end
    local Rand = _SP.Random(1, TotalWeight)
    local Current = 0
    local SelectIndex = 1
    for i, v in ipairs(self.TextInfos_Copy) do
      Current = Current + v.Weight
      if Rand <= Current then
        SelectIndex = i
        break
      end
    end
    local TipInfo = self.TextInfos[SelectIndex]
    if nil ~= TipInfo then
      if self.CurrentShopTipIndex < 0 then
        self.TextBlock_LoadingTitle:SetRenderOpacity(0)
        self.TextBlock_LoadingText:SetRenderOpacity(0)
        self.TextBlock_LoadingTitle_1:SetRenderOpacity(1)
        self.TextBlock_LoadingText_1:SetRenderOpacity(1)
      else
        self.TextBlock_LoadingTitle:SetText(self.TextBlock_LoadingTitle_1:GetText())
        self.TextBlock_LoadingText:SetText(self.TextBlock_LoadingText_1:GetText())
        self:PlayAnimation(self.Loading_Text_Switch)
      end
      self.TextBlock_LoadingTitle_1:SetText(self:GetLoadingTipTransData(TipInfo.InfoHead))
      self.TextBlock_LoadingText_1:SetText(self:GetLoadingTipTransData(TipInfo.InfoBody))
      self.CurrentShopTipTimer = tonumber(TipInfo.StayTime or 3000) / 1000
      self.CurrentShopTipIndex = SelectIndex
    end
  end
end

return UMG_Common_LoadingWidget
