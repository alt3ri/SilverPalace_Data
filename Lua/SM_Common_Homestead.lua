local SM_Common_Homestead = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Homestead.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Homestead/SMC_Common_Homestead"):New()
SM_Common_Homestead.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Homestead/SL_Common_Homestead"):New()

function SM_Common_Homestead:OnConstruct(MainModuleConfig)
  self.HomesteadHandbookSystem = self:GetSubModuleSystem("HomesteadHandbook")
  self.HomesteadButlerSubModule = self:GetOtherSubModule("HomesteadButler")
  if self.HomesteadButlerSubModule then
    self.HomesteadButlerSystem = self.HomesteadButlerSubModule:GetSubModuleSystem("HomesteadButler")
  end
  self.HomesteadGuestSystem = self:GetSubModuleSystem("HomesteadGuest")
  self.HomesteadFurnitureUsage = self:GetSubModuleSystem("HomesteadFurnitureUsage")
  self.HomesteadData = self:GetSubModuleSystem("HomesteadData")
  self.HomesteadCamera = self:GetSubModuleSystem("HomesteadCamera")
  self._FurniturePreview = nil
  self._PendingFurniturePreview = nil
  self._bFurnitureRuntimeEditState = false
  self._bFurniturePreviewCameraOwned = false
  if self.HomesteadCamera ~= nil then
    self._FurnitureCameraFinishedBindID = self:RegisterCameraMoveFinishedDelegate(self, self._OnFurnitureCameraMoveFinished)
  end
  self.FurniturePreviewChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FurnitureInventoryChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FurnitureUnreadChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HomesteadData:RegisterFurnitureInventoryChangedDelegate(self, self._OnFurnitureInventoryChanged)
  self._FurnitureUnreadDataBindID = self.HomesteadData:RegisterFurnitureUnreadChangedDelegate(self, self._OnFurnitureUnreadChanged)
end

function SM_Common_Homestead:OnInitialize(MainModuleConfig)
  local HomeDecorationSubModule = self:_GetHomeDecorationModule()
  if HomeDecorationSubModule and HomeDecorationSubModule.OnLoadStateChanged then
    self._HomeDecorationLoadStateChangedBindID = HomeDecorationSubModule.OnLoadStateChanged:Register(self, self._OnHomeDecorationLoadStateChanged)
  end
  self.bPendingHomeDecorationResidentInit = true
  self:InitQuickWheelRedDotDynamicBind()
  self:RefreshFurnitureRedDot()
end

function SM_Common_Homestead:_OnFurnitureUnreadChanged()
  self:RefreshFurnitureRedDot()
  self.FurnitureUnreadChangedDelegate:Broadcast()
end

function SM_Common_Homestead:RefreshFurnitureRedDot()
  local HouseID = tonumber(self:GetCurrentInteriorHouseID())
  local UnreadIDs = self.HomesteadData:GetUnreadFurnitureIDSet()
  local Matched = {}
  local Rooms = HouseID and self:GetHouseFurnitureRooms(HouseID) or nil
  local Snapshot = HouseID and self:GetHouseFurnitureSnapshot(HouseID) or nil
  if Rooms and Snapshot then
    for _, Room in ipairs(Rooms) do
      for _, Slot in ipairs(self:GetHouseFurnitureSlots(Room.AreaId) or {}) do
        for _, Candidate in ipairs(self:GetSlotFurnitureCandidates(Slot.SlotId) or {}) do
          if UnreadIDs[Candidate.FurnitureId] then
            Matched[Candidate.FurnitureId] = true
          end
        end
        if Snapshot.placements[Slot.SlotId] then
          for _, Group in ipairs(self:GetFurnitureAttachedCandidates(Slot.SlotId) or {}) do
            for _, Candidate in ipairs(Group.Candidates or {}) do
              if UnreadIDs[Candidate.FurnitureId] then
                Matched[Candidate.FurnitureId] = true
              end
            end
          end
        end
      end
    end
  end
  local RedDotUI = self:GetOtherSubModule("RedDotUI")
  local Enum = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_Furniture_New
  if RedDotUI and HouseID then
    RedDotUI:SetRedDotActive(Enum, HouseID, next(Matched) ~= nil, "Homestead furniture candidates")
  end
  self._CurrentHouseUnreadFurnitureIDs = Matched
end

function SM_Common_Homestead:IsFurnitureUnread(FurnitureID)
  return self._CurrentHouseUnreadFurnitureIDs ~= nil and self._CurrentHouseUnreadFurnitureIDs[tonumber(FurnitureID)] == true
end

function SM_Common_Homestead:MarkFurnitureRead(FurnitureID)
  if self.HomesteadData then
    self.HomesteadData:MarkFurnitureRead({FurnitureID})
  end
end

function SM_Common_Homestead:RegisterFurnitureUnreadChangedDelegate(lua_object, callback, ...)
  return self.FurnitureUnreadChangedDelegate:Register(lua_object, callback, ...)
end

function SM_Common_Homestead:UnRegisterFurnitureUnreadChangedDelegate(bind_id)
  self.FurnitureUnreadChangedDelegate:UnRegister(bind_id)
end

function SM_Common_Homestead:InitQuickWheelRedDotDynamicBind()
  local CurrentHouseID = self:GetCurrentInteriorHouseID()
  local QuickWheelSubModule = self:GetOtherSubModule("QuickWheelModule")
  if QuickWheelSubModule and QuickWheelSubModule.OverrideRedDotEnumDynamicID then
    QuickWheelSubModule:OverrideRedDotEnumDynamicID(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.HomesteadButler_SkillUnlockUpdateHouseEntry, {CurrentHouseID})
    QuickWheelSubModule:OverrideRedDotEnumDynamicID(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_Furniture_New, {CurrentHouseID})
  end
end

function SM_Common_Homestead:_OnHomeDecorationLoadStateChanged(LoadState)
  local HomeDecorationSubModule = self:_GetHomeDecorationModule()
  if HomeDecorationSubModule and (LoadState == HomeDecorationSubModule.SubModuleConfig.LoadState.Ready or LoadState == HomeDecorationSubModule.SubModuleConfig.LoadState.ReadyWithErrors) then
    self:InitCurrentHouseHomeDecorationResident()
    HomeDecorationSubModule.OnLoadStateChanged:UnRegister(self._HomeDecorationLoadStateChangedBindID)
    self._HomeDecorationLoadStateChangedBindID = nil
  end
end

function SM_Common_Homestead:InitCurrentHouseHomeDecorationResident()
  if not self.bPendingHomeDecorationResidentInit then
    return
  end
  if self.HomesteadButlerSubModule then
    self.bPendingHomeDecorationResidentInit = false
    self.HomesteadButlerSubModule:InitCurrentHouseHomeDecorationResident()
    local ButlerCharacterID = self.HomesteadButlerSubModule:GetHouseButlerCharacterIDByHouseID(self:GetCurrentInteriorHouseID())
    if ButlerCharacterID then
      self.HomesteadGuestSystem:StartInvitationGuest(ButlerCharacterID)
    end
    self:_TryTrackHouseInteriorEnter()
  end
end

local function _SortedNumberList(SourceList)
  local Result = {}
  for _, Value in pairs(SourceList or {}) do
    local NumberValue = tonumber(Value)
    if nil ~= NumberValue then
      Result[#Result + 1] = NumberValue
    end
  end
  table.sort(Result)
  return Result
end

local function _NumberListToString(SourceList)
  local ValueList = {}
  for _, Value in ipairs(SourceList or {}) do
    ValueList[#ValueList + 1] = tostring(Value)
  end
  return "[" .. table.concat(ValueList, ",") .. "]"
end

local function _SkillListToString(SkillList)
  local SkillIDList = {}
  for SkillID in pairs(SkillList or {}) do
    SkillIDList[#SkillIDList + 1] = tonumber(SkillID) or 0
  end
  table.sort(SkillIDList)
  local ValueList = {}
  for _, SkillID in ipairs(SkillIDList) do
    ValueList[#ValueList + 1] = string.format("%d:%d", SkillID, tonumber(SkillList[tostring(SkillID)]) or 0)
  end
  return "{" .. table.concat(ValueList, ",") .. "}"
end

function SM_Common_Homestead:_BuildHouseFurnitureIDList(house_id, OverridePositionID, OverrideFurnitureID)
  local Snapshot = self:GetHouseFurnitureSnapshot(house_id)
  if nil == Snapshot then
    return {}
  end
  local PositionMap = {}
  for PositionID, Placement in pairs(Snapshot.placements or {}) do
    local Key = tonumber(PositionID)
    if nil ~= Key then
      PositionMap[Key] = tonumber(Placement.furniture_id) or 0
    end
  end
  if nil ~= OverridePositionID then
    PositionMap[tonumber(OverridePositionID)] = tonumber(OverrideFurnitureID) or 0
  end
  local PositionIDs = {}
  for PositionID in pairs(PositionMap) do
    PositionIDs[#PositionIDs + 1] = PositionID
  end
  table.sort(PositionIDs)
  local Result = {}
  for _, PositionID in ipairs(PositionIDs) do
    Result[#Result + 1] = PositionMap[PositionID]
  end
  return Result
end

function SM_Common_Homestead:_GetCurrentHouseInteriorStageID()
  local HandbookSystem = self.HomesteadHandbookSystem
  if nil == HandbookSystem or not HandbookSystem:IsNetDataReady() then
    return "0"
  end
  local StageID = 0
  local ChapterDataMap = HandbookSystem:GetChapterDataMap() or {}
  for RawChapterID, ChapterData in pairs(ChapterDataMap) do
    local ChapterID = tonumber(RawChapterID)
    if nil ~= ChapterID and ChapterData.bFinished then
      StageID = math.max(StageID, ChapterID)
    end
  end
  return tostring(StageID)
end

function SM_Common_Homestead:_TryTrackHouseInteriorEnter()
  local HouseID = tonumber(self:GetCurrentInteriorHouseID())
  if nil == HouseID or nil == self:GetHouseFurnitureSnapshot(HouseID) or self._TrackedInteriorHouseID == HouseID then
    return
  end
  local ButlerCharacterID = self.HomesteadButlerSubModule and self.HomesteadButlerSubModule:GetHouseButlerCharacterIDByHouseID(HouseID)
  local ResidentIDList = self.HomesteadButlerSubModule and self.HomesteadButlerSubModule:GetHouseResidentCharacterIDListByHouseID(HouseID) or {}
  ResidentIDList = _SortedNumberList(ResidentIDList)
  if nil ~= ButlerCharacterID then
    for Index, ResidentID in ipairs(ResidentIDList) do
      if ResidentID == tonumber(ButlerCharacterID) then
        table.remove(ResidentIDList, Index)
        break
      end
    end
    table.insert(ResidentIDList, 1, tonumber(ButlerCharacterID))
  end
  local SkillList = {}
  local SkillCount, ActiveSkillCount = 0, 0
  for _, SkillView in ipairs(self.HomesteadButlerSubModule and self.HomesteadButlerSubModule:GetHouseSkillDataList(HouseID) or {}) do
    local SkillID = SkillView.CurrentSkillConfig and tonumber(SkillView.CurrentSkillConfig.SkillId)
    if nil == SkillID then
      local SkillTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorButlerSkillTable)
      local SkillGroup = tonumber(SkillView.SkillGroup) or 0
      local MinLevel, MinSkillID
      for _, SkillRow in pairs(SkillTable or {}) do
        if tonumber(SkillRow.SkillGroup) == SkillGroup then
          local SkillLevel = tonumber(SkillRow.SkillLevel) or 0
          if nil == MinLevel or MinLevel > SkillLevel then
            MinLevel, MinSkillID = SkillLevel, tonumber(SkillRow.ID)
          end
        end
      end
      SkillID = MinSkillID
    end
    SkillID = SkillID or tonumber(SkillView.SkillGroup) or 0
    SkillList[tostring(SkillID)] = tonumber(SkillView.Level) or 0
    SkillCount = SkillCount + 1
    if (tonumber(SkillView.Level) or 0) > 0 then
      ActiveSkillCount = ActiveSkillCount + 1
    end
  end
  local ChapterDataMap = self.HomesteadHandbookSystem and self.HomesteadHandbookSystem:GetChapterDataMap() or {}
  if SkillCount <= 0 or nil == next(ChapterDataMap) or not self.HomesteadHandbookSystem:IsNetDataReady() then
    return
  end
  local EventData = self:_GetHouseInteriorTrackEventData()
  EventData.house_id = HouseID
  EventData.housekeeper_id = nil ~= ButlerCharacterID and tonumber(ButlerCharacterID) or nil
  EventData.resident_list = _NumberListToString(ResidentIDList)
  EventData.skill_list = _SkillListToString(SkillList)
  EventData.progress = string.format("%d/%d", ActiveSkillCount, SkillCount)
  EventData.stage_id = self:_GetCurrentHouseInteriorStageID()
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.HouseSystemInterior, _SP.TrackSystem.Config.SubCategoryType.Enter_House, EventData)
  self._TrackedInteriorHouseID = HouseID
end

function SM_Common_Homestead:_GetHouseInteriorTrackEventData()
  return _SP.TrackSystem:GetEventDataFromPool()
end

function SM_Common_Homestead:TrackDataReport_HouseInterior_FurnitureInteract(Params)
  Params = Params or {}
  local EventData = self:_GetHouseInteriorTrackEventData()
  EventData.furniture_id = tonumber(Params.furniture_id) or 0
  EventData.furniture_type = tonumber(Params.furniture_type) or 0
  EventData.house_id = tonumber(Params.house_id or self:GetCurrentInteriorHouseID()) or 0
  EventData.interact_type = tonumber(Params.interact_type) or 0
  EventData.character_id = Params.character_id ~= nil and tonumber(Params.character_id) or nil
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.HouseSystemInterior, _SP.TrackSystem.Config.SubCategoryType.Furniture_Interact, EventData)
end

function SM_Common_Homestead:TrackDataReport_HouseInterior_HouseDecorateSave(PositionID, FurnitureID)
  local HouseID = tonumber(self:GetCurrentInteriorHouseID())
  if nil == HouseID then
    return
  end
  local BeforeList = self:_BuildHouseFurnitureIDList(HouseID)
  local CurrentList = self:_BuildHouseFurnitureIDList(HouseID, PositionID, FurnitureID)
  local EventData = self:_GetHouseInteriorTrackEventData()
  EventData.house_id = HouseID
  EventData.furniture_list = _NumberListToString(CurrentList)
  EventData.furniture_list_before = _NumberListToString(BeforeList)
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.HouseSystemInterior, _SP.TrackSystem.Config.SubCategoryType.House_Decorate_Save, EventData)
end

function SM_Common_Homestead:OnUnInitialize()
  local HomeDecorationSubModule = self:_GetHomeDecorationModule()
  if HomeDecorationSubModule then
    HomeDecorationSubModule.OnLoadStateChanged:UnRegister(self._HomeDecorationLoadStateChangedBindID)
    self._HomeDecorationLoadStateChangedBindID = nil
  end
  self:EndFurniturePreviewSession()
  if nil ~= self._FurnitureCameraFinishedBindID and nil ~= self.HomesteadCamera then
    self:UnRegisterCameraMoveFinishedDelegate(self._FurnitureCameraFinishedBindID)
    self._FurnitureCameraFinishedBindID = nil
  end
  if nil ~= self._FurniturePreview then
    self:ClearFurniturePreview()
  end
  if nil ~= self.FurnitureInventoryChangedDelegate then
    self.FurnitureInventoryChangedDelegate:RemoveAll()
    self.FurnitureInventoryChangedDelegate = nil
  end
  if self._FurnitureUnreadDataBindID then
    self.HomesteadData:UnRegisterFurnitureUnreadChangedDelegate(self._FurnitureUnreadDataBindID)
    self._FurnitureUnreadDataBindID = nil
  end
  if nil ~= self.FurnitureUnreadChangedDelegate then
    self.FurnitureUnreadChangedDelegate:RemoveAll()
    self.FurnitureUnreadChangedDelegate = nil
  end
end

function SM_Common_Homestead:OnClear(waitingList)
  self:EndFurniturePreviewSession()
  if self._FurnitureCameraFinishedBindID ~= nil and nil ~= self.HomesteadCamera then
    self:UnRegisterCameraMoveFinishedDelegate(self._FurnitureCameraFinishedBindID)
    self._FurnitureCameraFinishedBindID = nil
  end
end

function SM_Common_Homestead:InitHomesteadCamera()
  if self.HomesteadCamera == nil then
    return false
  end
  return self.HomesteadCamera:InitHomesteadCamera()
end

function SM_Common_Homestead:ReleaseHomesteadCamera()
  if self.HomesteadCamera ~= nil then
    self.HomesteadCamera:ReleaseHomesteadCamera()
  end
end

function SM_Common_Homestead:HasDecorationSlotCameraConfig(slot_id)
  local data = self.HomesteadData
  local config = nil ~= data and data:GetDecorationSlotCameraConfig(slot_id) or nil
  return nil ~= config and nil ~= config.CameraLocation and nil ~= config.CameraRotator and nil ~= tonumber(config.CameraFOV) and tonumber(config.CameraFOV) > 0
end

function SM_Common_Homestead:MoveCameraToSlot(slot_id, bNeedBlackScreen)
  if self.HomesteadCamera == nil then
    return false
  end
  return self.HomesteadCamera:MoveCameraToSlot(slot_id, bNeedBlackScreen)
end

function SM_Common_Homestead:RegisterCameraMoveStartedDelegate(lua_object, callback, ...)
  return self.HomesteadCamera:RegisterCameraMoveStartedDelegate(lua_object, callback, ...)
end

function SM_Common_Homestead:UnRegisterCameraMoveStartedDelegate(bind_id)
  self.HomesteadCamera:UnRegisterCameraMoveStartedDelegate(bind_id)
end

function SM_Common_Homestead:RegisterCameraBlackOutStartingDelegate(lua_object, callback, ...)
  return self.HomesteadCamera:RegisterCameraBlackOutStartingDelegate(lua_object, callback, ...)
end

function SM_Common_Homestead:UnRegisterCameraBlackOutStartingDelegate(bind_id)
  self.HomesteadCamera:UnRegisterCameraBlackOutStartingDelegate(bind_id)
end

function SM_Common_Homestead:RegisterCameraMoveFinishedDelegate(lua_object, callback, ...)
  return self.HomesteadCamera:RegisterCameraMoveFinishedDelegate(lua_object, callback, ...)
end

function SM_Common_Homestead:UnRegisterCameraMoveFinishedDelegate(bind_id)
  self.HomesteadCamera:UnRegisterCameraMoveFinishedDelegate(bind_id)
end

function SM_Common_Homestead:GetHouseFurniture(house_id)
  return self.HomesteadData ~= nil and self.HomesteadData:RequestHouseFurniture(house_id) or false
end

function SM_Common_Homestead:GetHouseIDByMapID(map_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetHouseIDByMapID(map_id) or nil
end

function SM_Common_Homestead:EnterHouseInterior(house_id)
  if self.HomesteadData == nil then
    return false
  end
  local map_id = self.HomesteadData:GetInteriorMapIDByHouseID(house_id)
  if nil == map_id then
    return false
  end
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil == world_region_module then
    return false
  end
  return world_region_module:TravelToMap(map_id) == true
end

function SM_Common_Homestead:ExitHouseInterior()
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil == world_region_module then
    return false
  end
  local finish_enter_map_msg = world_region_module:GetCurrentFinishEnterMapMsg()
  local map_id = finish_enter_map_msg and tonumber(finish_enter_map_msg.world_map_id) or nil
  if nil == map_id or map_id <= 0 then
    _SP.Logger.LogWarn("SM_Common_Homestead:ExitHouseInterior \230\151\160\230\156\137\230\149\136\230\156\141\229\138\161\229\153\168\229\155\158\231\168\139\229\156\176\229\155\190")
    return false
  end
  return world_region_module:TravelToMap(map_id) == true
end

function SM_Common_Homestead:GetCurrentInteriorHouseID()
  return self.HomesteadData ~= nil and self.HomesteadData:GetCurrentInteriorHouseID() or nil
end

function SM_Common_Homestead:GetHouseFurnitureSnapshot(house_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetHouseFurnitureSnapshot(house_id) or nil
end

function SM_Common_Homestead:GetHouseFurniturePlacement(position_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetHouseFurniturePlacement(position_id) or nil
end

function SM_Common_Homestead:SaveHouseFurniture(position_id, furniture_id)
  return self.HomesteadData ~= nil and self.HomesteadData:SaveHouseFurniture(position_id, furniture_id) or false
end

function SM_Common_Homestead:ReplaceHouseFurniture(position_id, target_path, furniture_id)
  if self.HomesteadData == nil then
    return false
  end
  return self.HomesteadData:ReplaceHouseFurniture(position_id, target_path, furniture_id)
end

function SM_Common_Homestead:GetHomeDecorationInitializeData(house_id, map_id)
  if self.HomesteadData == nil then
    return nil, "HomesteadData is unavailable"
  end
  return self.HomesteadData:GetHomeDecorationInitializeData(house_id, map_id)
end

function SM_Common_Homestead:GetHouseFurnitureCandidates(house_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetHouseFurnitureCandidates(house_id) or nil
end

function SM_Common_Homestead:GetHouseFurnitureRooms(house_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetHouseFurnitureRooms(house_id) or nil
end

function SM_Common_Homestead:GetCurrentInteriorAreaIDByCharacterLocation()
  if self.HomesteadData == nil then
    return nil
  end
  local role_manager = self:GetOtherSubModule("RoleManager")
  if nil == role_manager then
    return nil
  end
  local world_x, world_y, world_z = role_manager:GetCurrentCharacterLocation()
  return self.HomesteadData:FindHouseAreaIDByWorldLocation(self:GetCurrentInteriorHouseID(), world_x, world_y, world_z)
end

function SM_Common_Homestead:GetHouseFurnitureSlots(area_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetHouseFurnitureSlots(area_id) or nil
end

function SM_Common_Homestead:GetSlotFurnitureCandidates(position_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetSlotFurnitureCandidates(position_id) or nil
end

function SM_Common_Homestead:GetFurnitureItemID(furniture_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetFurnitureItemID(furniture_id) or nil
end

function SM_Common_Homestead:GetFurnitureCountByItemID(ItemID)
  return self.HomesteadData ~= nil and self.HomesteadData:GetFurnitureCountByItemID(ItemID) or 0
end

function SM_Common_Homestead:GetHouseAIButlerCandidates(house_id)
  return self.HomesteadData ~= nil and self.HomesteadData:GetHouseAIButlerCandidates(house_id) or nil
end

function SM_Common_Homestead:GetFurnitureAttachedCandidates(position_id, slot_path)
  return self.HomesteadData ~= nil and self.HomesteadData:GetFurnitureAttachedCandidates(position_id, slot_path) or nil
end

function SM_Common_Homestead:_GetHomeDecorationModule()
  return self:GetOtherSubModule("HomeDecoration")
end

function SM_Common_Homestead:_CopyFurniturePreviewPath(slot_path)
  local result = {}
  for _, slot_id in ipairs(slot_path or {}) do
    result[#result + 1] = tonumber(slot_id)
  end
  return result
end

function SM_Common_Homestead:_RestoreFurniturePreview()
  local preview = self._FurniturePreview
  if nil == preview then
    return true
  end
  local home_decoration = self:_GetHomeDecorationModule()
  if nil == home_decoration then
    return false
  end
  local equipped_id = nil ~= self.HomesteadData and self.HomesteadData:GetFurnitureIDByPath(preview.PositionID, preview.SlotPath) or nil
  local restored_id = equipped_id or preview.OriginalFurnitureID
  local bRestored = home_decoration:ReplacePreviewDecorationItem(preview.PositionID, preview.SlotPath, restored_id) == true
  if bRestored then
    preview.PreviewFurnitureID = restored_id
    if 0 == #(preview.SlotPath or {}) then
      self:_ApplyPreviewAttachmentStates(preview.PositionID, restored_id)
    end
  end
  self:_RestorePreviewAttachments(preview)
  return bRestored
end

function SM_Common_Homestead:_ApplyPreviewAttachmentStates(PositionID, FurnitureID)
  local home_decoration = self:_GetHomeDecorationModule()
  local AttachmentStates = self.HomesteadData ~= nil and self.HomesteadData:GetPreviewAttachmentStates(PositionID, FurnitureID) or nil
  if nil == home_decoration or nil == AttachmentStates then
    return false
  end
  local bApplied = true
  for _, AttachmentState in ipairs(AttachmentStates) do
    if home_decoration:SetRuntimeAttachmentContent(PositionID, AttachmentState.attached_id, tonumber(AttachmentState.furniture_id) or 0) ~= true then
      bApplied = false
    end
  end
  return bApplied
end

function SM_Common_Homestead:_RestorePreviewAttachments(preview)
  local Containers = preview and preview.AttachmentContainers
  if nil == Containers or nil == next(Containers) then
    return true
  end
  if #(preview.SlotPath or {}) > 0 then
    return true
  end
  local home_decoration = self:_GetHomeDecorationModule()
  if nil == home_decoration or nil == self.HomesteadData then
    _SP.Logger.LogWarn("[Homestead] RestorePreviewAttachments skipped: HomeDecoration or HomesteadData unavailable")
    return false
  end
  local bRestored = true
  for ContainerSlotID in pairs(Containers) do
    local AttachmentItemID, bReady = self.HomesteadData:GetEquippedAttachmentID(preview.PositionID, ContainerSlotID)
    if true ~= bReady or nil == AttachmentItemID then
      _SP.Logger.LogWarn(string.format("[Homestead] RestorePreviewAttachments data not ready, PositionID=%s, ContainerSlotID=%s", tostring(preview.PositionID), tostring(ContainerSlotID)))
      bRestored = false
    elseif true ~= home_decoration:SetRuntimeAttachmentContent(preview.PositionID, ContainerSlotID, AttachmentItemID) then
      _SP.Logger.LogWarn(string.format("[Homestead] RestorePreviewAttachments rejected, PositionID=%s, ContainerSlotID=%s, AttachmentItemID=%s", tostring(preview.PositionID), tostring(ContainerSlotID), tostring(AttachmentItemID)))
      bRestored = false
    end
  end
  if bRestored then
    preview.AttachmentContainers = nil
  end
  return bRestored
end

function SM_Common_Homestead:RestoreAttachmentPreview()
  return self:_RestorePreviewAttachments(self._FurniturePreview)
end

function SM_Common_Homestead:InitializeFurniturePreview(PositionID, SlotPath)
  if self._FurniturePreview ~= nil or nil == self.HomesteadData then
    return false
  end
  PositionID = tonumber(PositionID)
  if nil == PositionID or PositionID <= 0 then
    return false
  end
  local original_id = self.HomesteadData:GetFurnitureIDByPath(PositionID, SlotPath)
  if nil == original_id or original_id <= 0 then
    return false
  end
  local preview = {
    PositionID = PositionID,
    SlotPath = self:_CopyFurniturePreviewPath(SlotPath),
    OriginalFurnitureID = original_id,
    PreviewFurnitureID = original_id
  }
  if not self:InitHomesteadCamera() then
    return false
  end
  self._bFurniturePreviewCameraOwned = true
  self._FurniturePreview = preview
  if not self:MoveCameraToSlot(PositionID, true) then
    self._FurniturePreview = nil
    self._bFurniturePreviewCameraOwned = false
    self:ReleaseHomesteadCamera()
    return false
  end
  return true
end

function SM_Common_Homestead:ClearFurniturePreview()
  if self._FurniturePreview == nil then
    return false
  end
  return self:EndFurniturePreviewSession()
end

function SM_Common_Homestead:PreviewFurniture(PositionID, FurnitureID)
  PositionID = tonumber(PositionID)
  FurnitureID = tonumber(FurnitureID)
  if nil == PositionID or PositionID <= 0 or 0 ~= PositionID % 1 or nil == FurnitureID or FurnitureID <= 0 or 0 ~= FurnitureID % 1 then
    _SP.Logger.LogWarn("Homestead PreviewFurniture rejected: invalid PositionID or FurnitureID")
    return false
  end
  if nil ~= self._PendingFurniturePreview then
    _SP.Logger.LogWarn("Homestead PreviewFurniture rejected: target switch pending")
    return false
  end
  local target
  for _, room in ipairs(self:GetHouseFurnitureRooms(self:GetCurrentInteriorHouseID()) or {}) do
    for _, slot in ipairs(self:GetHouseFurnitureSlots(room.AreaId) or {}) do
      if slot.SlotId == PositionID then
        target = self:_BuildFurniturePreviewTarget(room.AreaId, PositionID, {})
        break
      end
    end
    if nil ~= target then
      break
    end
  end
  if nil == target then
    _SP.Logger.LogWarn("Homestead PreviewFurniture rejected: ordinary slot or equipped furniture unavailable, PositionID=%s", tostring(PositionID))
    return false
  end
  local preview = self._FurniturePreview
  if nil ~= preview and (preview.PositionID ~= PositionID or #preview.SlotPath > 0) and not self:_RestoreFurniturePreview() then
    _SP.Logger.LogWarn("Homestead PreviewFurniture rejected: previous preview restore failed")
    return false
  end
  local home_decoration = self:_GetHomeDecorationModule()
  local bSuccess = nil ~= home_decoration and home_decoration:ReplacePreviewDecorationItem(PositionID, {}, FurnitureID) == true
  if bSuccess then
    self:_ApplyPreviewAttachmentStates(PositionID, FurnitureID)
    target.PreviewFurnitureID = FurnitureID
    self._FurniturePreview = target
    self.FurniturePreviewChangedDelegate:Broadcast(target.PositionID, target.SlotPath, target.PreviewFurnitureID, true)
  else
    _SP.Logger.LogWarn("Homestead PreviewFurniture rejected: runtime replacement failed, PositionID=%s FurnitureID=%s", tostring(PositionID), tostring(FurnitureID))
  end
  return bSuccess
end

function SM_Common_Homestead:PreviewAttachmentContent(PositionID, DecorationItemID, ContainerSlotID, AttachmentItemID)
  if self._FurniturePreview == nil or nil ~= self._PendingFurniturePreview or nil ~= self.HomesteadCamera and self.HomesteadCamera.bMoving then
    return false
  end
  local preview = self._FurniturePreview
  if tonumber(PositionID) ~= preview.PositionID then
    return false
  end
  local home_decoration = self:_GetHomeDecorationModule()
  local bAccepted = nil ~= home_decoration and home_decoration:SetAttachmentContent(tonumber(PositionID), tonumber(DecorationItemID), tonumber(ContainerSlotID), AttachmentItemID) == true
  local ContainerKey = tonumber(ContainerSlotID)
  if bAccepted and nil ~= ContainerKey then
    preview.AttachmentContainers = preview.AttachmentContainers or {}
    preview.AttachmentContainers[ContainerKey] = true
  end
  return bAccepted
end

function SM_Common_Homestead:SwitchFurniturePreviewSlot(PositionID, SlotPath)
  local preview = self._FurniturePreview
  PositionID = tonumber(PositionID)
  if nil == preview or nil == PositionID or PositionID <= 0 then
    return false
  end
  if not self:HasDecorationSlotCameraConfig(PositionID) then
    return false
  end
  local target = self:_BuildFurniturePreviewTarget(preview.RoomID, PositionID, SlotPath or preview.SlotPath)
  return nil ~= target and self:_SwitchFurniturePreviewTarget(target, false) or false
end

function SM_Common_Homestead:_BuildFurniturePreviewTarget(room_id, position_id, slot_path)
  if self.HomesteadData == nil or nil == self:_GetHomeDecorationModule() then
    _SP.Logger.LogWarn("Homestead Preview target rejected: HomesteadData or HomeDecoration unavailable")
    return nil
  end
  if nil ~= room_id then
    local target_room_id = tonumber(room_id)
    local target_room
    for _, room in ipairs(self:GetHouseFurnitureRooms(self:GetCurrentInteriorHouseID()) or {}) do
      if room.AreaId == target_room_id then
        target_room = room
        break
      end
      for _, member_area_id in ipairs(room.MemberAreaIds or {}) do
        if tonumber(member_area_id) == target_room_id then
          target_room = room
          break
        end
      end
      if nil ~= target_room then
        break
      end
    end
    if nil == target_room then
      _SP.Logger.LogWarn("Homestead Preview target rejected: RoomID=%s is not in current house", tostring(room_id))
      return nil
    end
    room_id = target_room.AreaId
    local slots = self:GetHouseFurnitureSlots(room_id)
    if nil == position_id then
      position_id = nil ~= slots and nil ~= slots[1] and slots[1].SlotId or nil
    end
    local bSlotFound = false
    for _, slot in ipairs(slots or {}) do
      if slot.SlotId == tonumber(position_id) then
        bSlotFound = true
        break
      end
    end
    if not bSlotFound then
      _SP.Logger.LogWarn("Homestead Preview target rejected: PositionID=%s is not in RoomID=%s", tostring(position_id), tostring(room_id))
      return nil
    end
  end
  position_id = tonumber(position_id)
  if nil == position_id or position_id <= 0 or 0 ~= position_id % 1 then
    return nil
  end
  if nil ~= slot_path and type(slot_path) ~= "table" then
    return nil
  end
  local path = {}
  for index, slot_id in ipairs(slot_path or {}) do
    slot_id = tonumber(slot_id)
    if nil == slot_id or slot_id <= 0 or 0 ~= slot_id % 1 then
      return nil
    end
    path[index] = slot_id
  end
  local original_id = self.HomesteadData:GetFurnitureIDByPath(position_id, path)
  if nil == original_id or original_id <= 0 then
    _SP.Logger.LogWarn("Homestead Preview target rejected: no equipped furniture, PositionID=%s SlotPath=%s", tostring(position_id), _SP.SPUtil.print_r_dump(path))
    return nil
  end
  return {
    RoomID = tonumber(room_id),
    PositionID = position_id,
    SlotPath = path,
    OriginalFurnitureID = original_id,
    PreviewFurnitureID = original_id
  }
end

function SM_Common_Homestead:BeginFurniturePreviewSession(room_id, existing_second_argument, position_id)
  room_id = tonumber(room_id)
  if self._FurniturePreview ~= nil or nil ~= self._PendingFurniturePreview then
    _SP.Logger.LogWarn("Homestead PreviewBegin rejected: session already exists")
    return false
  end
  local target = self:_BuildFurniturePreviewTarget(room_id, position_id, {})
  if nil == target then
    _SP.Logger.LogWarn("Homestead PreviewBegin rejected: invalid RoomID or first slot has no equipped furniture, RoomID=%s", tostring(room_id))
    return false
  end
  if not self:HasDecorationSlotCameraConfig(target.PositionID) then
    _SP.Logger.LogWarn("Homestead PreviewBegin skipped: camera config unavailable, PositionID=%s", tostring(target.PositionID))
    return false
  end
  if not self:InitHomesteadCamera() then
    _SP.Logger.LogWarn("Homestead PreviewBegin rejected: camera ownership unavailable, RoomID=%s", tostring(room_id))
    return false
  end
  self._bFurniturePreviewCameraOwned = true
  local home_decoration = self:_GetHomeDecorationModule()
  if nil == home_decoration then
    self._bFurniturePreviewCameraOwned = false
    self:ReleaseHomesteadCamera()
    return false
  end
  home_decoration:EnterRuntimeEditState()
  self._bFurnitureRuntimeEditState = true
  self._FurniturePreview = target
  self._PendingFurniturePreview = target
  if not self:MoveCameraToSlot(target.PositionID, true) then
    _SP.Logger.LogWarn("Homestead PreviewBegin rejected: camera move failed, PositionID=%s", tostring(target.PositionID))
    self:EndFurniturePreviewSession()
    return false
  end
  return true
end

function SM_Common_Homestead:_SwitchFurniturePreviewTarget(target, bBlackScreen)
  if self._PendingFurniturePreview ~= nil or nil == self.HomesteadCamera or self.HomesteadCamera.bMoving then
    return false
  end
  if nil == target or not self:HasDecorationSlotCameraConfig(target.PositionID) then
    return false
  end
  if not self:_RestoreFurniturePreview() then
    return false
  end
  self._PendingFurniturePreview = target
  if not self:MoveCameraToSlot(target.PositionID, bBlackScreen) then
    self:EndFurniturePreviewSession()
    return false
  end
  return true
end

function SM_Common_Homestead:SwitchFurniturePreviewRoom(room_id, position_id)
  if self._FurniturePreview == nil then
    return false
  end
  local target = self:_BuildFurniturePreviewTarget(room_id, position_id, {})
  if nil == target or not self:HasDecorationSlotCameraConfig(target.PositionID) then
    return false
  end
  return self:_SwitchFurniturePreviewTarget(target, true)
end

function SM_Common_Homestead:_OnFurnitureCameraMoveFinished(slot_id, bSuccess)
  local target = self._PendingFurniturePreview
  if nil == target or target.PositionID ~= slot_id then
    return
  end
  self._PendingFurniturePreview = nil
  if bSuccess then
    self._FurniturePreview = target
  else
    self:EndFurniturePreviewSession()
  end
end

function SM_Common_Homestead:EndFurniturePreviewSession()
  local bRestored = self:_RestoreFurniturePreview()
  local home_decoration = self:_GetHomeDecorationModule()
  if self._bFurnitureRuntimeEditState and nil ~= home_decoration then
    home_decoration:ExitRuntimeEditState()
  end
  self._bFurnitureRuntimeEditState = false
  self._FurniturePreview = nil
  self._PendingFurniturePreview = nil
  if self._bFurniturePreviewCameraOwned then
    self._bFurniturePreviewCameraOwned = false
    self:ReleaseHomesteadCamera()
  end
  return bRestored
end

function SM_Common_Homestead:GetFurniturePreviewState()
  if self._FurniturePreview == nil then
    return nil
  end
  return _SP.DeepCopyTable(self._FurniturePreview, {})
end

function SM_Common_Homestead:RegisterFurniturePreviewChangedDelegate(lua_object, callback, ...)
  return self.FurniturePreviewChangedDelegate:Register(lua_object, callback, ...)
end

function SM_Common_Homestead:UnRegisterFurniturePreviewChangedDelegate(bind_id)
  self.FurniturePreviewChangedDelegate:UnRegister(bind_id)
end

function SM_Common_Homestead:_OnFurnitureInventoryChanged(inventory)
  if self.FurnitureInventoryChangedDelegate ~= nil then
    self.FurnitureInventoryChangedDelegate:Broadcast(inventory)
  end
end

function SM_Common_Homestead:RegisterFurnitureInventoryChangedDelegate(lua_object, callback, ...)
  return self.FurnitureInventoryChangedDelegate:Register(lua_object, callback, ...)
end

function SM_Common_Homestead:UnRegisterFurnitureInventoryChangedDelegate(bind_id)
  self.FurnitureInventoryChangedDelegate:UnRegister(bind_id)
end

function SM_Common_Homestead:OpenHomeDecorationInteractionUI()
  local CanInteractCharacterIDList = self:GetCurrentHomeDecorationActionItemValidCharacterIDList()
  if 0 == #CanInteractCharacterIDList then
    local popup_module = self:GetOtherSubModule("Popup")
    if nil ~= popup_module then
      popup_module:ShowToastWidgetByID(1925100237)
    end
    return
  end
  local UIParam = {CharacterIDList = CanInteractCharacterIDList}
  return _SP.SystemFunctionController:SwitchMutexGroup("HomesteadInteractSelectCharUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SM_Common_Homestead", UIParam)
end

function SM_Common_Homestead:GetCurrentHomeDecorationActionItemValidCharacterIDList()
  if self.HomesteadFurnitureUsage == nil or nil == self.HomesteadButlerSystem then
    return {}
  end
  local allowCharacterIDList, forbiddenCharacterIDList = self.HomesteadFurnitureUsage:GetCurrentHomeDecorationActionItemAllowAndForbiddenCharacterIDList()
  return allowCharacterIDList
end

function SM_Common_Homestead:PlayGScenarioWithCurrentHomeDecorationActionSlotAndItemID()
  if self.HomesteadFurnitureUsage then
    self.HomesteadFurnitureUsage:PlayGScenarioWithCurrentHomeDecorationActionSlotAndItemID()
  end
end

function SM_Common_Homestead:GetHomeDecorationItemIDByCharacterID(CharacterID)
  local PlayerDetailSubModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailSubModule then
    return nil
  end
  local CharacterInstID = PlayerDetailSubModule:GetInstIDByCharacterID(CharacterID, nil, true)
  local CharacterSkilID = PlayerDetailSubModule:GetCharacterCurrentSkinID(CharacterInstID)
  local C_HomeNPCDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HomeNpcTable, CharacterSkilID)
  if nil == C_HomeNPCDataRow then
    return nil
  end
  return C_HomeNPCDataRow.HomeDecorationItemID
end

function SM_Common_Homestead:OnFurnitureUsageCharacterSelected(CharacterID)
  if self.HomesteadFurnitureUsage then
    self.HomesteadFurnitureUsage:PlayGScenarioWithCurrentHomeDecorationActionSlotAndItemID(CharacterID)
  end
end

function SM_Common_Homestead:ReqCurrentHouseInteriorCharInteract(DecorationItemID, CharacterID)
  self:RequestHouseInteriorCharInteract(self:GetCurrentInteriorHouseID(), CharacterID, DecorationItemID)
end

function SM_Common_Homestead:RequestHouseInteriorCharInteract(house_id, char_id, DecorationItemID)
  self.HomesteadData:RequestHouseInteriorCharInteract(house_id, char_id, DecorationItemID)
end

function SM_Common_Homestead:RegisterOnHouseInteriorCharInteractDelegate(luaObject, callback, ...)
  return self.HomesteadData:RegisterOnHouseInteriorCharInteractDelegate(luaObject, callback, ...)
end

function SM_Common_Homestead:UnRegisterOnHouseInteriorCharInteractDelegate(bindId)
  self.HomesteadData:UnRegisterOnHouseInteriorCharInteractDelegate(bindId)
end

function SM_Common_Homestead:RegisterOnGuestCameraChangeDelegateDelegate(luaObject, callback, ...)
  if self.HomesteadGuestSystem then
    return self.HomesteadGuestSystem:RegisterOnGuestCameraChangeDelegate(luaObject, callback, ...)
  end
end

function SM_Common_Homestead:UnRegisterOnGuestCameraChangeDelegate(bindId)
  if self.HomesteadGuestSystem then
    self.HomesteadGuestSystem:UnRegisterOnGuestCameraChangeDelegate(bindId)
  end
end

function SM_Common_Homestead:IsGuestCameraInit()
  if self.HomesteadGuestSystem then
    return self.HomesteadGuestSystem:IsGuestCameraInit()
  end
  return false
end

function SM_Common_Homestead:GetHomesteadButlerSystem()
  return self.HomesteadButlerSystem
end

function SM_Common_Homestead:GetHomesteadGuestSystem()
  return self.HomesteadGuestSystem
end

function SM_Common_Homestead:RequestHouseInteriorResident(houseId, characterIdList, butlerCharacterId)
  if not self.HomesteadButlerSubModule then
    return nil
  end
  self.HomesteadButlerSubModule:RequestHouseInteriorResident(houseId, characterIdList, butlerCharacterId)
end

function SM_Common_Homestead:RegisterOnHouseResidentDelegate(luaObject, callback, ...)
  if not self.HomesteadButlerSubModule then
    return nil
  end
  return self.HomesteadButlerSubModule:RegisterOnHouseResidentDelegate(luaObject, callback, ...)
end

function SM_Common_Homestead:UnRegisterOnHouseResidentDelegate(bindId)
  if not self.HomesteadButlerSubModule then
    return nil
  end
  self.HomesteadButlerSubModule:UnRegisterOnHouseResidentDelegate(bindId)
end

function SM_Common_Homestead:OpenDecorationUI()
  local UIParam = {EntryMode = "Decoration"}
  return _SP.SystemFunctionController:SwitchGroupByUserOperation("HomesteadDecorationUI", UIParam)
end

function SM_Common_Homestead:OpenHandbookUI()
  local UIParam = {}
  return _SP.SystemFunctionController:SwitchMutexGroup("HomesteadHandbookUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SM_Common_Homestead", UIParam)
end

function SM_Common_Homestead:OpenButlerUI()
  local UIParam = {}
  return _SP.SystemFunctionController:SwitchMutexGroup("HomesteadButlerUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SM_Common_Homestead", UIParam)
end

function SM_Common_Homestead:OpenButlerSkillUI()
  if self.HomesteadButlerSubModule == nil then
    return nil
  end
  return self.HomesteadButlerSubModule:OpenButlerSkillUI()
end

function SM_Common_Homestead:OpenButlerSkillRewardGainUI()
  local UIParam = {}
  if self.HomesteadGuestSystem then
    self.HomesteadGuestSystem:InitInvitationGuestCamera()
  end
  return _SP.SystemFunctionController:SwitchMutexGroup("HomesteadButlerSkillRewardGainUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SM_Common_Homestead", UIParam)
end

function SM_Common_Homestead:GetHouseButlerCharacterUIDByHouseID(houseID)
  if self.HomesteadButlerSubModule == nil then
    return nil
  end
  return self.HomesteadButlerSubModule:GetHouseButlerCharacterUIDByHouseID(houseID)
end

function SM_Common_Homestead:GetHouseResidentCharacterUIDListByHouseID(houseID)
  if self.HomesteadButlerSubModule == nil then
    return {}
  end
  return self.HomesteadButlerSubModule:GetHouseResidentCharacterUIDListByHouseID(houseID)
end

function SM_Common_Homestead:GetHouseButlerCharacterIDByHouseID(houseID)
  if self.HomesteadButlerSubModule == nil then
    return nil
  end
  return self.HomesteadButlerSubModule:GetHouseButlerCharacterIDByHouseID(houseID)
end

function SM_Common_Homestead:GetHouseResidentCharacterIDListByHouseID(houseID)
  if self.HomesteadButlerSubModule == nil then
    return {}
  end
  return self.HomesteadButlerSubModule:GetHouseResidentCharacterIDListByHouseID(houseID)
end

function SM_Common_Homestead:IsSkillGroupUnlocked(skillGroup)
  if self.HomesteadButlerSubModule == nil then
    return false
  end
  return self.HomesteadButlerSubModule:IsSkillGroupUnlocked(skillGroup)
end

function SM_Common_Homestead:MarkDungeonHouseReturnMapID()
  local house_id = self:GetCurrentInteriorHouseID()
  if self.HomesteadData then
    local map_id = self.HomesteadData:GetInteriorMapIDByHouseID(house_id)
    _SP.SystemFunctionController:SetSystemParam("RepeatableDungeon_HouseReturnMapID", map_id)
  end
end

function SM_Common_Homestead:MarkOpenButlerSkillRewardUI()
  _SP.SystemFunctionController:SetSystemParam("RepeatableDungeon_ReturnFromHouse", true)
end

function SM_Common_Homestead:CheckOpenButlerSkillRewardUIBySystemParam()
  if _SP.SystemFunctionController:GetSystemParam("RepeatableDungeon_ReturnFromHouse") then
    self:OpenButlerSkillRewardGainUI()
  end
end

function SM_Common_Homestead:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

function SM_Common_Homestead:SetCameraIgnoreDitherStateForHomesteadButler(bIgnore)
  if self.HomesteadCamera ~= nil then
    self.HomesteadCamera:SetCameraIgnoreDitherStateForHomesteadButler(bIgnore)
  end
end

return SM_Common_Homestead
