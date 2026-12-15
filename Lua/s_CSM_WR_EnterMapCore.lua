local s_CSM_WR_EnterMapCore = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WR_EnterMapCore:OnConstruct()
  self.LogicMapID = nil
  self.EnterMapMsg = nil
  self.EnterMapMsgCallback = {}
  self.FinishEnterMapMsg = nil
  self.FinishEnterMapMsgCallback = {}
  self.EnterMapRspEventHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ENTER_MAP.cmd, self, self.OnEnterMapRsp)
  self.FinishEnterMapEventHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FINISH_ENTER_MAP.cmd, self, self.OnFinishEnterMapRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetOnEstablish)
  self.MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  self.bHasRequestedEnterMap = false
  self.bWaitingEnterMap = false
  self.InSewer = false
  self.SewerWorldID = nil
  self.SewerMapID = nil
end

function s_CSM_WR_EnterMapCore:OnInitialize()
end

function s_CSM_WR_EnterMapCore:OnUnInitialize()
  self.LogicMapID = nil
  self.EnterMapMsg = nil
  self.EnterMapMsgCallback = {}
  self.FinishEnterMapMsg = nil
  self.FinishEnterMapMsgCallback = {}
  if nil ~= self.EnterMapRspEventHandle then
    _SP.NetWork:UnRegisterNetHandler(self.EnterMapRspEventHandle)
    self.EnterMapRspEventHandle = nil
  end
  if nil ~= self.FinishEnterMapEventHandle then
    _SP.NetWork:UnRegisterNetHandler(self.FinishEnterMapEventHandle)
    self.FinishEnterMapEventHandle = nil
  end
  if nil ~= self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
  self.MapDataTable = nil
end

function s_CSM_WR_EnterMapCore:OnNetOnEstablish()
  if self.bWaitingEnterMap then
    _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:OnNetOnEstablish, bWaitingEnterMap=%s", tostring(self.bWaitingEnterMap)))
    self:RequestEnterMap(self.CachedRequestEnterMapParam[1], self.CachedRequestEnterMapParam[2], self.CachedRequestEnterMapParam[3], self.CachedRequestEnterMapParam[4], self.CachedRequestEnterMapParam[5])
  end
end

function s_CSM_WR_EnterMapCore:GetNextReturnPos(TargetMapID)
  local ReturnPos = _SP.MsgEnum.EnmReturnPos
  local WorldType = _SP.DataManager.DataEnumTypeConfig.WorldType
  local CurrentMapData = self:GetMapDataForID(self:GetCurrentHostMapID())
  local TargetMapData = self:GetMapDataForID(TargetMapID)
  if not (CurrentMapData and TargetMapData) or CurrentMapData.WorldType ~= WorldType.MainWorld or TargetMapData.WorldType ~= WorldType.ParallelWorld then
    return ReturnPos.ENM_RETURN_POS_IGNORE
  end
  local WorldRegion = self.ParentSubModule
  WorldRegion:RefreshPlayerClosedLIState()
  if WorldRegion:IsPlayerInClosedLI() then
    return ReturnPos.ENM_RETURN_POS_NO_USE
  end
  local SystemObserver = self:GetOtherSubModule("SystemStateObserver")
  if SystemObserver and SystemObserver:CanUseReturnPos() then
    return ReturnPos.ENM_RETURN_POS_USE
  end
  return ReturnPos.ENM_RETURN_POS_NO_USE
end

function s_CSM_WR_EnterMapCore:RequestEnterMap(TargetMapID, teleportPointID, savePointID, bInLockNet, NextReturnPos)
  local MapType = self:GetMapTypeByMapID(TargetMapID)
  local bLockNet = bInLockNet or false
  _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:RequestEnterMap, TargetMapID=%s, MapType=%s", tostring(TargetMapID), tostring(MapType)))
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self.EnterMapMsg = nil
    local response = {
      id = _SP.MsgInfo.MsgType.SC_RES_ENTER_MAP.cmd,
      msg = {
        result = 0,
        role_id = 1,
        map_id = TargetMapID,
        teleport_id = teleportPointID or 0,
        savepoint_id = savePointID or 0
      }
    }
    self.bHasRequestedEnterMap = true
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ENTER_MAP, {}, false, true, response)
    _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:RequestEnterMap, Not NetMode, MapID=%s, MapType=%s", tostring(TargetMapID), tostring(MapType)))
  else
    self.EnterMapMsg = nil
    if nil == NextReturnPos then
      NextReturnPos = self:GetNextReturnPos(TargetMapID)
    end
    local body = {
      role_id = _SP.NetWork.PlayerInfo.role_id,
      map_id = TargetMapID,
      map_type = MapType,
      next_return_pos = NextReturnPos,
      teleport_id = teleportPointID or 0,
      savepoint_id = savePointID or 0
    }
    self.bHasRequestedEnterMap = true
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ENTER_MAP, body, bLockNet)
    self.CachedRequestEnterMapParam = {
      TargetMapID,
      teleportPointID,
      savePointID,
      bInLockNet,
      NextReturnPos
    }
    self.bWaitingEnterMap = true
    _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:RequestEnterMap, Real NetMode, MapID=%s, MapType=%s, NextReturnPos=%s", tostring(TargetMapID), tostring(MapType), tostring(NextReturnPos)))
  end
end

function s_CSM_WR_EnterMapCore:OnEnterMapRsp(MsgInfo)
  _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:OnEnterMapRsp"))
  if nil == MsgInfo then
    _SP.Logger.LogError(string.format("s_CSM_WR_EnterMapCore:OnEnterMapRsp, Msg is nil!"))
    return
  end
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError(string.format("s_CSM_WR_EnterMapCore:OnEnterMapRsp, EnterMapMsg result = %d, continue", MsgInfo.result))
    return
  end
  self.EnterMapMsg = {}
  _SP.CopyTable(MsgInfo, self.EnterMapMsg)
  for obj, func in pairs(self.EnterMapMsgCallback) do
    func(obj, self.EnterMapMsg)
  end
  self.EnterMapMsgCallback = {}
end

function s_CSM_WR_EnterMapCore:RegisterEnterMapMsgCallback(luaObject, Callback)
  if self.EnterMapMsg ~= nil then
    Callback(luaObject, self.EnterMapMsg)
    return self.EnterMapMsg, true
  else
    self.EnterMapMsgCallback[luaObject] = Callback
    return nil, false
  end
end

function s_CSM_WR_EnterMapCore:UnRegisterEnterMapMsgCallback(luaObject)
  self.EnterMapMsgCallback[luaObject] = nil
end

function s_CSM_WR_EnterMapCore:RequestFinishEnterMap(TargetMapID)
  local MapType = self:GetMapTypeByMapID(TargetMapID)
  _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:RequestFinishEnterMap, TargetMapID=%s, MapType=%s", tostring(TargetMapID), tostring(MapType)))
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self.FinishEnterMapMsg = nil
    local response = {
      id = _SP.MsgInfo.MsgType.CS_FINISH_ENTER_MAP.cmd,
      msg = {
        result = 0,
        role_id = 1,
        map_id = TargetMapID
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FINISH_ENTER_MAP, {}, true, true, response)
    _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:RequestFinishEnterMap, Not NetMode, MapID=%s, MapType=%s", tostring(TargetMapID), tostring(MapType)))
  else
    self.FinishEnterMapMsg = nil
    if _SP.NetWork:GetConnectionState() ~= _SP.NetWork.ConnectionState.Established then
      _SP.Logger.LogWarn("s_CSM_WR_EnterMapCore:RequestFinishEnterMap, network not established, return to StartUp")
      _SP.NetWork:ReturnToStartUp()
      return false
    end
    local body = {
      role_id = _SP.NetWork.PlayerInfo.role_id,
      map_id = TargetMapID,
      map_type = MapType
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FINISH_ENTER_MAP, body)
    _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:RequestFinishEnterMap, Real NetMode, MapID=%s, MapType=%s", tostring(TargetMapID), tostring(MapType)))
  end
  return true
end

function s_CSM_WR_EnterMapCore:OnFinishEnterMapRsp(MsgInfo)
  _SP.Logger.Log(string.format("s_CSM_WR_EnterMapCore:OnFinishEnterMapRsp"))
  if nil == MsgInfo then
    _SP.Logger.LogError(string.format("s_CSM_WR_EnterMapCore:OnFinishEnterMapRsp, Msg is nil!"))
    return
  end
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError(string.format("s_CSM_WR_EnterMapCore:OnFinishEnterMapRsp, FinishEnterMapMsg result = %d", MsgInfo.result))
    return
  end
  self.FinishEnterMapMsg = {}
  _SP.CopyTable(MsgInfo, self.FinishEnterMapMsg)
  self.LogicMapID = self.FinishEnterMapMsg.map_id
  for _, v in ipairs(self.FinishEnterMapMsgCallback) do
    v.Callback(v.luaObject, self.FinishEnterMapMsg)
  end
  self.FinishEnterMapMsgCallback = {}
end

function s_CSM_WR_EnterMapCore:RegisterFinishEnterMapMsgCallback(luaObject, Callback)
  if self.FinishEnterMapMsg ~= nil then
    Callback(luaObject, self.FinishEnterMapMsg)
    return self.FinishEnterMapMsg, true
  else
    self.FinishEnterMapMsgCallback[#self.FinishEnterMapMsgCallback + 1] = {luaObject = luaObject, Callback = Callback}
    return nil, false
  end
end

function s_CSM_WR_EnterMapCore:UnRegisterFinishEnterMapMsgCallback(luaObject)
  for i = #self.FinishEnterMapMsgCallback, 1, -1 do
    if self.FinishEnterMapMsgCallback[i].luaObject == luaObject then
      table.remove(self.FinishEnterMapMsgCallback, i)
    end
  end
end

function s_CSM_WR_EnterMapCore:GetCurrentMapID()
  if self.InSewer == true then
    return self.SewerMapID
  end
  return self.LogicMapID
end

function s_CSM_WR_EnterMapCore:GetCurrentHostMapID()
  return self.LogicMapID
end

function s_CSM_WR_EnterMapCore:SetCurrentMapID(MapID)
  if self.MapDataTable[MapID] == nil then
    _SP.Logger.LogError(string.format("s_CSM_WR_EnterMapCore:SetCurrentMapID, MapData invalid for MapID=%s", tostring(MapID)))
    return
  end
  self.LogicMapID = MapID
end

function s_CSM_WR_EnterMapCore:GetCurrentMapData()
  return self:GetMapDataForID(self:GetCurrentMapID())
end

function s_CSM_WR_EnterMapCore:GetMapDataForID(MapID)
  if nil ~= MapID and nil ~= self.MapDataTable then
    return self.MapDataTable[MapID]
  end
  return nil
end

function s_CSM_WR_EnterMapCore:GetMapTypeByMapID(MapID)
  local NetWorldType = 0
  if self.MapDataTable ~= nil and self.MapDataTable[MapID] ~= nil then
    local WorldType = self.MapDataTable[MapID].WorldType
    if WorldType == _SP.DataManager.DataEnumTypeConfig.WorldType.MainWorld then
      NetWorldType = 0
    elseif WorldType == _SP.DataManager.DataEnumTypeConfig.WorldType.ParallelWorld then
      NetWorldType = 2
    end
    return NetWorldType
  end
  _SP.Logger.LogError(string.format("s_CSM_WR_EnterMapCore:GetMapTypeByMapID, MapData invalid for MapID=%s, return default MainWorldType", tostring(MapID)))
  return NetWorldType
end

function s_CSM_WR_EnterMapCore:EnterSewer(SewerWorldID, SewerMapID)
  if self:GetMapDataForID(SewerMapID) == nil then
    _SP.Logger.LogError(string.format("s_CSM_WR_EnterMapCore:EnterSewer, MapData invalid for SewerMapID=%s", tostring(SewerMapID)))
    return false
  end
  self.InSewer = true
  self.SewerWorldID = SewerWorldID
  self.SewerMapID = SewerMapID
  return true
end

function s_CSM_WR_EnterMapCore:ExitSewer()
  self.InSewer = false
  self.SewerMapID = nil
  self.SewerWorldID = nil
end

return s_CSM_WR_EnterMapCore
