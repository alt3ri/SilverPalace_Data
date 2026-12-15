local s_CSM_H_HomesteadData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local ProtoCommMacroEnum = require("Global/GlobalSystem/NetWorkManager/ProtoCommMacroEnum")
local find_attached_furniture_id

function s_CSM_H_HomesteadData:OnConstruct(waitingList)
  self.OnHouseInteriorCharInteractDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HouseInteriorCharInteractEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_CHAR_INTERACT_RSP.cmd, self, self._OnRspHouseInteriorCharInteract)
  self._FurnitureByHouse = {}
  self._FurnitureInventory = nil
  self.OnFurnitureInventoryChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._FurnitureInventoryReadyHouseIDs = {}
  self._FurnitureHouseIDs = {}
  self._InteriorHouseIDByMapID = nil
  self._InteriorMapIDByHouseID = nil
  self._CurrentInteriorHouseID = nil
  self._FurnitureAutoRequestMapID = nil
  self._FurnitureMapRetryCoreTickHandle = nil
  self._WorldRegionMapIDChangeBindID = nil
  self._FurnitureItemIndex = nil
  self._FurnitureItemIDByFurnitureID = nil
  self._FurnitureConfigCache = nil
  self._FurnitureSavePending = nil
  self._FurnitureWasDisconnected = false
  self._HomesteadDataWaitingNetworkHandle = nil
  self._HouseFurnitureEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_DATA_RSP.cmd, self, self._OnHouseFurnitureData)
  self._FurnitureSaveEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FURNITURE_SAVE_HOUSE_PLACEMENT_RSP.cmd, self, self._OnFurnitureSave)
  self._FurnitureInventoryEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FURNITURE_INVENTORY_NTF.cmd, self, self._OnFurnitureInventoryNtf)
  self._FurnitureDisconnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnFurnitureDisconnected)
  self._FurnitureEstablishedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnFurnitureEstablished)
  self._UnreadFurnitureIDs = {}
  self.OnFurnitureUnreadChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._FurnitureRedDotNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NTF_REDPOINT_UPDATE_NOTIFY.cmd, self, self._OnFurnitureRedDotNotify)
  self._FurnitureRedDotListEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_REDPOINT_LIST.cmd, self, self._OnFurnitureRedDotList)
end

function s_CSM_H_HomesteadData:OnInitializeNetworkData(waitingList)
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= world_region_module and nil == self._WorldRegionMapIDChangeBindID then
    self._WorldRegionMapIDChangeBindID = world_region_module:RegisterMapIDChange(self, self._OnWorldRegionMapIDChanged)
  end
  if _SP.NetWork:IsNetMode() then
    self._HomesteadDataWaitingNetworkHandle = waitingList:RegisterWaitingList("HomesteadDataWaitingNetworkHandle")
  end
  self:_RequestCurrentInteriorFurniture()
end

function s_CSM_H_HomesteadData:OnInitialize(waitingList)
end

function s_CSM_H_HomesteadData:OnUnInitialize()
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= world_region_module and nil ~= self._WorldRegionMapIDChangeBindID then
    world_region_module:UnregisterMapIDChange(self._WorldRegionMapIDChangeBindID)
  end
  self:_FinishHomesteadDataWaiting("OnUnInitialize")
  if self.HouseInteriorCharInteractEventID then
    _SP.NetWork:UnRegisterNetHandler(self.HouseInteriorCharInteractEventID)
  end
  for _, event_id in ipairs({
    self._HouseFurnitureEventID,
    self._FurnitureSaveEventID,
    self._FurnitureInventoryEventID,
    self._FurnitureDisconnectedEventID,
    self._FurnitureEstablishedEventID,
    self._FurnitureRedDotNotifyEventID,
    self._FurnitureRedDotListEventID
  }) do
    if nil ~= event_id then
      _SP.NetWork:UnRegisterNetHandler(event_id)
    end
  end
  self._FurnitureByHouse = {}
  self._FurnitureInventory = nil
  if nil ~= self.OnFurnitureInventoryChangedDelegate then
    self.OnFurnitureInventoryChangedDelegate:RemoveAll()
    self.OnFurnitureInventoryChangedDelegate = nil
  end
  self._FurnitureInventoryReadyHouseIDs = {}
  self._FurnitureHouseIDs = {}
  self._InteriorHouseIDByMapID = nil
  self._InteriorMapIDByHouseID = nil
  self._CurrentInteriorHouseID = nil
  self._FurnitureAutoRequestMapID = nil
  if nil ~= self._FurnitureMapRetryCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._FurnitureMapRetryCoreTickHandle)
    self._FurnitureMapRetryCoreTickHandle = nil
  end
  self._WorldRegionMapIDChangeBindID = nil
  self._FurnitureItemIndex = nil
  self._FurnitureItemIDByFurnitureID = nil
  self._FurnitureConfigCache = nil
  self._FurnitureSavePending = nil
  self._FurnitureWasDisconnected = false
  self._UnreadFurnitureIDs = {}
  if nil ~= self.OnFurnitureUnreadChangedDelegate then
    self.OnFurnitureUnreadChangedDelegate:RemoveAll()
    self.OnFurnitureUnreadChangedDelegate = nil
  end
end

function s_CSM_H_HomesteadData:OnClear(waitingList)
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil ~= world_region_module and nil ~= self._WorldRegionMapIDChangeBindID then
    world_region_module:UnregisterMapIDChange(self._WorldRegionMapIDChangeBindID)
  end
  self:_FinishHomesteadDataWaiting("OnClear")
  self._FurnitureByHouse = {}
  self._FurnitureInventory = nil
  if nil ~= self.OnFurnitureInventoryChangedDelegate then
    self.OnFurnitureInventoryChangedDelegate:Broadcast({})
  end
  self._FurnitureInventoryReadyHouseIDs = {}
  self._FurnitureHouseIDs = {}
  self._InteriorHouseIDByMapID = nil
  self._InteriorMapIDByHouseID = nil
  self._CurrentInteriorHouseID = nil
  self._FurnitureAutoRequestMapID = nil
  if nil ~= self._FurnitureMapRetryCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._FurnitureMapRetryCoreTickHandle)
    self._FurnitureMapRetryCoreTickHandle = nil
  end
  self._WorldRegionMapIDChangeBindID = nil
  self._FurnitureItemIndex = nil
  self._FurnitureItemIDByFurnitureID = nil
  self._FurnitureConfigCache = nil
  self._FurnitureSavePending = nil
  self._FurnitureWasDisconnected = false
  self._UnreadFurnitureIDs = {}
  if nil ~= self.OnFurnitureUnreadChangedDelegate then
    self.OnFurnitureUnreadChangedDelegate:Broadcast()
  end
end

function s_CSM_H_HomesteadData:OnActive()
end

function s_CSM_H_HomesteadData:RequestHouseInteriorCharInteract(house_id, char_id, furniture_id)
  if nil == house_id or house_id <= 0 or nil == char_id or char_id <= 0 or nil == furniture_id then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadData: RequestHouseInteriorCharInteract param not valid")
    return
  end
  local body = {
    house_id = house_id,
    char_id = char_id,
    furniture_id = furniture_id
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_INTERIOR_CHAR_INTERACT_REQ, body, false)
end

function s_CSM_H_HomesteadData:_OnRspHouseInteriorCharInteract(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadData: _OnRspHouseInteriorCharInteract msg result not valid")
    self.OnHouseInteriorCharInteractDelegate:Broadcast(false)
    return
  end
  self.OnHouseInteriorCharInteractDelegate:Broadcast(true)
end

function s_CSM_H_HomesteadData:RegisterOnHouseInteriorCharInteractDelegate(luaObject, callback, ...)
  return self.OnHouseInteriorCharInteractDelegate:Register(luaObject, callback, ...)
end

function s_CSM_H_HomesteadData:UnRegisterOnHouseInteriorCharInteractDelegate(bindId)
  self.OnHouseInteriorCharInteractDelegate:UnRegister(bindId)
end

function s_CSM_H_HomesteadData:_FinishHomesteadDataWaiting(reason)
  if self._HomesteadDataWaitingNetworkHandle == nil then
    return
  end
  self._HomesteadDataWaitingNetworkHandle:OnWaitingOver()
  self._HomesteadDataWaitingNetworkHandle = nil
end

function s_CSM_H_HomesteadData:_IsFurnitureRequestEnabled()
  return _SP.NetWork ~= nil and (_SP.NetWork:IsNetMode() or nil ~= self:GetOtherSubModule("FakeNetWork"))
end

function s_CSM_H_HomesteadData:RequestHouseFurniture(house_id)
  house_id = tonumber(house_id)
  local bRequestEnabled = self:_IsFurnitureRequestEnabled()
  if nil == house_id or house_id <= 0 or not bRequestEnabled then
    return false
  end
  self._FurnitureHouseIDs[house_id] = true
  local system_param_key = "HouseInteriorUseTeleportSkill"
  local use_teleport_skill = true == _SP.SystemFunctionController:GetSystemParam(system_param_key)
  _SP.SystemFunctionController:SetSystemParam(system_param_key, nil)
  _SP.Logger.LogWithGFrameNumber("[HomesteadData] CS_HOUSE_INTERIOR_DATA_REQ house_id=%s use_teleport_skill=%s", tostring(house_id), tostring(use_teleport_skill))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_INTERIOR_DATA_REQ, {house_id = house_id, use_teleport_skill = use_teleport_skill}, false)
  return true
end

function s_CSM_H_HomesteadData:_SaveFurniturePlacement(house_id, placement)
  house_id = tonumber(house_id)
  if nil == house_id or house_id <= 0 or type(placement) ~= "table" then
    return false
  end
  if not self:_IsFurnitureRequestEnabled() or nil ~= self._FurnitureSavePending then
    _SP.Logger.LogWarn("[HomesteadData] SavePlacement rejected house_id=%s position_id=%s pending=%s", tostring(house_id), tostring(placement.position_id), tostring(nil ~= self._FurnitureSavePending))
    return false
  end
  if nil == tonumber(placement.position_id) then
    return false
  end
  self._FurnitureSavePending = {
    HouseID = house_id,
    Placement = _SP.DeepCopyTable(placement, {})
  }
  _SP.Logger.LogWithGFrameNumber("[HomesteadData] SavePlacement request house_id=%s placement=%s", tostring(house_id), _SP.TableToString(placement))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FURNITURE_SAVE_HOUSE_PLACEMENT_REQ, {
    house_id = house_id,
    placements = {
      _SP.DeepCopyTable(placement, {})
    }
  }, true)
  return true
end

function s_CSM_H_HomesteadData:SaveHouseFurniture(position_id, furniture_id)
  local house_id = self._CurrentInteriorHouseID
  position_id = tonumber(position_id)
  furniture_id = tonumber(furniture_id)
  if nil == house_id or nil == position_id or position_id <= 0 or nil == furniture_id or furniture_id <= 0 then
    return false
  end
  local current_data = self._FurnitureByHouse[house_id]
  local current_placement = nil ~= current_data and current_data.placements[position_id] or nil
  if nil == current_placement then
    return false
  end
  local cache = self:_GetFurnitureConfigCache()
  local slot = nil ~= cache and cache.SlotRowsByID[position_id] or nil
  local item = nil ~= cache and cache.ItemRowsByID[furniture_id] or nil
  if nil == cache or nil == slot or nil == item or self:_IsFurnitureBlocked(item) or not self:_IsRootFurnitureCompatible(furniture_id, slot, cache) then
    return false
  end
  local placement = _SP.DeepCopyTable(current_placement, {})
  placement.position_id = position_id
  local old_furniture_id = tonumber(placement.furniture_id) or 0
  placement.furniture_id = furniture_id
  placement.attached_list = self:_MigrateAttachedList(old_furniture_id, furniture_id, placement.attached_list, cache)
  return self:_SaveFurniturePlacement(house_id, placement)
end

function s_CSM_H_HomesteadData:_BuildAttachedBySlotIndex(attached_list, cache)
  local result = {}
  for _, attached in ipairs(attached_list or {}) do
    local attached_id = tonumber(attached.attached_id)
    local container = nil ~= attached_id and cache.ContainerRowsByID[attached_id] or nil
    local slot_index = nil ~= container and tonumber(container.SlotIndex) or nil
    if nil ~= slot_index then
      result[slot_index] = attached
    end
  end
  return result
end

function s_CSM_H_HomesteadData:_AreContainerSlotsCompatible(old_container, new_container)
  if nil == old_container or nil == new_container or tonumber(old_container.SizeType) ~= tonumber(new_container.SizeType) then
    return false
  end
  local old_mount_types = self:_NormalizeFurnitureMountTypes(old_container.MountTypes)
  local new_mount_types = self:_NormalizeFurnitureMountTypes(new_container.MountTypes)
  if #old_mount_types ~= #new_mount_types then
    return false
  end
  for _, mount_type in ipairs(old_mount_types) do
    if not self:_HasFurnitureMountType(new_mount_types, mount_type) then
      return false
    end
  end
  return true
end

function s_CSM_H_HomesteadData:_MigrateAttachedList(old_furniture_id, new_furniture_id, old_attached_list, cache)
  local new_item = cache.ItemRowsByID[tonumber(new_furniture_id)]
  if nil == new_item then
    return {}
  end
  local old_by_index = self:_BuildAttachedBySlotIndex(old_attached_list, cache)
  local result = {}
  for _, container_id_value in ipairs(new_item.ContainerSlotIDs or {}) do
    local container_id = tonumber(container_id_value)
    local new_container = nil ~= container_id and cache.ContainerRowsByID[container_id] or nil
    local slot_index = nil ~= new_container and tonumber(new_container.SlotIndex) or nil
    local old_attached = nil ~= slot_index and old_by_index[slot_index] or nil
    local old_container = nil ~= old_attached and cache.ContainerRowsByID[tonumber(old_attached.attached_id)] or nil
    local bCompatible = self:_AreContainerSlotsCompatible(old_container, new_container)
    local migrated = {
      attached_id = container_id,
      furniture_id = 0,
      sub_attached_list = {}
    }
    if bCompatible then
      migrated.furniture_id = tonumber(old_attached.furniture_id) or 0
      migrated.sub_attached_list = self:_MigrateAttachedList(old_attached.furniture_id, old_attached.furniture_id, old_attached.sub_attached_list, cache)
    end
    result[#result + 1] = migrated
  end
  return result
end

function s_CSM_H_HomesteadData:_ReplacePlacementNode(node, target_path, path_index, furniture_id, cache, bRootNode)
  if path_index > #target_path then
    local old_furniture_id = tonumber(node.furniture_id) or 0
    node.furniture_id = tonumber(furniture_id) or 0
    local old_attached_list = bRootNode and node.attached_list or node.sub_attached_list
    if node.furniture_id > 0 then
      local migrated_list = self:_MigrateAttachedList(old_furniture_id, node.furniture_id, old_attached_list, cache)
      if bRootNode then
        node.attached_list = migrated_list
      else
        node.sub_attached_list = migrated_list
        node.attached_list = nil
      end
    elseif bRootNode then
      node.attached_list = {}
    else
      node.sub_attached_list = {}
      node.attached_list = nil
    end
    return true
  end
  local target_attached_id = tonumber(target_path[path_index])
  local child_list = bRootNode and node.attached_list or node.sub_attached_list
  for _, attached in ipairs(child_list or {}) do
    if tonumber(attached.attached_id) == target_attached_id then
      return self:_ReplacePlacementNode(attached, target_path, path_index + 1, furniture_id, cache, false)
    end
  end
  local parent_item = cache.ItemRowsByID[tonumber(node.furniture_id)]
  for _, container_id_value in ipairs(nil ~= parent_item and parent_item.ContainerSlotIDs or {}) do
    if tonumber(container_id_value) == target_attached_id then
      child_list = child_list or {}
      local attached = {
        attached_id = target_attached_id,
        furniture_id = 0,
        sub_attached_list = {}
      }
      child_list[#child_list + 1] = attached
      if bRootNode then
        node.attached_list = child_list
      else
        node.sub_attached_list = child_list
      end
      return self:_ReplacePlacementNode(attached, target_path, path_index + 1, furniture_id, cache, false)
    end
  end
  return false
end

function s_CSM_H_HomesteadData:_IsReplacementFurnitureValid(position_id, target_path, furniture_id, cache)
  if 0 == furniture_id and #target_path > 0 then
    return true
  end
  if furniture_id <= 0 then
    return false
  end
  local item = cache.ItemRowsByID[furniture_id]
  if nil == item or self:_IsFurnitureBlocked(item) then
    return false
  end
  if 0 == #target_path then
    local slot = cache.SlotRowsByID[position_id]
    return nil ~= slot and self:_IsRootFurnitureCompatible(furniture_id, slot, cache)
  end
  local container = cache.ContainerRowsByID[tonumber(target_path[#target_path])]
  return nil ~= container and self:_IsFurnitureCompatible(item, container.SizeType, container.MountTypes)
end

function s_CSM_H_HomesteadData:ReplaceHouseFurniture(position_id, target_path, furniture_id)
  local house_id = self._CurrentInteriorHouseID
  position_id = tonumber(position_id)
  furniture_id = tonumber(furniture_id)
  if nil == house_id or nil == position_id or position_id <= 0 or nil == furniture_id or type(target_path) ~= "table" then
    return false
  end
  if 0 == #target_path and furniture_id <= 0 then
    return false
  end
  local current_data = self._FurnitureByHouse[house_id]
  local current_placement = nil ~= current_data and current_data.placements[position_id] or nil
  if nil == current_placement then
    return false
  end
  local cache = self:_GetFurnitureConfigCache()
  if nil == cache or nil == cache.SlotRowsByID[position_id] then
    return false
  end
  if not self:_IsReplacementFurnitureValid(position_id, target_path, furniture_id, cache) then
    return false
  end
  local placement = _SP.DeepCopyTable(current_placement, {})
  placement.position_id = position_id
  if not self:_ReplacePlacementNode(placement, target_path, 1, furniture_id, cache, true) then
    return false
  end
  return self:_SaveFurniturePlacement(house_id, placement)
end

function s_CSM_H_HomesteadData:GetHouseFurnitureSnapshot(house_id)
  local data = self._FurnitureByHouse[tonumber(house_id)]
  return nil ~= data and _SP.DeepCopyTable(data, {}) or nil
end

function s_CSM_H_HomesteadData:GetHouseFurniturePlacement(position_id)
  local house_id = self._CurrentInteriorHouseID
  position_id = tonumber(position_id)
  if nil == house_id or nil == position_id or position_id <= 0 then
    return nil
  end
  local furniture = self._FurnitureByHouse[house_id]
  local placement = nil ~= furniture and furniture.placements[position_id] or nil
  return nil ~= placement and _SP.DeepCopyTable(placement, {}) or nil
end

function s_CSM_H_HomesteadData:GetFurnitureIDByPath(position_id, slot_path)
  local house_id = self._CurrentInteriorHouseID
  local furniture = nil ~= house_id and self._FurnitureByHouse[house_id] or nil
  local placement = nil ~= furniture and furniture.placements[tonumber(position_id)] or nil
  if nil == placement then
    return nil
  end
  slot_path = slot_path or {}
  if 0 == #slot_path then
    return tonumber(placement.furniture_id)
  end
  return find_attached_furniture_id(placement.attached_list, slot_path, 1)
end

function s_CSM_H_HomesteadData:GetPreviewAttachmentStates(position_id, furniture_id)
  local house_id = self._CurrentInteriorHouseID
  local furniture = nil ~= house_id and self._FurnitureByHouse[house_id] or nil
  local placement = nil ~= furniture and furniture.placements[tonumber(position_id)] or nil
  local cache = self:_GetFurnitureConfigCache()
  if nil == placement or nil == cache then
    return nil
  end
  return self:_MigrateAttachedList(tonumber(placement.furniture_id) or 0, tonumber(furniture_id) or 0, placement.attached_list, cache)
end

function s_CSM_H_HomesteadData:GetEquippedAttachmentID(position_id, container_slot_id)
  local house_id = self._CurrentInteriorHouseID
  local furniture = nil ~= house_id and self._FurnitureByHouse[house_id] or nil
  if nil == furniture then
    return nil, false
  end
  local target_position_id = tonumber(position_id)
  local target_container_id = tonumber(container_slot_id)
  if nil == target_position_id or nil == target_container_id then
    return nil, false
  end
  local placement = furniture.placements[target_position_id]
  if nil == placement then
    return 0, true
  end
  for _, attached in ipairs(placement.attached_list or {}) do
    if tonumber(attached.attached_id) == target_container_id then
      return tonumber(attached.furniture_id) or 0, true
    end
  end
  return 0, true
end

function s_CSM_H_HomesteadData:_OnHouseFurnitureData(msg)
  local house_id = nil ~= msg and tonumber(msg.house_id) or nil
  local result = nil ~= msg and tonumber(msg.result) or nil
  if nil == msg then
    self:_FinishHomesteadDataWaiting("HouseFurnitureDataRsp")
    return
  end
  if 0 ~= result or nil == msg.furniture or nil == house_id then
    self:_FinishHomesteadDataWaiting("HouseFurnitureDataRsp")
    return
  end
  local cache = self:_GetFurnitureConfigCache()
  if nil == cache then
    _SP.Logger.LogWarn("[HomesteadData] HouseFurnitureDataRsp configuration unavailable, house_id=%s", tostring(house_id))
    self:_FinishHomesteadDataWaiting("HouseFurnitureDataRsp")
    return
  end
  local furniture = _SP.DeepCopyTable(msg.furniture, {})
  local placements = {}
  for key, placement in pairs(furniture.placements or {}) do
    local position_id = tonumber(placement.position_id or key)
    if nil ~= position_id and nil ~= cache.SlotRowsByID[position_id] then
      placements[position_id] = placement
    end
  end
  furniture.placements = placements
  if nil == self._FurnitureInventory then
    self._FurnitureInventory = _SP.DeepCopyTable(furniture.inventory or {}, {})
  else
    furniture.inventory = _SP.DeepCopyTable(self._FurnitureInventory, {})
  end
  self._FurnitureByHouse[house_id] = furniture
  self._FurnitureInventoryReadyHouseIDs[house_id] = true
  self.OnFurnitureInventoryChangedDelegate:Broadcast(_SP.DeepCopyTable(self._FurnitureInventory, {}))
  self:_FinishHomesteadDataWaiting("HouseFurnitureDataRsp")
end

function s_CSM_H_HomesteadData:_OnFurnitureInventoryNtf(msg)
  if nil == msg then
    return
  end
  self._FurnitureInventory = _SP.DeepCopyTable(msg.inventory or {}, {})
  for _, furniture in pairs(self._FurnitureByHouse) do
    if nil ~= furniture then
      furniture.inventory = _SP.DeepCopyTable(self._FurnitureInventory, {})
    end
  end
  self.OnFurnitureInventoryChangedDelegate:Broadcast(_SP.DeepCopyTable(self._FurnitureInventory, {}))
end

function s_CSM_H_HomesteadData:RegisterFurnitureInventoryChangedDelegate(lua_object, callback, ...)
  return self.OnFurnitureInventoryChangedDelegate:Register(lua_object, callback, ...)
end

function s_CSM_H_HomesteadData:UnRegisterFurnitureInventoryChangedDelegate(bind_id)
  self.OnFurnitureInventoryChangedDelegate:UnRegister(bind_id)
end

local function IsHouseFurnitureRedDot(RedPointID)
  return tonumber(RedPointID) == tonumber(_SP.DataManager.DataEnumTypeConfig.RedDotConfigType.HouseFurnitureNew)
end

function s_CSM_H_HomesteadData:_ApplyFurnitureRedDotIDs(FurnitureIDs, bActive)
  for _, FurnitureID in ipairs(FurnitureIDs or {}) do
    FurnitureID = tonumber(FurnitureID)
    if FurnitureID and FurnitureID > 0 then
      if bActive then
        self._UnreadFurnitureIDs[FurnitureID] = true
      else
        self._UnreadFurnitureIDs[FurnitureID] = nil
      end
    end
  end
end

function s_CSM_H_HomesteadData:_OnFurnitureRedDotList(msg)
  if nil == msg or 0 ~= tonumber(msg.result) then
    return
  end
  local UnreadFurnitureIDs = {}
  for _, DynamicData in ipairs(msg.dynamic_red_point_list or {}) do
    if IsHouseFurnitureRedDot(DynamicData.red_point_id) then
      for _, FurnitureID in ipairs(DynamicData.bussiness_ids or {}) do
        FurnitureID = tonumber(FurnitureID)
        if FurnitureID and FurnitureID > 0 then
          UnreadFurnitureIDs[FurnitureID] = true
        end
      end
    end
  end
  self._UnreadFurnitureIDs = UnreadFurnitureIDs
  self.OnFurnitureUnreadChangedDelegate:Broadcast()
end

function s_CSM_H_HomesteadData:_OnFurnitureRedDotNotify(msg)
  if nil == msg then
    return
  end
  local bActive = tonumber(msg.notify_type) == ProtoCommMacroEnum.EnmRedPointChangeNotifyType.ENM_RP_CNT_ADD
  for _, DynamicData in ipairs(msg.updated_dynamic_red_point_list or {}) do
    if IsHouseFurnitureRedDot(DynamicData.red_point_id) then
      self:_ApplyFurnitureRedDotIDs(DynamicData.bussiness_ids, bActive)
    end
  end
  self.OnFurnitureUnreadChangedDelegate:Broadcast()
end

function s_CSM_H_HomesteadData:GetUnreadFurnitureIDSet()
  return self._UnreadFurnitureIDs
end

function s_CSM_H_HomesteadData:RegisterFurnitureUnreadChangedDelegate(lua_object, callback, ...)
  return self.OnFurnitureUnreadChangedDelegate:Register(lua_object, callback, ...)
end

function s_CSM_H_HomesteadData:UnRegisterFurnitureUnreadChangedDelegate(bind_id)
  if self.OnFurnitureUnreadChangedDelegate ~= nil and nil ~= bind_id then
    self.OnFurnitureUnreadChangedDelegate:UnRegister(bind_id)
  end
end

function s_CSM_H_HomesteadData:MarkFurnitureRead(FurnitureIDs)
  local UniqueIDs = {}
  for _, FurnitureID in ipairs(FurnitureIDs or {}) do
    FurnitureID = tonumber(FurnitureID)
    if FurnitureID and FurnitureID > 0 then
      UniqueIDs[FurnitureID] = true
      self._UnreadFurnitureIDs[FurnitureID] = nil
    end
  end
  local DynamicData = {}
  for FurnitureID in pairs(UniqueIDs) do
    DynamicData[#DynamicData + 1] = FurnitureID
  end
  if 0 == #DynamicData then
    return
  end
  self.OnFurnitureUnreadChangedDelegate:Broadcast()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_REDPOINT_MARKREAD, {
    mark_static_read_list = {},
    mark_dynamic_read_list = {
      {
        red_point_id = _SP.DataManager.DataEnumTypeConfig.RedDotConfigType.HouseFurnitureNew,
        bussiness_ids = DynamicData
      }
    }
  }, false)
end

function s_CSM_H_HomesteadData:_AccumulateFurniturePlacementCount(CountByFurnitureID, FurnitureID, AttachedList)
  FurnitureID = tonumber(FurnitureID) or 0
  if FurnitureID > 0 then
    CountByFurnitureID[FurnitureID] = (CountByFurnitureID[FurnitureID] or 0) + 1
  end
  for _, Attached in ipairs(AttachedList or {}) do
    self:_AccumulateFurniturePlacementCount(CountByFurnitureID, Attached.furniture_id, Attached.sub_attached_list)
  end
end

function s_CSM_H_HomesteadData:_ApplyFurniturePlacementUsedCountDelta(Furniture, OldPlacement, NewPlacement)
  if nil == Furniture or type(Furniture.inventory) ~= "table" or nil == NewPlacement or nil == OldPlacement then
    return
  end
  local OldCountByFurnitureID, NewCountByFurnitureID = {}, {}
  self:_AccumulateFurniturePlacementCount(OldCountByFurnitureID, OldPlacement.furniture_id, OldPlacement.attached_list)
  self:_AccumulateFurniturePlacementCount(NewCountByFurnitureID, NewPlacement.furniture_id, NewPlacement.attached_list)
  for _, Inventory in ipairs(Furniture.inventory) do
    local FurnitureID = tonumber(Inventory.furniture_id) or 0
    local Delta = (NewCountByFurnitureID[FurnitureID] or 0) - (OldCountByFurnitureID[FurnitureID] or 0)
    if 0 ~= Delta then
      local OldUsedCount = tonumber(Inventory.used_count) or 0
      Inventory.used_count = math.max(OldUsedCount + Delta, 0)
    end
  end
end

function s_CSM_H_HomesteadData:_OnFurnitureSave(msg)
  local pending = self._FurnitureSavePending
  self._FurnitureSavePending = nil
  local result = nil ~= msg and tonumber(msg.result) or nil
  _SP.Logger.LogWithGFrameNumber("[HomesteadData] SavePlacement response house_id=%s position_id=%s furniture_id=%s result=%s has_pending=%s", tostring(pending and pending.HouseID), tostring(pending and pending.Placement.position_id), tostring(pending and pending.Placement.furniture_id), tostring(result), tostring(nil ~= pending))
  if nil == pending or nil == msg then
    return
  end
  local data = self._FurnitureByHouse[pending.HouseID] or {
    placements = {},
    inventory = {}
  }
  if 0 == result then
    local PositionID = tonumber(pending.Placement.position_id)
    local OldPlacement = data.placements[PositionID]
    local NewPlacement = _SP.DeepCopyTable(pending.Placement, {})
    self:_ApplyFurniturePlacementUsedCountDelta(data, OldPlacement, NewPlacement)
    data.placements[PositionID] = NewPlacement
    self._FurnitureByHouse[pending.HouseID] = data
    if nil ~= OldPlacement and nil ~= self._FurnitureInventory then
      self._FurnitureInventory = _SP.DeepCopyTable(data.inventory or {}, {})
      for _, CachedFurniture in pairs(self._FurnitureByHouse) do
        if nil ~= CachedFurniture then
          CachedFurniture.inventory = _SP.DeepCopyTable(self._FurnitureInventory, {})
        end
      end
    end
  else
    local popup_module = self:GetOtherSubModule("Popup")
    if nil ~= popup_module then
      popup_module:ShowErrorCodeToast(result)
    end
  end
  self.OnFurnitureInventoryChangedDelegate:Broadcast(_SP.DeepCopyTable(data.inventory or {}, {}))
end

function s_CSM_H_HomesteadData:_OnFurnitureDisconnected()
  self._FurnitureWasDisconnected = true
  self._FurnitureSavePending = nil
  self._FurnitureByHouse = {}
  self._FurnitureInventory = nil
  self._FurnitureInventoryReadyHouseIDs = {}
  if nil ~= self.OnFurnitureInventoryChangedDelegate then
    self.OnFurnitureInventoryChangedDelegate:Broadcast({})
  end
end

function s_CSM_H_HomesteadData:_OnFurnitureEstablished()
  if not self._FurnitureWasDisconnected then
    return
  end
  self._FurnitureWasDisconnected = false
  for house_id in pairs(self._FurnitureHouseIDs) do
    self:RequestHouseFurniture(house_id)
  end
end

function s_CSM_H_HomesteadData:_GetFurnitureTable(name)
  return _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[name])
end

function s_CSM_H_HomesteadData:_BuildFurnitureItemIDIndex()
  local item_table = self:_GetFurnitureTable("P_ItemTable")
  if nil == item_table then
    return nil
  end
  local index = {}
  local convert_furniture = _SP.DataManager.DataEnumTypeConfig.UseEffectType.ConvertFurniture
  for item_key, item_row in pairs(item_table or {}) do
    local item_id = tonumber(item_row.ID or item_key)
    local furniture_id = type(item_row.Param) == "table" and tonumber(item_row.Param[1]) or nil
    if nil ~= item_id and item_id > 0 and nil ~= furniture_id and furniture_id > 0 and item_row.UseType == convert_furniture then
      local current_item_id = index[furniture_id]
      if nil == current_item_id or item_id < current_item_id then
        index[furniture_id] = item_id
      end
    end
  end
  return index
end

function s_CSM_H_HomesteadData:GetFurnitureCountByItemID(ItemID)
  if type(ItemID) ~= "number" or ItemID <= 0 or ItemID >= math.huge or 0 ~= ItemID % 1 or self._FurnitureInventory == nil then
    return 0
  end
  local ItemRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
  if nil == ItemRow or ItemRow.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.ConvertFurniture then
    return 0
  end
  local FurnitureID = type(ItemRow.Param) == "table" and tonumber(ItemRow.Param[1]) or nil
  if nil == FurnitureID or FurnitureID <= 0 or FurnitureID >= math.huge or 0 ~= FurnitureID % 1 then
    return 0
  end
  for _, Entry in ipairs(self._FurnitureInventory) do
    if tonumber(Entry.furniture_id) == FurnitureID then
      return tonumber(Entry.count) or 0
    end
  end
  return 0
end

function s_CSM_H_HomesteadData:GetFurnitureItemID(furniture_id)
  furniture_id = tonumber(furniture_id)
  if nil == furniture_id or furniture_id <= 0 or 0 ~= furniture_id % 1 then
    return nil
  end
  if nil == self._FurnitureItemIDByFurnitureID then
    self._FurnitureItemIDByFurnitureID = self:_BuildFurnitureItemIDIndex()
  end
  return nil ~= self._FurnitureItemIDByFurnitureID and self._FurnitureItemIDByFurnitureID[furniture_id] or nil
end

function s_CSM_H_HomesteadData:_GetFurnitureConfigCache()
  if self._FurnitureConfigCache ~= nil then
    return self._FurnitureConfigCache
  end
  self._FurnitureItemIDByFurnitureID = nil
  local house_table = self:_GetFurnitureTable("P_HouseInteriorTable")
  local area_table = self:_GetFurnitureTable("C_HomeAreaTable")
  local map_table = self:_GetFurnitureTable("P_HomeDecorationMapTable")
  local slot_table = self:_GetFurnitureTable("P_HomeDecorationSlotTable")
  local item_table = self:_GetFurnitureTable("P_HomeDecorationItemTable")
  local container_table = self:_GetFurnitureTable("P_HomeDecorationContainerSlot")
  if nil == house_table or nil == area_table or nil == map_table or nil == slot_table or nil == item_table or nil == container_table then
    return nil
  end
  local cache = {
    HouseTable = house_table,
    AreaTable = area_table,
    MapTable = map_table,
    SlotTable = slot_table,
    ItemTable = item_table,
    ContainerTable = container_table,
    AreaIdsByHouseID = {},
    SlotIdsByAreaID = {},
    MapRowsByID = {},
    MapRowsByMapID = {},
    AreaRowsByID = {},
    SlotRowsByID = {},
    ItemRowsByID = {},
    ContainerRowsByID = {},
    HardMountTypeMap = {},
    MaterialGroupIDsBySourceConfigID = {}
  }
  for _, house_row in pairs(house_table) do
    local house_id = tonumber(house_row.HouseID)
    if nil ~= house_id then
      cache.AreaIdsByHouseID[house_id] = cache.AreaIdsByHouseID[house_id] or {}
      local configured_area_ids = house_row.HouseAreaID
      if type(configured_area_ids) ~= "table" or 0 == #configured_area_ids then
        configured_area_ids = {
          house_row.ID
        }
      end
      for _, area_id in pairs(configured_area_ids) do
        area_id = tonumber(area_id)
        if nil ~= area_id then
          cache.AreaIdsByHouseID[house_id][#cache.AreaIdsByHouseID[house_id] + 1] = area_id
        end
      end
    end
  end
  for area_key, area_row in pairs(area_table) do
    local area_id = tonumber(area_row.ID or area_key)
    if nil ~= area_id then
      cache.AreaRowsByID[area_id] = area_row
      cache.SlotIdsByAreaID[area_id] = cache.SlotIdsByAreaID[area_id] or {}
      for _, slot_id in pairs(area_row.SlotIdList or {}) do
        slot_id = tonumber(slot_id)
        if nil ~= slot_id then
          cache.SlotIdsByAreaID[area_id][#cache.SlotIdsByAreaID[area_id] + 1] = slot_id
        end
      end
    end
  end
  for map_key, map_row in pairs(map_table) do
    local map_row_id = tonumber(map_row.ID or map_key)
    if nil ~= map_row_id then
      cache.MapRowsByID[map_row_id] = map_row
    end
    local row_map_id = tonumber(map_row.MapId)
    if nil ~= row_map_id then
      cache.MapRowsByMapID[row_map_id] = map_row
    end
  end
  for slot_key, slot_row in pairs(slot_table) do
    local slot_id = tonumber(slot_row.ID or slot_key)
    if nil ~= slot_id then
      cache.SlotRowsByID[slot_id] = slot_row
    end
  end
  for item_key, item_row in pairs(item_table) do
    local item_id = tonumber(item_row.ID or item_key)
    if nil ~= item_id then
      cache.ItemRowsByID[item_id] = item_row
    end
  end
  local hard_table = self:_GetFurnitureTable("C_HomeDecorationHardTable") or {}
  for _, hard_row in pairs(hard_table) do
    local mount_type = tonumber(hard_row.MountType)
    if nil ~= mount_type then
      cache.HardMountTypeMap[mount_type] = true
    end
  end
  local material_table = self:_GetFurnitureTable("C_HDHomeDecorationMaterial") or {}
  for _, material_row in pairs(material_table) do
    local source_config_id = tonumber(material_row.SourceConfigID)
    local child_item_id = tonumber(material_row.GroupID)
    if nil ~= source_config_id and nil ~= child_item_id then
      cache.MaterialGroupIDsBySourceConfigID[source_config_id] = cache.MaterialGroupIDsBySourceConfigID[source_config_id] or {}
      cache.MaterialGroupIDsBySourceConfigID[source_config_id][#cache.MaterialGroupIDsBySourceConfigID[source_config_id] + 1] = child_item_id
    end
  end
  for _, child_item_ids in pairs(cache.MaterialGroupIDsBySourceConfigID) do
    table.sort(child_item_ids)
  end
  for container_key, container_row in pairs(container_table) do
    local container_id = tonumber(container_row.ID or container_key)
    if nil ~= container_id then
      cache.ContainerRowsByID[container_id] = container_row
    end
  end
  self._FurnitureConfigCache = cache
  return cache
end

function s_CSM_H_HomesteadData:GetDecorationSlotCameraConfig(slot_id)
  local cache = self:_GetFurnitureConfigCache()
  local slot_row = nil ~= cache and cache.SlotRowsByID[tonumber(slot_id)] or nil
  if nil == slot_row or nil == slot_row.CameraLocation or nil == slot_row.CameraRotator or nil == slot_row.CameraFOV then
    return nil
  end
  return {
    CameraLocation = slot_row.CameraLocation,
    CameraRotator = slot_row.CameraRotator,
    CameraFOV = slot_row.CameraFOV
  }
end

function s_CSM_H_HomesteadData:_BuildInteriorHouseIDByMapID()
  local map_table = self:_GetFurnitureTable("P_HomeDecorationMapTable")
  local house_table = self:_GetFurnitureTable("P_HouseInteriorTable")
  if nil == map_table or nil == house_table then
    return nil
  end
  local map_house_index = {}
  for map_key, map_row in pairs(map_table) do
    local map_id = tonumber(map_row.MapId)
    local config_id = tonumber(map_row.ID or map_key)
    local house_row = self:_FindFurnitureConfigRow(house_table, config_id)
    if nil ~= map_id and map_id > 0 and nil ~= house_row then
      map_house_index[map_id] = tonumber(house_row.HouseID)
    end
  end
  return map_house_index
end

function s_CSM_H_HomesteadData:GetHouseIDByMapID(map_id)
  map_id = tonumber(map_id)
  if nil == map_id or map_id <= 0 then
    return nil
  end
  if nil == self._InteriorHouseIDByMapID then
    self._InteriorHouseIDByMapID = self:_BuildInteriorHouseIDByMapID() or {}
  end
  return self._InteriorHouseIDByMapID[map_id]
end

function s_CSM_H_HomesteadData:GetInteriorMapIDByHouseID(house_id)
  house_id = tonumber(house_id)
  if nil == house_id or house_id <= 0 then
    return nil
  end
  if nil == self._InteriorMapIDByHouseID then
    local map_table = self:_GetFurnitureTable("P_HomeDecorationMapTable")
    local house_table = self:_GetFurnitureTable("P_HouseInteriorTable")
    local map_index = {}
    if nil ~= map_table and nil ~= house_table then
      for map_key, map_row in pairs(map_table) do
        local config_id = tonumber(map_row.ID or map_key)
        local map_id = tonumber(map_row.MapId)
        local house_row = nil ~= config_id and self:_FindFurnitureConfigRow(house_table, config_id) or nil
        local row_house_id = nil ~= house_row and tonumber(house_row.HouseID) or nil
        if nil ~= row_house_id and nil ~= map_id and map_id > 0 then
          map_index[row_house_id] = map_id
        end
      end
    end
    self._InteriorMapIDByHouseID = map_index
  end
  return self._InteriorMapIDByHouseID[house_id]
end

function s_CSM_H_HomesteadData:GetCurrentInteriorHouseID()
  return self._CurrentInteriorHouseID
end

function s_CSM_H_HomesteadData:GetOutdoorMapIDByHouseID(house_id)
  house_id = tonumber(house_id)
  if nil == house_id or house_id <= 0 or 0 ~= house_id % 1 then
    return nil
  end
  local house_table = self:_GetFurnitureTable("C_HouseTable")
  if nil == house_table then
    return nil
  end
  local house_row = self:_FindFurnitureConfigRow(house_table, house_id)
  local map_id = nil ~= house_row and tonumber(house_row.MapID) or nil
  if nil == map_id or map_id <= 0 or 0 ~= map_id % 1 then
    return nil
  end
  return map_id
end

function s_CSM_H_HomesteadData:_RequestCurrentInteriorFurniture()
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  if nil == world_region_module then
    return
  end
  local map_id = tonumber(world_region_module:GetCurrentMapID())
  if nil == map_id or map_id <= 0 then
    self:_StartFurnitureMapRetry()
    return
  end
  self:_RequestFurnitureForMapID(map_id)
end

function s_CSM_H_HomesteadData:_StartFurnitureMapRetry()
  if self._FurnitureMapRetryCoreTickHandle ~= nil then
    return
  end
  self._FurnitureMapRetryCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnFurnitureMapRetryCoreTick)
end

function s_CSM_H_HomesteadData:_OnFurnitureMapRetryCoreTick()
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  local map_id = nil ~= world_region_module and tonumber(world_region_module:GetCurrentMapID()) or nil
  if nil == map_id or map_id <= 0 then
    return
  end
  if nil ~= self._FurnitureMapRetryCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._FurnitureMapRetryCoreTickHandle)
    self._FurnitureMapRetryCoreTickHandle = nil
  end
  self:_RequestFurnitureForMapID(map_id)
end

function s_CSM_H_HomesteadData:_RequestFurnitureForMapID(map_id)
  map_id = tonumber(map_id)
  local house_id = self:GetHouseIDByMapID(map_id)
  self._CurrentInteriorHouseID = house_id
  if nil == house_id then
    self:_FinishHomesteadDataWaiting("InvalidHouseID")
    return
  end
  if self._FurnitureAutoRequestMapID == map_id then
    return
  end
  if self:RequestHouseFurniture(house_id) then
    self._FurnitureAutoRequestMapID = map_id
  else
    self:_FinishHomesteadDataWaiting("RequestNotAccepted")
  end
end

function s_CSM_H_HomesteadData:_OnWorldRegionMapIDChanged(map_id)
  self:_RequestFurnitureForMapID(map_id)
end

function s_CSM_H_HomesteadData:_FindFurnitureConfigRow(config_table, row_id)
  row_id = tonumber(row_id)
  if nil == config_table or nil == row_id then
    return nil
  end
  local direct_row = config_table[row_id]
  if nil ~= direct_row then
    return direct_row
  end
  for _, row in pairs(config_table) do
    if tonumber(row.ID) == row_id then
      return row
    end
  end
  return nil
end

function s_CSM_H_HomesteadData:_HasFurnitureMountType(mount_types, mount_type)
  if type(mount_types) ~= "table" then
    return mount_types == mount_type
  end
  for _, candidate_mount_type in pairs(mount_types) do
    if candidate_mount_type == mount_type then
      return true
    end
  end
  return false
end

function s_CSM_H_HomesteadData:_IsAIButlerSlot(mount_types)
  local ai_butler_mount_type = _SP.DataManager.DataEnumTypeConfig.HomeDecorationMountType.AIButler
  return self:_HasFurnitureMountType(mount_types, ai_butler_mount_type)
end

function s_CSM_H_HomesteadData:_IsNoFurnitureSlot(mount_types)
  local mount_type_config = _SP.DataManager.DataEnumTypeConfig.HomeDecorationMountType
  return self:_HasFurnitureMountType(mount_types, mount_type_config.AIButler) or self:_HasFurnitureMountType(mount_types, mount_type_config.NpcInvite)
end

function s_CSM_H_HomesteadData:_IsFurnitureCompatible(item_row, size_type, mount_types)
  return nil ~= item_row and item_row.SizeType == size_type and self:_HasFurnitureMountType(mount_types, item_row.MountType)
end

function s_CSM_H_HomesteadData:_BuildFurnitureItemIndex(item_table)
  local item_index = {}
  for item_key, item_row in pairs(item_table) do
    local furniture_id = tonumber(item_row.ID or item_key)
    local size_type = tonumber(item_row.SizeType)
    local mount_types = item_row.MountType
    if type(mount_types) ~= "table" then
      mount_types = {mount_types}
    end
    if nil ~= furniture_id and nil ~= size_type then
      for _, mount_type in pairs(mount_types) do
        mount_type = tonumber(mount_type)
        if nil ~= mount_type and self:_IsFurnitureCompatible(item_row, size_type, {mount_type}) then
          item_index[mount_type] = item_index[mount_type] or {}
          item_index[mount_type][size_type] = item_index[mount_type][size_type] or {}
          item_index[mount_type][size_type][#item_index[mount_type][size_type] + 1] = furniture_id
        end
      end
    end
  end
  for _, size_index in pairs(item_index) do
    for _, furniture_ids in pairs(size_index) do
      table.sort(furniture_ids)
    end
  end
  return item_index
end

function s_CSM_H_HomesteadData:_GetFurnitureItemIndex(item_table)
  if self._FurnitureItemIndex == nil then
    self._FurnitureItemIndex = self:_BuildFurnitureItemIndex(item_table)
  end
  return self._FurnitureItemIndex
end

function s_CSM_H_HomesteadData:_NormalizeFurnitureMountTypes(mount_types)
  if type(mount_types) == "table" then
    return mount_types
  end
  return {mount_types}
end

function s_CSM_H_HomesteadData:_IsFurnitureBlocked(item_row)
  return nil ~= item_row and item_row.Block == true
end

function s_CSM_H_HomesteadData:_GetMatchingFurnitureIds(cache, size_type, mount_types)
  local furniture_ids = {}
  local furniture_id_set = {}
  local item_index = self:_GetFurnitureItemIndex(cache.ItemTable)
  for _, mount_type in pairs(self:_NormalizeFurnitureMountTypes(mount_types)) do
    local size_index = item_index[mount_type]
    local matched_ids = nil ~= size_index and size_index[size_type] or nil
    for _, furniture_id in ipairs(matched_ids or {}) do
      if not furniture_id_set[furniture_id] and not self:_IsFurnitureBlocked(cache.ItemRowsByID[furniture_id]) then
        furniture_id_set[furniture_id] = true
        furniture_ids[#furniture_ids + 1] = furniture_id
      end
    end
  end
  table.sort(furniture_ids)
  return furniture_ids
end

function s_CSM_H_HomesteadData:_IsHardDecorationSlot(slot_row, cache)
  local mount_types = self:_NormalizeFurnitureMountTypes(nil ~= slot_row and slot_row.MountType)
  for _, mount_type in pairs(mount_types) do
    if cache.HardMountTypeMap[tonumber(mount_type)] == true then
      return true
    end
  end
  return false
end

function s_CSM_H_HomesteadData:_GetHardDecorationFurnitureIds(slot_row, cache)
  local home_decoration = self.ParentSubModule:GetOtherSubModule("HomeDecoration")
  local hard_decoration_id = nil ~= home_decoration and home_decoration:GetSlotHardDecorationID(nil ~= slot_row and slot_row.ID) or 0
  local configured_ids = hard_decoration_id > 0 and cache.MaterialGroupIDsBySourceConfigID[hard_decoration_id] or nil
  local result, seen = {}, {}
  for _, child_item_id in ipairs(configured_ids or {}) do
    local item_row = cache.ItemRowsByID[child_item_id]
    if nil ~= item_row and not self:_IsFurnitureBlocked(item_row) and not seen[child_item_id] then
      seen[child_item_id] = true
      result[#result + 1] = child_item_id
    end
  end
  table.sort(result)
  return result
end

function s_CSM_H_HomesteadData:_GetRootMatchingFurnitureIds(slot_row, cache)
  if self:_IsHardDecorationSlot(slot_row, cache) then
    return self:_GetHardDecorationFurnitureIds(slot_row, cache)
  end
  return self:_GetMatchingFurnitureIds(cache, slot_row.SizeType, slot_row.MountType)
end

function s_CSM_H_HomesteadData:_IsRootFurnitureCompatible(furniture_id, slot_row, cache)
  furniture_id = tonumber(furniture_id)
  if nil == slot_row or nil == furniture_id then
    return false
  end
  for _, candidate_furniture_id in ipairs(self:_GetRootMatchingFurnitureIds(slot_row, cache)) do
    if candidate_furniture_id == furniture_id then
      return true
    end
  end
  return false
end

function s_CSM_H_HomesteadData:_GetHouseAreaIds(house_table, house_id)
  local area_ids = {}
  for _, house_row in pairs(house_table) do
    if tonumber(house_row.HouseID) == tonumber(house_id) then
      local configured_area_ids = house_row.HouseAreaID
      if type(configured_area_ids) ~= "table" or 0 == #configured_area_ids then
        configured_area_ids = {
          house_row.ID
        }
      end
      for _, area_id in pairs(configured_area_ids) do
        area_id = tonumber(area_id)
        if nil ~= area_id then
          area_ids[area_id] = true
        end
      end
    end
  end
  return area_ids
end

function s_CSM_H_HomesteadData:GetHomeDecorationInitializeData(house_id, map_id)
  local furniture = self._FurnitureByHouse[tonumber(house_id)]
  if nil == furniture then
    return nil, "Homestead furniture data is not ready"
  end
  local cache = self:_GetFurnitureConfigCache()
  if nil == cache then
    return nil, "HomeDecoration configuration is unavailable"
  end
  local slots = {}
  local slot_source = "MapRowHit"
  local skipped_area_count = 0
  local map_row = nil ~= map_id and cache.MapRowsByMapID[tonumber(map_id)] or nil
  if nil ~= map_row then
    for _, slot_id in ipairs(map_row.SlotIDs or {}) do
      slot_id = tonumber(slot_id)
      if nil ~= slot_id then
        slots[slot_id] = true
      end
    end
  else
    slot_source = "RoomFallback"
    for _, area_id in ipairs(cache.AreaIdsByHouseID[tonumber(house_id)] or {}) do
      local area_row = cache.AreaRowsByID[tonumber(area_id)]
      if nil == area_row then
        skipped_area_count = skipped_area_count + 1
      elseif nil == map_id or tonumber(area_row.MapId) == tonumber(map_id) then
        for _, slot_id in ipairs(cache.SlotIdsByAreaID[tonumber(area_id)] or {}) do
          slot_id = tonumber(slot_id)
          if nil ~= slot_id then
            slots[slot_id] = true
          end
        end
      end
    end
  end
  if nil == next(slots) then
    local placement_count = 0
    for _ in pairs(furniture.placements or {}) do
      placement_count = placement_count + 1
    end
    _SP.Logger.LogError(string.format("[HomesteadData] GetHomeDecorationInitializeData empty slot set, house_id=%s, map_id=%s, placements=%s, skippedAreaCount=%s, slotSource=%s", tostring(house_id), tostring(map_id), tostring(placement_count), tostring(skipped_area_count), slot_source))
  end
  local result = {
    MapId = tonumber(map_id),
    SlotStates = {},
    ResidentIDs = {}
  }
  for _, placement in pairs(furniture.placements or {}) do
    if slots[tonumber(placement.position_id)] and 0 ~= tonumber(placement.furniture_id) then
      local state = {
        SlotId = tonumber(placement.position_id),
        DecorationItemId = tonumber(placement.furniture_id)
      }
      if type(placement.attached_list) == "table" and #placement.attached_list > 0 then
        state.Attachments = {}
        for _, attached in ipairs(placement.attached_list) do
          state.Attachments[#state.Attachments + 1] = {
            ContainerSlotId = tonumber(attached.attached_id),
            AttachmentItemId = tonumber(attached.furniture_id)
          }
        end
      end
      result.SlotStates[#result.SlotStates + 1] = state
    end
  end
  table.sort(result.SlotStates, function(left, right)
    return left.SlotId < right.SlotId
  end)
  local CharacterIDs = self.ParentSubModule:GetHouseResidentCharacterIDListByHouseID(house_id)
  for i, v in ipairs(CharacterIDs) do
    local characterHomeDecorationItemID = self.ParentSubModule:GetHomeDecorationItemIDByCharacterID(v)
    if characterHomeDecorationItemID then
      result.ResidentIDs[#result.ResidentIDs + 1] = characterHomeDecorationItemID
    else
      _SP.Logger.LogWarn("s_CSM_H_HomesteadData:GetHomeDecorationInitializeData characterConfig  nil for CharacterID:%d", v)
    end
  end
  return result
end

function s_CSM_H_HomesteadData:_GetHouseFurnitureCandidates(house_id, bAIButlerOnly)
  local cache = self:_GetFurnitureConfigCache()
  if nil == cache then
    return nil
  end
  local result = {}
  local area_ids = cache.AreaIdsByHouseID[tonumber(house_id)] or {}
  for _, area_id in ipairs(area_ids) do
    local area = {
      AreaId = tonumber(area_id),
      Slots = {}
    }
    for _, slot_id in ipairs(cache.SlotIdsByAreaID[tonumber(area_id)] or {}) do
      local slot_row = cache.SlotRowsByID[tonumber(slot_id)]
      local bIsAIButlerSlot = nil ~= slot_row and self:_IsAIButlerSlot(slot_row.MountType)
      if nil ~= slot_row and bIsAIButlerSlot == bAIButlerOnly then
        area.Slots[#area.Slots + 1] = {
          SlotId = tonumber(slot_id),
          FurnitureIds = self:_GetRootMatchingFurnitureIds(slot_row, cache)
        }
      end
    end
    if #area.Slots > 0 then
      result[#result + 1] = area
    end
  end
  table.sort(result, function(left, right)
    return left.AreaId < right.AreaId
  end)
  for _, area in ipairs(result) do
    table.sort(area.Slots, function(left, right)
      return left.SlotId < right.SlotId
    end)
  end
  return result
end

function s_CSM_H_HomesteadData:GetHouseFurnitureCandidates(house_id)
  return self:_GetHouseFurnitureCandidates(house_id, false)
end

function s_CSM_H_HomesteadData:_GetHouseAreaRows(house_id)
  local map_id = self:GetInteriorMapIDByHouseID(house_id)
  local area_table = self:_GetFurnitureTable("C_HomeAreaTable")
  if nil == map_id or nil == area_table then
    return nil
  end
  local result = {}
  local seen = {}
  for area_key, area_row in pairs(area_table) do
    local area_row_id = tonumber(area_row.ID or area_key)
    if nil ~= area_row_id and tonumber(area_row.MapId) == map_id and not seen[area_row_id] then
      seen[area_row_id] = true
      result[#result + 1] = area_row
    end
  end
  table.sort(result, function(left, right)
    return tonumber(left.ID) < tonumber(right.ID)
  end)
  return result
end

function s_CSM_H_HomesteadData:_BuildHouseFurnitureRoomGroups(area_rows)
  local rooms, room_by_key, seen_area_ids = {}, {}, {}
  for _, area_row in ipairs(area_rows or {}) do
    local area_row_id = tonumber(area_row.ID)
    if nil ~= area_row_id and not seen_area_ids[area_row_id] then
      seen_area_ids[area_row_id] = true
      local map_id = tonumber(area_row.MapId)
      local area_id = tonumber(area_row.AreaID)
      local group_key = nil ~= map_id and nil ~= area_id and tostring(map_id) .. ":" .. tostring(area_id) or nil
      local room = nil ~= group_key and room_by_key[group_key] or nil
      if nil == room then
        room = {
          AreaId = area_row_id,
          AreaName = area_row.AreaName,
          MapId = map_id,
          MemberAreaIds = {}
        }
        rooms[#rooms + 1] = room
        if nil ~= group_key then
          room_by_key[group_key] = room
        end
      elseif area_row_id < room.AreaId then
        room.AreaId = area_row_id
        room.AreaName = area_row.AreaName
      end
      room.MemberAreaIds[#room.MemberAreaIds + 1] = area_row_id
    end
  end
  table.sort(rooms, function(left, right)
    return left.AreaId < right.AreaId
  end)
  local representative_id_by_member_id = {}
  for _, room in ipairs(rooms) do
    table.sort(room.MemberAreaIds)
    for _, member_area_id in ipairs(room.MemberAreaIds) do
      representative_id_by_member_id[member_area_id] = room.AreaId
    end
  end
  return rooms, representative_id_by_member_id
end

function s_CSM_H_HomesteadData:FindHouseAreaIDByWorldLocation(house_id, world_x, world_y, world_z)
  house_id = tonumber(house_id)
  world_x, world_y, world_z = tonumber(world_x), tonumber(world_y), tonumber(world_z)
  if nil == house_id or house_id <= 0 or nil == world_x or nil == world_y or nil == world_z then
    return nil
  end
  local area_rows = self:_GetHouseAreaRows(house_id)
  if nil == area_rows or nil == _SP.BaseType or nil == _SP.BaseType.FQuat or nil == _SP.BaseType.FRotator or nil == _SP.BaseType.FVector then
    return nil
  end
  local _, representative_id_by_member_id = self:_BuildHouseFurnitureRoomGroups(area_rows)
  
  local function Component(Value, UpperName, LowerName)
    if nil == Value then
      return nil
    end
    return tonumber(Value[UpperName] or Value[LowerName])
  end
  
  for _, area_row in ipairs(area_rows) do
    local location, rotation, scale = area_row.AreaLocation, area_row.AreaRotation, area_row.AreaScale
    local location_x = Component(location, "X", "x")
    local location_y = Component(location, "Y", "y")
    local location_z = Component(location, "Z", "z")
    local pitch = Component(rotation, "Pitch", "pitch")
    local yaw = Component(rotation, "Yaw", "yaw")
    local roll = Component(rotation, "Roll", "roll")
    local scale_x = Component(scale, "X", "x")
    local scale_y = Component(scale, "Y", "y")
    local scale_z = Component(scale, "Z", "z")
    if nil ~= location_x and nil ~= location_y and nil ~= location_z and nil ~= pitch and nil ~= yaw and nil ~= roll and nil ~= scale_x and nil ~= scale_y and nil ~= scale_z and scale_x > 0 and scale_y > 0 and scale_z > 0 then
      local area_quat = _SP.BaseType.FQuat.FromRotator(_SP.BaseType.FRotator:new(pitch, yaw, roll))
      local local_location = area_quat:GetInverse() * _SP.BaseType.FVector:new(world_x - location_x, world_y - location_y, world_z - location_z)
      local half_x, half_y, half_z = scale_x * 50, scale_y * 50, scale_z * 50
      if half_x >= math.abs(local_location.x) and half_y >= math.abs(local_location.y) and half_z >= math.abs(local_location.z) then
        local area_row_id = tonumber(area_row.ID)
        return representative_id_by_member_id[area_row_id] or area_row_id
      end
    end
  end
  return nil
end

function s_CSM_H_HomesteadData:GetHouseFurnitureRooms(house_id)
  house_id = tonumber(house_id)
  if nil == house_id or house_id <= 0 or 0 ~= house_id % 1 then
    return nil
  end
  local area_rows = self:_GetHouseAreaRows(house_id)
  if nil == area_rows then
    return nil
  end
  local rooms = self:_BuildHouseFurnitureRoomGroups(area_rows)
  return rooms
end

function s_CSM_H_HomesteadData:GetHouseFurnitureSlots(area_id)
  area_id = tonumber(area_id)
  if nil == area_id or area_id <= 0 or 0 ~= area_id % 1 then
    return nil
  end
  local area_table = self:_GetFurnitureTable("C_HomeAreaTable")
  if nil == area_table then
    return nil
  end
  local area_row = self:_FindFurnitureConfigRow(area_table, area_id)
  if nil == area_row then
    return nil
  end
  local area_rows = {}
  local target_map_id, target_area_id = tonumber(area_row.MapId), tonumber(area_row.AreaID)
  local seen_area_ids = {}
  for area_key, candidate_row in pairs(area_table) do
    local candidate_area_id = tonumber(candidate_row.ID or area_key)
    local bSameGroup = nil ~= target_map_id and nil ~= target_area_id and tonumber(candidate_row.MapId) == target_map_id and tonumber(candidate_row.AreaID) == target_area_id
    if nil ~= candidate_area_id and not seen_area_ids[candidate_area_id] and (candidate_area_id == area_id or bSameGroup) then
      seen_area_ids[candidate_area_id] = true
      area_rows[#area_rows + 1] = candidate_row
    end
  end
  table.sort(area_rows, function(left, right)
    return tonumber(left.ID) < tonumber(right.ID)
  end)
  local slot_ids = {}
  local seen = {}
  for _, member_area_row in ipairs(area_rows) do
    for _, slot_id in pairs(member_area_row.SlotIdList or {}) do
      slot_id = tonumber(slot_id)
      if nil ~= slot_id and not seen[slot_id] then
        seen[slot_id] = true
        slot_ids[#slot_ids + 1] = slot_id
      end
    end
  end
  table.sort(slot_ids)
  local cache = self:_GetFurnitureConfigCache()
  if nil == cache then
    return nil
  end
  local result = {}
  for _, slot_id in ipairs(slot_ids) do
    local slot_row = cache.SlotRowsByID[slot_id]
    if nil ~= slot_row and not self:_IsNoFurnitureSlot(slot_row.MountType) then
      result[#result + 1] = {SlotId = slot_id}
    end
  end
  return result
end

function s_CSM_H_HomesteadData:GetSlotFurnitureCandidates(position_id)
  position_id = tonumber(position_id)
  local house_id = self._CurrentInteriorHouseID
  if nil == position_id or position_id <= 0 or 0 ~= position_id % 1 then
    return nil
  end
  if nil == house_id then
    return nil
  end
  local furniture = self._FurnitureByHouse[house_id]
  if self._FurnitureInventoryReadyHouseIDs[house_id] ~= true or nil == furniture then
    return nil
  end
  local cache = self:_GetFurnitureConfigCache()
  local slot_row = nil ~= cache and cache.SlotRowsByID[position_id] or nil
  if nil == slot_row or self:_IsAIButlerSlot(slot_row.MountType) then
    return nil
  end
  local bSlotInHouse = false
  for _, area_row in ipairs(self:_GetHouseAreaRows(house_id) or {}) do
    for _, slot_id in pairs(area_row.SlotIdList or {}) do
      if tonumber(slot_id) == position_id then
        bSlotInHouse = true
        break
      end
    end
    if bSlotInHouse then
      break
    end
  end
  if not bSlotInHouse then
    return nil
  end
  local current_placement = furniture.placements[position_id]
  local current_furniture_id = nil ~= current_placement and tonumber(current_placement.furniture_id) or 0
  local inventory_by_id = {}
  for _, inventory in ipairs(furniture.inventory or {}) do
    local furniture_id = tonumber(inventory.furniture_id)
    if nil ~= furniture_id then
      inventory_by_id[furniture_id] = inventory
    end
  end
  local result = {}
  local furniture_ids = self:_GetRootMatchingFurnitureIds(slot_row, cache)
  for _, furniture_id in ipairs(furniture_ids) do
    local inventory = inventory_by_id[furniture_id]
    local count = nil ~= inventory and tonumber(inventory.count) or 0
    local used_count = nil ~= inventory and tonumber(inventory.used_count) or 0
    count = count or 0
    used_count = used_count or 0
    result[#result + 1] = {
      FurnitureId = furniture_id,
      ItemId = self:GetFurnitureItemID(furniture_id),
      Count = count,
      TotalCount = count,
      UsedCount = used_count,
      AvailableCount = math.max(count - used_count, 0),
      IsOwned = count > 0,
      IsOccupied = used_count > 0,
      IsEquipped = furniture_id == current_furniture_id
    }
  end
  return result
end

function s_CSM_H_HomesteadData:GetHouseAIButlerCandidates(house_id)
  return self:_GetHouseFurnitureCandidates(house_id, true)
end

function find_attached_furniture_id(attached_list, slot_path, path_index)
  local target_slot_id = slot_path[path_index]
  for _, attached in ipairs(attached_list or {}) do
    if tonumber(attached.attached_id) == target_slot_id then
      if path_index == #slot_path then
        return tonumber(attached.furniture_id)
      end
      return find_attached_furniture_id(attached.sub_attached_list, slot_path, path_index + 1)
    end
  end
  return nil
end

local function find_attached_node(attached_list, slot_path, path_index)
  local target_slot_id = tonumber(slot_path[path_index])
  for _, attached in ipairs(attached_list or {}) do
    if tonumber(attached.attached_id) == target_slot_id then
      if path_index == #slot_path then
        return attached
      end
      return find_attached_node(attached.sub_attached_list, slot_path, path_index + 1)
    end
  end
  return nil
end

function s_CSM_H_HomesteadData:_BuildSlotFurnitureCandidates(cache, size_type, mount_types, inventory_by_id, current_furniture_id)
  local result = {}
  local furniture_ids = self:_GetMatchingFurnitureIds(cache, size_type, mount_types)
  for _, furniture_id in ipairs(furniture_ids) do
    local inventory = inventory_by_id[furniture_id]
    local count = nil ~= inventory and tonumber(inventory.count) or 0
    local used_count = nil ~= inventory and tonumber(inventory.used_count) or 0
    count = count or 0
    used_count = used_count or 0
    result[#result + 1] = {
      FurnitureId = furniture_id,
      ItemId = self:GetFurnitureItemID(furniture_id),
      Count = count,
      TotalCount = count,
      UsedCount = used_count,
      AvailableCount = math.max(count - used_count, 0),
      IsOwned = count > 0,
      IsOccupied = used_count > 0,
      IsEquipped = furniture_id == current_furniture_id
    }
  end
  return result
end

function s_CSM_H_HomesteadData:GetFurnitureAttachedCandidates(position_id, slot_path)
  if nil ~= slot_path and type(slot_path) ~= "table" then
    return nil
  end
  local house_id = self._CurrentInteriorHouseID
  local furniture = nil ~= house_id and self._FurnitureByHouse[house_id] or nil
  local placement = nil ~= furniture and furniture.placements[tonumber(position_id)] or nil
  if nil == placement then
    return nil
  end
  slot_path = slot_path or {}
  local cache = self:_GetFurnitureConfigCache()
  if nil == cache then
    return nil
  end
  local parent_attached_list = placement.attached_list
  local slot_row = cache.SlotRowsByID[tonumber(position_id)]
  if nil == slot_row or self:_IsAIButlerSlot(slot_row.MountType) then
    return nil
  end
  local parent_furniture_id = tonumber(placement.furniture_id)
  if #slot_path > 0 then
    local target_node = find_attached_node(placement.attached_list, slot_path, 1)
    if nil == target_node or 0 == tonumber(target_node.furniture_id) then
      return nil
    end
    parent_attached_list = target_node.sub_attached_list
    parent_furniture_id = tonumber(target_node.furniture_id)
  end
  local parent_item = nil ~= parent_furniture_id and cache.ItemRowsByID[parent_furniture_id] or nil
  if nil == parent_item then
    return nil
  end
  local equipped_by_slot = {}
  for _, attached in ipairs(parent_attached_list or {}) do
    local attached_id = tonumber(attached.attached_id)
    if nil ~= attached_id then
      equipped_by_slot[attached_id] = tonumber(attached.furniture_id) or 0
    end
  end
  local inventory_by_id = {}
  for _, inventory in ipairs(furniture.inventory or {}) do
    local furniture_id = tonumber(inventory.furniture_id)
    if nil ~= furniture_id then
      inventory_by_id[furniture_id] = inventory
    end
  end
  local result = {}
  for _, container_id in ipairs(parent_item.ContainerSlotIDs or {}) do
    local attached_id = tonumber(container_id)
    local container = nil ~= attached_id and cache.ContainerRowsByID[attached_id] or nil
    if nil ~= container then
      result[#result + 1] = {
        SlotId = attached_id,
        Candidates = self:_BuildSlotFurnitureCandidates(cache, container.SizeType, container.MountTypes, inventory_by_id, equipped_by_slot[attached_id] or 0)
      }
    end
  end
  return result
end

return s_CSM_H_HomesteadData
