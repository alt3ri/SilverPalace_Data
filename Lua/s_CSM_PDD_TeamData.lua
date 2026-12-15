local s_CSM_PDD_TeamData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local EChangeTeamLAType = {
  Invalid = 0,
  ToMainRole = 1,
  ChangeTmpTeam = 2,
  ActiveClientTeam = 3,
  DeActiveClientTeam = 4
}

function s_CSM_PDD_TeamData:RegisterOnActiveClientCharacterTeam(luaobject, callback, ...)
  return self.OnActiveClientCharacterTeamChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnActiveClientCharacterTeam(bindId)
  self.OnActiveClientCharacterTeamChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnDeActiveClientCharacterTeam(luaobject, callback, ...)
  return self.OnDeActiveClientCharacterTeamChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnDeActiveClientCharacterTeam(bindId)
  self.OnDeActiveClientCharacterTeamChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnMainCharacterChange(luaobject, callback, ...)
  return self.OnMainCharacterChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnMainCharacterChange(bindId)
  self.OnMainCharacterChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnTmpTeamCharacterChange(luaobject, callback, ...)
  return self.OnTmpTeamCharacterChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnTmpTeamCharacterChange(bindId)
  self.OnTmpTeamCharacterChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnTeamDataChange(luaobject, callback, ...)
  return self.OnTeamDataChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnTeamDataChange(bindId)
  self.OnTeamDataChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnActiveTeamChange(luaobject, callback, ...)
  return self.OnActiveTeamChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnActiveTeamChange(bindId)
  self.OnActiveTeamChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterTmpTeamChange(luaobject, callback, ...)
  if not self.OnTmpTeamChange then
    return nil
  end
  return self.OnTmpTeamChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterTmpTeamChange(bindId)
  if self.OnTmpTeamChange then
    self.OnTmpTeamChange:UnRegister(bindId)
  end
end

function s_CSM_PDD_TeamData:RegisterOnActiveTeamCharacterChange(luaobject, callback, ...)
  return self.OnActiveTeamCharacterChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnActiveTeamCharacterChange(bindId)
  self.OnActiveTeamCharacterChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterExitTeam(luaobject, callback, ...)
  return self.OnExitTeamMultiple:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterExitTeam(bindId)
  self.OnExitTeamMultiple:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnTemporary_Liquid_Pool_Change(luaobject, callback, ...)
  if not self.OnTemporary_Liquid_Pool_Change then
    return nil
  end
  return self.OnTemporary_Liquid_Pool_Change:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnTemporary_Liquid_Pool_Change(bindId)
  if self.OnTemporary_Liquid_Pool_Change then
    self.OnTemporary_Liquid_Pool_Change:UnRegister(bindId)
  end
end

function s_CSM_PDD_TeamData:RegisterChangeCharacterLAChange(luaobject, callback, ...)
  return self.OnChangeCharacterLAChange:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterChangeCharacterLAChange(bindId)
  self.OnChangeCharacterLAChange:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnTeamRoleCreated(luaobject, callback, ...)
  return self.OnTeamRoleCreated:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnTeamRoleCreated(bindId)
  self.OnTeamRoleCreated:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:RegisterOnTeamReconnected(luaobject, callback, ...)
  return self.OnTeamReconnected:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TeamData:UnRegisterOnTeamReconnected(bindId)
  self.OnTeamReconnected:UnRegister(bindId)
end

function s_CSM_PDD_TeamData:OnConstruct(waitingList)
  self.bHasInitTeamData = false
  self.MaxTeamMember = 4
  self.DebugOverrideCharacterIDList = nil
  self.DebugOverrideCharacterNum = nil
  self.CharacterCreateEvtBindID = nil
  self.IsDisConnected = false
  self.ForceGM = false
  self.TeamContainerTemplate = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/TeamContainer")
  self.BigWorldTeam = self.TeamContainerTemplate:new(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, self.MaxTeamMember)
  self.CurrentTeamContainer = self.BigWorldTeam
  self.CharacterSlotToIndex = {}
  self.CharacterIndexToSlot = {}
  self.ChangeTeamData = {OldCharacterID = 0, NewCharacterID = 0}
  self.TmpTeamMsgCopy = {
    req = {},
    sendRes = false
  }
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self.LocalDebugTeam = self.TeamContainerTemplate:new(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, self.MaxTeamMember)
    self.CurrentTeamContainer = self.LocalDebugTeam
  else
    self.MindSpaceTeam = self.TeamContainerTemplate:new(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, self.MaxTeamMember)
    self:ConstructMindSpaceTeam(self.MindSpaceTeam)
    self.TeamDataRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_TEAMS.cmd, self, self.OnTeamDataRsp)
    self.TeamUpdateRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NTF_CHARACTER_UPDATE_TEAM.cmd, self, self.OnTeamUpdateRsp)
    self.SwitchTeamRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_SWITCH_TEAM.cmd, self, self.OnTeamSwitchRsp)
    self.CurTeamRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_CUR_TEAM_RSP.cmd, self, self.OnCurTeamRsp)
    self.TempTeamUpdateEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_UPDATE_TMP_TEAM.cmd, self, self.OnTempTeamUpdateRsp)
    self.Temporary_Liquid_Pool_NtfEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TEMPORARY_LIQUID_POOL_NTF.cmd, self, self.OnTemporary_Liquid_Pool_Ntf)
    self.TmpTeamQueryEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_TMP_TEAM_QUERY.cmd, self, self.OnTmpTeamQueryRsp)
    self.SwitchMemberEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_SWITCH_MEMBER.cmd, self, self.OnCharacterSwitchMemberRsp)
    self.UpdateMainCharacerEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SWITCH_MAIN_CHARACTER.cmd, self, self.OnUpdateMainCharacterRsp)
    local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
    self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
    self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
  end
  self:InitMainRoleID()
  self.OnTeamDataChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActiveTeamChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActiveTeamCharacterChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnExitTeamMultiple = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTemporary_Liquid_Pool_Change = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterSwitchMember_Change = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTmpTeamChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChangeCharacterLAChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTmpTeamCharacterChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMainCharacterChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActiveClientCharacterTeamChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDeActiveClientCharacterTeamChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTeamRoleCreated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTeamReconnected = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CharacterData = self:GetSubModuleOtherSystem("CharacterData")
  self.ModuleConfig = self.ParentSubModule.SubModuleConfig
  self.TravelMap = false
  self:InitLAConfig()
  self.InSystemFunction = false
  self.ReviewTeam = false
  self._bWaitMainCharacterRsp = false
end

function s_CSM_PDD_TeamData:InitLAConfig()
  self.LAConfig = {
    ShowBlackScreen = true,
    ChangeTeamLAType = EChangeTeamLAType.Invalid,
    ChangeRoleIndex = 1,
    ChangeRoleToServer = true,
    ChangeCharacterIndex = 0,
    ChangeCharacterIstID = 0,
    IsSystemFuncBlackScreen = true,
    Transform = nil,
    Npc = nil
  }
end

function s_CSM_PDD_TeamData:OnInitialize(waitingList)
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.PddTeamData)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  if self.WorldRegion then
    self.RegisterOnTryTravelToMapHandle = self.WorldRegion:RegisterOnTryTravelToMap(self, self.TryTravelToMap)
  end
  self.BroadcastTmpCharacterChange = false
  self.TravelMap = false
  self:InitLAConfig()
end

function s_CSM_PDD_TeamData:OnInitializeNetworkData(waitingList)
  self.CharacterAttribute = self.ParentSubModule.OutsideAttribute:GetSubModuleSystem("CharacterOutsideAttribute")
  self.TempCharacterAttribute = self.ParentSubModule.OutsideAttribute:GetSubModuleSystem("TempCharacterOutsideAttribute")
  if self.bHasInitTeamData then
    return
  end
  self.NetDataWaitingHandle = waitingList:RegisterWaitingList("TeamData_NetWorkData")
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self:OnDebug()
  else
    self:ReqTeamData()
  end
end

function s_CSM_PDD_TeamData:OnDebug()
  local FakeMsgData = self:Debug_ConstructDebugTeamData()
  self:OnTeamDataRsp_Debug(FakeMsgData)
  local DebugTeamData = self:Debug_ConstructDebugTeamData_WithTeamID()
  self:OnTeamDataRsp_Debug_WithTeamID(DebugTeamData)
end

function s_CSM_PDD_TeamData:OnClear(waitingList)
end

function s_CSM_PDD_TeamData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.TeamDataRspEventId)
  _SP.NetWork:UnRegisterNetHandler(self.TeamUpdateRspEventId)
  _SP.NetWork:UnRegisterNetHandler(self.SwitchTeamRspEventId)
  _SP.NetWork:UnRegisterNetHandler(self.TempTeamUpdateEventId)
  _SP.NetWork:UnRegisterNetHandler(self.Temporary_Liquid_Pool_NtfEventId)
  _SP.NetWork:UnRegisterNetHandler(self.TmpTeamQueryEventId)
  _SP.NetWork:UnRegisterNetHandler(self.SwitchMemberEventId)
  _SP.NetWork:UnRegisterNetHandler(self.UpdateMainCharacerEventId)
  _SP.NetWork:UnRegisterNetHandler(self.CurTeamRspEventId)
  self.CurTeamRspEventId = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
  self.NetHandler_NetDisConnected = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
  self.NetHandler_NetEstablished = nil
  if self.RegisterOnTryTravelToMapHandle then
    self.WorldRegion:UnregisterOnTryTravelToMap(self.RegisterOnTryTravelToMapHandle)
    self.RegisterOnTryTravelToMapHandle = nil
  end
  self:UnRegisterCharacterCreateEvt()
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.PddTeamData)
  end
  self.TravelMap = false
  self.ReviewTeam = false
  self:InitLAConfig()
  self:_ClearMainCharacterReqState()
end

function s_CSM_PDD_TeamData:ReqTeamData()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_TEAMS, {}, false)
  _SP.Logger.Log("s_PlayerDetailData_TeamData:ReqTeamData: Send ReqTeamData to server.")
end

function s_CSM_PDD_TeamData:_TryRecoverCurrentTeamData(msg)
  local NormalTeamType = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE
  local CurTeam = msg.cur_team
  if CurTeam and CurTeam.team_type ~= nil and CurTeam.team_type ~= NormalTeamType then
    return nil
  end
  local ActiveTeamID = self.CurrentTeamContainer:GetActiveTeamIndex()
  local FallbackTeam, FallbackSlot
  for _, Team in pairs(msg.teams or {}) do
    if type(Team.team_id) == "number" and Team.team_id > 0 and type(Team.member_data) == "table" then
      local MemberSlot
      for _, Member in pairs(Team.member_data) do
        local Slot = Member.member_slot_id
        if type(Slot) == "number" and Slot >= 1 and Slot <= self.MaxTeamMember and (tonumber(Member.inst_id) or 0) > 0 then
          if Slot == (CurTeam and CurTeam.using_member_slot) then
            MemberSlot = Slot
            break
          end
          if nil == MemberSlot or Slot < MemberSlot then
            MemberSlot = Slot
          end
        end
      end
      if MemberSlot and (nil == FallbackTeam or Team.team_id == ActiveTeamID or FallbackTeam.team_id ~= ActiveTeamID and Team.team_id < FallbackTeam.team_id) then
        FallbackTeam, FallbackSlot = Team, MemberSlot
      end
    end
  end
  if nil == FallbackTeam then
    return nil
  end
  local RecoveredTeam = _SP.CopyTable(CurTeam or {}, {})
  RecoveredTeam.team_type = NormalTeamType
  RecoveredTeam.team_data = FallbackTeam
  RecoveredTeam.using_member_slot = FallbackSlot
  _SP.Logger.LogWarn(string.format("s_CSM_PDD_TeamData:OnTeamDataRsp: Missing cur_team.team_data, temporarily use team_id=%s member_slot=%s.", tostring(FallbackTeam.team_id), tostring(FallbackSlot)))
  return RecoveredTeam
end

function s_CSM_PDD_TeamData:_SkipInvalidTeamDataRsp(Reason)
  _SP.Logger.LogWarn("s_CSM_PDD_TeamData:OnTeamDataRsp: Skip invalid response, " .. Reason)
  self.ReviewTeam = false
  local WaitingHandle = self.NetDataWaitingHandle
  self.NetDataWaitingHandle = nil
  if WaitingHandle then
    WaitingHandle:OnWaitingOver()
  end
end

function s_CSM_PDD_TeamData:OnTeamDataRsp(msg)
  if nil == msg or 0 ~= msg.result then
    self:_SkipInvalidTeamDataRsp("result=" .. tostring(msg and msg.result))
    return
  end
  local cur_team = msg.cur_team
  if nil == cur_team or nil == cur_team.team_data then
    cur_team = self:_TryRecoverCurrentTeamData(msg)
    if nil == cur_team then
      self:_SkipInvalidTeamDataRsp("reason=CurrentTeamDataMissing teamType=" .. tostring(msg.cur_team and msg.cur_team.team_type))
      return
    end
  end
  local cur_team_data = cur_team.team_data
  local teamIdx = self:NetIndex2LuaIndex(cur_team_data.team_id)
  local memberIdx = self:NetIndex2LuaIndex(cur_team.using_member_slot)
  self:InitializeTeamData(msg.teams, cur_team, teamIdx, memberIdx)
  self:UpdateSlotToIndexMapping()
  self:SetCurActiveTeamIndex(cur_team.team_type, teamIdx)
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  GemDataSystem:InitGemData(msg.teams, cur_team)
  local btempTeam = self.CurrentTeamContainer:IsTempTeam()
  if not btempTeam then
    if nil ~= cur_team.attrib_data then
      for _, proto_data in pairs(cur_team.attrib_data) do
        self.CharacterAttribute:InitAttributeContainerFromProtocolData(proto_data, true)
      end
    end
  elseif nil ~= cur_team.attrib_data then
    for _, proto_data in pairs(cur_team.attrib_data) do
      self.TempCharacterAttribute:InitAttributeContainerFromProtocolData(proto_data, true)
    end
  end
  local bIsTempTeam = self.CurrentTeamContainer:IsTempTeam()
  if bIsTempTeam then
    _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
  end
  self:UpdateLiquid(cur_team.character_temporary_liquid)
  local CurrentTeamData = self.CurrentTeamContainer:GetActiveCharacterTeam()
  if nil == CurrentTeamData then
    _SP.Logger.LogWarn("c Current team data is empty.")
  else
    for _, inst_id in pairs(CurrentTeamData.characters or {}) do
      _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTeamDataRsp: Current team member inst_id = %d.", inst_id)
    end
    for _, character_id in pairs(CurrentTeamData.character_ids or {}) do
      _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTeamDataRsp: Current team member character_id = %d.", character_id)
    end
  end
  if self.IsDisConnected then
    self.OnTeamReconnected:Broadcast()
    self.IsDisConnected = false
  end
  if self.ReviewTeam then
    self:ForceStartAssembleCharactersFromLua()
  elseif self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
  end
end

function s_CSM_PDD_TeamData:RequestTeamData(waitingList)
  if not waitingList then
    return
  end
  self.ReviewTeam = true
  self.NetDataWaitingHandle = waitingList:RegisterWaitingList("TeamData_NetWorkData")
  self:ReqTeamData()
end

function s_CSM_PDD_TeamData:ReqSwitchTeam(inTeamID)
  local reqBody = {
    team_id = self:LuaIndex2NetIndex(inTeamID)
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_SWITCH_TEAM, reqBody)
  _SP.Logger.LogFormat("s_PlayerDetailData_TeamData:ReqSwitchTeam: Send ReqSwitchTeam to server, team_id = %d", inTeamID)
end

function s_CSM_PDD_TeamData:OnTeamSwitchRsp(msg)
  if msg and msg.result then
    if 0 == msg.result then
      if msg.attrib_data ~= nil then
        for _, proto_data in pairs(msg.attrib_data) do
          self.CharacterAttribute:InitAttributeContainerFromProtocolData(proto_data, true)
        end
      end
      self.CurrentTeamContainer:UpdateUsingMemberSlot(msg.using_member_slot)
      local newTeamIndex = self:NetIndex2LuaIndex(msg.team_id)
      self.CurrentTeamContainer:UpdateCurTeamDataOnSwitch(newTeamIndex, msg.using_member_slot)
      self:UpdateLiquid(msg.character_temporary_liquid)
      if self.BigWorldTeam:SetActiveTeamIndex(newTeamIndex) then
        local bSwitchTeam = true
        self.OnActiveTeamChange:Broadcast()
        self.OnActiveTeamCharacterChange:Broadcast(bSwitchTeam)
        _SP.Logger.Log("s_CSM_PDD_TeamData:OnTeamSwitchRsp: Switch team to " .. newTeamIndex)
      end
    elseif msg.result == 1104 then
      _SP.Logger.LogError("s_CSM_PDD_TeamData:OnTeamSwitchRsp: Invalid team ID.")
    elseif msg.result == 1105 then
      _SP.Logger.LogError("s_CSM_PDD_TeamData:OnTeamSwitchRsp: Invalid team member index.")
    elseif msg.result == 1107 then
      _SP.Logger.Log("s_CSM_PDD_TeamData:OnTeamSwitchRsp: No actual switch made, team is already active.")
    elseif msg.result == 1108 then
      _SP.Logger.Log("s_CSM_PDD_TeamData:OnTeamSwitchRsp: Cannot switch team at this time.")
    elseif msg.result == 1111 then
      _SP.Logger.Log("s_CSM_PDD_TeamData:OnTeamSwitchRsp: Cannot switch to the same team.")
    else
      _SP.Logger.LogError("s_CSM_PDD_TeamData:OnTeamSwitchRsp: Unknown error with code " .. tostring(msg.result))
    end
  end
end

function s_CSM_PDD_TeamData:ReqUpdateTeam(inTeamID, teamData)
  local currentTeam = self.CurrentTeamContainer:GetTeamConst(inTeamID)
  if nil == currentTeam then
    _SP.Logger.LogWarn("s_PlayerDetailData_TeamData:ReqUpdateTeam: Can't find team with id " .. inTeamID)
    return
  end
  local reqBody = self:MakeCS_TeamDataMsg(inTeamID, teamData)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CHARACTER_UPDATE_TEAM, reqBody)
  _SP.Logger.LogFormat("s_PlayerDetailData_TeamData:ReqUpdateTeam: Send ReqUpdateTeam to server, team_id = %d", inTeamID)
end

function s_CSM_PDD_TeamData:ReqChangeTeamName(inTeamID, newName)
  if nil == newName or "" == newName then
    _SP.Logger.LogWarn("s_PlayerDetailData_TeamData:ReqChangeTeamName: newName is inValid.")
    return
  end
  local reqBody = {team_id = inTeamID, name = newName}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_UPDATE_TEAM_NAME, reqBody, false)
  _SP.Logger.LogFormat("s_PlayerDetailData_TeamData:ReqChangeTeamName: Send ReqUpdateTeam to server, team_id = %d", inTeamID)
end

function s_CSM_PDD_TeamData:OnTeamUpdateRsp(msgaData)
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnTeamUpdateRsp")
  if msgaData and msgaData.result then
    if 0 == msgaData.result then
      local msg = msgaData
      if nil == msg then
        return
      end
      self.CurrentTeamContainer:UpdateTeamData(msgaData)
      self.CurrentTeamContainer:UpdateUsingMemberSlot(msg.using_member_slot)
      local currentTeam = self.CurrentTeamContainer:GetTeamRef(msgaData.team_data.team_id)
      if currentTeam then
        if msg.team_data.name then
          currentTeam.name = msg.team_data.name
        end
        local bNeedBroadcastActiveTeamCharacterChange = false
        if self.CurrentTeamContainer:GetActiveTeamIndex() == msg.team_data.team_id then
          for i, new_inst_id in ipairs(msg.team_data.member_data) do
            if currentTeam.characters[i] and new_inst_id.character_id ~= currentTeam.characters[i] then
              bNeedBroadcastActiveTeamCharacterChange = true
              break
            end
          end
          bNeedBroadcastActiveTeamCharacterChange = bNeedBroadcastActiveTeamCharacterChange or #msg.team_data.characters ~= #currentTeam.characters
        end
        self:UpdateSlotToIndexMappingByTeamIndex(msgaData.team_data.team_id)
        local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
        GemDataSystem:UpdateGemData(msgaData.team_data.team_id, msgaData.team_data)
        if nil ~= msgaData.attrib_data then
          for _, proto_data in pairs(msgaData.attrib_data) do
            self.CharacterAttribute:InitAttributeContainerFromProtocolData(proto_data, true)
          end
        end
        if nil ~= msgaData.character_temporary_liquid and self.CurrentTeamContainer:GetActiveTeamIndex() == msgaData.team_data.team_id then
          self:UpdateLiquid(msgaData.character_temporary_liquid)
        end
        self.OnTeamDataChange:Broadcast(msgaData.result)
        self.OnActiveTeamCharacterChange:Broadcast()
        self:ForceStartAssembleCharacterByGM()
      else
        _SP.Logger.LogError("s_CSM_PDD_TeamData:OnTeamUpdateRsp: Can't find team with id " .. msg.team_id)
      end
    elseif msgaData.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_CHARACTER_CANNOT_CLEAR_MEMBERS_IN_MAIN_TEAM or msgaData.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_CHARACTER_TEAM_MEMBER_ALL_DEAD then
      self:ShowErrorMsg(1010800027)
      self.OnTeamDataChange:Broadcast(msgaData.result)
    elseif msgaData.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_WORD_CHECK_FAILED then
      self:ShowErrorMsg(msgaData.result)
      self.OnTeamDataChange:Broadcast(msgaData.result)
    else
      self.OnTeamDataChange:Broadcast(msgaData.result)
      local errMsg = string.format("s_CSM_PDD_TeamData:OnTeamUpdateRsp: %s", _SP.NetWork:GetErrorMessage(msgaData.result))
      _SP.Logger.LogWarn(errMsg)
    end
  end
end

function s_CSM_PDD_TeamData:OnCurTeamRsp(msg)
  local msgData = msg
  _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnCurTeamRsp result = %d", msg.result)
  if msgData and msgData.result then
    if 0 == msgData.result then
      self:OnTempTeamNtf(msgData)
    else
      local PopupModule = self:GetOtherSubModule("Popup")
      if nil ~= PopupModule then
        PopupModule:ShowErrorCodeToast(msgData.result)
      end
    end
  end
end

function s_CSM_PDD_TeamData:SendRequestCurTeamData()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_CUR_TEAM_REQ, {})
  _SP.Logger.Log("s_CSM_PDD_TeamData:SendRequestCurTeamData")
end

function s_CSM_PDD_TeamData:OnTempTeamNtf(msg)
  if self.TravelMap then
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamNtf: PlayerInTravelMap.")
    self.ChangeTeamData = {OldCharacterID = 0, NewCharacterID = 0}
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    return
  end
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamNtf:Begin")
  if nil == msg or nil == msg.cur_team then
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamNtf: msg =nil")
    self.ChangeTeamData = {OldCharacterID = 0, NewCharacterID = 0}
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    return
  end
  if msg.cur_team.team_type == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    self:UpdateTmpTeamToMainTeamData(msg)
  else
    self:UpdateMainTeamToTempTeamData(msg)
  end
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamNtf:End")
end

function s_CSM_PDD_TeamData:UpdateTmpTeamToMainTeamData(msg)
  local TeamData = self:GetSubModuleOtherSystem("PddTempTeam")
  if TeamData then
    TeamData:RecycleTmpTeam(false)
  end
  if nil == msg or nil == msg.cur_team then
    self.OnActiveTeamCharacterChange:Broadcast()
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    return
  end
  _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateTmpTeamToMainTeamData. Src = %s , teamType = %s", msg.cur_team.team_src, msg.cur_team.team_type)
  self.BroadcastTmpCharacterChange = false
  local teamMember = msg.cur_team.team_data.member_data
  local bNeedBroadcastActiveTeamCharacterChange = true
  self:UpdateChangeTeamData(teamMember)
  if nil ~= msg.cur_team.attrib_data then
    for _, proto_data in pairs(msg.cur_team.attrib_data) do
      if not self.CharacterAttribute then
        self.CharacterAttribute = self.ParentSubModule.OutsideAttribute:GetSubModuleSystem("CharacterOutsideAttribute")
      end
      if self.CharacterAttribute then
        self.CharacterAttribute:InitAttributeContainerFromProtocolData(proto_data, true)
      end
    end
  end
  local teamData = _SP.SPUtil.MakeDeepConst(msg.cur_team)
  local team_id = tonumber(teamData.team_data.team_id)
  self.CurrentTeamContainer:UpdateCurTeamData(teamData)
  self.CurrentTeamContainer:SetActiveTeamIndex(team_id)
  self:UpdateSlotToIndexMappingByTeamIndex(team_id)
  local CurrentTeamData = self.CurrentTeamContainer:GetActiveCharacterTeam()
  if not CurrentTeamData or nil == CurrentTeamData.characters or 0 == #CurrentTeamData.characters then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateTmpTeamToMainTeamData: Current team data is empty.")
    self.OnActiveTeamCharacterChange:Broadcast()
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    return
  end
  for _, inst_id in pairs(CurrentTeamData.characters) do
    _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateTmpTeamToMainTeamData: Current team member inst_id = %d.", inst_id)
  end
  for _, character_id in pairs(CurrentTeamData.character_ids) do
    _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateTmpTeamToMainTeamData: Current team member character_id = %d.", character_id)
  end
  local gemData = msg.cur_team.team_data
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  GemDataSystem:UpdateGemData(team_id, gemData)
  self:UpdateLiquid(msg.cur_team.character_temporary_liquid)
  if bNeedBroadcastActiveTeamCharacterChange then
    self:RegisterCharacterCreateEvt()
    self.OnActiveTeamCharacterChange:Broadcast()
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager then
      RoleManager:ForceStartAssembleCharactersFromLua()
    end
  else
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    self.OnActiveTeamCharacterChange:Broadcast()
  end
  _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
end

function s_CSM_PDD_TeamData:UpdateMainTeamToTempTeamData(msg)
  if nil == msg or nil == msg.cur_team then
    self.OnActiveTeamCharacterChange:Broadcast()
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    return
  end
  self.BroadcastTmpCharacterChange = false
  _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateMainTeamToTempTeamData. Src = %s , teamType = %s", msg.cur_team.team_src, msg.cur_team.team_type)
  local teamMember = msg.cur_team.team_data.member_data
  local bNeedBroadcastActiveTeamCharacterChange = true
  self:UpdateChangeTeamData(teamMember)
  local curData = _SP.SPUtil.MakeDeepConst(msg.cur_team)
  self.CurrentTeamContainer:UpdateCurTeamData(curData)
  local CurTempTeam = self.CurrentTeamContainer:GetTeamRef(self.SubModuleConfig.Const.TEMP_TEAM_INDEX)
  self:UpdateSlotToIndexMappingByTeamIndex(self.SubModuleConfig.Const.TEMP_TEAM_INDEX)
  local gemData = msg.cur_team.team_data
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  GemDataSystem:UpdateGemData(self.SubModuleConfig.Const.TEMP_TEAM_INDEX, gemData)
  if nil ~= msg.cur_team.attrib_data and self.TempCharacterAttribute then
    for _, proto_data in pairs(msg.cur_team.attrib_data) do
      self.TempCharacterAttribute:InitAttributeContainerFromProtocolData(proto_data, true)
    end
  end
  self:UpdateLiquid(msg.cur_team.character_temporary_liquid)
  self.CurrentTeamContainer:SetActiveTeamIndex(self.SubModuleConfig.Const.TEMP_TEAM_INDEX)
  local CurrentTeamData = self.CurrentTeamContainer:GetActiveCharacterTeam()
  if nil == CurrentTeamData then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateMainTeamToTempTeamData: Current team data is empty.")
    self.OnActiveTeamCharacterChange:Broadcast()
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    return
  end
  for _, inst_id in pairs(CurrentTeamData.characters) do
    _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateMainTeamToTempTeamData: Current team member inst_id = %d.", inst_id)
  end
  for _, character_id in pairs(CurrentTeamData.character_ids) do
    _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateMainTeamToTempTeamData: Current team member character_id = %d.", character_id)
  end
  if bNeedBroadcastActiveTeamCharacterChange then
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateMainTeamToTempTeamData: NotifyStartAssembleCharactersFromLua.")
    self:RegisterCharacterCreateEvt()
    self.OnActiveTeamCharacterChange:Broadcast(true)
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager then
      RoleManager:ForceStartAssembleCharactersFromLua()
    end
  else
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamNtf: UpdateMainTeamToTempTeamData: No NotifyStartAssembleCharactersFromLua.")
    self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
    self.OnActiveTeamCharacterChange:Broadcast()
  end
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
end

function s_CSM_PDD_TeamData:UpdateChangeTeamData(ChangeTeamMember)
  self.ChangeTeamData.NewCharacterID = 0
  self.ChangeTeamData.OldCharacterID = 0
  local changeCharacters = {}
  for _, member in pairs(ChangeTeamMember) do
    changeCharacters[member.member_slot_id] = member.character_id
  end
  local tempTeam = self.CurrentTeamContainer:GetCurTeamCharacter()
  if tempTeam and tempTeam.character_ids and changeCharacters[1] and tempTeam.character_ids[1] then
    self.ChangeTeamData.NewCharacterID = changeCharacters[1]
    self.ChangeTeamData.OldCharacterID = tempTeam.character_ids[1]
  end
end

function s_CSM_PDD_TeamData:QueryTmpTeam(team_type, team_src)
  local TeamSrc = {}
  for k, src_v in pairs(team_src) do
    local data = {src = src_v, src_ext = 0}
    TeamSrc[#TeamSrc + 1] = data
  end
  local reqBody = {team_type = team_type, team_src = TeamSrc}
  self.CurrentTeamContainer:InitTempTeamData(team_type, team_src)
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  if GemDataSystem then
    for _, v in pairs(team_src) do
      GemDataSystem:InitGemData_Tmp(team_type, v, nil)
    end
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_TMP_TEAM_QUERY, reqBody, false)
  _SP.Logger.Log("s_CSM_PDD_TeamData:QueryTmpTeam")
end

function s_CSM_PDD_TeamData:OnTmpTeamQueryRsp(msgData)
  _SP.Logger.Log("cOnTmpTeamQueryRsp: msgData %s", msgData)
  if 0 ~= msgData.result then
    _SP.Logger.LogError("s_CSM_PDD_TeamData:OnTmpTeamQueryRsp: result is not 0.")
    return
  end
  self:UpdateTempTeamData(msgData)
end

function s_CSM_PDD_TeamData:UpdateTmpTeamData(team_type, teamData)
  _SP.Logger.LogFormat("s_CSM_PDD_TeamData:UpdateTmpTeamData: team_type %s", tostring(team_type))
  _SP.Logger.LogTable("s_CSM_PDD_TeamData:UpdateTmpTeamData teamData = ", teamData)
  local reqBody = {team_type = team_type, tmp_team_data = teamData}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_UPDATE_TMP_TEAM, reqBody, true)
end

function s_CSM_PDD_TeamData:UpdateTmpTeamGemData(team_type, teamData)
  local reqBody = {team_type = team_type, tmp_team_data = teamData}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TMP_TEAM_UPDATE_GEM_REQ, reqBody, true)
end

function s_CSM_PDD_TeamData:OnTempTeamUpdateRsp(msg)
  if msg and 0 == msg.result then
    self:UpdateTempTeamData(msg)
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamUpdateRsp: msg code %s ", msg)
  else
    if -24 ~= msg.result then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(msg.result)
    end
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTempTeamUpdateRsp: Unknown error with code " .. tostring(msg.result))
  end
end

function s_CSM_PDD_TeamData:UpdateTempTeamData(msgData)
  local team_type = msgData.team_type
  local teamData = msgData.tmp_team_data
  self.CurrentTeamContainer:UpdateTempTeamData(team_type, teamData)
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  if GemDataSystem then
    for _, v in pairs(teamData) do
      GemDataSystem:InitGemData_Tmp(team_type, v.team_src.src, v.team_data)
    end
  end
  local param = {team_type = team_type}
  self.OnTmpTeamChange:Broadcast(param)
end

function s_CSM_PDD_TeamData:OnTemporary_Liquid_Pool_Ntf(msg)
  if msg then
    self:UpdateLiquid(msg.character_temporary_liquid)
    _SP.Logger.LogFormat("s_CSM_PDD_TeamData:UpdateLiquid: msg = %s, ", msg)
  else
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTemporary_Liquid_Pool_Ntf: Unknown error with code ")
  end
end

function s_CSM_PDD_TeamData:UpdateLiquid(character_temporary_liquid)
  self.CurrentTeamContainer:UpdateTempLiquidPool(character_temporary_liquid)
  local temporary_liquid = self.CurrentTeamContainer:GetCurTeamTemporaryLiquid()
  self.OnTemporary_Liquid_Pool_Change:Broadcast(temporary_liquid)
  for key, value in pairs(temporary_liquid) do
    _SP.Logger.LogFormat("s_CSM_PDD_TeamData:UpdateLiquid: %s = %s, ", tostring(key), tostring(value))
  end
end

function s_CSM_PDD_TeamData:OnCharacterSwitchMemberRsp(msg)
  if msg and 0 == msg.result then
    local ret = self.CurrentTeamContainer:UpdateUsingMemberSlot(msg.using_member_slot)
    if not ret then
      _SP.Logger.LogError("s_CSM_PDD_TeamData:OnCharacterSwitchMemberRsp: UpdateUsingMemberSlot failed.")
      return
    end
    self.OnCharacterSwitchMember_Change:Broadcast(msg.using_member_slot)
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:OnCharacterSwitchMemberRsp: Unknown error with code " .. tostring(msg.result))
  end
end

function s_CSM_PDD_TeamData:MakeCS_TmpTeamDataMsg(team_type, team_src, teamData)
  local RetTable = {
    team_src = 0,
    team_data = {}
  }
  local data = self:MakeCS_TeamDataMsg(team_src, teamData)
  local teamid = self.CurrentTeamContainer:GetCurTeamData_Temp(team_type, team_src).team_id
  local teamname = self.CurrentTeamContainer:GetCurTeamData_Temp(team_type, team_src).team_name
  data.team_id = teamid
  data.team_name = teamname
  RetTable.team_src = {src = team_src, src_ext = 0}
  RetTable.team_data = data.team_data
  return RetTable
end

function s_CSM_PDD_TeamData:CheckGemData(gemdatas)
  for _, data in pairs(gemdatas) do
    if data.gem_itemid > 0 then
      return true
    end
  end
  return false
end

function s_CSM_PDD_TeamData:MakeCS_TeamDataMsg(inTeamID, teamDatas)
  local reqBody = {
    team_data = {}
  }
  local teamData = teamDatas
  local msgData = {
    team_id = 0,
    name = "",
    member_data = {}
  }
  msgData.team_id = inTeamID
  msgData.name = ""
  local Teams = {}
  local inst_id_list = teamData.characters
  local character_id_list = teamData.character_ids
  local gemdatas = teamData.character_gem_data
  if nil ~= inst_id_list and nil ~= character_id_list then
    for index = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAM_MEMBERS do
      local inst_id = inst_id_list[index] or 0
      local character_id = character_id_list[index] or 0
      local gemValid = false
      if nil ~= gemdatas and #gemdatas > 0 then
        gemValid = self:CheckGemData(gemdatas[index].gem_slots)
      end
      if 0 ~= inst_id and 0 ~= character_id or gemValid then
        local teamMemberData = {
          member_slot_id = index,
          inst_id = inst_id,
          character_id = character_id,
          gem_slots = {}
        }
        if nil ~= gemdatas and #gemdatas > 0 then
          local slot = gemdatas[index].gem_slots
          if nil ~= slot and #gemdatas > 0 then
            for index, value in ipairs(slot) do
              if value.gem_itemid > 0 then
                local teamGemData = {
                  gem_slot_id = 0,
                  gem_itemid = 0,
                  gem_state = _SP.MsgEnum.EnmGemState.EMPTY
                }
                teamGemData.gem_slot_id = index
                teamGemData.gem_itemid = value.gem_itemid
                teamGemData.gem_state = value.gem_state
                teamMemberData.gem_slots[#teamMemberData.gem_slots + 1] = teamGemData
              end
            end
          end
        end
        Teams[#Teams + 1] = teamMemberData
      end
    end
  end
  msgData.member_data = Teams
  reqBody.team_data = msgData
  return reqBody
end

function s_CSM_PDD_TeamData:ShowErrorMsg(err)
  if self:GetOtherSubModule("Popup") then
    local errcode = tonumber(err)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(errcode)
  else
    _SP.Logger.Log("s_CSM_PDD_TeamData:OnTeamUpdateRsp: Word check failed, but Popup module not found.")
  end
end

function s_CSM_PDD_TeamData:SetCurActiveTeamIndex(src, teamIdx)
  if src == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    self.CurrentTeamContainer:SetActiveTeamIndex(teamIdx)
  else
    self.CurrentTeamContainer:SetActiveTeamIndex(self.SubModuleConfig.Const.TEMP_TEAM_INDEX)
  end
end

function s_CSM_PDD_TeamData:TryTravelToMap(mapID)
  self.TravelMap = true
  _SP.Logger.Log("s_CSM_PDD_TeamData:TryTravelToMap: PlayerInTravelMap.")
end

function s_CSM_PDD_TeamData:InitializeTeamData(teams, temp_team, current_team_index, current_character_index)
  self.bHasInitTeamData = true
  if teams and not _SP.SPUtil.TableIsEmpty(teams) then
    self.CurrentTeamContainer:Initialize(teams, temp_team)
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:Received teams is nil or empty.")
  end
  if nil == current_team_index then
    _SP.Logger.Log("s_CSM_PDD_TeamData:Received current_team is nil. Set 1 as default.")
    current_team_index = 1
  end
  if temp_team.team_src then
    _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnTeamDataRsp: Currentteam Src = %d,SrcExt = %s,Type = %d", temp_team.team_src.src, tostring(temp_team.team_src.src_ext), temp_team.team_type)
  end
  self.ActiveCharacterSlotIndex = self:NetIndex2LuaIndex(current_character_index)
end

function s_CSM_PDD_TeamData:UpdateSlotToIndexMapping()
  local AllTeamListConst = self.CurrentTeamContainer:GetAllTeamListConst()
  for TeamIndex, TeamData in pairs(AllTeamListConst) do
    self:UpdateSlotToIndexMappingByTeamIndex(TeamIndex)
  end
  self:UpdateSlotToIndexMappingByTeamIndex(self.SubModuleConfig.Const.TEMP_TEAM_INDEX)
end

function s_CSM_PDD_TeamData:UpdateSlotToIndexMappingByTeamIndex(TeamIndex)
  local TeamData = self.CurrentTeamContainer:GetTeamConst(TeamIndex)
  if TeamData and TeamData.characters then
    local IndexToSlot = self.CharacterIndexToSlot[TeamIndex] or {}
    local SlotToIndex = self.CharacterSlotToIndex[TeamIndex] or {}
    local CharacterIndex = 1
    for SlotIndex, InstID in pairs(TeamData.characters) do
      if 0 ~= InstID then
        SlotToIndex[SlotIndex] = CharacterIndex
        IndexToSlot[CharacterIndex] = SlotIndex
        CharacterIndex = CharacterIndex + 1
      elseif SlotToIndex[SlotIndex] then
        SlotToIndex[SlotIndex] = nil
      end
    end
    self.CharacterIndexToSlot[TeamIndex] = IndexToSlot
    self.CharacterSlotToIndex[TeamIndex] = SlotToIndex
  end
end

function s_CSM_PDD_TeamData:ConstructMindSpaceTeam(inTeamContainer)
  local MainCharacterID = _SP.NetWork.ServerGlobalConfig.default_character
  if nil ~= MainCharacterID then
    local teamMemberData = {
      character_id = {MainCharacterID},
      inst_id = {MainCharacterID},
      member_slot_id = 1,
      gem_slots = {}
    }
    local teamGroup = {
      {
        name = "",
        team_id = 1,
        member_data = {teamMemberData}
      }
    }
    inTeamContainer:Initialize(teamGroup)
  end
end

function s_CSM_PDD_TeamData:GetActiveCharacterSlotIndexFromServer()
  return self.ActiveCharacterSlotIndex
end

function s_CSM_PDD_TeamData:GetAllTeamList()
  return self.CurrentTeamContainer:GetAllTeamList()
end

function s_CSM_PDD_TeamData:GetTeamConst(TeamID)
  return self.CurrentTeamContainer:GetTeamConst(TeamID)
end

function s_CSM_PDD_TeamData:GetTeamInstIDConst(TeamID)
  local retVal = self.CurrentTeamContainer:GetTeamConst(TeamID)
  if retVal and retVal.characters then
    return retVal.characters
  else
    return nil
  end
end

function s_CSM_PDD_TeamData:GetCurrentTeamID()
  if self.CurrentTeamContainer:GetActiveClientCharacterTeam() then
    return -1
  end
  local retVal = self.CurrentTeamContainer:GetActiveTeamIndex()
  if retVal then
    return retVal
  end
  _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetCurrentTeam: current team is nil.")
end

function s_CSM_PDD_TeamData:GetCurrentTeam()
  local retVal = self.CurrentTeamContainer:GetActiveTeamConst()
  if retVal then
    return retVal
  end
  _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetCurrentTeam: current team is nil.")
end

function s_CSM_PDD_TeamData:GetCurrentTeamCharacterIDs()
  local retVal = self.CurrentTeamContainer:GetActiveTeamConst()
  if retVal and retVal.characters then
    return retVal.characters
  end
  _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetCurrentTeamCharacterIDs: current team is nil or characters is nil.")
end

function s_CSM_PDD_TeamData:GetCurrentTeamCharacterIDsConst()
  return self:GetCurrentTeamCharacterIDs()
end

function s_CSM_PDD_TeamData:GetCurrentTeamCharacterCharacterIDsConst()
  local retVal = self.CurrentTeamContainer:GetActiveTeamConst()
  if retVal and retVal.character_ids then
    return retVal.character_ids
  end
  _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetCurrentTeamCharacterCharacterIDsConst: current team is nil or characters is nil.")
end

function s_CSM_PDD_TeamData:IsCharacterInCurrentTeam(inst_id)
  local current_team = self.CurrentTeamContainer:GetActiveTeamConst()
  if current_team and current_team.characters then
    for _, existing_inst_id in pairs(current_team.characters) do
      if existing_inst_id == inst_id then
        return true
      end
    end
  end
  return false
end

function s_CSM_PDD_TeamData:NetIndex2LuaIndex(index)
  return index
end

function s_CSM_PDD_TeamData:LuaIndex2NetIndex(index)
  return index
end

function s_CSM_PDD_TeamData:GetCharacterIndexToSlot(TeamIndex, Index)
  if not self.CharacterIndexToSlot[TeamIndex] then
    return nil
  end
  return self.CharacterIndexToSlot[TeamIndex][Index]
end

function s_CSM_PDD_TeamData:GetCharacterSlotToIndex(TeamIndex, Slot)
  if not self.CharacterSlotToIndex[TeamIndex] then
    return nil
  end
  return self.CharacterSlotToIndex[TeamIndex][Slot]
end

function s_CSM_PDD_TeamData:GetCurrentCharacterIndexToSlot(Index)
  return self:GetCharacterIndexToSlot(self:GetCurrentTeamID(), Index)
end

function s_CSM_PDD_TeamData:GetCurrentCharacterSlotToIndex(Slot)
  return self:GetCharacterSlotToIndex(self:GetCurrentTeamID(), Slot)
end

function s_CSM_PDD_TeamData:GetCurTeamData_Temp(team_type, index)
  return self.CurrentTeamContainer:GetCurTeamData_Temp(team_type, index)
end

function s_CSM_PDD_TeamData:GetCurTeamTemporaryLiquid()
  return self.CurrentTeamContainer:GetCurTeamTemporaryLiquid()
end

function s_CSM_PDD_TeamData:GetCurrentCharacterTeamIDs_Temp(team_type, team_src)
  local retVal = self.CurrentTeamContainer:GetCurTeamData_Temp(team_type, team_src)
  if retVal and retVal.characters then
    return retVal.characters
  else
    _SP.Logger.Log("s_CSM_PDD_TeamData:GetCurrentCharacterTeamIDs_Temp: current team is nil or character_ids is nil.")
    return nil
  end
end

function s_CSM_PDD_TeamData:GetCurrentCharacterTeamIDsConst_Temp(team_type, index)
  local retVal = self.CurrentTeamContainer:GetCurTeamData_Temp_Const(team_type, index)
  if retVal and retVal.character_ids then
    return retVal.character_ids
  else
    _SP.Logger.Log("s_CSM_PDD_TeamData:GetCurrentCharacterTeamIDsConst_Temp: current team is nil or character_ids is nil.")
    return nil
  end
end

function s_CSM_PDD_TeamData:GetTeamDataConst_Temp(team_type, index)
  return self.CurrentTeamContainer:GetCurTeamData_Temp_Const(team_type, index)
end

function s_CSM_PDD_TeamData:IsTempTeam()
  return self.CurrentTeamContainer:IsTempTeam()
end

function s_CSM_PDD_TeamData:CanUseAffix()
  return self.CurrentTeamContainer:CanUseAffix()
end

function s_CSM_PDD_TeamData:IsNormalTeam()
  return self.CurrentTeamContainer:IsNormalTeam()
end

function s_CSM_PDD_TeamData:TrySwitchTeam(newTeamIndex)
  if not newTeamIndex then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:TrySwitchTeam: newTeamIndex is nil.")
    return
  end
  local newTeam = self.CurrentTeamContainer:GetCharacterTeam(newTeamIndex)
  if not newTeam then
    newTeam = self.CurrentTeamContainer:GetTeam(newTeamIndex)
    if not newTeam then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:TrySwitchTeam: Can't find team with index " .. newTeamIndex)
      return
    end
  end
  local bHasCharacter = _SP.SPUtil.CountTableNum(newTeam.characters) > 0
  if not bHasCharacter then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:TrySwitchTeam: Team " .. newTeamIndex .. " has no character.")
    return
  end
  if newTeamIndex == self.CurrentTeamContainer:GetActiveTeamIndex() then
    _SP.Logger.Log("s_CSM_PDD_TeamData:TrySwitchTeam: Team " .. newTeamIndex .. " is already active.")
    return
  end
  if newTeam.characters and _SP.SPUtil.CountTableNum(newTeam.characters) > 0 then
    local res = self:CheckSelectTeamCharacterState(newTeam.characters)
    if false == res then
      return
    end
  end
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    self:ReqSwitchTeam(newTeamIndex)
  elseif self.CurrentTeamContainer:SetActiveTeamIndex(newTeamIndex) then
    local bSwitchTeam = true
    self.OnActiveTeamChange:Broadcast()
    self.OnActiveTeamCharacterChange:Broadcast(bSwitchTeam)
  end
end

function s_CSM_PDD_TeamData:_BuildValidatedCharacterIDs(character_inst_id_list)
  local character_ids = {}
  local uniqueCharacterIDList = {}
  local CharacterData = self:GetSubModuleOtherSystem("CharacterData")
  for index, inst_id in ipairs(character_inst_id_list) do
    if 0 ~= inst_id then
      if not CharacterData:HasCharacter(inst_id) then
        _SP.Logger.LogWarn("s_CSM_PDD_TeamData:_BuildValidatedCharacterIDs: inst_id " .. inst_id .. " is not in CharacterTable.")
        return nil
      end
      if uniqueCharacterIDList[inst_id] then
        _SP.Logger.LogWarn("s_CSM_PDD_TeamData:_BuildValidatedCharacterIDs: inst_id " .. inst_id .. " is duplicated.")
        return nil
      end
      uniqueCharacterIDList[inst_id] = true
    end
    character_ids[index] = CharacterData:GetCharacterIDByInstID(inst_id)
  end
  return character_ids
end

function s_CSM_PDD_TeamData:_ApplyGemServerDataToTeamCopy(teamCopy, gemData)
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  teamCopy.character_gem_data = GemDataSystem:TeamGemDataToServerData(gemData)
end

function s_CSM_PDD_TeamData:SetTeamCharacterID(teamIndex, slotIndex, new_inst_id, teamType)
  local teamCopy
  local teamType = teamType or 0
  if 0 ~= teamType then
    teamCopy = self:SetTeamCharacterID_TmpTeam(teamIndex, teamType, slotIndex, new_inst_id)
  else
    teamCopy = self:SetTeamCharacterID_Normal(teamIndex, slotIndex, new_inst_id)
  end
  return teamCopy
end

function s_CSM_PDD_TeamData:SetTeamCharacterID_Normal(teamIndex, slotIndex, new_inst_id)
  if not new_inst_id then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetTeamCharacterID: new_inst_id invalid")
    return "Invalid new_inst_id"
  end
  if not teamIndex then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetTeamCharacterID: teamIndex is nil.")
    return "Invalid teamIndex"
  end
  local teamCopy = self.CurrentTeamContainer:GetCharacterTeam(teamIndex)
  if nil == teamCopy then
    teamCopy = self.CurrentTeamContainer:GetTeam(teamIndex)
    if nil == teamCopy then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetTeamCharacterID: Can't find team with index " .. teamIndex)
      return "Invalid teamIndex"
    end
  end
  local netMode = _SP.NetWork:IsNetMode()
  if teamIndex == self.CurrentTeamContainer:GetActiveTeamIndex() then
    local bAnyCharacterExist = false
    for _, inst_id in pairs(teamCopy.characters) do
      if 0 ~= inst_id then
        bAnyCharacterExist = true
        break
      end
    end
    if netMode and not bAnyCharacterExist then
      _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterID: Team " .. teamIndex .. " has no character.")
      return "No character in current team"
    end
  end
  if 0 == new_inst_id then
    if nil == teamCopy.characters[slotIndex] then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:RemoveCharacterFromSlot: Slot " .. slotIndex .. " is empty or invalid.")
      return
    end
    teamCopy.characters[slotIndex] = 0
    teamCopy.character_ids[slotIndex] = 0
  else
    local swapFlag = false
    if netMode then
      for i, inst_id in pairs(teamCopy.characters) do
        if new_inst_id == inst_id then
          if i == slotIndex then
            _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterID: inst_id " .. inst_id .. " is already in slot " .. slotIndex)
            return
          else
            local swapTmp = teamCopy.characters[slotIndex]
            teamCopy.characters[slotIndex] = new_inst_id
            teamCopy.characters[i] = swapTmp
            swapTmp = teamCopy.character_ids[slotIndex]
            teamCopy.character_ids[slotIndex] = self:_GetTeamCharacterIDByInstID(new_inst_id)
            teamCopy.character_ids[i] = swapTmp
            swapFlag = true
            break
          end
        end
      end
    else
      for i, inst_id in ipairs(teamCopy.characters) do
        if new_inst_id == inst_id then
          local swapTmp = teamCopy.characters[slotIndex]
          teamCopy.characters[slotIndex] = new_inst_id
          teamCopy.characters[i] = swapTmp
          teamCopy.character_ids[slotIndex] = self:_GetTeamCharacterIDByInstID(new_inst_id)
          teamCopy.character_ids[i] = self:_GetTeamCharacterIDByInstID(swapTmp)
          swapFlag = true
          break
        end
      end
    end
    if not swapFlag then
      teamCopy.characters[slotIndex] = new_inst_id
      teamCopy.character_ids[slotIndex] = self:_GetTeamCharacterIDByInstID(new_inst_id)
    end
  end
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  local GemData = GemDataSystem:GenerateTempTeamGemsBySingle(teamIndex, slotIndex, new_inst_id)
  if not GemData then
    _SP.Logger.LogError("s_CSM_PDD_TeamData:SetTeamCharacterIDList: Team " .. teamIndex .. " Gem's Data generate failed.")
    return
  end
  self:_ApplyGemServerDataToTeamCopy(teamCopy, GemData)
  if netMode then
    local res = self:CheckChangeTeamState(teamIndex, teamCopy.characters)
    if false == res then
      return "Invalid teamIndex"
    end
    self:ReqUpdateTeam(teamIndex, teamCopy)
    return "Success"
  else
    local teamRef = self.CurrentTeamContainer:GetCharacterTeamRef(teamIndex)
    local teamRefOld = self.CurrentTeamContainer:GetTeamRef(teamIndex)
    teamRef.characters = teamCopy.characters
    teamRef.character_ids = teamCopy.character_ids
    teamRef.team_inst_id_list = teamCopy.characters
    self:UpdateSlotToIndexMappingByTeamIndex(teamIndex)
    _SP.CopyTable(teamCopy, teamRefOld)
    self.OnTeamDataChange:Broadcast()
    if teamIndex == self.CurrentTeamContainer:GetActiveTeamIndex() then
      self.OnActiveTeamCharacterChange:Broadcast()
    end
  end
end

function s_CSM_PDD_TeamData:CheckChangeTeamState(teamIndex, team_inst_id_list)
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    return true
  end
  local ret = false
  local bIsSameTeam = teamIndex == self.CurrentTeamContainer:GetActiveTeamIndex()
  if bIsSameTeam then
    local allRemove = true
    for i, id in pairs(team_inst_id_list) do
      if 0 ~= id then
        allRemove = false
        break
      end
    end
    if true == allRemove then
      return true
    end
    for i, inst_id in pairs(team_inst_id_list) do
      if 0 ~= inst_id then
        ret = self:CheckTeamCharacterHP(inst_id)
        if ret then
          ret = true
          break
        end
      end
    end
  else
    ret = true
  end
  if false == ret then
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010800025)
    else
      _SP.Logger.Log("s_CSM_PDD_TeamData:CheckChangeTeamState: Word check failed, but Popup module not found.")
    end
  end
  return ret
end

function s_CSM_PDD_TeamData:CheckTeamCharacterHP(inst_id)
  local ret = true
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:CheckTeamCharacterHP: Module \"PlayerDetailDataModule\" not found !")
    return ret
  end
  local currentHP = PlayerDetailDataModule:GetCharacterCurrentHp(inst_id)
  if currentHP <= 0 then
    ret = false
  end
  return ret
end

function s_CSM_PDD_TeamData:CheckSelectTeamCharacterState(teamCharacterInstIDs)
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    return true
  end
  local ret = false
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:CheckSelectTeamCharacterState: Module \"PlayerDetailDataModule\" not found !")
    return ret
  end
  for i, inst_id in pairs(teamCharacterInstIDs) do
    if 0 ~= inst_id then
      local currentHP = PlayerDetailDataModule:GetCharacterCurrentHp(inst_id)
      if currentHP > 0 then
        ret = true
        break
      end
    end
  end
  if false == ret then
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010800026)
    else
      _SP.Logger.Log("s_CSM_PDD_TeamData:CheckSelectTeamCharacterState: Word check failed, but Popup module not found.")
    end
  end
  return ret
end

function s_CSM_PDD_TeamData:SetTeamCharacterIDList(teamIndex, character_inst_id_list, teamType)
  _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList:Begin")
  if self.TravelMap then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList: PlayerInTravelMap.")
    return
  end
  local bIsTmpTeam = teamType or 0
  if 0 ~= bIsTmpTeam then
    return self:SetTeamCharacterIDList_TmpTeam(teamIndex, teamType, character_inst_id_list)
  else
    return self:SetTeamCharacterIDList_Normal(teamIndex, character_inst_id_list)
  end
end

function s_CSM_PDD_TeamData:SetTeamCharacterIDList_Normal(teamIndex, character_inst_id_list)
  if not character_inst_id_list then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetCharacterTeamCharacterIDList: character_id_list is nil.")
    return false
  end
  if not teamIndex then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetCharacterTeamCharacterIDList: teamIndex is nil.")
    return false
  end
  local teamCopy = self.CurrentTeamContainer:GetTeam(teamIndex)
  if nil == teamCopy then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetCharacterTeamCharacterIDList: Can't find team with index " .. teamIndex)
    return false
  end
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    if teamIndex == self.CurrentTeamContainer:GetActiveTeamIndex() then
      local bAnyCharacterExist = false
      for _, inst_id in ipairs(teamCopy.characters) do
        if 0 ~= inst_id then
          bAnyCharacterExist = true
          break
        end
      end
      if not bAnyCharacterExist then
        _SP.Logger.Log("s_CSM_PDD_TeamData:SetCharacterTeamCharacterIDList: Team " .. teamIndex .. " has no character.")
        return "No character in current team"
      end
    end
    local character_ids = self:_BuildValidatedCharacterIDs(character_inst_id_list)
    if not character_ids then
      return false
    end
    teamCopy.characters = character_inst_id_list
    teamCopy.character_ids = character_ids
    if self:CheckChangeTeamState(teamIndex, teamCopy.characters) == false then
      return false
    end
    local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
    local GemData = GemDataSystem:GenerateTempTeamGemsByList(teamIndex, teamCopy.characters)
    if not GemData then
      _SP.Logger.LogError("s_CSM_PDD_TeamData:SetCharacterTeamCharacterIDList: Team " .. teamIndex .. " Gem's Data generate failed.")
      return false
    end
    self:_ApplyGemServerDataToTeamCopy(teamCopy, GemData)
    self:ReqUpdateTeam(teamIndex, teamCopy)
  else
    local teamData = self.CurrentTeamContainer:GetTeamRef(teamIndex)
    local characters = {}
    local character_ids = {}
    local slot_count = math.max(#(teamData.characters or {}), #character_inst_id_list)
    for index = 1, slot_count do
      local inst_id = character_inst_id_list[index] or 0
      characters[index] = inst_id
      character_ids[index] = self:_GetTeamCharacterIDByInstID(inst_id)
    end
    teamCopy.characters = characters
    teamCopy.character_ids = character_ids
    local teamRef = self.CurrentTeamContainer:GetCharacterTeamRef(teamIndex)
    local teamRefOld = self.CurrentTeamContainer:GetTeamRef(teamIndex)
    teamRef.team_inst_id_list = characters
    teamRef.character_ids = character_ids
    teamRef.characters = characters
    _SP.CopyTable(teamCopy, teamRefOld)
    self:UpdateSlotToIndexMappingByTeamIndex(teamIndex)
    self.OnTeamDataChange:Broadcast()
    if teamIndex == self.CurrentTeamContainer:GetActiveTeamIndex() then
      self.OnActiveTeamCharacterChange:Broadcast()
    end
  end
  return true
end

function s_CSM_PDD_TeamData:SetGemData(TeamIndex, character_gem_data)
  local TeamCopy = self.CurrentTeamContainer:GetTeam(TeamIndex)
  if nil == TeamCopy then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetTeamCharacterIDList: Can't find team with index " .. TeamIndex)
    return false
  end
  TeamCopy.character_gem_data = character_gem_data
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    self:ReqUpdateTeam(TeamIndex, TeamCopy)
  else
  end
end

function s_CSM_PDD_TeamData:ChangeTeamName(inTeamID, newName)
  if nil == newName or "" == newName then
    _SP.Logger.LogWarn("s_PlayerDetailData_TeamData:ReqUpdateTeam: newName is inValid.")
    return
  end
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    self:ReqChangeTeamName(inTeamID, newName)
  else
    local currentTeamRef = self.CurrentTeamContainer:GetTeamRef(inTeamID)
    currentTeamRef.name = newName
    _SP.Logger.LogFormat("s_PlayerDetailData_TeamData:ChangeTeamName: Change team name to %s", newName)
    return
  end
  _SP.Logger.LogFormat("s_PlayerDetailData_TeamData:ChangeTeamName: Send ReqUpdateTeam to server, team_id = %d", inTeamID)
end

function s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam(teamIndex, teamType, character_inst_id_list)
  _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam:Begin")
  if not character_inst_id_list then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam: character_id_list is nil.")
    return false
  end
  if not teamIndex then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam: teamIndex is nil.")
    return false
  end
  local teamCopy = self.CurrentTeamContainer:GetCurTeamData_Temp_Copy(teamType, teamIndex)
  if nil == teamCopy then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam: Can't find team with index " .. teamIndex)
    return false
  end
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    local character_ids = self:_BuildValidatedCharacterIDs(character_inst_id_list)
    if not character_ids then
      return false
    end
    local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
    local GemData = GemDataSystem:GenerateTempTeamGemsByList(teamIndex, character_inst_id_list, teamType)
    teamCopy.characters = character_inst_id_list
    teamCopy.character_ids = character_ids
    self:_ApplyGemServerDataToTeamCopy(teamCopy, GemData)
    local TeamTable = {}
    local data = self:MakeCS_TmpTeamDataMsg(teamType, teamIndex, teamCopy)
    TeamTable[#TeamTable + 1] = data
    self:UpdateTmpTeamData(teamType, TeamTable)
    return true
  end
end

function s_CSM_PDD_TeamData:SetTeamCharacterID_TmpTeam(teamIndex, teamType, slotIndex, new_inst_id)
  _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterID_TmpTeam:Begin")
  if not new_inst_id then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterID_TmpTeam: new_inst_id invalid")
    return "Invalid new_inst_id"
  end
  if not teamIndex then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCSetTeamCharacterID_TmpTeamharacterID: teamIndex is nil.")
    return "Invalid teamIndex"
  end
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  local GemData = GemDataSystem:GenerateTempTeamGemsBySingle(teamIndex, slotIndex, new_inst_id, teamType)
  local teamCopy = self.CurrentTeamContainer:GetCurTeamData_Temp(teamType, teamIndex)
  if 0 == new_inst_id then
    if teamCopy.characters[slotIndex] == nil then
      _SP.Logger.Log("s_CSM_PDD_TeamData:RemoveCharacterFromSlot: Slot " .. slotIndex .. " is empty or invalid.")
      return
    end
    teamCopy.characters[slotIndex] = 0
    teamCopy.character_ids[slotIndex] = 0
  else
    local swapFlag = false
    for i, inst_id in pairs(teamCopy.characters) do
      if new_inst_id == inst_id then
        if i == slotIndex then
          _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterID_TmpTeam: inst_id " .. inst_id .. " is already in slot " .. slotIndex)
          return
        else
          local swapTmp = teamCopy.characters[slotIndex]
          teamCopy.characters[slotIndex] = new_inst_id
          teamCopy.characters[i] = swapTmp
          swapTmp = teamCopy.character_ids[slotIndex]
          teamCopy.character_ids[slotIndex] = self.ParentSubModule:GetCharacterIDByInstID(new_inst_id)
          teamCopy.character_ids[i] = swapTmp
          swapFlag = true
          break
        end
      end
    end
    if not swapFlag then
      teamCopy.characters[slotIndex] = new_inst_id
      teamCopy.character_ids[slotIndex] = self.ParentSubModule:GetCharacterIDByInstID(new_inst_id)
    end
  end
  if not GemData then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterID_TmpTeam: Team " .. teamIndex .. " Gem's Data generate failed.")
    return
  end
  self:_ApplyGemServerDataToTeamCopy(teamCopy, GemData)
  local TeamTable = {}
  local data = self:MakeCS_TmpTeamDataMsg(teamType, teamIndex, teamCopy)
  TeamTable[#TeamTable + 1] = data
  self:UpdateTmpTeamData(teamType, TeamTable)
  return "Success"
end

function s_CSM_PDD_TeamData:SetGemData_TmpTeam(teamIndex, teamType, character_gem_data, isWantedPoster)
  _SP.Logger.Log("s_CSM_PDD_TeamData:SetGemData_TmpTeam:Begin")
  if self.TravelMap then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetGemData_TmpTeam: PlayerInTravelMap.")
    return
  end
  local teams = self.CurrentTeamContainer:GetCurTeamData_Temp_Copy(teamType, teamIndex)
  if nil == teams then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetGemData_TmpTeam: Can't find team with type " .. teamType)
    return false
  end
  teams.character_gem_data = character_gem_data
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    local TeamTable = {}
    local data = self:MakeCS_TmpTeamDataMsg(teamType, teamIndex, teams)
    TeamTable[#TeamTable + 1] = data
    if nil == isWantedPoster or false == isWantedPoster then
      self:UpdateTmpTeamData(teamType, TeamTable)
    else
      self:UpdateTmpTeamGemData(teamType, data)
    end
  else
  end
end

function s_CSM_PDD_TeamData:SetTeamCharacterIDList_MultipleTeams(teamType, TeamDataList)
  _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList_MultipleTeams:Begin")
  local TeamTable = {}
  local ret = self:TablesHaveCommonValues(TeamDataList)
  if ret then
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetTeamCharacterIDList_MultipleTeams: TeamDataList have common values.")
    return false
  end
  for teamIndex, character_inst_id_list in pairs(TeamDataList) do
    local teamCopy = self:GetTmpTeamSingleData(teamType, teamIndex, character_inst_id_list)
    local data = self:MakeCS_TmpTeamDataMsg(teamType, teamIndex, teamCopy)
    TeamTable[#TeamTable + 1] = data
  end
  self:UpdateTmpTeamData(teamType, TeamTable)
  return true
end

function s_CSM_PDD_TeamData:TablesHaveCommonValues(teamData)
  local seenPlayers = {}
  for teamId, members in pairs(teamData) do
    for _, playerId in ipairs(members) do
      if 0 ~= playerId then
        if seenPlayers[playerId] then
          return true
        end
        seenPlayers[playerId] = teamId
      end
    end
  end
  return false
end

function s_CSM_PDD_TeamData:GetTmpTeamSingleData(teamType, teamIndex, character_inst_id_list)
  local teamCopy = self.CurrentTeamContainer:GetCurTeamData_Temp_Copy(teamType, teamIndex)
  if nil == teamCopy then
    _SP.Logger.Log("s_CSM_PDD_TeamData:GetTmpTeamSingleData: Can't find team with index " .. teamIndex)
    return false
  end
  local character_ids = self:_BuildValidatedCharacterIDs(character_inst_id_list)
  if not character_ids then
    return false
  end
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  local GemData = GemDataSystem:GenerateTempTeamGemsByList(teamIndex, character_inst_id_list, teamType)
  teamCopy.characters = character_inst_id_list
  teamCopy.character_ids = character_ids
  self:_ApplyGemServerDataToTeamCopy(teamCopy, GemData)
  return teamCopy
end

function s_CSM_PDD_TeamData:CheckCanEnterDungeon(teamType, teamIndex)
  local ret = false
  local teamCopy = {}
  for _, id in pairs(teamIndex) do
    local teamData = self.CurrentTeamContainer:GetCurTeamData_Temp(teamType, id)
    if teamData then
      teamCopy[#teamCopy + 1] = teamData
    end
  end
  if teamCopy and _SP.SPUtil.CountTableNum(teamCopy) > 0 then
    for _, teamData in pairs(teamCopy) do
      for index, inst_id in ipairs(teamData.characters) do
        if 0 ~= inst_id then
          ret = true
          break
        end
      end
    end
  end
  if false == ret then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010800014)
  end
  return ret
end

function s_CSM_PDD_TeamData:GetCurTeamTmpCharacters()
  local ret = {}
  local realID = self.CurrentTeamContainer:GetCurTeamDataRealId()
  local TmpTeam = self:GetTmpTeamTableDataByID(realID)
  if nil == TmpTeam then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetCurTmpCharacterTableData: Can't find team with index " .. realID)
    return ret
  end
  local TmpCharactersData = TmpTeam.TmpCharacters
  if nil == TmpCharactersData then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetCurTmpCharacterTableData: Can't find TmpCharacters with index " .. realID)
    return ret
  end
  _SP.CopyTable(TmpCharactersData, ret)
  return ret
end

function s_CSM_PDD_TeamData:GetTmpTeamTableDataByID(TeamIndex)
  local TmpTeamTableData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpTeamTable, TeamIndex)
  return TmpTeamTableData or nil
end

function s_CSM_PDD_TeamData:GetTmpCharacterTableByID(ID)
  local TmpCharacterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpCharacterTable, ID)
  return TmpCharacterData or nil
end

function s_CSM_PDD_TeamData:GetTmpCharacterDataBy_CharacterID(CharacterID)
  local data
  local TmpCharacterData = self:GetCurTeamTmpCharacters()
  for index, c_id in ipairs(TmpCharacterData) do
    if 0 ~= c_id then
      local TmpCharacter = self:GetTmpCharacterTableByID(c_id)
      if nil ~= TmpCharacter and TmpCharacter.Character_ID == CharacterID then
        data = TmpCharacter
        break
      end
    end
  end
  return data or nil
end

function s_CSM_PDD_TeamData:GetTmpCharacterDataBy_InstID(in_inst_id)
  local data
  local curTeam = self.CurrentTeamContainer:GetCurTeamCharacter()
  if nil == curTeam then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetTmpCharacterDataBy_InstID: Can't find team with index " .. curTeam)
    return nil
  end
  local cid_Index = 0
  for index, inst_id in pairs(curTeam.characters) do
    if inst_id == in_inst_id then
      cid_Index = index
      break
    end
  end
  local Cid = 0
  for index, C_id in pairs(curTeam.character_ids) do
    if index == cid_Index then
      Cid = C_id
      break
    end
  end
  if 0 == Cid then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:GetTmpCharacterDataBy_InstID: Can't find CharacterID with index " .. cid_Index)
    return nil
  end
  data = self:GetTmpCharacterDataBy_CharacterID(Cid)
  return data
end

function s_CSM_PDD_TeamData:GetTeamDataList_Temp(teamType, teamIndex)
  local table = {}
  for _, index in pairs(teamIndex) do
    local teamDatas = self.CurrentTeamContainer:GetCurTeamData_Temp_Copy(teamType, index)
    table[#table + 1] = teamDatas
  end
  return table
end

function s_CSM_PDD_TeamData:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnGameSystemActivePrepare")
  OutActivePrepareParams.PlayFadeIn = true
  if self.LAConfig.IsSystemFuncBlackScreen == false then
    OutActivePrepareParams.PlayFadeIn = false
  end
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  self.InSystemFunction = true
end

function s_CSM_PDD_TeamData:OnGameSystemActiveStart(Params)
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnGameSystemActiveStart")
  if self.LAConfig.ChangeTeamLAType == EChangeTeamLAType.ActiveClientTeam then
    self:ActiveClientCharacterTeam()
    return
  end
  if self.LAConfig.ChangeTeamLAType == EChangeTeamLAType.DeActiveClientTeam then
    local index = self.CurrentTeamContainer:GetClientCharacterIndex()
    self:ForceStartAssembleCharactersFromLua(nil, index, false)
    return
  end
  if self.LAConfig.ChangeRoleToServer then
    self:ChangeMainRole()
  else
    self:ExitSystem()
  end
end

function s_CSM_PDD_TeamData:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnGameSystemDeActivePrepare")
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutDeActivePrepareParams.PlayFadeIn = true
  if self.LAConfig.IsSystemFuncBlackScreen == false then
    OutDeActivePrepareParams.PlayFadeIn = false
  end
end

function s_CSM_PDD_TeamData:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnGameSystemDeActiveStart")
  self.InSystemFunction = false
  self:InitLAConfig()
  self.OnMainCharacterChange:Broadcast()
  self.GameplaySystemHandle:OnSystemDeActiveFinished()
end

function s_CSM_PDD_TeamData:StartSystem()
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.PddTeamData, {})
    _SP.Logger.Log("s_CSM_PDD_TeamData:StartSystem, PushRequest")
  end
end

function s_CSM_PDD_TeamData:ExitSystem()
  self.OnTmpTeamCharacterChange:Broadcast(self.ChangeTeamData)
  self.ChangeTeamData = {OldCharacterID = 0, NewCharacterID = 0}
  _SP.Logger.Log("s_CSM_PDD_TeamData:ExitSystem")
  if self.ReviewTeam then
    self.ReviewTeam = false
    if self.NetDataWaitingHandle then
      self.NetDataWaitingHandle:OnWaitingOver()
    end
  end
  if self.LAConfig.ChangeTeamLAType ~= EChangeTeamLAType.Invalid then
    self:UnRegisterCharacterCreateEvt()
    if self.LAConfig.ChangeTeamLAType == EChangeTeamLAType.ToMainRole then
      self:_ClearMainCharacterReqState()
      self:SelectMainCharacter(self.LAConfig.ChangeRoleIndex)
    end
    if self.LAConfig.ChangeTeamLAType == EChangeTeamLAType.ActiveClientTeam then
      self.OnActiveClientCharacterTeamChange:Broadcast()
    end
    if self.LAConfig.ChangeTeamLAType == EChangeTeamLAType.DeActiveClientTeam then
      self.OnDeActiveClientCharacterTeamChange:Broadcast()
    end
    self:DeActiveSystem()
    if self.LAConfig.ChangeTeamLAType == EChangeTeamLAType.ToMainRole then
      self.OnChangeCharacterLAChange:Broadcast()
    end
    if false == self.InSystemFunction then
      self:InitLAConfig()
    end
  end
end

function s_CSM_PDD_TeamData:DeActiveSystem()
  if self.InSystemFunction then
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
  end
end

function s_CSM_PDD_TeamData:OnRequestExitTeam()
  self.OnActiveTeamCharacterChange:Broadcast()
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if RoleManager then
    self:RegisterCharacterCreateEvt()
    RoleManager:ForceStartAssembleCharactersFromLua()
  else
    self:OnCharacterCreated()
  end
end

function s_CSM_PDD_TeamData:RegisterCharacterCreateEvt()
  self:UnRegisterCharacterCreateEvt()
  self.RoleManagerCharacterCreatedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnCharacterCreated)
  _SP.Logger.Log("s_CSM_PDD_TeamData:RegisterCharacterCreateEvt")
end

function s_CSM_PDD_TeamData:UnRegisterCharacterCreateEvt()
  if self.RoleManagerCharacterCreatedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RoleManagerCharacterCreatedHandle)
    self.RoleManagerCharacterCreatedHandle = nil
  end
end

function s_CSM_PDD_TeamData:OnCharacterCreated()
  self:UnRegisterCharacterCreateEvt()
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TeamData:OnCharacterCreated OnTeamRoleCreated Broadcast")
  self.OnTeamRoleCreated:Broadcast()
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TeamData:OnCharacterCreated OnExitTeamMultiple Broadcast")
  self.OnExitTeamMultiple:Broadcast()
  self:ExitSystem()
end

function s_CSM_PDD_TeamData:SetMainRoleToTeam(teamIndex, slotIndex, new_inst_id)
  if not new_inst_id then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetMainRoleToTeam: new_inst_id invalid")
    self:ExitSystem()
    return
  end
  if not teamIndex then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetMainRoleToTeam: teamIndex is nil.")
    self:ExitSystem()
    return
  end
  local teamCopy = self.CurrentTeamContainer:GetCharacterTeam(teamIndex)
  if nil == teamCopy then
    teamCopy = self.CurrentTeamContainer:GetTeam(teamIndex)
    if nil == teamCopy then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetMainRoleToTeam: Can't find team with index " .. teamIndex)
      self:ExitSystem()
      return
    end
  end
  local netMode = _SP.NetWork:IsNetMode()
  if 0 == new_inst_id then
    if nil == teamCopy.characters[slotIndex] then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetMainRoleToTeam: Slot " .. slotIndex .. " is empty or invalid.")
      self:ExitSystem()
      return
    end
    teamCopy.characters[slotIndex] = 0
    teamCopy.character_ids[slotIndex] = 0
  else
    local swapFlag = false
    if netMode then
      for i, inst_id in pairs(teamCopy.characters) do
        if new_inst_id == inst_id then
          if i == slotIndex then
            break
          end
          local swapTmp = teamCopy.characters[slotIndex]
          teamCopy.characters[slotIndex] = new_inst_id
          teamCopy.characters[i] = swapTmp
          swapTmp = teamCopy.character_ids[slotIndex]
          teamCopy.character_ids[slotIndex] = self.ParentSubModule:GetCharacterIDByInstID(new_inst_id)
          teamCopy.character_ids[i] = swapTmp
          swapFlag = true
          break
        end
      end
    else
      for i, inst_id in ipairs(teamCopy.characters) do
        if new_inst_id == inst_id then
          local swapTmp = teamCopy.characters[slotIndex]
          teamCopy.characters[slotIndex] = new_inst_id
          teamCopy.characters[i] = swapTmp
          teamCopy.character_ids[slotIndex] = new_inst_id
          teamCopy.character_ids[i] = swapTmp
          swapFlag = true
          break
        end
      end
    end
    if not swapFlag then
      teamCopy.characters[slotIndex] = new_inst_id
      teamCopy.character_ids[slotIndex] = self.ParentSubModule:GetCharacterIDByInstID(new_inst_id)
    end
  end
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  local GemData = GemDataSystem:GenerateTempTeamGemsBySingle(teamIndex, slotIndex, new_inst_id)
  if not GemData then
    _SP.Logger.LogError("s_CSM_PDD_TeamData:SetMainRoleToTeam: Team " .. teamIndex .. " Gem's Data generate failed.")
    self:ExitSystem()
    return
  end
  self:_ApplyGemServerDataToTeamCopy(teamCopy, GemData)
  if netMode then
    self:ReqUpdateMainCharacter(teamIndex, teamCopy)
  end
end

function s_CSM_PDD_TeamData:ReqUpdateMainCharacter(inTeamID, teamData)
  local reqBody = self:MakeCS_TeamDataMsg(inTeamID, teamData)
  reqBody.using_member_slot = 1
  _SP.Logger.LogTable("s_CSM_PDD_TeamData:ReqUpdateMainCharacter: ", reqBody)
  self._bWaitMainCharacterRsp = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SWITCH_MAIN_CHARACTER, reqBody, false)
end

function s_CSM_PDD_TeamData:OnUpdateMainCharacterRsp(msg)
  if not self._bWaitMainCharacterRsp then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:OnUpdateMainCharacterRsp: not waiting rsp, ignore result = " .. tostring(msg and msg.result))
    return
  end
  self:_ClearMainCharacterReqState()
  self:OnMainCharacterTeamUpdateRsp(msg)
end

function s_CSM_PDD_TeamData:_ClearMainCharacterReqState()
  self._bWaitMainCharacterRsp = false
end

function s_CSM_PDD_TeamData:_ResendMainCharacterReqOnReconnect()
  if not self._bWaitMainCharacterRsp then
    return
  end
  if self.LAConfig.ChangeTeamLAType ~= EChangeTeamLAType.ToMainRole then
    self:_ClearMainCharacterReqState()
    return
  end
  _SP.Logger.Log("s_CSM_PDD_TeamData:_ResendMainCharacterReqOnReconnect: resend switch main character")
  self:ChangeMainRole()
end

function s_CSM_PDD_TeamData:SetMainRoleToCurTeam()
  _SP.Logger.Log("s_CSM_PDD_TeamData:SetMainRoleToCurTeam: Set main role to current role")
  self.LAConfig.ChangeTeamLAType = EChangeTeamLAType.ToMainRole
  local new_inst_id = 0
  local teamIndex = self:GetCurrentTeamID()
  self.LAConfig.ChangeRoleIndex = 1
  self.LAConfig.ChangeRoleToServer = true
  local roleID = self.ParentSubModule:GetCurrentMainCharacterID()
  local curTeam = self:GetCurrentTeam()
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  local currentIndex = 0
  for key, data in pairs(curTeam.character_ids) do
    if roleID == data then
      currentIndex = key
      break
    end
  end
  local CurRoleIndex = CharacterOperatorSystem:GetCurRoleIndex()
  local CurRoleSlot = self:GetCharacterSlotToIndex(teamIndex, currentIndex)
  if 0 ~= currentIndex then
    new_inst_id = curTeam.characters[currentIndex]
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil == PlayerDetailDataModule then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:CheckSelectTeamCharacterState: Module \"PlayerDetailDataModule\" not found !")
      self:ExitSystem()
      return
    end
    local currentHP = PlayerDetailDataModule:GetCharacterCurrentHp(new_inst_id)
    self.LAConfig.ChangeRoleIndex = CurRoleSlot
    if currentHP > 0 then
      if CurRoleSlot == CurRoleIndex then
        _SP.Logger.Log("s_CSM_PDD_TeamData:SetMainRoleToCurTeam currentHP > 0, main role is current role")
        self.OnMainCharacterChange:Broadcast()
        self:ExitSystem()
        return
      else
        _SP.Logger.Log("s_CSM_PDD_TeamData:SetMainRoleToCurTeam currentHP > 0 , not main role, set to current role")
        self.LAConfig.ChangeRoleToServer = false
      end
    else
      _SP.Logger.Log("s_CSM_PDD_TeamData:SetMainRoleToCurTeam currentHP < 0, set to 1st slot")
      self.LAConfig.ChangeRoleIndex = 1
    end
  else
    local characterList = self.CharacterData:GetCharacterList()
    for key, data in pairs(characterList) do
      if data.character_id == roleID then
        new_inst_id = key
        break
      end
    end
    _SP.Logger.Log("s_CSM_PDD_TeamData:SetMainRoleToCurTeam role not in team")
  end
  if 0 ~= new_inst_id then
    self.LAConfig.ChangeCharacterIndex = teamIndex
    self.LAConfig.ChangeCharacterIstID = new_inst_id
    self:StartSystem()
  else
    self:ExitSystem()
  end
end

function s_CSM_PDD_TeamData:ChangeMainRole()
  self:SetMainRoleToTeam(self.LAConfig.ChangeCharacterIndex, 1, self.LAConfig.ChangeCharacterIstID)
end

function s_CSM_PDD_TeamData:OnMainCharacterTeamUpdateRsp(msgaData)
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnMainCharacterTeamUpdateRsp")
  if msgaData and msgaData.result then
    if 0 == msgaData.result then
      local msg = msgaData
      local bNeedBroadcastActiveTeamCharacterChange = false
      local currentTeam = self.CurrentTeamContainer:GetTeamRef(msgaData.team_data.team_id)
      if currentTeam and self.CurrentTeamContainer:GetActiveTeamIndex() == msg.team_data.team_id then
        for i, new_inst_id in ipairs(msg.team_data.member_data) do
          if currentTeam.characters[i] and new_inst_id.character_id ~= currentTeam.characters[i] then
            bNeedBroadcastActiveTeamCharacterChange = true
            break
          end
        end
        bNeedBroadcastActiveTeamCharacterChange = bNeedBroadcastActiveTeamCharacterChange or #msg.team_data.characters ~= #currentTeam.characters
      end
      local teamMember = msgaData.team_data.member_data
      if teamMember then
        self:UpdateChangeTeamData(teamMember)
      end
      self.CurrentTeamContainer:UpdateTeamData(msgaData)
      self.CurrentTeamContainer:UpdateUsingMemberSlot(msg.using_member_slot)
      currentTeam = self.CurrentTeamContainer:GetTeamRef(msgaData.team_data.team_id)
      if currentTeam then
        if msg.team_data.name then
          currentTeam.name = msg.team_data.name
        end
        self:UpdateSlotToIndexMappingByTeamIndex(msgaData.team_data.team_id)
        local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
        GemDataSystem:UpdateGemData(msgaData.team_data.team_id, msgaData.team_data)
        if msgaData.attrib_data ~= nil then
          for _, proto_data in pairs(msgaData.attrib_data) do
            self.CharacterAttribute:InitAttributeContainerFromProtocolData(proto_data, false)
          end
        end
        self.OnTeamDataChange:Broadcast()
        self.OnActiveTeamCharacterChange:Broadcast()
        local RoleManager = self:GetOtherSubModule("RoleManager")
        if RoleManager then
          _SP.Logger.Log("s_CSM_PDD_TeamData:OnMainCharacterTeamUpdateRsp:ForceStartAssembleCharactersFromLua ")
          self:RegisterCharacterCreateEvt()
          RoleManager:ForceStartAssembleCharactersFromLua()
        else
          self:ExitSystem()
        end
      else
        _SP.Logger.Log("s_CSM_PDD_TeamData:OnMainCharacterTeamUpdateRsp: Can't find team with id " .. msg.team_id)
        self:ExitSystem()
      end
    else
      local errMsg = string.format("s_CSM_PDD_TeamData:OnMainCharacterTeamUpdateRsp: %s", _SP.NetWork:GetErrorMessage(msgaData.result))
      _SP.Logger.LogWarn(errMsg)
      self:ExitSystem()
    end
  else
    self:ExitSystem()
  end
end

function s_CSM_PDD_TeamData:Debug_SetDeepGameTeam(teamType, Src, teamIndexs)
  local TeamTable = {}
  local normalIndex = 1
  for i, id in pairs(Src) do
    local teamCopy = self:Debug_GetGameTeamData(id, teamType, teamIndexs[normalIndex])
    if nil ~= teamCopy then
      TeamTable[#TeamTable + 1] = teamCopy
      normalIndex = normalIndex + 1
    end
  end
  self:UpdateTmpTeamData(teamType, TeamTable)
end

function s_CSM_PDD_TeamData:Debug_GetGameTeamData(teamIndex, teamType, CurTeamIndex)
  local teamCopy = self.CurrentTeamContainer:GetCurTeamData_Temp(teamType, teamIndex)
  if nil == teamCopy then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam: Can't find team with index " .. teamIndex)
    return nil
  end
  local character_inst_id_list = {}
  if nil ~= self:GetTeamConst(CurTeamIndex) then
    character_inst_id_list = self:GetTeamConst(CurTeamIndex).characters
  else
    character_inst_id_list = self:GetTeamConst(1).characters
  end
  local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
  local GemData = GemDataSystem:GenerateTempTeamGemsByList(CurTeamIndex, teamCopy.characters)
  local character_gem_data = GemDataSystem:TeamGemDataToServerData(GemData)
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    local character_ids = {}
    local uniqueCharacterIDList = {}
    local CharacterData = self:GetSubModuleOtherSystem("CharacterData")
    for index, inst_id in ipairs(character_inst_id_list) do
      if 0 ~= inst_id then
        if not CharacterData:HasCharacter(inst_id) then
          _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam: inst_id " .. inst_id .. " is not in CharacterTable.")
          return nil
        end
        if uniqueCharacterIDList[inst_id] then
          _SP.Logger.LogWarn("s_CSM_PDD_TeamData:SetTeamCharacterIDList_TmpTeam: inst_id " .. inst_id .. " is duplicated.")
          return nil
        end
        uniqueCharacterIDList[inst_id] = true
      end
      character_ids[index] = CharacterData:GetCharacterIDByInstID(inst_id)
    end
    teamCopy.characters = character_inst_id_list
    teamCopy.character_ids = character_ids
    teamCopy.character_gem_data = character_gem_data
    local data = self:MakeCS_TmpTeamDataMsg(teamType, teamIndex, teamCopy)
    return data
  end
end

function s_CSM_PDD_TeamData:Debug_SetTmpGameTeam(teamIndex, teamType, CurTeamIndex)
  local teamCopy = self:Debug_GetGameTeamData(teamIndex, teamType, CurTeamIndex)
  local TeamTable = {}
  local data = self:MakeCS_TmpTeamDataMsg(teamType, teamIndex, teamCopy)
  TeamTable[#TeamTable + 1] = data
  self:UpdateTmpTeamData(teamType, TeamTable)
end

function s_CSM_PDD_TeamData:Debug_ConstructDebugTeamData()
  local empty_gem_slot = {
    {
      gem_itemid = 0,
      gem_state = _SP.MsgEnum.EnmGemState.EMPTY
    }
  }
  local MaxGemNum = 3
  local empty_gem_data = {
    gem_slots = {}
  }
  for i = 1, MaxGemNum do
    empty_gem_data.gem_slots[i] = {}
    _SP.DeepCopyTable(empty_gem_slot, empty_gem_data.gem_slots[i])
  end
  local empty_characters = {}
  for i = 1, self.MaxTeamMember do
    local empty_team_member_data = {
      member_slot_id = i,
      inst_id = 0,
      character_id = 0,
      gem_slots = empty_gem_data
    }
    empty_characters[i] = empty_team_member_data
  end
  local empty_team_data = {
    team_id = 1,
    member_data = {},
    name = ""
  }
  empty_team_data.member_data = empty_characters
  local empty_cur_team_data = {
    team_type = 0,
    team_src = {src = 0, src_ext = 0},
    using_member_slot = 1,
    team_data = {},
    character_temporary_liquid = {},
    attrib_data = {}
  }
  empty_cur_team_data.team_data = empty_team_data
  local fake_team_msg = {
    teams = {},
    result = 0,
    cur_team = {}
  }
  fake_team_msg.cur_team = empty_cur_team_data
  local MaxTeamNum = 5
  for i = 1, MaxTeamNum do
    fake_team_msg.teams[i] = {}
    _SP.DeepCopyTable(empty_team_data, fake_team_msg.teams[i])
    fake_team_msg.teams[i].team_id = i
  end
  local CharacterTeamDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTeamDebugTable)
  if not CharacterTeamDebugTable then
    _SP.Logger.LogCfgError("C_CharacterTeamDebugTable", nil, nil, "s_CSM_PDD_TeamData:Debug_ConstructLocalTeamData: CharacterTeamDebugTable is nil.")
    return fake_team_msg
  end
  local TeamMemberCount = 0
  local debug_char_list = {}
  for _, DebugCharacterInfo in pairs(CharacterTeamDebugTable) do
    local localIdx = tonumber(DebugCharacterInfo.DefaultCreate)
    if localIdx and localIdx > 0 then
      table.insert(debug_char_list, {idx = localIdx, info = DebugCharacterInfo})
    end
  end
  table.sort(debug_char_list, function(a, b)
    return a.idx < b.idx
  end)
  for _, entry in ipairs(debug_char_list) do
    if TeamMemberCount >= self.MaxTeamMember then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:Debug_ConstructLocalTeamData: TeamCount > self.MaxTeamMember.")
      break
    end
    TeamMemberCount = TeamMemberCount + 1
    local DebugCharacterInfo = entry.info
    fake_team_msg.teams[1].member_data[TeamMemberCount].character_id = DebugCharacterInfo.character_id
    fake_team_msg.teams[1].member_data[TeamMemberCount].inst_id = DebugCharacterInfo.character_id
  end
  self:Debug_ApplyLocalTeamOverride(fake_team_msg.teams[1].member_data)
  fake_team_msg.cur_team.team_data = fake_team_msg.teams[1]
  return fake_team_msg
end

function s_CSM_PDD_TeamData:Debug_ConstructDebugTeamData_WithTeamID()
  local empty_characters = {}
  for i = 1, self.MaxTeamMember do
    local empty_TeamMemberData = {
      member_slot_id = i,
      inst_id = 0,
      character_id = 0,
      gem_slots = {}
    }
    empty_characters[i] = empty_TeamMemberData
  end
  local empty_team_data = {
    member_data = {},
    team_id = 1,
    name = ""
  }
  _SP.DeepCopyTable(empty_characters, empty_team_data.member_data)
  local empty_cur_team_data = {
    team_type = 0,
    team_src = {src = 0, src_ext = 0},
    using_member_slot = 1,
    team_data = {},
    character_temporary_liquid = {},
    attrib_data = {}
  }
  empty_cur_team_data.team_data = empty_team_data
  local fake_team_msg = {
    teams = {},
    result = 0,
    cur_team = {}
  }
  fake_team_msg.cur_team = empty_cur_team_data
  local MaxTeamNum = 5
  for i = 1, MaxTeamNum do
    local team_data = {
      team_id = i,
      name = tostring(i),
      member_data = {}
    }
    _SP.DeepCopyTable(empty_characters, team_data.member_data)
    fake_team_msg.teams[i] = team_data
  end
  local CharacterTeamDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTeamDebugTable)
  if not CharacterTeamDebugTable then
    _SP.Logger.LogCfgError("C_CharacterTeamDebugTable", nil, nil, "s_CSM_PDD_TeamData:Debug_ConstructLocalTeamData: CharacterTeamDebugTable is nil.")
    return fake_team_msg
  end
  local with_idx = {}
  local no_idx = {}
  for _, DebugCharacterInfo in pairs(CharacterTeamDebugTable) do
    local idx = tonumber(DebugCharacterInfo.DefaultCreate)
    if idx and idx > 0 then
      table.insert(with_idx, {idx = idx, info = DebugCharacterInfo})
    elseif DebugCharacterInfo.DefaultCreate == true then
      table.insert(no_idx, DebugCharacterInfo)
    end
  end
  table.sort(with_idx, function(a, b)
    return a.idx < b.idx
  end)
  local TeamMemberCount = 0
  for _, entry in ipairs(with_idx) do
    if TeamMemberCount >= self.MaxTeamMember then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:Debug_ConstructLocalTeamData: TeamCount > self.MaxTeamMember.")
      break
    end
    TeamMemberCount = TeamMemberCount + 1
    local info = entry.info
    fake_team_msg.teams[1].member_data[TeamMemberCount].character_id = info.character_id
    fake_team_msg.teams[1].member_data[TeamMemberCount].inst_id = info.character_id
  end
  if TeamMemberCount < self.MaxTeamMember then
    for _, info in ipairs(no_idx) do
      if TeamMemberCount >= self.MaxTeamMember then
        _SP.Logger.LogWarn("s_CSM_PDD_TeamData:Debug_ConstructLocalTeamData: TeamCount > self.MaxTeamMember.")
        break
      end
      TeamMemberCount = TeamMemberCount + 1
      fake_team_msg.teams[1].member_data[TeamMemberCount].character_id = info.character_id
      fake_team_msg.teams[1].member_data[TeamMemberCount].inst_id = info.character_id
    end
  end
  self:Debug_ApplyLocalTeamOverride(fake_team_msg.teams[1].member_data)
  fake_team_msg.cur_team.team_data = fake_team_msg.teams[1]
  return fake_team_msg
end

function s_CSM_PDD_TeamData:OnTeamDataRsp_Debug(msg)
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
  end
  if msg and 0 == msg.result then
    local teamIdx = self:NetIndex2LuaIndex(msg.cur_team.team_data.team_id)
    local memberIdx = self:NetIndex2LuaIndex(msg.cur_team.using_member_slot)
    self:InitializeTeamData(msg.teams, msg.cur_team, teamIdx, memberIdx)
    self:UpdateSlotToIndexMapping()
    local GemDataSystem = self:GetSubModuleOtherSystem("GemData")
    GemDataSystem:InitGemData(msg.teams, msg.cur_team.team_data)
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:OnTeamDataRsp: Unknown error with code " .. tostring(msg.result))
  end
end

function s_CSM_PDD_TeamData:OnTeamDataRsp_Debug_WithTeamID(msg)
  if msg and 0 == msg.result then
    local teamIdx = self:NetIndex2LuaIndex(msg.cur_team.team_data.team_id)
    local memberIdx = self:NetIndex2LuaIndex(msg.cur_team.using_member_slot)
    self:InitializeTeamData(msg.teams, msg.cur_team, teamIdx, memberIdx)
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:OnTeamDataRsp_Debug_WithTeamID: Unknown error with code " .. tostring(msg.result))
  end
end

function s_CSM_PDD_TeamData:SetCurrentTeamCharacterID_GM(slotIndex, new_character_id)
  local teamIndex = self.CurrentTeamContainer:GetActiveTeamIndex()
  self:SetTeamCharacterID(teamIndex, slotIndex, new_character_id)
end

function s_CSM_PDD_TeamData:_GetTeamCharacterIDByInstID(inst_id)
  if nil == inst_id or 0 == inst_id then
    return 0
  end
  local character_id = 0
  if nil ~= self.ParentSubModule and nil ~= self.ParentSubModule.GetCharacterIDByInstID then
    character_id = self.ParentSubModule:GetCharacterIDByInstID(inst_id, nil, true) or 0
  end
  if character_id <= 0 then
    return inst_id
  end
  return character_id
end

function s_CSM_PDD_TeamData:Debug_SetLocalTeamCharacterNum(newNum)
  self.DebugOverrideCharacterNum = math.max(0, math.min(tonumber(newNum) or self.MaxTeamMember, self.MaxTeamMember))
  newNum = self.DebugOverrideCharacterNum
  if self.CurrentTeamContainer == self.LocalDebugTeam then
    local team = self.CurrentTeamContainer:GetActiveTeam()
    if team then
      local characterList = team.characters
      if characterList then
        local characterCount = #characterList
        if newNum > characterCount then
          for i = characterCount + 1, newNum do
            characterList[i] = 0
          end
        elseif newNum < characterCount then
          for i = characterCount, newNum + 1, -1 do
            table.remove(characterList, i)
          end
        end
      end
    end
  end
end

function s_CSM_PDD_TeamData:Debug_SetLocalTeamCharacterIDList(CharacterIDList)
  self.DebugOverrideCharacterIDList = {}
  for _, CharacterID in ipairs(CharacterIDList or {}) do
    CharacterID = tonumber(CharacterID)
    if CharacterID and CharacterID > 0 then
      table.insert(self.DebugOverrideCharacterIDList, CharacterID)
    end
    if #self.DebugOverrideCharacterIDList >= self.MaxTeamMember then
      break
    end
  end
end

function s_CSM_PDD_TeamData:Debug_ApplyLocalTeamOverride(MemberData)
  if not MemberData then
    return
  end
  if self.DebugOverrideCharacterIDList or self.DebugOverrideCharacterNum ~= nil then
    for Index = 1, self.MaxTeamMember do
      MemberData[Index] = MemberData[Index] or {
        member_slot_id = Index,
        inst_id = 0,
        character_id = 0,
        gem_slots = {}
      }
    end
  end
  if self.DebugOverrideCharacterIDList then
    for Index = 1, self.MaxTeamMember do
      local CharacterID = self.DebugOverrideCharacterIDList[Index] or 0
      MemberData[Index].character_id = CharacterID
      MemberData[Index].inst_id = CharacterID
    end
    return
  end
  if self.DebugOverrideCharacterNum ~= nil then
    for Index = self.DebugOverrideCharacterNum + 1, self.MaxTeamMember do
      MemberData[Index].character_id = 0
      MemberData[Index].inst_id = 0
    end
  end
end

function s_CSM_PDD_TeamData:GetMainCharacterInfo()
  local team = self.CurrentTeamContainer:GetCurTeam()
  local ret = {InstID = 0, characterID = 0}
  if team.characters and team.character_ids then
    for index, character in ipairs(team.characters) do
      if 0 ~= character then
        ret.characterID = team.character_ids[index]
        ret.InstID = character
        break
      end
    end
  end
  return ret
end

function s_CSM_PDD_TeamData:GM_SetCharacterToTeam(characterid, slot)
  if not characterid or 0 == characterid then
    return
  end
  local character_data = self:GetSubModuleOtherSystem("CharacterData"):GetCharacterDataByTID(characterid)
  if not character_data then
    return
  end
  self:SetCurrentTeamCharacterID_GM(slot, character_data.inst_id)
end

function s_CSM_PDD_TeamData:GetTeamByTypeAndID(team_type, team_ids)
  if not self.CurrentTeamContainer then
    return nil
  end
  return self.CurrentTeamContainer:GetTeamByTypeAndID(team_type, team_ids)
end

function s_CSM_PDD_TeamData:GetCurrentTeamData()
  if not self.CurrentTeamContainer then
    return nil
  end
  return self.CurrentTeamContainer:GetCurrentTeamData()
end

function s_CSM_PDD_TeamData:SelectMainCharacter(Index)
  self:SelectCharacter(Index)
end

function s_CSM_PDD_TeamData:SelectCharacter(Index, bSilenceSwitch)
  _SP.Logger.LogFormat("s_CSM_PDD_TeamData:SelectCharacter: Index = %s.", tostring(Index))
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if CharacterOperatorSystem then
      CharacterOperatorSystem:ForceChangeCharacter(Index, bSilenceSwitch)
    end
  end
end

function s_CSM_PDD_TeamData:GetCurrentTeamType()
  if not self.CurrentTeamContainer then
    return _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_INVALID
  end
  return self.CurrentTeamContainer:GetCurrentTeamType()
end

function s_CSM_PDD_TeamData:GetCurTeamID()
  if not self.CurrentTeamContainer then
    return 0
  end
  return self.CurrentTeamContainer:GetCurrentTeamID()
end

function s_CSM_PDD_TeamData:ActiveClientCharacterTeam()
  _SP.Logger.Log("s_CSM_PDD_TeamData:ActiveClientCharacterTeam")
  local roleID = self.ParentSubModule:GetCurrentMainCharacterID()
  self.CurrentTeamContainer:ActiveClientCharacterTeam(roleID, self.LAConfig.ChangeRoleIndex)
  self:UpdateSlotToIndexMappingByTeamIndex(-1)
  local Transform = self.LAConfig.Transform
  self:ForceStartAssembleCharactersFromLua(Transform, nil, false)
end

function s_CSM_PDD_TeamData:DeActiveClientCharacterTeam(IsBlackScreenShow)
  _SP.Logger.Log("s_CSM_PDD_TeamData:DeActiveClientCharacterTeam")
  _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
  if not self.CurrentTeamContainer:GetActiveClientCharacterTeam() then
    self.OnDeActiveClientCharacterTeamChange:Broadcast()
    return
  end
  self.LAConfig.ChangeTeamLAType = EChangeTeamLAType.DeActiveClientTeam
  self.CurrentTeamContainer:DeActiveClientCharacterTeam()
  self:UpdateSlotToIndexMapping()
  local IsBlackScreen = true
  if false == IsBlackScreenShow or nil == IsBlackScreenShow or 0 == IsBlackScreenShow then
    IsBlackScreen = false
  end
  self.LAConfig.ShowBlackScreen = IsBlackScreen
  if IsBlackScreen then
    self.LAConfig.IsSystemFuncBlackScreen = false
    self:StartSystem()
  else
    local index = self.CurrentTeamContainer:GetClientCharacterIndex() - 1
    self:ForceStartAssembleCharactersFromLua(nil, index, false)
  end
end

function s_CSM_PDD_TeamData:ForceStartAssembleCharactersFromLua(Transform, SelectIndex, bSilenceSwitch)
  self.OnTeamDataChange:Broadcast()
  self.OnActiveTeamCharacterChange:Broadcast()
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if RoleManager then
    _SP.Logger.Log("s_CSM_PDD_TeamData:ActiveClientCharacterTeam:ForceStartAssembleCharactersFromLua ")
    self:RegisterCharacterCreateEvt()
    RoleManager:ForceStartAssembleCharactersFromLua(Transform, SelectIndex, bSilenceSwitch)
  else
    self:ExitSystem()
  end
end

function s_CSM_PDD_TeamData:ChangeToClientTeam(showBlackScreen, Transform, Npc)
  _SP.Logger.Log("s_CSM_PDD_TeamData:ChangeToClientTeam: Change to client main role")
  self.LAConfig.ChangeTeamLAType = EChangeTeamLAType.ActiveClientTeam
  self.LAConfig.ChangeRoleIndex = 1
  self.LAConfig.Transform = Transform
  self.LAConfig.Npc = Npc
  local IsBlackScreen = true
  if false == showBlackScreen or nil == showBlackScreen or 0 == showBlackScreen then
    IsBlackScreen = false
  end
  self.LAConfig.ShowBlackScreen = IsBlackScreen
  if self.LAConfig.ShowBlackScreen then
    self.LAConfig.IsSystemFuncBlackScreen = false
    self:ShowOtherClientTeam()
  elseif self.LAConfig.Npc and self.LAConfig.Npc == true then
    self:ShowOtherClientTeam()
  else
    self:OnActiveClientTeamChange()
  end
end

function s_CSM_PDD_TeamData:ShowOtherClientTeam()
  local roleID = self.ParentSubModule:GetCurrentMainCharacterID()
  local curTeam = self:GetCurrentTeam()
  local teamIndex = self:GetCurrentTeamID()
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:ChangeToClientTeam: Module \"RoleManager\" not found !")
    self:ExitSystem()
    return
  end
  local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  if nil == CharacterOperatorSystem then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:ChangeToClientTeam: Module \"CharacterOperatorSystem\" not found !")
    self:ExitSystem()
    return
  end
  local currentIndex = 0
  for key, data in pairs(curTeam.character_ids) do
    if roleID == data then
      currentIndex = key
      break
    end
  end
  local CurRoleIndex = CharacterOperatorSystem:GetCurRoleIndex()
  local CurRoleSlot = self:GetCharacterSlotToIndex(teamIndex, currentIndex)
  self.LAConfig.ChangeRoleIndex = CurRoleIndex
  if 0 ~= currentIndex then
    local new_inst_id = curTeam.characters[currentIndex]
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil == PlayerDetailDataModule then
      _SP.Logger.LogWarn("s_CSM_PDD_TeamData:CheckSelectTeamCharacterState: Module \"PlayerDetailDataModule\" not found !")
      self:ExitSystem()
      return
    end
    local currentHP = PlayerDetailDataModule:GetCharacterCurrentHp(new_inst_id)
    if currentHP > 0 then
      if CurRoleSlot == CurRoleIndex then
        self:ExitSystem()
        return
      else
        self:SelectCharacter(currentIndex, false)
        self:ExitSystem()
        return
      end
    else
      self:OnActiveClientTeamChange()
    end
  else
    self:OnActiveClientTeamChange()
  end
end

function s_CSM_PDD_TeamData:OnActiveClientTeamChange()
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnActiveClientTeamChange: Change to client main role")
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:ChangeToClientTeam: Module \"RoleManager\" not found !")
    self:ExitSystem()
    return
  end
  local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  if nil == CharacterOperatorSystem then
    _SP.Logger.LogWarn("s_CSM_PDD_TeamData:ChangeToClientTeam: Module \"CharacterOperatorSystem\" not found !")
    self:ExitSystem()
    return
  end
  local teamIndex = self:GetCurrentTeamID()
  local CurRoleIndex = CharacterOperatorSystem:GetCurRoleIndex()
  self.LAConfig.ChangeRoleIndex = CurRoleIndex
  if self.LAConfig.ShowBlackScreen then
    self:StartSystem()
  else
    self:ActiveClientCharacterTeam()
  end
end

function s_CSM_PDD_TeamData:IsClientCharacterTeam()
  return self.CurrentTeamContainer:GetActiveClientCharacterTeam()
end

function s_CSM_PDD_TeamData:GetLastCharacterSlot()
  return self.CurrentTeamContainer:GetClientCharacterIndex()
end

function s_CSM_PDD_TeamData:GetCurrentMainRoleIDInTeam()
  local CurrentTeamData = self.CurrentTeamContainer:GetCurrentTeamDataCopy()
  if nil == CurrentTeamData then
    return 0
  end
  if not CurrentTeamData.team_data then
    return 0
  end
  if not CurrentTeamData.team_data.character_ids then
    return 0
  end
  for _, data in pairs(CurrentTeamData.team_data.character_ids) do
    if data == self.MAIN_CHARACTER_ID_MALE or data == self.MAIN_CHARACTER_ID_FEMALE then
      return data
    end
  end
  return 0
end

function s_CSM_PDD_TeamData:InitMainRoleID()
  local function GetFiledValue(key)
    return _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig, key) or 0
  end
  
  self.MAIN_CHARACTER_ID_FEMALE = GetFiledValue("FemaleMainCharacterID")
  self.MAIN_CHARACTER_ID_MALE = GetFiledValue("MaleMainCharacterID")
end

function s_CSM_PDD_TeamData:OnDisConnected()
  self.IsDisConnected = true
  _SP.Logger.Log("s_CSM_PDD_TeamData:OnDisConnected: IsDisConnected = true.")
end

function s_CSM_PDD_TeamData:OnEstablished()
  self.IsDisConnected = false
  self:_ResendMainCharacterReqOnReconnect()
  if not self.TmpTeamMsgCopy or not self.TmpTeamMsgCopy.sendRes then
    return
  end
  local req = self.TmpTeamMsgCopy.req
  local TeamTypeNone = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE
  local ReqType = req.team_type
  local ReqSrc = tonumber(req.team_src and req.team_src.src) or 0
  local ReqSrcExt = tonumber(req.team_src and req.team_src.src_ext) or 0
  local CurType = self:GetCurrentTeamType()
  local CurTeamData = self.CurrentTeamContainer and self.CurrentTeamContainer:GetCurrentTeamDataCopy()
  local CurSrc = tonumber(CurTeamData and CurTeamData.team_src) or 0
  local CurSrcExt = tonumber(CurTeamData and CurTeamData.team_src_ext) or 0
  local bBothWorldTeam = ReqType == TeamTypeNone and CurType == TeamTypeNone
  local bSameTmpTeam = ReqType == CurType and ReqSrc == CurSrc and ReqSrcExt == CurSrcExt
  local bNeedResend = not bBothWorldTeam and not bSameTmpTeam
  _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnEstablished: pending TmpTeam req, bNeedResend = %s, req_type = %s, req_src = %s, req_src_ext = %s, cur_type = %s, cur_src = %s, cur_src_ext = %s", tostring(bNeedResend), tostring(ReqType), tostring(ReqSrc), tostring(ReqSrcExt), tostring(CurType), tostring(CurSrc), tostring(CurSrcExt))
  local TmpTeamSystem = self:GetSubModuleOtherSystem("PddTempTeam")
  if nil ~= TmpTeamSystem and bNeedResend then
    TmpTeamSystem:ResendPendingSwitchOnReconnect(req)
    return
  end
  self:UpdateTmpTeamMsg({}, false)
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil == RoleManager or self.TravelMap then
    if nil ~= TmpTeamSystem then
      TmpTeamSystem:AbortPendingSwitchOnReconnect()
    end
    return
  end
  _SP.Logger.LogFormat("s_CSM_PDD_TeamData:OnEstablished: pending TmpTeam req already applied, ForceStartAssemble, cur_type = %s", tostring(CurType))
  if nil ~= TmpTeamSystem then
    TmpTeamSystem:PrepareAssembleOnReconnect()
  end
  self.ChangeTeamData = {OldCharacterID = 0, NewCharacterID = 0}
  self:RegisterCharacterCreateEvt()
  if CurType ~= TeamTypeNone then
    _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
    self.OnActiveTeamCharacterChange:Broadcast(true)
  else
    _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
    self.OnActiveTeamCharacterChange:Broadcast()
  end
  RoleManager:ForceStartAssembleCharactersFromLua()
end

function s_CSM_PDD_TeamData:UpdateTmpTeamMsg(msg, send)
  self.TmpTeamMsgCopy = {
    req = {},
    sendRes = false
  }
  self.TmpTeamMsgCopy.req = msg
  self.TmpTeamMsgCopy.sendRes = send
end

function s_CSM_PDD_TeamData:GetMainRoleIndexInTeam()
  local roleID = self.ParentSubModule:GetCurrentMainCharacterID()
  local curTeam = self:GetCurrentTeam()
  local teamIndex = self:GetCurrentTeamID()
  local currentIndex = -1
  for key, data in pairs(curTeam.character_ids) do
    if roleID == data then
      currentIndex = key
      break
    end
  end
  return currentIndex
end

function s_CSM_PDD_TeamData:GM_SetCharacterToTeamNew(slot, characterID)
  self.ForceGM = true
  self:GM_SetCharacterToTeam(characterID, slot)
  _SP.Logger.Log(string.format("GMSystem:CharacterTeam_ChangeToIdx%d Character_ID:%d", slot, characterID))
end

function s_CSM_PDD_TeamData:ForceStartAssembleCharacterByGM()
  if self.ForceGM then
    self.ForceGM = false
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager then
      _SP.Logger.Log("s_CSM_PDD_TeamData:ActiveClientCharacterTeam:ForceStartAssembleCharactersFromLua ")
      RoleManager:ForceStartAssembleCharactersFromLua()
    end
  end
end

function s_CSM_PDD_TeamData:IsActiveCharacterMain()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if not RoleManagerModule then
    return false
  end
  local roleID = RoleManagerModule:GetCurrentCharacterID()
  local CurRoleID = self.ParentSubModule:GetCurrentMainCharacterID()
  return roleID == CurRoleID
end

return s_CSM_PDD_TeamData
