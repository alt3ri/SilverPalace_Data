local lt_GTH_GoTrackHandle = {}

function lt_GTH_GoTrackHandle:OnConstruct(GoTrackType, SubModuleConfig)
  self.GoTrackType = GoTrackType
  self.SubModuleConfig = SubModuleConfig
  self.GoTrackModule = _SP.ModuleManager:GetSubModule("GoTrack")
  self.GoTrackSystem = self.GoTrackModule:GetSubModuleSystem("GoTrack")
  self.NavigationModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  self.MapModule = _SP.ModuleManager:GetSubModule("MapSubModule")
  self.MapSystem = self.MapModule:GetSubModuleSystem("Map")
  self.MapUIModule = _SP.ModuleManager:GetSubModule("MapUISubModule")
  self.CurState = SubModuleConfig.HandleState.Wait
  self.CurExtraParam = nil
  self.TargetDataMap = {}
  self.TagNavTypeMap = {}
  self.PrepareOuterWaitingList = nil
  self.PrepareInnerWaitingList = nil
  self.Delegate_OnPreCheckCanTrack = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnPrepareTrackData = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnAssignTrackTarget = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnStartTrackTarget = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnCancelTrackTarget = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnEndGoTrack = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnAllTargetFinished = _SP.DeclarationUtil.LuaDelegate()
end

function lt_GTH_GoTrackHandle:GetTrackParam()
  return {}
end

function lt_GTH_GoTrackHandle:AddListenTrackType(TagType, NavType)
  self.TagNavTypeMap[TagType] = NavType
  self.GoTrackSystem:SetTagType2GoTrackType(TagType, self.GoTrackType)
  self.GoTrackSystem:SetTagType2NavType(TagType, NavType)
  self.NavigationModule:RegisterOnNavPointSetNotifyByNavType(NavType, self, self.OnSetTrackTarget)
  self.NavigationModule:RegisterOnNavPointRemoveNotifyByNavType(NavType, self, self.OnRemoveTrackTarget)
end

function lt_GTH_GoTrackHandle:ReleaseHandle()
  for _, NavType in pairs(self.TagNavTypeMap) do
    self.NavigationModule:UnRegisterOnNavPointSetNotifyByNavType(NavType)
    self.NavigationModule:UnRegisterOnNavPointRemoveNotifyByNavType(NavType)
  end
  self.Delegate_OnPreCheckCanTrack:UnBind()
  self.Delegate_OnPrepareTrackData:UnBind()
  self.Delegate_OnAssignTrackTarget:UnBind()
  self.Delegate_OnStartTrackTarget:UnBind()
  self.Delegate_OnCancelTrackTarget:UnBind()
  self.Delegate_OnEndGoTrack:UnBind()
  self.Delegate_OnAllTargetFinished:UnBind()
end

function lt_GTH_GoTrackHandle:LogTrack(Format, ...)
  local Message = string.format(Format, ...)
  _SP.Logger.LogWithGFrameNumber(string.format("%s, GoTrackType: %s", Message, self.GoTrackModule:GetGoTrackName(self.GoTrackType)))
end

function lt_GTH_GoTrackHandle:LogTrackError(Format, ...)
  local Message = string.format(Format, ...)
  _SP.Logger.LogError(string.format("%s, GoTrackType: %s", Message, self.GoTrackModule:GetGoTrackName(self.GoTrackType)))
end

function lt_GTH_GoTrackHandle:RegisterOnPreCheckCanTrack(LuaObject, Callback)
  if self.Delegate_OnPreCheckCanTrack:IsBinded() then
    self:LogTrackError("lt_GTH_GoTrackHandle:RegisterOnPreCheckCanTrack failed, Delegate_OnPreCheckCanTrack already binded")
    return
  end
  self.Delegate_OnPreCheckCanTrack:Bind(LuaObject, Callback)
end

function lt_GTH_GoTrackHandle:RegisterOnPrepareTrackData(LuaObject, Callback)
  if self.Delegate_OnPrepareTrackData:IsBinded() then
    self:LogTrackError("lt_GTH_GoTrackHandle:RegisterOnPrepareTrackData failed, Delegate_OnPrepareTrackData already binded")
    return
  end
  self.Delegate_OnPrepareTrackData:Bind(LuaObject, Callback)
end

function lt_GTH_GoTrackHandle:RegisterOnAssignTrackTarget(LuaObject, Callback)
  if self.Delegate_OnAssignTrackTarget:IsBinded() then
    self:LogTrackError("lt_GTH_GoTrackHandle:RegisterOnAssignTrackTarget failed, Delegate_OnAssignTrackTarget already binded")
    return
  end
  self.Delegate_OnAssignTrackTarget:Bind(LuaObject, Callback)
end

function lt_GTH_GoTrackHandle:RegisterOnStartTrackTarget(LuaObject, Callback)
  if self.Delegate_OnStartTrackTarget:IsBinded() then
    self:LogTrackError("lt_GTH_GoTrackHandle:RegisterOnStartTrackTarget failed, Delegate_OnStartTrackTarget already binded")
    return
  end
  self.Delegate_OnStartTrackTarget:Bind(LuaObject, Callback)
end

function lt_GTH_GoTrackHandle:RegisterOnCancelTrackTarget(LuaObject, Callback)
  if self.Delegate_OnCancelTrackTarget:IsBinded() then
    self:LogTrackError("lt_GTH_GoTrackHandle:RegisterOnCancelTrackTarget failed, Delegate_OnCancelTrackTarget already binded")
    return
  end
  self.Delegate_OnCancelTrackTarget:Bind(LuaObject, Callback)
end

function lt_GTH_GoTrackHandle:RegisterOnEndGoTrack(LuaObject, Callback)
  if self.Delegate_OnEndGoTrack:IsBinded() then
    self:LogTrackError("lt_GTH_GoTrackHandle:RegisterOnEndGoTrack failed, Delegate_OnEndGoTrack already binded")
    return
  end
  self.Delegate_OnEndGoTrack:Bind(LuaObject, Callback)
end

function lt_GTH_GoTrackHandle:RegisterOnAllTargetFinished(LuaObject, Callback)
  if self.Delegate_OnAllTargetFinished:IsBinded() then
    self:LogTrackError("lt_GTH_GoTrackHandle:RegisterOnAllTargetFinished failed, Delegate_OnAllTargetFinished already binded")
    return
  end
  self.Delegate_OnAllTargetFinished:Bind(LuaObject, Callback)
end

function lt_GTH_GoTrackHandle:SetTrackTarget(TrackParam)
  if not TrackParam or not TrackParam.TargetID then
    self:LogTrackError("lt_GTH_GoTrackHandle:SetTrackTarget failed, TrackParam or TrackParam.TargetID is nil")
    return
  end
  if not self.TargetDataMap[TrackParam.MapTagType] then
    self.TargetDataMap[TrackParam.MapTagType] = {}
  end
  self.TargetDataMap[TrackParam.MapTagType][TrackParam.TargetID] = TrackParam
  if 0 ~= TrackParam.MapTagType then
    local TagParam = self.MapModule:GetTagParam()
    TagParam.IconID = TrackParam.IconID
    TagParam.LocationX = TrackParam.LocationX
    TagParam.LocationY = TrackParam.LocationY
    TagParam.LocationZ = TrackParam.LocationZ
    TagParam.SubRegionID = TrackParam.SubRegionID
    if TrackParam.NavRange then
      TagParam.SizeX = TrackParam.NavRange
      TagParam.SizeY = TrackParam.NavRange
      TagParam.bNeedShowRange = true
      if TrackParam.bShowRangeNoDisLimit then
        TagParam.RangeShowDistance = -1
      end
    end
    if self.MapSystem:IsInBigMap() then
      TagParam.bUpdateInWhitelist = true
    end
    self.MapModule:SetTagData(TrackParam.WorldID, TrackParam.MapTagType, TrackParam.TargetID, TagParam)
  end
end

function lt_GTH_GoTrackHandle:RemoveTrackTarget(MapTagType, TargetID)
  if not MapTagType then
    self:LogTrackError("lt_GTH_GoTrackHandle:RemoveTrackTarget failed, MapTagType is nil")
    return
  end
  if not TargetID then
    self:LogTrackError("lt_GTH_GoTrackHandle:RemoveTrackTarget failed, TargetID is nil")
    return
  end
  if not self.TargetDataMap[MapTagType] or not self.TargetDataMap[MapTagType][TargetID] then
    return
  end
  self:RemoveNavPointForTarget(MapTagType, TargetID)
  local Data = self.TargetDataMap[MapTagType][TargetID]
  if 0 ~= MapTagType then
    self.MapModule:RemoveTagData(Data.WorldID, MapTagType, TargetID, true)
  end
  self.TargetDataMap[MapTagType][TargetID] = nil
end

function lt_GTH_GoTrackHandle:FinishTarget(MapTagType, TargetID)
  local IsCurTrackTargetID = false
  local NavType = self.TagNavTypeMap[MapTagType]
  if NavType then
    IsCurTrackTargetID = self.NavigationModule:IsInNavigation(NavType, TargetID)
  end
  self:RemoveTrackTarget(MapTagType, TargetID)
  if IsCurTrackTargetID then
    self:CallAssignTrackTarget(MapTagType)
  end
end

function lt_GTH_GoTrackHandle:GetCurState()
  return self.CurState
end

function lt_GTH_GoTrackHandle:CalcNearestTargetToPlayer(MapTagType)
  local NearestTargetID, NearestDistanceSqr
  for TargetID, Data in pairs(self.TargetDataMap[MapTagType] or {}) do
    local DistanceSqr = self.NavigationModule:GetTargetDistanceSquareToPlayer(Data.LocationX, Data.LocationY, Data.LocationZ)
    if not NearestDistanceSqr or NearestDistanceSqr > DistanceSqr then
      NearestDistanceSqr = DistanceSqr
      NearestTargetID = TargetID
    end
  end
  return NearestTargetID
end

function lt_GTH_GoTrackHandle:CallPreCheckCanTrack(ExtraParam)
  local PreCheckContext = {bCanTrack = true, ExtraParam = ExtraParam}
  self.Delegate_OnPreCheckCanTrack:ExecuteIfBind(PreCheckContext)
  return PreCheckContext.bCanTrack
end

function lt_GTH_GoTrackHandle:StartGoTrack(ExtraParam, WaitingList)
  if not self:CallPreCheckCanTrack(ExtraParam) then
    self:LogTrack("lt_GTH_GoTrackHandle:StartGoTrack, block start, PreCheckCanTrack failed")
    return false
  end
  if self.CurState == self.SubModuleConfig.HandleState.Prepare then
    self:LogTrack("lt_GTH_GoTrackHandle:StartGoTrack, block start, current in Prepare state")
    return false
  end
  if self.CurState == self.SubModuleConfig.HandleState.Start then
    if _SP.SPUtil.TableIsSame(ExtraParam or {}, self.CurExtraParam or {}) then
      self:LogTrack("lt_GTH_GoTrackHandle:StartGoTrack, current in Start state, AssignTrackTarget")
      self:CallAssignTrackTarget()
      return false
    end
    self:LogTrack("lt_GTH_GoTrackHandle:StartGoTrack, different ExtraParam, stop and restart")
    self.GoTrackSystem:StopGoTrack(self.GoTrackType)
  end
  self.GoTrackSystem:HandleGoTrackMutex(self.GoTrackType)
  self.CurState = self.SubModuleConfig.HandleState.Prepare
  self.CurExtraParam = ExtraParam
  self:LogTrack("lt_GTH_GoTrackHandle:StartGoTrack")
  local PrepareContext = self.SubModuleConfig.GoTrackPrepareContextClass.New(ExtraParam)
  self.PrepareOuterWaitingList = WaitingList
  self.PrepareInnerWaitingList = _SP.DeclarationUtil.WaitingList("PrepareGoTrack")
  self.Delegate_OnPrepareTrackData:ExecuteIfBind(PrepareContext, self.PrepareInnerWaitingList)
  if self.PrepareInnerWaitingList and not self.PrepareInnerWaitingList:CheckWaitingListIsEmpty() then
    if self.PrepareOuterWaitingList then
      self.OutWaitHandle = self.PrepareOuterWaitingList:RegisterWaitingList(string.format("PrepareGoTrack_%s", self.GoTrackModule:GetGoTrackName(self.GoTrackType)))
    end
    return true
  end
  self.PrepareOuterWaitingList = nil
  self.PrepareInnerWaitingList = nil
  self:CallAssignTrackTarget()
  return true
end

function lt_GTH_GoTrackHandle:StopGoTrack()
  self:CallEndGoTrack()
end

function lt_GTH_GoTrackHandle:OnTick(DeltaTime)
  if self.PrepareInnerWaitingList and self.PrepareInnerWaitingList:CheckWaitingListIsEmpty() then
    self.PrepareInnerWaitingList = nil
    self:LogTrack("lt_GTH_GoTrackHandle:OnTick, CallAssignTrackTarget")
    self:CallAssignTrackTarget()
    if self.OutWaitHandle then
      self.OutWaitHandle:OnWaitingOver()
      self.OutWaitHandle = nil
    end
  end
end

function lt_GTH_GoTrackHandle:CallAssignTrackTarget(LastFinishedTagType)
  self:LogTrack("lt_GTH_GoTrackHandle:CallAssignTrackTarget, LastFinishedTagType: %s", tostring(LastFinishedTagType))
  self.CurState = self.SubModuleConfig.HandleState.Start
  local AssignContext = self.SubModuleConfig.GoTrackAssignContextClass.New()
  self.Delegate_OnAssignTrackTarget:Execute(AssignContext, LastFinishedTagType)
  for MapTagType, AssignTargetIDList in pairs(AssignContext.AssignTargetIDMap) do
    if not AssignTargetIDList or AssignTargetIDList[1] then
    end
  end
  if self:CheckAndCallAllTargetFinished() then
    return
  end
  if _SP.SystemFunctionController:IsGroupSwitching("BigMapPanel") then
    local JumpMapTagType = LastFinishedTagType
    local JumpTargetIDList = JumpMapTagType and AssignContext.AssignTargetIDMap[JumpMapTagType]
    if not JumpTargetIDList or not JumpTargetIDList[1] then
      JumpMapTagType, JumpTargetIDList = next(AssignContext.AssignTargetIDMap)
    end
    local FirstTargetID = JumpTargetIDList and JumpTargetIDList[1]
    if not FirstTargetID then
      return
    elseif not self.TargetDataMap[JumpMapTagType] or not self.TargetDataMap[JumpMapTagType][FirstTargetID] then
      self:LogTrackError("lt_GTH_GoTrackHandle:CallAssignTrackTarget failed, TargetDataMap not found, MapTagType: %s, TargetID: %s", tostring(JumpMapTagType), tostring(FirstTargetID))
    else
      local Data = self.TargetDataMap[JumpMapTagType][FirstTargetID]
      if self.MapUIModule then
        self.MapUIModule:SetPresetJumpTag(Data.WorldID, Data.MapTagType, Data.TargetID)
      else
        self:LogTrackError("lt_GTH_GoTrackHandle:CallAssignTrackTarget failed, MapUIModule not found")
      end
    end
    return
  end
  for MapTagType, AssignTargetIDList in pairs(AssignContext.AssignTargetIDMap) do
    for _, TargetID in ipairs(AssignTargetIDList) do
      self:SetNavPointForTarget(MapTagType, TargetID)
    end
  end
end

function lt_GTH_GoTrackHandle:SetNavPointForTarget(MapTagType, TargetID)
  if not self.TargetDataMap[MapTagType] or not self.TargetDataMap[MapTagType][TargetID] then
    self:LogTrackError("lt_GTH_GoTrackHandle:SetNavPointForTarget failed, TargetDataMap not found, MapTagType: %s, TargetID: %s", tostring(MapTagType), tostring(TargetID))
    return
  end
  local Data = self.TargetDataMap[MapTagType][TargetID]
  local NavParam = self.NavigationModule:GetNavParam()
  NavParam.WorldID = Data.WorldID
  NavParam.LocationX = Data.LocationX
  NavParam.LocationY = Data.LocationY
  NavParam.LocationZ = Data.LocationZ
  NavParam.IconPath = self.MapUIModule:GetIconPath(Data.IconID)
  NavParam.NavRange = Data.NavRange
  if Data.bShowRangeNoDisLimit then
    NavParam.NavRangeShowDistance = -1
  end
  NavParam.bAutoExitNav = false
  local TagPair = self.NavigationModule:GetTrackTagPair()
  TagPair.TrackType = _SP.DataManager.DataEnumTypeConfig.MapTrackType.NPC
  TagPair.MapID = Data.WorldID
  TagPair.TagType = Data.MapTagType
  TagPair.TagID = Data.TargetID
  self.NavigationModule:SetNavigationPoint(Data.NavType, TargetID, NavParam, TagPair)
end

function lt_GTH_GoTrackHandle:OnSetTrackTarget(NavType, TargetID)
  self.Delegate_OnStartTrackTarget:ExecuteIfBind(NavType, TargetID)
end

function lt_GTH_GoTrackHandle:OnRemoveTrackTarget(NavType, TargetID)
  self.Delegate_OnCancelTrackTarget:ExecuteIfBind(NavType, TargetID)
end

function lt_GTH_GoTrackHandle:RemoveNavPointForTarget(MapTagType, TargetID)
  if not self.TargetDataMap[MapTagType] or not self.TargetDataMap[MapTagType][TargetID] then
    return
  end
  local NavType = self.TagNavTypeMap[MapTagType]
  if NavType then
    self.NavigationModule:RemoveNavigationPoint(NavType, TargetID)
  end
end

function lt_GTH_GoTrackHandle:CallEndGoTrack()
  self.CurState = self.SubModuleConfig.HandleState.Wait
  self.CurExtraParam = nil
  self:LogTrack("lt_GTH_GoTrackHandle:CallEndGoTrack, remove all targets")
  for MapTagType, TargetMap in pairs(self.TargetDataMap) do
    for TargetID, _ in pairs(TargetMap) do
      self:RemoveTrackTarget(MapTagType, TargetID)
    end
  end
  self.Delegate_OnEndGoTrack:ExecuteIfBind()
end

function lt_GTH_GoTrackHandle:CheckAndCallAllTargetFinished()
  for _, TargetMap in pairs(self.TargetDataMap) do
    if next(TargetMap) then
      return false
    end
  end
  self:LogTrack("lt_GTH_GoTrackHandle:FinishTarget, All targets finished")
  self.Delegate_OnAllTargetFinished:ExecuteIfBind()
  self.GoTrackSystem:StopGoTrack(self.GoTrackType)
  return true
end

return lt_GTH_GoTrackHandle
