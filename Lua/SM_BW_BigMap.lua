local SM_BW_BigMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_BigMap.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/SMC_BW_BigMap"):New()
SM_BW_BigMap.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/SL_BW_BigMap"):New()

function SM_BW_BigMap:OnConstruct(MainModuleConfig, WaitingList)
  self.bMapConfigException = nil
end

function SM_BW_BigMap:OnSystemFunctionConstruct(Params, WaitingList)
  local MapModule = self:GetOtherSubModule("MapSubModule")
  if MapModule then
    MapModule.Delegate_BigMapPrepareData:Broadcast(WaitingList)
  end
  local SwitcherParams = Params.ActiveParams
  if SwitcherParams.SystemJump then
    self:HandleSystemJump(SwitcherParams.SystemJump, WaitingList)
  elseif SwitcherParams.GoTrack then
    self:HandleGoTrack(SwitcherParams.GoTrack, WaitingList)
  end
end

function SM_BW_BigMap:HandleSystemJump(SystemJump, WaitingList)
  local IntArgs = SystemJump and SystemJump.IntArgs or nil
  if not IntArgs then
    return
  end
  self.JumpWorldID = IntArgs[1]
  self.JumpTagType = IntArgs[2]
  self.JumpTagID = IntArgs[3]
  self:PreloadSidePanel_Construct(WaitingList)
end

function SM_BW_BigMap:HandleGoTrack(GoTrackParams, WaitingList)
  local IntArgs = GoTrackParams and GoTrackParams.IntArgs or nil
  if not IntArgs then
    _SP.Logger.LogError("SM_BW_BigMap:HandleGoTrack failed, IntArgs is nil")
    return
  end
  local GoTrackType = IntArgs[1]
  if not IntArgs then
    _SP.Logger.LogError("SM_BW_BigMap:HandleGoTrack failed, GoTrackType is nil")
    return
  end
  local ParamList = {}
  for i = 2, #IntArgs do
    table.insert(ParamList, IntArgs[i])
  end
  local GoTrackModule = self:GetOtherSubModule("GoTrack")
  if not GoTrackModule then
    _SP.Logger.LogWarn("SM_BW_BigMap:HandleGoTrack failed to get GoTrackModule")
    return
  end
  _SP.Logger.LogWithGFrameNumber("SM_BW_BigMap:HandleGoTrack StartGoTrack, GoTrackType: %s, ParamList: [%s]", tostring(GoTrackType), table.concat(ParamList, ","))
  GoTrackModule:StartGoTrack(GoTrackType, ParamList, WaitingList)
  local MapUIModule = self:GetOtherSubModule("MapUISubModule")
  self.JumpWorldID, self.JumpTagType, self.JumpTagID = MapUIModule:GetPresetJumpTag()
  if self.JumpWorldID and self.JumpTagType and self.JumpTagID then
    MapUIModule:ClearPresetJumpTag()
    self:PreloadSidePanel_Construct(WaitingList)
  end
end

function SM_BW_BigMap:PreloadSidePanel_Construct(WaitingList)
  local SideMgr = self.SubSystems and self.SubSystems.BigMapSideMgr
  local BigMapSys = self.SubSystems and self.SubSystems.BigMap
  local TagType = self.JumpTagType
  if not TagType then
    return
  end
  if BigMapSys.InitMapTagTable then
    BigMapSys:InitMapTagTable()
  end
  if SideMgr.bLoading then
    return
  end
  local MapModule = self:GetOtherSubModule("MapSubModule")
  if not MapModule then
    return
  end
  local TagInfo = MapModule:GetTagData(self.JumpWorldID, TagType, self.JumpTagID)
  if not TagInfo then
    _SP.Logger.LogWarn("SM_BW_BigMap:PreloadSidePanel_Construct no TagInfo found, WorldID: %q, TagType: %q, TagID: %q", self.JumpWorldID, TagType, self.JumpTagID)
    return
  end
  if not BigMapSys:GetTipsTypeByTag(TagInfo) then
    return
  end
  local WaitHandle = WaitingList and WaitingList:RegisterWaitingList("BigMapPreloadSidePanel_Construct") or nil
  SideMgr:CreateSideWidgetByTag(TagInfo, self, self.OnPreloadSidePanelCreated_Construct, WaitHandle)
end

function SM_BW_BigMap:OnPreloadSidePanelCreated_Construct(ControllerID, TipsType, WaitHandle)
  if WaitHandle then
    WaitHandle:OnWaitingOver()
  end
end

function SM_BW_BigMap:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.BigMapPanel)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle:RegisterOnSystemFunctionUpdate(self, self.OnSystemFunctionUpdate)
    self.Handle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnload)
  end
end

function SM_BW_BigMap:OnUnInitialize()
  self.bMapConfigException = nil
  if nil ~= self.Handle then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
    self.Handle:UnRegisterOnSystemFunctionUpdate()
    self.Handle:UnRegisterOnSystemFunctionLoad()
    self.Handle:UnRegisterOnSystemFunctionUnLoad()
  end
end

function SM_BW_BigMap:NeedAutoTickSystem()
  return true
end

function SM_BW_BigMap:OpenBigMap()
  self:OpenWidget("UMG_BigMap_Main")
end

function SM_BW_BigMap:OpenRegionalExplorationBigMapTitle()
  self:OpenWidget("UMG_RegionalExploration_BigMap_Tittle")
end

function SM_BW_BigMap:CloseRegionalExplorationBigMapTitle()
  self:CloseWidget("UMG_RegionalExploration_BigMap_Tittle")
end

function SM_BW_BigMap:OnSubModuleActive(WaitingList)
end

function SM_BW_BigMap:OnSystemFunctionLoad(Params, WaitingList)
  if self.bMapConfigException then
    self.SwitcherHandle = Params.SwitcherHandle
    if self.SwitcherHandle then
      local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
      _SP.Logger.LogWithGFrameNumber("SM_BW_BigMap:OnSystemFunctionLoad MapConfigException, WorldID: %s", tostring(WorldRegionModule:GetCurrentWorldID()))
      self.SwitcherHandle:OnSystemExit("BigMapConfigException")
    end
    return
  end
  local BigMapSys = self.SubSystems.BigMap
  BigMapSys.BigMapActive:Broadcast(WaitingList)
end

function SM_BW_BigMap:OnSystemFunctionActive(Params)
  if self.bMapConfigException then
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    _SP.Logger.LogWithGFrameNumber("SM_BW_BigMap:OnSystemFunctionActive MapConfigException, WorldID: %s", tostring(WorldRegionModule:GetCurrentWorldID()))
    return
  end
  self.PrevSwitchingGroup = _SP.SystemFunctionController:GetAnotherSwitchingGroup("BigMapPanel")
  self.SwitcherHandle = Params.SwitcherHandle
  self:OpenBigMap()
end

function SM_BW_BigMap:OnSystemFunctionDeActive(Params)
  local ViewModel = self:GetViewModel()
  ViewModel:CloseWidget("UMG_BigMap_Main")
end

function SM_BW_BigMap:OnSystemFunctionUnload(Params)
end

function SM_BW_BigMap:OnSystemFunctionUpdate(Params)
  if not Params.ActiveParams then
    _SP.Logger.LogWarn("SM_BW_BigMap:OnSystemFunctionUpdate Param invalid, no ActiveParams found in Params")
    return
  end
  local SystemJump = Params.ActiveParams.SystemJump
  if not SystemJump then
    _SP.Logger.LogWarn("SM_BW_BigMap:OnSystemFunctionUpdate Param invalid, no SystemJump found in UpdateParams")
    return
  end
  local IntArgs = SystemJump.IntArgs
  if not IntArgs then
    _SP.Logger.LogWarn("SM_BW_BigMap:OnSystemFunctionUpdate Param invalid, no IntArgs found in SystemJump")
    return
  end
  self.JumpWorldID = IntArgs[1]
  self.JumpTagType = IntArgs[2]
  self.JumpTagID = IntArgs[3]
  if not (self.JumpWorldID and self.JumpTagType) or not self.JumpTagID then
    _SP.Logger.LogWarn("SM_BW_BigMap:OnSystemFunctionUpdate Param invalid, JumpWorldID, JumpTagType or JumpTagID is missing in IntArgs, IntArgs: %s", table.concat(IntArgs, ","))
    return
  end
  local BigMapSys = self.SubSystems.BigMap
  BigMapSys:TryJumpToTag(self.JumpWorldID, self.JumpTagType, self.JumpTagID)
end

function SM_BW_BigMap:OnSubModuleClear()
end

function SM_BW_BigMap:GetTagTipsType(TagType)
  local TagTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapTagTable)
  for _, v in pairs(TagTable) do
    if v.TagType == TagType then
      return v.TagTipsType
    end
  end
  return nil
end

function SM_BW_BigMap:CloseBigMap()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_BW_BigMap:SetJumpParams(WorldID, TagType, TagID)
  self.JumpWorldID = WorldID
  self.JumpTagType = TagType
  self.JumpTagID = TagID
end

return SM_BW_BigMap
