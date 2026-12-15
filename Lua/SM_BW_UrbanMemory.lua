local SM_BW_UrbanMemory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_UrbanMemory.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_UrbanMemory/SMC_BW_UrbanMemory"):New()
SM_BW_UrbanMemory.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_UrbanMemory/SL_BW_UrbanMemory"):New()

function SM_BW_UrbanMemory:OnConstruct(MainModuleConfig)
  self.Delegate_RefreshCoreCollectionUI_AllData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_RefreshCoreCollectionUI_SubmitData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_RefreshCoreCollectionUI_LevelReward = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_RefreshBookCollectionUI = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_UrbanMemory_LevelUp = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ObserveCollection_State = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ObserveCollection_Update = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_UrbanMemory_GetCollection = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CoreCollectionTrack_Update = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_BW_UrbanMemory:OnInitialize(MainModuleConfig)
  self.UrbanMemorySystem = self:GetSubModuleSystem("UrbanMemory")
  self.CoreCollectionSystem = self:GetSubModuleSystem("CoreCollection")
  self.ObserveCollectionSystem = self:GetSubModuleSystem("ObserveCollection")
  self.BookCollectionSystem = self:GetSubModuleSystem("BookCollection")
end

function SM_BW_UrbanMemory:OnUnInitialize()
  if self.Delegate_RefreshCoreCollectionUI_AllData then
    self.Delegate_RefreshCoreCollectionUI_AllData:RemoveAll()
    self.Delegate_RefreshCoreCollectionUI_AllData = nil
  end
  if self.Delegate_RefreshCoreCollectionUI_SubmitData then
    self.Delegate_RefreshCoreCollectionUI_SubmitData:RemoveAll()
    self.Delegate_RefreshCoreCollectionUI_SubmitData = nil
  end
  if self.Delegate_RefreshCoreCollectionUI_LevelReward then
    self.Delegate_RefreshCoreCollectionUI_LevelReward:RemoveAll()
    self.Delegate_RefreshCoreCollectionUI_LevelReward = nil
  end
  if self.Delegate_RefreshBookCollectionUI then
    self.Delegate_RefreshBookCollectionUI:RemoveAll()
    self.Delegate_RefreshBookCollectionUI = nil
  end
  if self.Delegate_UrbanMemory_LevelUp then
    self.Delegate_UrbanMemory_LevelUp:RemoveAll()
    self.Delegate_UrbanMemory_LevelUp = nil
  end
  if self.Delegate_ObserveCollection_State then
    self.Delegate_ObserveCollection_State:RemoveAll()
    self.Delegate_ObserveCollection_State = nil
  end
  if self.Delegate_ObserveCollection_Update then
    self.Delegate_ObserveCollection_Update:RemoveAll()
    self.Delegate_ObserveCollection_Update = nil
  end
  if self.Delegate_UrbanMemory_GetCollection then
    self.Delegate_UrbanMemory_GetCollection:RemoveAll()
    self.Delegate_UrbanMemory_GetCollection = nil
  end
  if self.Delegate_CoreCollectionTrack_Update then
    self.Delegate_CoreCollectionTrack_Update:RemoveAll()
    self.Delegate_CoreCollectionTrack_Update = nil
  end
end

function SM_BW_UrbanMemory:Send_CS_URBAN_MEMORY_GET_DATA_Req(RequestToken)
  self.UrbanMemorySystem:Send_CS_URBAN_MEMORY_GET_DATA_Req(RequestToken)
end

function SM_BW_UrbanMemory:Send_CS_URBAN_MEMORY_SUBMIT_REQUEST_Req(UrbanMemoryID, SubmitItemList)
  self.CoreCollectionSystem:Send_CS_URBAN_MEMORY_SUBMIT_REQUEST_Req(UrbanMemoryID, SubmitItemList)
end

function SM_BW_UrbanMemory:Send_CS_URBAN_MEMORY_CLAIM_LEVEL_REWARD_REQUEST_Req(UrbanMemoryID)
  self.UrbanMemorySystem:Send_CS_URBAN_MEMORY_CLAIM_LEVEL_REWARD_REQUEST_Req(UrbanMemoryID)
end

function SM_BW_UrbanMemory:Send_CS_URBAN_MEMORY_READ_BOOK_REQUEST_Req(BookCollectionID)
  self.BookCollectionSystem:Send_CS_URBAN_MEMORY_READ_BOOK_REQUEST_Req(BookCollectionID)
end

function SM_BW_UrbanMemory:Send_CS_URBAN_MEMORY_OBSERVE_REQUEST_Req(ObserveCollectionID)
  self.ObserveCollectionSystem:Send_CS_URBAN_MEMORY_OBSERVE_REQUEST_Req(ObserveCollectionID)
end

function SM_BW_UrbanMemory:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(CollectionInstanceID, InNeedOpenBigMap)
  self.UrbanMemorySystem:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(CollectionInstanceID, InNeedOpenBigMap)
end

function SM_BW_UrbanMemory:Send_CS_URBAN_MEMORY_GET_TRACK_REQ()
  self.UrbanMemorySystem:Send_CS_URBAN_MEMORY_GET_TRACK_REQ()
end

function SM_BW_UrbanMemory:Register_Delegate_RefreshCoreCollectionUI_AllData(luaObject, callback)
  return self.Delegate_RefreshCoreCollectionUI_AllData:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_RefreshCoreCollectionUI_AllData(BindID)
  if self.Delegate_RefreshCoreCollectionUI_AllData then
    self.Delegate_RefreshCoreCollectionUI_AllData:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_RefreshCoreCollectionUI_SubmitData(luaObject, callback)
  return self.Delegate_RefreshCoreCollectionUI_SubmitData:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_RefreshCoreCollectionUI_SubmitData(BindID)
  if self.Delegate_RefreshCoreCollectionUI_SubmitData then
    self.Delegate_RefreshCoreCollectionUI_SubmitData:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_RefreshCoreCollectionUI_LevelReward(luaObject, callback)
  return self.Delegate_RefreshCoreCollectionUI_LevelReward:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_RefreshCoreCollectionUI_LevelReward(BindID)
  if self.Delegate_RefreshCoreCollectionUI_LevelReward then
    self.Delegate_RefreshCoreCollectionUI_LevelReward:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_RefreshBookCollectionUI(luaObject, callback)
  return self.Delegate_RefreshBookCollectionUI:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_RefreshBookCollectionUI(BindID)
  if self.Delegate_RefreshBookCollectionUI then
    self.Delegate_RefreshBookCollectionUI:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_UrbanMemory_LevelUp(luaObject, callback)
  return self.Delegate_UrbanMemory_LevelUp:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_UrbanMemory_LevelUp(BindID)
  if self.Delegate_UrbanMemory_LevelUp then
    self.Delegate_UrbanMemory_LevelUp:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_ObserveCollection_State(luaObject, callback)
  return self.Delegate_ObserveCollection_State:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_ObserveCollection_State(BindID)
  if self.Delegate_ObserveCollection_State then
    self.Delegate_ObserveCollection_State:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_ObserveCollection_Update(luaObject, callback)
  return self.Delegate_ObserveCollection_Update:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_ObserveCollection_Update(BindID)
  if self.Delegate_ObserveCollection_Update then
    self.Delegate_ObserveCollection_Update:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_UrbanMemory_GetCollection(luaObject, callback)
  return self.Delegate_UrbanMemory_GetCollection:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_UrbanMemory_GetCollection(BindID)
  if self.Delegate_UrbanMemory_GetCollection then
    self.Delegate_UrbanMemory_GetCollection:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:Register_Delegate_CoreCollectionTrack_Update(luaObject, callback)
  return self.Delegate_CoreCollectionTrack_Update:Register(luaObject, callback)
end

function SM_BW_UrbanMemory:UnRegister_Delegate_CoreCollectionTrack_Update(BindID)
  if self.Delegate_CoreCollectionTrack_Update then
    self.Delegate_CoreCollectionTrack_Update:UnRegister(BindID)
  end
end

function SM_BW_UrbanMemory:GetUrbanMemoryAllData()
  return self.UrbanMemorySystem:GetUrbanMemoryAllData()
end

function SM_BW_UrbanMemory:GetUrbanMemoryDataByID(UrbanMemoryID)
  return self.UrbanMemorySystem:GetUrbanMemoryDataByID(UrbanMemoryID)
end

function SM_BW_UrbanMemory:IsUrbanMemoryRewardCanBeClaimed(UrbanMemoryID)
  return self.UrbanMemorySystem:IsUrbanMemoryRewardCanBeClaimed(UrbanMemoryID)
end

function SM_BW_UrbanMemory:GetAllObserveCollectionsState()
  return self.ObserveCollectionSystem:GetAllObserveCollectionsState()
end

function SM_BW_UrbanMemory:GetObserveCollectionStateByID(ObserveCollectionID)
  return self.ObserveCollectionSystem:GetObserveCollectionStateByID(ObserveCollectionID)
end

function SM_BW_UrbanMemory:ObserveCollectionByID(ObserveCollectionID)
  return self.ObserveCollectionSystem:ObserveCollectionByID(ObserveCollectionID)
end

function SM_BW_UrbanMemory:SetObserveCollectionStateByID(ObserveCollectionID, InState)
  self.ObserveCollectionSystem:SetObserveCollectionStateByID(ObserveCollectionID, InState)
end

function SM_BW_UrbanMemory:GetObserveCollectionStateIsReachNotObserve(UrbanMemoryID)
  return self.ObserveCollectionSystem:GetObserveCollectionStateIsReachNotObserve(UrbanMemoryID)
end

function SM_BW_UrbanMemory:GetObserveCollectionNewInfoBreakState(UrbanMemoryID, OldLevel, NewLevel)
  return self.UrbanMemorySystem:GetObserveCollectionNewInfoBreakState(UrbanMemoryID, OldLevel, NewLevel)
end

function SM_BW_UrbanMemory:GetUrbanMemoryIDByCurrentMapID()
  return self.UrbanMemorySystem:GetUrbanMemoryIDByCurrentMapID()
end

function SM_BW_UrbanMemory:GetUrbanMemoryIDBySubRegionID(SubRegionID)
  return self.UrbanMemorySystem:GetUrbanMemoryIDBySubRegionID(SubRegionID)
end

function SM_BW_UrbanMemory:GetUrbanMemoryExpAndLevelByID(UrbanMemoryID)
  return self.UrbanMemorySystem:GetUrbanMemoryExpAndLevelByID(UrbanMemoryID)
end

function SM_BW_UrbanMemory:GetUrbanMemoryRewardStateByLevel(UrbanMemoryID, UrbanMemoryLevel)
  return self.UrbanMemorySystem:GetUrbanMemoryRewardStateByLevel(UrbanMemoryID, UrbanMemoryLevel)
end

function SM_BW_UrbanMemory:OpenBookUIByItemID(InItemId)
  if not InItemId then
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  local ItemType = 0
  if nil ~= PlayerDetailDataModule then
    local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
    local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
    if nil ~= ItemTable[InItemId] then
      ItemType = nil ~= ItemTableReader and ItemTableReader:GetItemTypeByID(InItemId) or 0
    end
  end
  if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection then
    return
  end
  local ViewData = {ItemID = InItemId}
  _SP.SystemFunctionController:SwitchGroupByUserOperation("BookCollectionContentUI", ViewData)
end

function SM_BW_UrbanMemory:OpenBookUIByBookUIID(InBookUIId)
  if not InBookUIId then
    _SP.Logger.Log("SM_BW_UrbanMemory:OpenBookUIByBookUIID - InBookUIId is nil")
    return
  end
  local BookContextTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CollectionBookContentTable)
  if BookContextTable[InBookUIId] then
    local ViewData = {BookUIID = InBookUIId}
    _SP.SystemFunctionController:SwitchGroupByUserOperation("BookCollectionContentUI", ViewData)
  else
    _SP.Logger.LogFormat("[SM_BW_UrbanMemory] SM_BW_UrbanMemory:OpenBookUIByBookID - BookContextTable single config is nil - BookUIID=%d", InBookUIId)
  end
end

function SM_BW_UrbanMemory:GetTrackedCollectionInstanceID()
  return self.UrbanMemorySystem:GetTrackedCollectionInstanceID()
end

function SM_BW_UrbanMemory:RecordDiscoveredCoreCollectionInstanceID(InstanceID)
  return self.UrbanMemorySystem:RecordDiscoveredCoreCollectionInstanceID(InstanceID)
end

function SM_BW_UrbanMemory:BeginCoreCollectionIconSearch(ItemID, InstanceID)
  return self.UrbanMemorySystem:BeginCoreCollectionIconSearch(ItemID, InstanceID)
end

function SM_BW_UrbanMemory:IsCoreCollectionIconSearchPending(ItemID, InstanceID)
  return self.UrbanMemorySystem:IsCoreCollectionIconSearchPending(ItemID, InstanceID)
end

function SM_BW_UrbanMemory:CancelCoreCollectionIconSearch(ItemID, InstanceID)
  self.UrbanMemorySystem:CancelCoreCollectionIconSearch(ItemID, InstanceID)
end

function SM_BW_UrbanMemory:ResolveCoreCollectionIconSearchResponse(Msg, InstanceID)
  return self.UrbanMemorySystem:ResolveCoreCollectionIconSearchResponse(Msg, InstanceID)
end

function SM_BW_UrbanMemory:IsDiscoveredCoreCollectionInstanceID(InstanceID)
  return self.UrbanMemorySystem:IsDiscoveredCoreCollectionInstanceID(InstanceID)
end

function SM_BW_UrbanMemory:GetDiscoveredCoreCollectionInstanceIDs()
  return self.UrbanMemorySystem:GetDiscoveredCoreCollectionInstanceIDs()
end

function SM_BW_UrbanMemory:JumpToMapCoreCollectionByInstanceID(WorldID, InWorldCollectionInstanceID)
  return self.UrbanMemorySystem:JumpToMapCoreCollectionByInstanceID(WorldID, InWorldCollectionInstanceID)
end

function SM_BW_UrbanMemory:GetCoreCollectionItemIDByInstanceID(InWorldCollectionInstanceID)
  return self.UrbanMemorySystem:GetCoreCollectionItemIDByInstanceID(InWorldCollectionInstanceID)
end

function SM_BW_UrbanMemory:GetCoreCollectionTrackTagName(InstanceID)
  return _SP.MultiLanguageManager:GetLanguageTransData(1862006143) or ""
end

function SM_BW_UrbanMemory:GetUrbanMemoryTagIsLockState(IconState, ObserveID)
  local IconState = self.UrbanMemorySystem:GetIconState(IconState, ObserveID)
  if IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Complete then
    return true
  elseif IconState == _SP.DataManager.DataEnumTypeConfig.ObserveCollectionState.Reach then
    return true
  else
    return false
  end
end

return SM_BW_UrbanMemory
