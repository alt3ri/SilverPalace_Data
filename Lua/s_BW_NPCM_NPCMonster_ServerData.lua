local s_BW_NPCM_NPCMonster_ServerData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_NPCM_NPCMonster_ServerData:OnConstruct()
  self.MonsterListInCD = {}
  self.Delegate_MonsterInfo = nil
  self.Delegate_NPCMonsterCDChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_NPCM_NPCMonster_ServerData:OnInitializeNetworkData(WaitingList)
  self.Delegate_MonsterInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PATROL_MONSTER_RES.cmd, self, self.OnRecv_MonsterInfo)
  self.Delegate_MonsterCDNTF = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PATROL_MONSTER_NTF.cmd, self, self.OnRecv_MonsterCDNTF)
  if _SP.NetWork:IsNetMode() then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("NPCMonster_ServerData")
    self:Req_MonsterCDInfo()
  end
  if _SP.IsEditor and not self.ParentSubModule.bNPCDataByServer then
    self:OnMonsterDataResponse()
  elseif _SP.NetWork:IsNetMode() then
    self:Req_MonsterPositionInfo()
  end
end

function s_BW_NPCM_NPCMonster_ServerData:OnInitialize()
end

function s_BW_NPCM_NPCMonster_ServerData:OnUnInitialize()
  if self.Delegate_MonsterInfo then
    _SP.NetWork:UnRegisterNetHandler(self.Delegate_MonsterInfo)
    self.Delegate_MonsterInfo = nil
  end
  if self.Delegate_MonsterCDNTF then
    _SP.NetWork:UnRegisterNetHandler(self.Delegate_MonsterCDNTF)
    self.Delegate_MonsterCDNTF = nil
  end
  if self.NPCMonsterResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NPCMonsterResponseHandle)
    self.NPCMonsterResponseHandle = nil
  end
  self:WaitOver()
  self.MonsterListInCD = {}
end

function s_BW_NPCM_NPCMonster_ServerData:GetMonsterCDList()
  return _SP.SPUtil.MakeDeepConst(self.MonsterListInCD)
end

function s_BW_NPCM_NPCMonster_ServerData:IsMonsterInCD(NPCid)
  local inCD = self.MonsterListInCD[NPCid]
  if inCD then
    return true
  end
  return false
end

function s_BW_NPCM_NPCMonster_ServerData:Req_MonsterCDInfo()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PATROL_MONSTER_REQ, {}, false)
  self.WaitingReq_MonsterCDInfo = true
end

function s_BW_NPCM_NPCMonster_ServerData:Req_MonsterPositionInfo()
  local ClusterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_PatrolMonsterClusterTable)
  local AllMapIDs = {}
  if ClusterTable then
    for ID, MonsterData in pairs(ClusterTable) do
      AllMapIDs[MonsterData.BlockID] = true
    end
  end
  local MapIDs = {}
  for ID, _ in pairs(AllMapIDs) do
    MapIDs[#MapIDs + 1] = ID
  end
  self.NPCMonsterResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PATROL_MONSTER_POS_RES.cmd, self, self.OnMonsterDataResponse, MapIDs)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PATROL_MONSTER_POS_REQ, {block_list = MapIDs}, false)
  self.WaitingMonsterPositionInfo = true
end

function s_BW_NPCM_NPCMonster_ServerData:OnMonsterDataResponse(msg)
  if self.NPCMonsterResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NPCMonsterResponseHandle)
    self.NPCMonsterResponseHandle = nil
  end
  self.WaitingMonsterPositionInfo = nil
  local NPCMonsterManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UNPCMonsterManager.StaticClass())
  NPCMonsterManager:ResetClusterWorldTransforms()
  local Position = UE.FVector(0, 0, 0)
  local Rotation = UE.FRotator(0, 0, 0)
  if msg then
    for _, MonsterPos in ipairs(msg.monsters) do
      Rotation.Pitch = MonsterPos.rot.x / 100
      Rotation.Yaw = MonsterPos.rot.y / 100
      Rotation.Roll = MonsterPos.rot.z / 100
      Position.X = MonsterPos.pos.x / 100
      Position.Y = MonsterPos.pos.y / 100
      Position.Z = MonsterPos.pos.z / 100
      NPCMonsterManager:SetClusterWorldTransform(MonsterPos.id, Position, Rotation)
    end
  else
    local TableData = _SP.DataManager:GetServerTableReader():GetTable(_SP.DataManager.DBConfig.TableType.P_PatrolMonsterClusterTable)
    local Position = UE.FVector(0, 0, 0)
    local Rotation = UE.FRotator(0, 0, 0)
    for ID, MonsterData in pairs(TableData) do
      Rotation.Pitch = MonsterData.Rotation.pitch
      Rotation.Yaw = MonsterData.Rotation.yaw
      Rotation.Roll = MonsterData.Rotation.roll
      Position.X = MonsterData.Position.x
      Position.Y = MonsterData.Position.y
      Position.Z = MonsterData.Position.z
      NPCMonsterManager:SetClusterWorldTransform(ID, Position, Rotation)
    end
  end
  self:WaitOver()
end

function s_BW_NPCM_NPCMonster_ServerData:OnRecv_MonsterInfo(msg)
  self.WaitingReq_MonsterCDInfo = nil
  self:WaitOver()
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_BW_NPCM_NPCMonster_ServerData: result = %q", _SP.NetWork:GetErrorMessage(msg.result))
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowErrorCodeToast(msg.result)
    end
    return
  end
  local IdsStr = table.concat(msg.cd_monsters, ",")
  _SP.Logger.Log("xxxxxx NPCMonster_ServerData: OnRecv_MonsterInfo, cd_monsters count: %s", tostring(#msg.cd_monsters), IdsStr)
  for _, monsterID in pairs(msg.cd_monsters) do
    self.MonsterListInCD[monsterID] = true
  end
end

function s_BW_NPCM_NPCMonster_ServerData:OnRecv_MonsterCDNTF(msg)
  self.MonsterListInCD[msg.monster_id] = not msg.cd_is_ok
  _SP.Logger.Log("NPCMonster_ServerData: OnRecv_MonsterCDNTF, monster_id: %s, cd_is_ok: %s", tostring(msg.monster_id), tostring(msg.cd_is_ok))
  if self.Delegate_NPCMonsterCDChange then
    self.Delegate_NPCMonsterCDChange:Broadcast(msg.monster_id, msg.cd_is_ok)
  end
end

function s_BW_NPCM_NPCMonster_ServerData:RegisterMonsterCDChangeDelegate(luaObject, callback)
  return self.Delegate_NPCMonsterCDChange:Register(luaObject, callback)
end

function s_BW_NPCM_NPCMonster_ServerData:UnRegisterMonsterCDChangeDelegate(bindID)
  if self.Delegate_NPCMonsterCDChange then
    self.Delegate_NPCMonsterCDChange:UnRegister(bindID)
  end
end

function s_BW_NPCM_NPCMonster_ServerData:WaitOver()
  if self.WaitingMonsterPositionInfo or self.WaitingReq_MonsterCDInfo then
    return
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

return s_BW_NPCM_NPCMonster_ServerData
