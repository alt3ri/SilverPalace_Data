local s_CSM_AS_AbyssMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AS_AbyssMain:OnConstruct()
  self.DataStore = _SP.MakeClass("Module/CommonSubModule/SubModule_AbyssSystem/Data/It_Abyss_DataStore").New(self)
  self.OnAbyssDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAbyssDataInfoReadyDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityQueryFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._bActivityQueryPending = false
  self._ActivityQueryContext = nil
  self.InfoHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ABYSS_INFO.cmd, self, self.OnAbyssInfoRsp)
  self.EnterHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ABYSS_ENTER.cmd, self, self.OnReqEnterAbyssRsp)
  self.FinsihHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ABYSS_FINISH.cmd, self, self.OnReqGiveUpProgressRsp)
  self.AwardHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ABYSS_STAR_AWARD.cmd, self, self.OnReqStarRewardRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self._QueryDisconnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnActivityQueryDisconnected)
  self.bAbyssDataValid = false
end

function s_CSM_AS_AbyssMain:OnInitialize(WaitingList)
  self.bReadyToEnterAbyss = false
  self:BuildAbyssRedotTree()
end

function s_CSM_AS_AbyssMain:OnUnInitialize()
  self:OnActivityQueryDisconnected()
  _SP.NetWork:UnRegisterNetHandler(self._QueryDisconnectedHandle)
  self._QueryDisconnectedHandle = nil
  self.OnActivityQueryFinished:RemoveAll()
  self.OnAbyssDataInfoReadyDelegate:RemoveAll()
  self.OnAbyssDataUpdateDelegate:RemoveAll()
  self.DataStore = nil
  _SP.NetWork:UnRegisterNetHandler(self.InfoHandle)
  _SP.NetWork:UnRegisterNetHandler(self.EnterHandle)
  _SP.NetWork:UnRegisterNetHandler(self.FinsihHandle)
  _SP.NetWork:UnRegisterNetHandler(self.AwardHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
end

function s_CSM_AS_AbyssMain:OnActive(WaitingList)
  local AbyssAutoOpen_Main = _SP.SystemFunctionController:GetSystemParam("AbyssAutoOpen_Main")
  if AbyssAutoOpen_Main then
    local AbyssID, Layer = string.match(AbyssAutoOpen_Main, "(%d+)#(%d*)")
    AbyssID = tonumber(AbyssID)
    Layer = tonumber(Layer)
    _SP.SystemFunctionController:SwitchMutexGroup("AbyssEntrance", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Entrance", {AbyssID = AbyssID})
  end
  _SP.SystemFunctionController:SetSystemParam("AbyssAutoOpen_Main", nil)
end

function s_CSM_AS_AbyssMain:OnEstablish()
  _SP.Logger.Log("s_CSM_AS_AbyssMain:OnEstablish")
  if self.WaitingAbyssDataHandle then
    _SP.Logger.Log("s_CSM_AS_AbyssMain:OnEstablish, re-send abyss info request")
    self:_RequestActivityQuery()
  end
end

function s_CSM_AS_AbyssMain:InitNetData(WaitingList)
  if not WaitingList then
    _SP.Logger.Log("s_CSM_AS_AbyssMain:InitNetData Invalid WaitingList")
  else
    self.WaitingAbyssDataHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. "AbyssData")
  end
  _SP.Logger.Log("s_CSM_AS_AbyssMain:InitNetData")
  if self:IsActivityQueryPending() then
    return true
  end
  self.bAbyssDataValid = false
  return self:_RequestActivityQuery()
end

function s_CSM_AS_AbyssMain:IsActivityQueryPending()
  return self._bActivityQueryPending
end

function s_CSM_AS_AbyssMain:PrepareActivityData(ActivityID, Context)
  return self:_RequestActivityQuery(Context)
end

function s_CSM_AS_AbyssMain:_RequestActivityQuery(Context)
  if self:IsActivityQueryPending() or not _SP.NetWork:IsNetMode() then
    return false
  end
  self._bActivityQueryPending = true
  self._ActivityQueryContext = Context
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ABYSS_INFO, {}, false)
  return true
end

function s_CSM_AS_AbyssMain:OnActivityQueryDisconnected()
  local Context = self._ActivityQueryContext
  local bPending = self._bActivityQueryPending
  self._bActivityQueryPending = false
  self._ActivityQueryContext = nil
  if bPending then
    self.OnActivityQueryFinished:Broadcast(Context and Context.ActivityID or 0, false, Context)
  end
end

function s_CSM_AS_AbyssMain:OnAbyssInfoRsp(MsgInfo)
  _SP.Logger.Log("s_CSM_AS_AbyssMain:OnAbyssInfoRsp")
  local Context = self._ActivityQueryContext
  self._bActivityQueryPending = false
  self._ActivityQueryContext = nil
  local bSuccess = nil ~= MsgInfo and 0 == MsgInfo.result and nil ~= MsgInfo.abyss_data
  if MsgInfo and 0 == MsgInfo.result then
    self.DataStore:InitAbyssInfoList(MsgInfo.active_abyss_list)
    if MsgInfo.abyss_data then
      self.DataStore:SetAbyssSnapShot(MsgInfo.abyss_data.cur_abyss_id, MsgInfo.abyss_data.cur_layer, MsgInfo.abyss_data.cur_room)
      self.DataStore:UpdateServerAbyssData(MsgInfo.abyss_data.abyss_list)
      self.bAbyssDataValid = true
      self.OnAbyssDataInfoReadyDelegate:Broadcast()
      self:UpdateAbyssRewardRedot()
    else
      _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnAbyssInfoRsp MsgInfo.abyss_data is empty")
    end
  elseif MsgInfo then
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnAbyssInfoRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
  if self.WaitingAbyssDataHandle then
    self.WaitingAbyssDataHandle:OnWaitingOver()
    self.WaitingAbyssDataHandle = nil
  end
  self.OnActivityQueryFinished:Broadcast(Context and Context.ActivityID or 0, bSuccess, Context)
end

function s_CSM_AS_AbyssMain:GetAbyssSnapShot()
  local SnapShot = self.DataStore:GetAbyssSnapShot()
  if nil ~= SnapShot then
    return {
      SnapShot.AbyssID,
      SnapShot.LayerIndex,
      SnapShot.RoomIndex
    }
  end
  return nil
end

function s_CSM_AS_AbyssMain:ReqEnterAbyss(AbyssID, LayerIndex, RoomIndex)
  _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:RequestEnterWP, AbyssID:%q, LayerIndex:%q, RoomIndex:%q", AbyssID, LayerIndex, RoomIndex)
  if not (AbyssID and LayerIndex) or not RoomIndex then
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:RequestEnterWP Invalid Param")
    return
  end
  if self.bReadyToEnterAbyss == true then
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:RequestEnterWP Already in entering process")
    return
  end
  self.EnterRequestBody = {
    abyss_id = AbyssID,
    layer = LayerIndex,
    room = RoomIndex
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ABYSS_ENTER, self.EnterRequestBody, true)
end

function s_CSM_AS_AbyssMain:OnReqEnterAbyssRsp(MsgInfo)
  if 0 == MsgInfo.result then
    local LayerTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable)
    local TargetMapID
    for _, v in pairs(LayerTable or {}) do
      if v.AbyssID == self.EnterRequestBody.abyss_id and v.LayerIndex == self.EnterRequestBody.layer then
        TargetMapID = v.MapID
        break
      end
    end
    if not TargetMapID then
      _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnReqEnterAbyssRsp AbyssID:%q, LayerIndex:%q not found in P_AbyssLayerTable", self.EnterRequestBody.abyss_id, self.EnterRequestBody.layer)
      return
    end
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if not WorldRegionModule then
      _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnReqEnterAbyssRsp, WorldRegionModule is nil")
      return
    end
    _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:OnReqEnterAbyssRsp, SwitchMap to %q", TargetMapID)
    self.bReadyToEnterAbyss = true
    WorldRegionModule:TravelToMap(TargetMapID)
  else
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnReqEnterAbyssRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_AS_AbyssMain:ReqGiveUpProgress()
  local SnapShot = self.DataStore:GetAbyssSnapShot()
  if not SnapShot then
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:ReqGiveUpProgress No Active Abyss Progress")
    return
  end
  _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:ReqGiveUpProgress, AbyssID:%q, LayerIndex:%q, RoomIndex:%q, FinishReason:GIVE_UP", SnapShot.AbyssID, SnapShot.LayerIndex, SnapShot.RoomIndex)
  local ReqBody = {
    abyss_id = SnapShot.AbyssID,
    is_win = false,
    finish_reason = _SP.MsgEnum.EnmAbyssFinishReason.ENM_ABYSS_FINISH_REASON_GIVE_UP
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ABYSS_FINISH, ReqBody, true)
end

function s_CSM_AS_AbyssMain:OnReqGiveUpProgressRsp(MsgInfo)
  if 0 == MsgInfo.result then
    _SP.Logger.Log("s_CSM_AS_AbyssMain:OnReqGiveUpProgressRsp Give up success")
    self.DataStore:SetAbyssSnapShot()
  else
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnReqGiveUpProgressRsp, result=%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_AS_AbyssMain:GetActiveAbyssList()
  if not self.DataStore.AbyssInfo then
    return {}
  end
  local Ret = {}
  for _, v in pairs(self.DataStore.AbyssInfo) do
    table.insert(Ret, v.ID)
  end
  return Ret
end

function s_CSM_AS_AbyssMain:GetCurrentAbyssID(bRotation)
  for _, AbyssID in pairs(self:GetActiveAbyssList()) do
    local AbyssData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssTable, AbyssID)
    if AbyssData then
      local bIsRotation = AbyssData.StartTime ~= nil and nil ~= AbyssData.EndTime
      if bIsRotation == bRotation then
        return AbyssID
      end
    end
  end
  return nil
end

function s_CSM_AS_AbyssMain:GetAbyssInfoByID(AbyssID)
  return self.DataStore:GetAbyssData(AbyssID)
end

function s_CSM_AS_AbyssMain:ReqAbyssStarReward(AbyssID)
  if not AbyssID then
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:ReqAbyssStarReward Invalid Param")
    return
  end
  _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:ReqAbyssStarReward, AbyssID:%q", AbyssID)
  local ReqBody = {abyss_id = AbyssID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_ABYSS_STAR_AWARD, ReqBody, true)
end

function s_CSM_AS_AbyssMain:OnReqStarRewardRsp(MsgInfo)
  _SP.Logger.Log("s_CSM_AS_AbyssMain:OnReqStarRewardRsp")
  if 0 == MsgInfo.result then
    local AbyssInfo = self:GetAbyssInfoByID(MsgInfo.abyss_id)
    if AbyssInfo then
      AbyssInfo.StarRewarded = MsgInfo.star_count
      _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:OnReqStarRewardRsp AbyssID:%q award received, current star count:%q", AbyssInfo.ID, AbyssInfo.StarRewarded)
      self:ShowObtainRewardUI(MsgInfo.award_list)
      self.OnAbyssDataUpdateDelegate:Broadcast(AbyssInfo.ID)
      self:UpdateAbyssRewardRedot()
    else
      _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnReqStarRewardRsp AbyssID:%q award received, but local data not exist", MsgInfo.abyss_id)
    end
  elseif MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_ITEM_HOLD_MAX and MsgInfo.result ~= _SP.MsgEnum.EnmTextCode.ENM_TEXT_PACKAGE_FULL then
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:OnReqStarRewardRsp, result:%q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_AS_AbyssMain:ShowObtainRewardUI(RewardList)
  local UIParam = {}
  for _, v in pairs(RewardList or {}) do
    table.insert(UIParam, {
      id = tonumber(v.item_id),
      num = tonumber(v.item_num)
    })
  end
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", UIParam, "ObtainItemsUI")
end

function s_CSM_AS_AbyssMain:LeaveAbyss()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    local DungeonModule = self:GetOtherSubModule("DungeonModule")
    if DungeonModule then
      local AbyssID, Layer = DungeonModule:GetCurrentAbyssInfo()
      _SP.SystemFunctionController:SetSystemParam("AbyssAutoOpen_Main", AbyssID .. "#" .. Layer)
    end
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.LogFormat("s_CSM_AS_AbyssMain:LeaveAbyss, back to mapid=%d", FinishEnterMapMsg.world_map_id)
    WorldRegionModule:TravelToMap(FinishEnterMapMsg.world_map_id)
  else
    _SP.Logger.LogWarn("s_CSM_AS_AbyssMain:LeaveAbyss, WorldRegionModule is nil")
  end
end

function s_CSM_AS_AbyssMain:BuildAbyssRedotTree()
  local RedDotClientConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AbyssTabTable)
    for _, v in pairs(TabTable or {}) do
      if v.ListID and next(v.ListID) then
        for _, AbyssID in pairs(v.ListID) do
          local TabDynamicInfos = {
            {
              RedDotConfigType = RedDotClientConfig.Abyss_TabID,
              DynamicId = v.ID
            },
            {
              RedDotConfigType = RedDotClientConfig.Abyss_AbyssID,
              DynamicId = AbyssID
            }
          }
          RedDotUIModule:AddMultiLayerDynamicRedDotNode(TabDynamicInfos)
        end
      end
    end
    local AbyssTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssTable)
    for _, v in pairs(AbyssTable or {}) do
      local TabDynamicInfos = {
        {
          RedDotConfigType = RedDotClientConfig.Abyss_AbyssID,
          DynamicId = v.ID
        },
        {
          RedDotConfigType = RedDotClientConfig.Abyss_AbyssReward,
          DynamicId = v.ID
        }
      }
      RedDotUIModule:AddMultiLayerDynamicRedDotNode(TabDynamicInfos)
    end
  end
end

function s_CSM_AS_AbyssMain:UpdateAbyssRewardRedot()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  local RedDotClientConfig = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local P_AbyssReward = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AbyssRewardTable)
  if not P_AbyssReward then
    return
  end
  local AbyssRewardMap = {}
  for _, v in pairs(P_AbyssReward) do
    local AbyssInfo = self:GetAbyssInfoByID(v.AbyssID)
    if AbyssInfo then
      if not AbyssRewardMap[v.AbyssID] then
        AbyssRewardMap[v.AbyssID] = {}
      end
      table.insert(AbyssRewardMap[v.AbyssID], v.Star)
    end
  end
  for _, StarList in pairs(AbyssRewardMap) do
    table.sort(StarList, function(a, b)
      return b < a
    end)
  end
  for AbyssID, StarList in pairs(AbyssRewardMap) do
    local AbyssInfo = self:GetAbyssInfoByID(AbyssID)
    if AbyssInfo then
      local StarRewarded = AbyssInfo.StarRewarded
      local StarTotal = AbyssInfo.StarTotal
      local bHasRedDot = false
      for _, RequiredStar in ipairs(StarList) do
        if RequiredStar <= StarTotal and RequiredStar > StarRewarded then
          RedDotUIModule:SetRedDotActive(RedDotClientConfig.Abyss_AbyssReward, AbyssID, true)
          bHasRedDot = true
        end
      end
      if bHasRedDot then
        RedDotUIModule:SetRedDotActive(RedDotClientConfig.Abyss_AbyssID, AbyssID, true)
      else
        RedDotUIModule:MarkDynamicRedDotRead(RedDotClientConfig.Abyss_AbyssID, {AbyssID})
      end
    end
  end
end

function s_CSM_AS_AbyssMain:PrintAllAbyssInfo()
  for _, AbyssInfo in pairs(self.DataStore.AbyssInfo) do
    _SP.Logger.LogFormat("AbyssID: %d | StarTotal: %d | StarRewarded: %d", AbyssInfo.ID or -1, AbyssInfo.StarTotal or 0, AbyssInfo.StarRewarded or 0)
    for _, LayerInfo in pairs(AbyssInfo.LayerList) do
      _SP.Logger.LogFormat("  LayerIndex: %d | Star: %d | Passed: %s", LayerInfo.LayerIndex or -1, LayerInfo.Star or 0, tostring(LayerInfo.bPassed))
    end
  end
  local SnapShot = self.DataStore:GetAbyssSnapShot()
  if SnapShot then
    _SP.Logger.LogFormat("AbyssSnapShot: AbyssID=%s, LayerIndex=%s, RoomIndex=%s", tostring(SnapShot.AbyssID), tostring(SnapShot.LayerIndex), tostring(SnapShot.RoomIndex))
  else
    _SP.Logger.Log("AbyssSnapShot is nil")
  end
end

return s_CSM_AS_AbyssMain
