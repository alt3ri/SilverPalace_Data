local s_PlayerDetailData_CharacterData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local OutsideAttributeDataClass = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
local HEAL_SOUND_EFFECT_ID = 110173

function s_PlayerDetailData_CharacterData:OnConstruct()
  _SP.Logger.Log("============>s_PlayerDetailData_CharacterData:OnConstruct")
  self.UseServer = true
  self._character_motive_unique_id_map = {}
  self.OnDataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterLevelDataChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterLevelUp = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterBreakUp = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._break_reward_claim_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNewCharacterDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHPChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPermanentLiquidChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEquipDataChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMotiveUniqueIDMapChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSkinUnlocked = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterSkinChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CharacterListRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_CHARACTER_LIST.cmd, self, self.Response_CharacterList)
  self.CharacterLevelUpRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_CHARACTER_LEVEL_UP.cmd, self, self.Response_LevelUp)
  self.CharacterBreakUpRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_LEVEL_BREAK.cmd, self, self.Response_BreakUp)
  self._break_reward_claim_rsp_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_BREAK_REWARD_CLAIM.cmd, self, self._Response_BreakRewardClaim)
  self.CharacterNewComerRspEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NTF_CHARACTER_NEWCOMER.cmd, self, self.Notify_NewComer)
  self.CharacterInfoChangeEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NTF_CHARACTER_UPDATE.cmd, self, self.Notify_CharacterData)
  self.EquipDataChangeEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_EQUIP.cmd, self, self.Response_EquipData)
  self.UnEquipDataChangeEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MOTIVE_UNEQUIP.cmd, self, self.Response_UnEquipData)
  self.HealAllCharacterEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_HEAL_RES.cmd, self, self.Response_HealAllCharacter)
  self.CharacterSkinUnlockEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_SKIN_UNLOCK_NTF.cmd, self, self._Notify_SkinUnlock)
  self.CharacterSkinChangeEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHARACTER_CHANGE_SKIN_RSP.cmd, self, self._Response_ChangeSkin)
  self:_InitFilterData()
  self:_InitSortData()
  self:_InitCharacterDataMap()
  self:_InitCharacterSkinConfig()
  self._develop_attribute_cache = nil
end

function s_PlayerDetailData_CharacterData:OnInitializeNetworkData(waitingList)
  self.OutsideAttribute = self.ParentSubModule.OutsideAttribute:GetSubModuleSystem("CharacterOutsideAttribute")
  self._attribute_changed_bind_id = self.OutsideAttribute:RegisterAttributeChangedDelegate(self, self.OnAttributeChanged)
  self._character_data_waiting_handle = waitingList:RegisterWaitingList("CharacterData_NetWorkData")
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self:Response_CharacterList(nil)
  elseif self.UseServer then
    self:Request_CharacterList()
  else
    self:Request_CharacterList({
      id = _SP.MsgInfo.MsgType.SC_RES_CHARACTER_LIST.cmd,
      msg = {
        list = {
          [1] = self:_BuildProtocolData(1, 1, 1),
          [2] = self:_BuildProtocolData(2, 1, 1),
          [3] = self:_BuildProtocolData(4, 1, 1),
          [4] = self:_BuildProtocolData(5, 1, 1)
        }
      }
    })
  end
end

function s_PlayerDetailData_CharacterData:OnInitialize()
  _SP.AudioUtil.LoadAudioEventAssetAsync(HEAL_SOUND_EFFECT_ID)
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow, self, self._CheckCharacterTrainingParams)
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkin, self, self._CheckCharacterSkinParams)
  for _, character_data in pairs(self._character_data_map) do
    self.OutsideAttribute:FillFixedAttributeData(character_data.inst_id, character_data.Fixed_Attribute_Id, true)
    local attribute_data_map = self.OutsideAttribute:GetAttributeDataMap(character_data.inst_id)
    if nil ~= attribute_data_map then
      character_data:SetAttributeDataMap(attribute_data_map)
    end
    self:_RegisterRedDotNode(character_data.inst_id)
  end
end

function s_PlayerDetailData_CharacterData:OnUnInitialize()
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow)
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkin)
  _SP.NetWork:UnRegisterNetHandler(self.CharacterListRspEventId)
  _SP.NetWork:UnRegisterNetHandler(self.CharacterLevelUpRspEventId)
  _SP.NetWork:UnRegisterNetHandler(self.CharacterBreakUpRspEventId)
  _SP.NetWork:UnRegisterNetHandler(self._break_reward_claim_rsp_event_id)
  _SP.NetWork:UnRegisterNetHandler(self.CharacterNewComerRspEventId)
  _SP.NetWork:UnRegisterNetHandler(self.CharacterInfoChangeEventID)
  _SP.NetWork:UnRegisterNetHandler(self.EquipDataChangeEventID)
  _SP.NetWork:UnRegisterNetHandler(self.UnEquipDataChangeEventID)
  _SP.NetWork:UnRegisterNetHandler(self.HealAllCharacterEventID)
  _SP.NetWork:UnRegisterNetHandler(self.CharacterSkinUnlockEventID)
  _SP.NetWork:UnRegisterNetHandler(self.CharacterSkinChangeEventID)
  if self.OutsideAttribute ~= nil and nil ~= self._attribute_changed_bind_id then
    self.OutsideAttribute:UnRegisterAttributeChangedDelegate(self._attribute_changed_bind_id)
    self._attribute_changed_bind_id = nil
  end
  self:_InitCharacterDataMap()
  self.teamList = {}
  self.currentTeam = {}
  if type(self._heal_sound_effect_playing_id) == "number" then
    _SP.AudioUtil.ExecuteActionByPlayingID(self._heal_sound_effect_playing_id)
    self._heal_sound_effect_playing_id = nil
  end
  _SP.AudioUtil.ReleaseAudioEventAsset(HEAL_SOUND_EFFECT_ID)
end

function s_PlayerDetailData_CharacterData:Request_CharacterList(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_CharacterList")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CHARACTER_LIST, {}, false, nil ~= local_resp, local_resp)
end

function s_PlayerDetailData_CharacterData:_OnEstablish()
  self:Request_CharacterList()
end

function s_PlayerDetailData_CharacterData:Response_CharacterList(msgInfo)
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Response_CharacterList")
  self:_InitCharacterDataMap()
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self:Debug_ConstructLocalCharacterData()
  elseif 0 == msgInfo.result then
    local character_id_list = self.ParentSubModule:BorrowTempTable()
    for _, v in pairs(msgInfo.list) do
      character_id_list[#character_id_list + 1] = tostring(v.character_id)
      local character_data = self:_BuildCharacterDataByProtocol(v)
      if nil ~= character_data then
        self:_UpdateCharacterData(character_data)
        local motive_unique_id = v.motive_uniq_id
        if 0 ~= motive_unique_id then
          self._character_motive_unique_id_map[v.inst_id] = motive_unique_id
        end
      else
        _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_CharacterList: Create character data (id = %d) failed !", v.character_id)
      end
    end
    _SP.Logger.LogFormat("s_PlayerDetailData_CharacterData:Response_CharacterList: Receive character data { %s }", table.concat(character_id_list, ", "))
    self.ParentSubModule:ReturnTempTable(character_id_list)
    for _, skin_id in ipairs(msgInfo.unlocked_skin_ids or {}) do
      self._unlocked_skin_id_map[skin_id] = true
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:Response_CharacterList", msgInfo.result)
  end
  if nil ~= self._character_data_waiting_handle then
    self._character_data_waiting_handle:OnWaitingOver()
    self._character_data_waiting_handle = nil
  end
  local motive_data_system = self:GetSubModuleOtherSystem("MotiveData")
  if nil ~= motive_data_system then
    motive_data_system:Request_RefreshCanWearRedDot()
  end
end

function s_PlayerDetailData_CharacterData:Request_LevelUp(inst_id, cost_item_list, local_resp)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_LevelUp: Invalid character inst id = %q !", inst_id)
    return
  end
  if type(cost_item_list) ~= "table" or #cost_item_list < 1 then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_LevelUp: Invalid cost item list = %s !", _SP.TableToString(cost_item_list, 3))
    return
  end
  if not self:HasCharacter(inst_id) then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_LevelUp: Character %q(%d) not unlocked !", self:GetCharacterName(inst_id) or "Unknown", inst_id)
    return
  end
  local level = self:GetLevel(inst_id)
  local current_max_level = self:GetCurrentMaxLevel(inst_id)
  if level >= current_max_level then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_LevelUp: Already reached max level %s/%s !", tostring(level), tostring(current_max_level))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_LevelUp: %s, %s, %s", tostring(inst_id), tostring(level), _SP.TableToString(cost_item_list, 2))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_CHARACTER_LEVEL_UP, {inst_id = inst_id, items = cost_item_list}, true, nil ~= local_resp, local_resp)
end

function s_PlayerDetailData_CharacterData:Response_LevelUp(msgInfo)
  if nil == msgInfo then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_LevelUp msgInfo is nil !")
    return
  end
  if 0 == msgInfo.result then
    local inst_id = msgInfo.current_data.inst_id
    if self._character_data_map[inst_id] then
      local level_before = self:GetLevel(inst_id)
      self:OnCharacterDataChange(inst_id, msgInfo.current_data)
      local level_after = self:GetLevel(inst_id)
      _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Response_LevelUp: %s, %s => %s", tostring(inst_id), tostring(level_before), tostring(level_after))
      self.OnCharacterLevelUp:Broadcast(inst_id, level_before, level_after, msgInfo.recycle_items)
      self.ParentSubModule.EquipmentDataSystem:_RefreshEquipCanWearRedDotForCharacter(inst_id, level_after)
    else
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_LevelUp: Character data not found by inst_id = %s", tostring(msgInfo.current_data.inst_id))
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:Response_LevelUp", msgInfo.result)
  end
end

function s_PlayerDetailData_CharacterData:Request_BreakUp(inst_id, local_resp)
  if type(inst_id) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_BreakUp: Invalid character id = %q !", inst_id)
    return
  end
  if not self:HasCharacter(inst_id) then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_BreakUp: Character %q(%d) not unlocked !", self:GetCharacterName(inst_id) or "Unknown", inst_id)
    return
  end
  if not self:IsCanBreak(inst_id, true) then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_BreakUp: %s, %s", tostring(inst_id), tostring(self:GetBreakLevel(inst_id)))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_LEVEL_BREAK, {inst_id = inst_id}, true, nil ~= local_resp, local_resp)
end

function s_PlayerDetailData_CharacterData:Response_BreakUp(msgInfo)
  if nil == msgInfo then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_BreakUp msgInfo is nil !")
    return
  end
  if 0 == msgInfo.result then
    local inst_id = msgInfo.current_data.inst_id
    if self._character_data_map[inst_id] then
      local break_level_before = self:GetBreakLevel(inst_id)
      self:OnCharacterDataChange(inst_id, msgInfo.current_data)
      local break_level_after = self:GetBreakLevel(inst_id)
      _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Response_BreakUp: %s, %s => %s", tostring(inst_id), tostring(break_level_before), tostring(break_level_after))
      self.OnCharacterBreakUp:Broadcast(inst_id, break_level_before, break_level_after)
    end
  else
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:Response_BreakUp", msgInfo.result)
  end
end

function s_PlayerDetailData_CharacterData:Request_BreakRewardClaim(inst_id, break_lv, local_resp)
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_BreakRewardClaim: inst_id = %s, break_lv = %s", tostring(inst_id), tostring(break_lv))
  if type(inst_id) ~= "number" or type(break_lv) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_BreakRewardClaim: Invalid inst_id = %s or break_lv = %s !", tostring(inst_id), tostring(break_lv))
    return false
  end
  if not self:HasCharacter(inst_id) or break_lv > self:GetBreakLevel(inst_id) or self:IsBreakRewardClaimed(inst_id, break_lv) then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_BREAK_REWARD_CLAIM, {inst_id = inst_id, break_lv = break_lv}, true, nil ~= local_resp, local_resp)
  return true
end

function s_PlayerDetailData_CharacterData:_Response_BreakRewardClaim(msg_info)
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:_Response_BreakRewardClaim")
  if nil == msg_info then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_Response_BreakRewardClaim: Empty response !")
    return
  end
  if 0 ~= msg_info.result then
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:_Response_BreakRewardClaim", msg_info.result)
    return
  end
  local current_data = msg_info.current_data
  local inst_id = current_data and current_data.inst_id
  local character_data = inst_id and self._character_data_map[inst_id]
  if nil == character_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_Response_BreakRewardClaim: Character data not found by inst_id = %s !", tostring(inst_id))
    return
  end
  local claimed_count_before = #character_data.claimed_break_lvs
  self:OnCharacterDataChange(inst_id, current_data)
  if claimed_count_before < #character_data.claimed_break_lvs then
    self._break_reward_claim_delegate:Broadcast(inst_id)
  end
end

function s_PlayerDetailData_CharacterData:Notify_NewComer(msgInfo)
  if self._character_data_map == nil then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Notify_NewComer: self._character_data_map not initialized !")
    return
  end
  if nil == msgInfo or nil == msgInfo.newcomer then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Notify_NewComer: Empty SC_Character_Newcomer_Ntf !")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Notify_NewComer: tid = %s, uid = %d", tostring(msgInfo.newcomer.character_id), tostring(msgInfo.newcomer.inst_id))
  local character_data = self:_BuildCharacterDataByProtocol(msgInfo.newcomer)
  if nil == character_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Notify_NewComer: Create character data (tid = %s, uid = %s) failed !", tostring(msgInfo.newcomer.character_id), tostring(msgInfo.newcomer.inst_id))
    return
  end
  self:_UpdateCharacterData(character_data)
  self:_RegisterRedDotNode(character_data.inst_id)
  self.ParentSubModule.EquipmentDataSystem:_RefreshEquipCanWearRedDotForCharacter(character_data.inst_id, character_data.level)
  self:_RefreshCharacterAssembleSkinID(character_data)
  self.OnNewCharacterDelegate:Broadcast(msgInfo.newcomer.inst_id)
end

function s_PlayerDetailData_CharacterData:Notify_CharacterData(msgInfo)
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Notify_CharacterData")
  local motive_change_info_list
  for _, protocol_data in pairs(msgInfo.characters) do
    local inst_id = protocol_data.inst_id
    local character_data = self._character_data_map[inst_id]
    if nil ~= character_data then
      character_data:ParseProtocolData(protocol_data)
      self:_UpdateConstCharacterData(character_data)
    else
      _SP.Logger.LogTable("s_PlayerDetailData_CharacterData:Notify_CharacterData: Create character data", protocol_data)
      character_data = self:_BuildCharacterDataByProtocol(protocol_data)
      if nil ~= character_data then
        self:_UpdateCharacterData(character_data)
        self:_RegisterRedDotNode(character_data.inst_id)
      else
        _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Notify_CharacterData: Create character data (uid = %s, tid = %s) failed !", tostring(protocol_data.inst_id), tostring(protocol_data.character_id))
      end
    end
    local old_motive_unique_id = self._character_motive_unique_id_map[inst_id] or 0
    local new_motive_unique_id = protocol_data.motive_uniq_id
    if old_motive_unique_id ~= new_motive_unique_id then
      self._character_motive_unique_id_map[inst_id] = 0 ~= new_motive_unique_id and new_motive_unique_id or nil
      if nil == motive_change_info_list then
        motive_change_info_list = {}
      end
      motive_change_info_list[#motive_change_info_list + 1] = {
        inst_id = inst_id,
        old_motive_unique_id = old_motive_unique_id,
        new_motive_unique_id = new_motive_unique_id
      }
    end
  end
  if nil ~= motive_change_info_list then
    self.OnMotiveUniqueIDMapChanged:Broadcast()
    for _, motive_change_info in ipairs(motive_change_info_list) do
      self.OnEquipDataChangeDelegate:Broadcast(motive_change_info.inst_id, motive_change_info.new_motive_unique_id, motive_change_info.old_motive_unique_id)
    end
  end
end

function s_PlayerDetailData_CharacterData:Request_EquipMotive(instID, equipBindID)
  local motive_data_system = self:GetSubModuleOtherSystem("MotiveData")
  local motive_data = motive_data_system and motive_data_system:GetMotiveData(equipBindID)
  if motive_data then
    local reqBody = {motive_uniq_id = equipBindID, inst_id = instID}
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_EQUIP, reqBody)
    _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_EquipMotive: instID=%q, equipBindID=%q", instID, equipBindID)
  else
    _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_EquipMotive: motive_data is nil, equipBindID=%q", equipBindID)
  end
end

function s_PlayerDetailData_CharacterData:Response_EquipData(msgInfo)
  if nil == msgInfo then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_EquipData msgInfo is nil !")
    return
  end
  if 0 == msgInfo.result then
    _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Response_EquipData: motive_uniq_id = %s, inst_id = %s", tostring(msgInfo.motive_uniq_id), tostring(msgInfo.inst_id))
  else
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:Response_EquipData", msgInfo.result)
  end
end

function s_PlayerDetailData_CharacterData:Request_UnEquipMotive(instID)
  local motive_uniq_id = self._character_motive_unique_id_map[instID]
  if type(motive_uniq_id) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Request_UnEquipMotive: Character[%s] has no motive !", tostring(instID))
    return
  end
  local reqBody = {motive_uniq_id = motive_uniq_id, inst_id = instID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MOTIVE_UNEQUIP, reqBody)
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_UnEquipMotive: instID=%q", instID)
end

function s_PlayerDetailData_CharacterData:Response_UnEquipData(msg)
  if nil == msg then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_UnEquipData msg is nil !")
    return
  end
  if 0 == msg.result then
    _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Response_UnEquipData: motive_uniq_id = %s, inst_id = %s", tostring(msg.motive_uniq_id), tostring(msg.inst_id))
  else
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:Response_UnEquipData", msg.result)
  end
end

function s_PlayerDetailData_CharacterData:Request_HealAllCharacter()
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_HealAllCharacter")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_HEAL_REQ, {}, false)
end

function s_PlayerDetailData_CharacterData:Response_HealAllCharacter(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:Response_HealAllCharacter", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Response_HealAllCharacter")
  local Popup = self:GetOtherSubModule("Popup")
  if nil ~= Popup then
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if nil ~= PopupSystem then
      PopupSystem:ShowToastWidgetByID(1000200008)
    end
  else
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_HealAllCharacter: Module \"Popup\" not found !")
  end
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager then
    RoleManager:PlayHealEffect()
  else
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Response_HealAllCharacter: Module \"RoleManager\" not found !")
  end
  if type(self._heal_sound_effect_playing_id) == "number" then
    _SP.AudioUtil.ExecuteActionByPlayingID(self._heal_sound_effect_playing_id)
    self._heal_sound_effect_playing_id = nil
  end
  self._heal_sound_effect_playing_id = _SP.AudioUtil.PlayAudioAt2DSync(HEAL_SOUND_EFFECT_ID)
end

function s_PlayerDetailData_CharacterData:_Notify_SkinUnlock(msg)
  local new_skin_ids = {}
  for _, skin_id in ipairs(msg and msg.unlocked_skin_ids or {}) do
    if 0 ~= skin_id and not self._unlocked_skin_id_map[skin_id] then
      self._unlocked_skin_id_map[skin_id] = true
      new_skin_ids[#new_skin_ids + 1] = skin_id
    end
  end
  if #new_skin_ids > 0 then
    _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:_Notify_SkinUnlock: {%s}", table.concat(new_skin_ids, ", "))
    self.OnSkinUnlocked:Broadcast(new_skin_ids)
  end
end

function s_PlayerDetailData_CharacterData:Request_ChangeSkin(inst_id, skin_id, track_action_id, local_resp)
  if type(inst_id) ~= "number" or type(skin_id) ~= "number" then
    return false
  end
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager and RoleManager:GetCurrentCharacterInstID() == inst_id and not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.SwitchCharacterSkin) then
    local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
    if nil ~= SystemStateObserver then
      SystemStateObserver:TryShowSystemFunctionDisableToast(_SP.SystemFunctionController.Config.SystemFunctionType.SwitchCharacterSkin)
    end
    return false
  end
  local character_data = self._character_data_map[inst_id]
  local protocol_skin_id = skin_id
  if nil ~= character_data then
    protocol_skin_id = self:_ToProtocolSkinID(character_data.character_id, skin_id)
  end
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:Request_ChangeSkin: inst_id=%s, skin_id=%s, protocol_skin_id=%s, action_id=%s", tostring(inst_id), tostring(skin_id), tostring(protocol_skin_id), tostring(track_action_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHARACTER_CHANGE_SKIN_REQ, {
    inst_id = inst_id,
    skin_id = protocol_skin_id,
    action_id = track_action_id
  }, true, nil ~= local_resp, local_resp)
  return true
end

function s_PlayerDetailData_CharacterData:_Response_ChangeSkin(msg)
  if nil == msg or 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_PlayerDetailData_CharacterData:_Response_ChangeSkin", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_PlayerDetailData_CharacterData:_Response_ChangeSkin: inst_id=%s, skin_id=%s", tostring(msg.inst_id), tostring(msg.skin_id))
  local character_data = self._character_data_map[msg.inst_id]
  if nil == character_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_Response_ChangeSkin: Character data not found by inst_id=%s", tostring(msg.inst_id))
    return
  end
  local old_skin_id = character_data.skin_id or 0
  rawset(character_data, "skin_id", msg.skin_id or 0)
  self:_RefreshCharacterAssembleSkinID(character_data)
  if not self:_AreSkinIDsEquivalent(character_data.character_id, old_skin_id, character_data.skin_id) then
    self.OnCharacterSkinChanged:Broadcast(msg.inst_id, self:_ToPublicSkinID(character_data.character_id, old_skin_id), self:_ToPublicSkinID(character_data.character_id, character_data.skin_id))
  end
end

function s_PlayerDetailData_CharacterData:_InitFilterData()
  self._filter_data_map = {}
  local CharacterEntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType
  for _, character_entry_type in pairs(CharacterEntryType) do
    self._filter_data_map[character_entry_type] = {}
  end
end

function s_PlayerDetailData_CharacterData:_InitSortData()
  self._sort_data_map = {}
  local CharacterEntryType = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType
  local CharacterSortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType
  local CharacterSortOrder = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder
  for _, character_entry_type in pairs(CharacterEntryType) do
    self._sort_data_map[character_entry_type] = {
      type = CharacterSortType.Level,
      order = CharacterSortOrder.Descending
    }
  end
end

function s_PlayerDetailData_CharacterData:_GetFieldBySortType(character_data, sort_type)
  local CharacterSortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType
  if CharacterSortType.Source == sort_type then
    return character_data.data_source
  elseif CharacterSortType.Rare == sort_type then
    return character_data.Rare_Type
  elseif CharacterSortType.Level == sort_type then
    return character_data.level
  else
    return character_data.character_id
  end
end

function s_PlayerDetailData_CharacterData:_BuildProtocolData(character_id, level, break_level, current_hp, permanent_liquid)
  return {
    character_id = character_id,
    inst_id = character_id,
    level = level or self.ParentSubModule.CharacterDataClass.MIN_LEVEL,
    break_level = break_level or self.ParentSubModule.CharacterDataClass.MIN_BREAK_LEVEL,
    motive_uniq_id = self.ParentSubModule.CharacterDataClass.NONE_MOTIVE_UNIQUE_ID,
    current_hp = current_hp or -1,
    permanent_liquid = permanent_liquid or -1
  }
end

function s_PlayerDetailData_CharacterData:_BuildCharacterData(character_id, inst_id)
  return self.ParentSubModule.CharacterDataClass.New(character_id, inst_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server)
end

function s_PlayerDetailData_CharacterData:_GetDevelopAttributeCache()
  if self._develop_attribute_cache ~= nil then
    return self._develop_attribute_cache
  end
  local battle_attribute_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleAttributeTable)
  if nil == battle_attribute_table then
    _SP.Logger.LogCfgError("C_BattleAttributeTable", nil, nil, "s_PlayerDetailData_CharacterData:_GetDevelopAttributeCache: C_BattleAttributeTable not found !")
    return nil
  end
  local develop_attribute_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DevelopAttributeTable)
  if nil == develop_attribute_table then
    _SP.Logger.LogCfgError("P_DevelopAttributeTable", nil, nil, "s_PlayerDetailData_CharacterData:_GetDevelopAttributeCache: P_DevelopAttributeTable not found !")
    return nil
  end
  local any_develop_attribute_config
  for _, develop_attribute_config in pairs(develop_attribute_table) do
    any_develop_attribute_config = develop_attribute_config
    break
  end
  if nil == any_develop_attribute_config then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_GetDevelopAttributeCache: No data found in P_DevelopAttributeTable !")
    return nil
  end
  local cache = {}
  for _, attribute_config in pairs(battle_attribute_table) do
    local attr_enum = attribute_config.Attr_Enum
    local attr_name = OutsideAttributeDataClass.GetAttrName(attr_enum)
    local attr_add_enum = OutsideAttributeDataClass.GetAttrAddEnum(attr_enum)
    local attr_add_name = nil ~= attr_add_enum and OutsideAttributeDataClass.GetAttrName(attr_add_enum) or nil
    local attr_multi_enum = OutsideAttributeDataClass.GetAttrMultiEnum(attr_enum)
    local attr_multi_name = nil ~= attr_multi_enum and OutsideAttributeDataClass.GetAttrName(attr_multi_enum) or nil
    if nil ~= attr_name and nil ~= any_develop_attribute_config[attr_name] or nil ~= attr_add_name and nil ~= any_develop_attribute_config[attr_add_name] or nil ~= attr_multi_name and nil ~= any_develop_attribute_config[attr_multi_name] then
      cache[attr_enum] = {
        attr_name = attr_name,
        attr_add_name = attr_add_name,
        attr_multi_name = attr_multi_name
      }
    end
  end
  self._develop_attribute_cache = _SP.SPUtil.MakeDeepConst(cache)
  return self._develop_attribute_cache
end

function s_PlayerDetailData_CharacterData:BuildCharacterLevelAttributeDataMap(character_id, level, break_level, out_attribute_data_map)
  if type(level) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:BuildCharacterLevelAttributeDataMap: Invalid level = %s", tostring(level))
    return nil
  end
  local character_config = self:GetCharacterPublicConfig(character_id)
  if nil == character_config then
    return nil
  end
  local develop_attribute_config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DevelopAttributeTable, character_config.Develop_Attribute_Id)
  if nil == develop_attribute_config then
    _SP.Logger.LogCfgError("P_DevelopAttributeTable", character_config.Develop_Attribute_Id, nil, "s_PlayerDetailData_CharacterData:BuildCharacterLevelAttributeDataMap: P_DevelopAttributeTable row not found by id = %s", tostring(character_config.Develop_Attribute_Id))
    return nil
  end
  local cache = self:_GetDevelopAttributeCache()
  if nil == cache then
    return nil
  end
  local character_data_class = self.ParentSubModule.CharacterDataClass
  local target_level = math.max(character_data_class.MIN_LEVEL, math.min(math.tointeger(level) or level, character_data_class.MAX_LEVEL))
  local target_break_level = break_level or character_data_class.GetBreakLevelByCharacterLevel(target_level)
  local attr_scale_map = character_data_class.GetLevelUpAttributeScaleMap(target_level, target_break_level)
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Level
  local attribute_data_map = out_attribute_data_map or {}
  if nil ~= out_attribute_data_map then
    _SP.SPUtil.ResetTable(out_attribute_data_map)
  end
  for attr_enum, attr_info in pairs(cache) do
    local attr_value = nil ~= attr_info.attr_name and develop_attribute_config[attr_info.attr_name] or 0
    local attr_add_value = nil ~= attr_info.attr_add_name and develop_attribute_config[attr_info.attr_add_name] or 0
    local attr_multi_value = nil ~= attr_info.attr_multi_name and develop_attribute_config[attr_info.attr_multi_name] or 0
    if attr_value > 0 or attr_add_value > 0 or attr_multi_value > 0 then
      local attr_scale = (nil ~= attr_scale_map and attr_scale_map[attr_info.attr_name] or 10000) * 1.0E-4
      local attribute_data = OutsideAttributeDataClass.New(attr_enum)
      if nil ~= attribute_data then
        attribute_data:SetModValueBase(attr_source, attr_value * attr_scale, true)
        attribute_data:SetModValueAdd(attr_source, attr_add_value * attr_scale, true)
        attribute_data:SetModValueMulti(attr_source, attr_multi_value * attr_scale, true)
        attribute_data:RefreshValue()
        attribute_data_map[attr_enum] = attribute_data
      end
    end
  end
  return attribute_data_map
end

function s_PlayerDetailData_CharacterData:FillCharacterCurrentValueAttributeDataMap(attribute_data_map, current_hp, permanent_liquid)
  local attr_enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init
  local max_hp_attribute_data = attribute_data_map[attr_enum.MAXHP]
  if nil ~= max_hp_attribute_data then
    local hp_attribute_data = attribute_data_map[attr_enum.HP]
    if nil == hp_attribute_data then
      hp_attribute_data = OutsideAttributeDataClass.New(attr_enum.HP)
      attribute_data_map[attr_enum.HP] = hp_attribute_data
    end
    if nil ~= hp_attribute_data then
      local hp = type(current_hp) == "number" and current_hp >= 0 and math.min(current_hp, max_hp_attribute_data.Value) or max_hp_attribute_data.Value
      hp_attribute_data:SetModValueBase(attr_source, hp)
    end
  end
  local max_liquid_attribute_data = attribute_data_map[attr_enum.PERMANENT_LIQUID_MAX]
  if nil ~= max_liquid_attribute_data then
    local liquid_attribute_data = attribute_data_map[attr_enum.PERMANENT_LIQUID]
    if nil == liquid_attribute_data then
      liquid_attribute_data = OutsideAttributeDataClass.New(attr_enum.PERMANENT_LIQUID)
      attribute_data_map[attr_enum.PERMANENT_LIQUID] = liquid_attribute_data
    end
    if nil ~= liquid_attribute_data then
      local liquid = type(permanent_liquid) == "number" and permanent_liquid >= 0 and math.min(permanent_liquid, max_liquid_attribute_data.Value) or max_liquid_attribute_data.Value
      liquid_attribute_data:SetModValueBase(attr_source, liquid)
    end
  end
end

function s_PlayerDetailData_CharacterData:FinalizeCharacterAttributeDataMap(character_id, attribute_data_map, current_hp, permanent_liquid)
  local character_config = self:GetCharacterPublicConfig(character_id)
  if nil == character_config or type(attribute_data_map) ~= "table" then
    return false
  end
  for _, attribute_data in pairs(attribute_data_map) do
    attribute_data:RefreshValue()
  end
  OutsideAttributeDataClass.FillFixedAttributeToMap(character_config.Fixed_Attribute_Id, attribute_data_map)
  self:FillCharacterCurrentValueAttributeDataMap(attribute_data_map, current_hp, permanent_liquid)
  return true
end

function s_PlayerDetailData_CharacterData:_BuildCharacterDataByProtocol(protocol_data)
  if nil == protocol_data then
    return nil
  end
  local inst_id = protocol_data.inst_id
  local character_id = protocol_data.character_id
  local character_data = self:_BuildCharacterData(character_id, inst_id)
  if nil == character_data then
    return nil
  end
  character_data:ParseProtocolData(protocol_data)
  local attribute_data_map = self:BuildCharacterLevelAttributeDataMap(character_id, character_data.level, character_data.break_level)
  if nil ~= attribute_data_map then
    self:FillCharacterCurrentValueAttributeDataMap(attribute_data_map, character_data.current_hp, character_data.permanent_liquid)
    character_data:SetAttributeDataMap(_SP.SPUtil.MakeDeepConst(attribute_data_map))
  end
  if nil ~= self.OutsideAttribute then
    self.OutsideAttribute:InitAttributeContainerFromLocalData(character_data, true)
  end
  local TalentData = self:GetSubModuleOtherSystem("TalentData")
  if nil ~= TalentData then
    TalentData:InitCharacterTalentData(inst_id, character_id)
  else
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_BuildCharacterDataByProtocol: System \"TalentData\" not found !")
  end
  local ConstellationData = self:GetSubModuleOtherSystem("ConstellationData")
  if ConstellationData then
    ConstellationData:InitCharacterConstellationData(inst_id, nil)
  else
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_BuildCharacterDataByProtocol: System \"ConstellationData\" not found !")
  end
  return character_data
end

function s_PlayerDetailData_CharacterData:_InitCharacterDataMap()
  if self._character_data_map == nil then
    self._character_data_map = {}
  else
    _SP.SPUtil.ResetTable(self._character_data_map)
  end
  if nil == self._const_character_data_map then
    self._const_character_data_map = {}
  else
    _SP.SPUtil.ResetTable(self._const_character_data_map)
  end
  if nil == self._unlocked_skin_id_map then
    self._unlocked_skin_id_map = {}
  else
    _SP.SPUtil.ResetTable(self._unlocked_skin_id_map)
  end
end

function s_PlayerDetailData_CharacterData:_InitCharacterSkinConfig()
  self._character_skin_id_list_map = {}
  local skin_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable) or {}
  for skin_id, row in pairs(skin_table) do
    local character_id = row.CharacterID
    if nil ~= character_id and character_id > 0 then
      local skin_id_list = self._character_skin_id_list_map[character_id]
      if nil == skin_id_list then
        skin_id_list = {}
        self._character_skin_id_list_map[character_id] = skin_id_list
      end
      skin_id_list[#skin_id_list + 1] = skin_id
    end
  end
end

function s_PlayerDetailData_CharacterData:_UpdateCharacterData(character_data)
  if nil == character_data then
    return
  end
  self._character_data_map[character_data.inst_id] = character_data
  self:_UpdateConstCharacterData(character_data)
end

function s_PlayerDetailData_CharacterData:_UpdateConstCharacterData(character_data)
  if nil == character_data then
    return
  end
  self._const_character_data_map[character_data.inst_id] = character_data:Const()
end

function s_PlayerDetailData_CharacterData:_IsCharacterDisplayableInUnitTest(character_id)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.BigWorld or _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.UINavigationTest then
    return self:IsCharacterDisplayable(character_id)
  else
    return true
  end
end

function s_PlayerDetailData_CharacterData:Debug_ConstructLocalCharacterData()
  local default_level = 1
  local default_star = 1
  local default_hp = -1
  local default_liquid = -1
  local CharacterTeamDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTeamDebugTable)
  if not CharacterTeamDebugTable then
    _SP.Logger.LogCfgError("C_CharacterTeamDebugTable", nil, nil, "s_PlayerDetailData_CharacterData:Debug_ConstructLocalCharacterData: CharacterTeamDebugTable not found !")
    return self._character_data_map
  end
  for _, debug_characterinfo in pairs(CharacterTeamDebugTable) do
    if debug_characterinfo.DefaultCreate ~= nil and debug_characterinfo.DefaultCreate > 0 or self:_IsCharacterDisplayableInUnitTest(debug_characterinfo.character_id) then
      local character_data
      character_data = self:_BuildCharacterDataByProtocol(self:_BuildProtocolData(debug_characterinfo.character_id, debug_characterinfo.level, debug_characterinfo.star, debug_characterinfo.current_hp, debug_characterinfo.permanent_liquid))
      if nil ~= character_data then
        self:_UpdateCharacterData(character_data)
        _SP.Logger.LogFormat("s_PlayerDetailData_CharacterData:Debug_ConstructLocalCharacterData: character_id=%q", debug_characterinfo.character_id)
      else
        _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Debug_ConstructLocalCharacterData: Create character data (id = %d) failed !", debug_characterinfo.character_id)
      end
    end
  end
  local CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  if not CharacterTable then
    return self._character_data_map
  end
  for _, CharacterRow in pairs(CharacterTable) do
    if not self._character_data_map[CharacterRow.ID] and self:_IsCharacterDisplayableInUnitTest(CharacterRow.ID) then
      local character_data = self:_BuildCharacterDataByProtocol(self:_BuildProtocolData(CharacterRow.ID, default_level, default_star, default_hp, default_liquid))
      if nil ~= character_data then
        self:_UpdateCharacterData(character_data)
      else
        _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:Debug_ConstructLocalCharacterData: Create character data (id = %d) failed !", CharacterRow.ID)
      end
    end
  end
  return self._character_data_map
end

function s_PlayerDetailData_CharacterData:OnCharacterDataChange(inst_id, protocol_data)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:OnCharacterDataChange: Character data not found by id = %q !", inst_id)
    return
  end
  local level_before = character_data.level
  local break_level_before = character_data.break_level
  local success, level_attr_changed = character_data:ParseProtocolData(protocol_data)
  if success and level_attr_changed then
    local attribute_data_map = self:BuildCharacterLevelAttributeDataMap(character_data.character_id, character_data.level, character_data.break_level)
    self.OutsideAttribute:SetLocalAttributeDataMap(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Level, attribute_data_map)
  end
  self:_UpdateConstCharacterData(character_data)
  self.OnDataChangedDelegate:Broadcast(inst_id)
  if level_before ~= character_data.level or break_level_before ~= character_data.break_level then
    self:BroadcastCharacterLevelDataChanged(inst_id)
  end
end

function s_PlayerDetailData_CharacterData:_RegisterRedDotNode(inst_id)
  local RedDotUI = self:GetOtherSubModule("RedDotUI")
  if nil == RedDotUI then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if nil == self._red_dot_node_template then
    self._red_dot_node_template = {
      [RedDotClientConfigType.Character_Head_Tab] = {
        RedDotClientConfigType.Character_Head_New,
        RedDotClientConfigType.Character_Constellation_Tab
      },
      [RedDotClientConfigType.Character_Motive_Tab] = {
        RedDotClientConfigType.Character_Motive_CanWear
      },
      [RedDotClientConfigType.Character_Equipment_Tab] = {
        RedDotClientConfigType.Character_Equipment_CanWear
      },
      [RedDotClientConfigType.Character_Constellation_Tab] = {
        RedDotClientConfigType.Character_Constellation_Activatable_1,
        RedDotClientConfigType.Character_Constellation_Activatable_2,
        RedDotClientConfigType.Character_Constellation_Activatable_3,
        RedDotClientConfigType.Character_Constellation_Activatable_4,
        RedDotClientConfigType.Character_Constellation_Activatable_5,
        RedDotClientConfigType.Character_Constellation_Activatable_6
      }
    }
  end
  for parent, children in pairs(self._red_dot_node_template) do
    local node_list = {
      {RedDotConfigType = parent, DynamicId = inst_id},
      {DynamicId = inst_id}
    }
    for _, child in pairs(children) do
      node_list[2].RedDotConfigType = child
      RedDotUI:AddMultiLayerDynamicRedDotNode(node_list)
    end
  end
  local Character_Head_Tab = RedDotClientConfigType.Character_Head_Tab
  local Character_Identity_SkinEntry = RedDotClientConfigType.Character_Identity_SkinEntry
  local Character_Identity_SkinUnlock = RedDotClientConfigType.Character_Identity_SkinUnlock
  local skin_id_list = self:GetCharacterSkinIDList(inst_id, false, self.ParentSubModule:BorrowTempTable())
  for _, skin_id in pairs(skin_id_list) do
    local node_list = {
      {RedDotConfigType = Character_Head_Tab, DynamicId = inst_id},
      {RedDotConfigType = Character_Identity_SkinEntry, DynamicId = skin_id},
      {RedDotConfigType = Character_Identity_SkinUnlock, DynamicId = skin_id}
    }
    RedDotUI:AddMultiLayerDynamicRedDotNode(node_list)
  end
  self.ParentSubModule:ReturnTempTable(skin_id_list)
end

function s_PlayerDetailData_CharacterData:_RefreshCharacterAssembleSkinID(character_data)
  if nil == character_data then
    return
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if nil == RoleManagerModule then
    return
  end
  RoleManagerModule:SetCharacterAssembleSkinID(character_data.pawn_id, self:GetCharacterPawnSkinID(character_data.skin_id))
  if self.ParentSubModule:IsCharacterInCurrentTeam(character_data.inst_id) then
    RoleManagerModule:RefreshEnterExitBattleEffect()
  end
end

function s_PlayerDetailData_CharacterData:_GetSkinOverrideAssetPath(character_id, field_name, skin_id)
  local skin_cfg = nil ~= skin_id and 0 ~= skin_id and self:GetSkinConfig(skin_id) or nil
  local has_skin_asset, skin_asset_path = self.ParentSubModule.CharacterDataClass.GetSkinAssetPathFromConfig(skin_cfg, field_name)
  if not has_skin_asset then
    return self:_GetCharacterAssetPathFromTable(character_id, field_name)
  end
  return skin_asset_path
end

function s_PlayerDetailData_CharacterData:_GetCharacterAssetPathFromTable(character_id, field_name)
  return self.ParentSubModule.CharacterDataClass.GetClientAssetPathFromConfig(self:GetCharacterClientConfig(character_id), field_name)
end

function s_PlayerDetailData_CharacterData:_GetCharacterAssetPath(inst_id, field_name)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and character_data:GetSkinAssetPath(field_name) or nil
end

function s_PlayerDetailData_CharacterData:_QuerySwitchCharacterSequenceRow(character_id, training_func)
  local table_data = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SwitchCharacterSequenceTable)
  if nil == table_data then
    _SP.Logger.LogCfgError("C_SwitchCharacterSequenceTable", nil, nil, "s_PlayerDetailData_CharacterData:_QuerySwitchCharacterSequenceRow: C_SwitchCharacterSequenceTable not found !")
    return nil
  end
  for _, row in pairs(table_data) do
    if row.CharacterID == character_id and row.Function == training_func then
      return row
    end
  end
  return nil
end

function s_PlayerDetailData_CharacterData:_QuerySwitchFunctionSequenceRow(character_id, training_func_from, training_func_to)
  local table_data = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SwitchFunctionSequenceTable)
  if nil == table_data then
    _SP.Logger.LogCfgError("C_SwitchFunctionSequenceTable", nil, nil, "s_PlayerDetailData_CharacterData:_QuerySwitchFunctionSequenceRow: C_SwitchFunctionSequenceTable not found !")
    return nil
  end
  for _, row in pairs(table_data) do
    if row.CharacterID == character_id and row.FunctionFrom == training_func_from and row.FunctionTo == training_func_to then
      return row
    end
  end
  return nil
end

function s_PlayerDetailData_CharacterData:_QuerySkinCharacterSequenceRow(skin_id, training_func)
  if nil == skin_id or 0 == skin_id then
    return nil
  end
  local table_data = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkinCharacterSequenceTable)
  if nil == table_data then
    return nil
  end
  for _, row in pairs(table_data) do
    if row.SkinID == skin_id and row.Function == training_func then
      return row
    end
  end
  return nil
end

function s_PlayerDetailData_CharacterData:_QuerySkinFunctionSequenceRow(skin_id, training_func_from, training_func_to)
  if nil == skin_id or 0 == skin_id then
    return nil
  end
  local table_data = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkinFunctionSequenceTable)
  if nil == table_data then
    return nil
  end
  for _, row in pairs(table_data) do
    if row.SkinID == skin_id and row.FunctionFrom == training_func_from and row.FunctionTo == training_func_to then
      return row
    end
  end
  return nil
end

function s_PlayerDetailData_CharacterData:_GetTrainingModeConfig(training_mode, try)
  local training_mode_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingModeTable)
  if nil == training_mode_table then
    return nil
  end
  for _, row in pairs(training_mode_table) do
    if row.Mode == training_mode then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_GetTrainingModeConfig: C_CharacterTrainingModeTable row not found by Mode = %s", tostring(training_mode))
  end
  return nil
end

function s_PlayerDetailData_CharacterData:_GetTrainingTabConfig(training_tab, try)
  local training_tab_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingTabTable)
  if nil == training_tab_table then
    return nil
  end
  for _, row in pairs(training_tab_table) do
    if row.Tab == training_tab then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_GetTrainingTabConfig: C_CharacterTrainingTabTable row not found by Tab = %s", tostring(training_tab))
  end
  return nil
end

function s_PlayerDetailData_CharacterData:_GetTrainingFuncConfig(training_func, try)
  local training_func_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingFuncTable)
  if nil == training_func_table then
    return nil
  end
  for _, row in pairs(training_func_table) do
    if row.Function == training_func then
      return row
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:_GetTrainingFuncConfig: C_CharacterTrainingFuncTable row not found by Function = %s", tostring(training_func))
  end
  return nil
end

function s_PlayerDetailData_CharacterData:_CheckTrainingFunction(params, mode_cfg)
  if mode_cfg.Tabs == nil then
    return nil, nil, string.format("No tab found in mode %s", tostring(mode_cfg.Mode))
  end
  local training_func = params.TrainingFunction
  if nil == training_func then
    if type(params.IntArgs) == "table" then
      if mode_cfg.Mode == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Team then
        training_func = params.IntArgs[2]
      else
        training_func = params.IntArgs[1]
      end
    end
    if nil == training_func then
      training_func = mode_cfg.InitialFunction
    end
  end
  if nil == training_func then
    return nil, nil, "Entry training function not found"
  end
  if nil ~= mode_cfg.DisabledFunctions then
    for _, disabled_function in ipairs(mode_cfg.DisabledFunctions) do
      if training_func == disabled_function then
        return nil, nil, string.format("Training function %s is disabled", tostring(training_func))
      end
    end
  end
  local func_cfg = self:_GetTrainingFuncConfig(training_func, true)
  if nil == func_cfg then
    return nil, nil, string.format("C_CharacterTrainingFuncTable row not found by Function = %s", tostring(training_func))
  end
  if nil ~= func_cfg.SystemFunctionType and (not _SP.SystemFunctionController:IsSystemFunctionUnlock(func_cfg.SystemFunctionType) or not _SP.SystemFunctionController:IsSystemFunctionEnable(func_cfg.SystemFunctionType)) then
    return nil, nil, string.format("Training function %s is locked or disabled", tostring(training_func))
  end
  local C_CharacterTrainingTabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrainingTabTable)
  if nil == C_CharacterTrainingTabTable then
    return nil, nil, "C_CharacterTrainingTabTable not found"
  end
  local valid_tab_map = _SP.DataManager:CreateReverseLookupTable(mode_cfg.Tabs)
  for _, row in pairs(C_CharacterTrainingTabTable) do
    if nil ~= valid_tab_map[row.Tab] and nil ~= row.Functions then
      for _, tab_func in ipairs(row.Functions) do
        if tab_func == training_func then
          if nil ~= row.SystemFunctionType and (not _SP.SystemFunctionController:IsSystemFunctionUnlock(row.SystemFunctionType) or not _SP.SystemFunctionController:IsSystemFunctionEnable(row.SystemFunctionType)) then
            return nil, nil, string.format("Training tab %s is locked or disabled", tostring(row.Tab))
          end
          return row.Tab, training_func
        end
      end
    end
  end
  return nil, nil, string.format("Training tab not found by mode = %s and function = %s", tostring(mode_cfg.Mode), tostring(training_func))
end

function s_PlayerDetailData_CharacterData:_CheckCharacterTrainingParams(params)
  if params.SwitcherParams ~= nil then
    return true
  end
  if nil == next(params.ActiveParams) then
    return true
  end
  for training_mode_name, training_mode in pairs(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode) do
    local active_params = params.ActiveParams[training_mode_name]
    if nil ~= active_params then
      local mode_cfg = self:_GetTrainingModeConfig(training_mode)
      if nil == mode_cfg then
        return false, string.format("C_CharacterTrainingModeTable row not found by Mode = %s", training_mode_name)
      end
      local training_tab, training_func, message = self:_CheckTrainingFunction(active_params, mode_cfg)
      if nil == training_tab or nil == training_func then
        return false, message
      end
      local parse_func_name = string.format("_CheckCharacterTrainingParams_%sMode", training_mode_name)
      local parse_func = self[parse_func_name]
      if nil ~= parse_func then
        return parse_func(self, active_params)
      else
        return true
      end
    end
  end
  return false, "SystemReason should be one of the CharacterTrainingMode enumeration names"
end

function s_PlayerDetailData_CharacterData:_CheckCharacterTrainingParams_PreviewMode(params)
  local character_id = params.CharacterID
  if nil == character_id and type(params.IntArgs) == "table" then
    character_id = params.IntArgs[1]
  end
  if type(character_id) ~= "number" then
    _SP.Logger.LogError("s_CSM_CT_Data:_ParseParams_PreviewMode: CharacterID required !")
    return false, "Parameter \"CharacterID\" required in Preview mode"
  end
  return true
end

function s_PlayerDetailData_CharacterData:_CheckCharacterTrainingParams_CustomMode(params)
  local inst_id_list = params.InstIDList
  if type(inst_id_list) ~= "table" then
    return false, "Parameter \"InstIDList\" required in Custom mode"
  end
  if #inst_id_list < 1 then
    return false, "Parameter \"InstIDList\" can't be empty"
  end
  local cur_inst_id = params.InstID
  if nil ~= cur_inst_id then
    local found = false
    for _, inst_id in ipairs(inst_id_list) do
      if cur_inst_id == inst_id then
        found = true
        break
      end
    end
    if not found then
      return false, string.format("InstID %s not found in InstIDList !", tostring(cur_inst_id))
    end
  end
  local found = false
  for _, inst_id in ipairs(inst_id_list) do
    local character_data = self.ParentSubModule:GetCharacterData(inst_id)
    if nil ~= character_data then
      found = true
      break
    end
  end
  if not found then
    return false, string.format("No character data found by InstIDList = %s", _SP.TableToString(inst_id_list, 1))
  end
  return true
end

function s_PlayerDetailData_CharacterData:_CheckCharacterTrainingParams_MotiveMode(params)
  if type(params.MotiveUID) ~= "number" then
    return false, "Parameter \"MotiveUID\" required in Motive mode"
  end
  local motive_data_system = self:GetSubModuleOtherSystem("MotiveData")
  if nil == motive_data_system then
    return false, "MotiveData system not found"
  end
  if not motive_data_system:HasMotiveData(params.MotiveUID) then
    return false, string.format("Motive data not found by uid = %s", tostring(params.MotiveUID))
  end
  return true
end

function s_PlayerDetailData_CharacterData:_CheckCharacterTrainingParams_EquipmentMode(params)
  if type(params.EquipmentUID) ~= "number" then
    return false, "Parameter \"EquipmentUID\" required in Equipment mode"
  end
  local equipment_data_system = self:GetSubModuleOtherSystem("EquipmentData")
  if nil == equipment_data_system then
    return false, "EquipmentData system not found"
  end
  if not equipment_data_system:HasEquipmentData(params.EquipmentUID) then
    return false, string.format("Equipment data not found by uid = %s", tostring(params.EquipmentUID))
  end
  return true
end

function s_PlayerDetailData_CharacterData:_CheckCharacterSkinParams(params)
  local active_params = params.ActiveParams
  if type(active_params) ~= "table" then
    return true
  end
  local skin_params = active_params.CharacterSkin
  if type(skin_params) ~= "table" then
    if active_params.CharacterID == nil and nil == active_params.ItemID then
      return false
    end
    skin_params = active_params
  end
  local item_id = skin_params.ItemID
  if type(item_id) == "number" then
    local skin_id = self:GetSkinIDByUnlockItemID(item_id)
    if nil == skin_id then
      return false, string.format("Item(%s) is not a valid character skin unlock item", tostring(item_id))
    end
    if nil == self:GetSkinCharacterID(skin_id) then
      return false, string.format("P_CharacterSkinTable row not found by ID = %s", tostring(skin_id))
    end
    return true
  end
  if nil ~= item_id then
    return false, "Parameter \"ItemID\" should be a number"
  end
  if type(skin_params.CharacterID) ~= "number" then
    return false, "Parameter \"CharacterID\" required"
  end
  return true
end

function s_PlayerDetailData_CharacterData:GetCharacterPublicConfig(character_id, try)
  if type(character_id) ~= "number" or character_id <= 0 then
    if not try then
      _SP.Logger.LogWarn([[
s_PlayerDetailData_CharacterData:GetCharacterPublicConfig: Invalid character_id = %s 
%s]], tostring(character_id), debug.traceback())
    end
    return nil
  end
  local character_public_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id)
  if nil == character_public_cfg and not try then
    _SP.Logger.LogCfgError("P_CharacterTable", character_id, nil, "s_PlayerDetailData_CharacterData:GetCharacterPublicConfig: P_CharacterTable row not found by ID = %s", tostring(character_id))
  end
  return character_public_cfg
end

function s_PlayerDetailData_CharacterData:GetCharacterClientConfig(character_id, try)
  if type(character_id) ~= "number" or character_id <= 0 then
    if not try then
      _SP.Logger.LogWarn([[
s_PlayerDetailData_CharacterData:GetCharacterClientConfig: Invalid character_id = %s 
%s]], tostring(character_id), debug.traceback())
    end
    return nil
  end
  local character_client_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, character_id)
  if nil == character_client_cfg and not try then
    _SP.Logger.LogCfgError("C_CharacterClientTable", character_id, nil, "s_PlayerDetailData_CharacterData:GetCharacterClientConfig: C_CharacterClientTable row not found by ID = %s", tostring(character_id))
  end
  return character_client_cfg
end

function s_PlayerDetailData_CharacterData:GetCharacterDefaultSkinID(character_id)
  character_id = math.tointeger(character_id)
  if nil == character_id or character_id <= 0 then
    return nil
  end
  local character_public_cfg = self:GetCharacterPublicConfig(character_id, true)
  local configured_skin_id = nil ~= character_public_cfg and math.tointeger(character_public_cfg.DefaultSkinID) or nil
  if nil ~= configured_skin_id and configured_skin_id > 0 then
    return configured_skin_id
  end
  return tonumber("10" .. tostring(character_id) .. "000")
end

function s_PlayerDetailData_CharacterData:GetCharacterBodySize(character_id, try)
  if type(character_id) ~= "number" or character_id <= 0 then
    if not try then
      _SP.Logger.LogCfgError("C_CharacterClientTable", character_id, "BodySize", "s_PlayerDetailData_CharacterData:GetCharacterBodySize: invalid character_id = %s", tostring(character_id))
    end
    return nil
  end
  local character_client_cfg = self:GetCharacterClientConfig(character_id, true)
  if nil == character_client_cfg then
    if not try then
      _SP.Logger.LogCfgError("C_CharacterClientTable", character_id, "BodySize", "s_PlayerDetailData_CharacterData:GetCharacterBodySize: C_CharacterClientTable row not found by ID = %s", tostring(character_id))
    end
    return nil
  end
  local body_size = math.tointeger(character_client_cfg.BodySize)
  if nil == body_size or body_size <= 0 then
    if not try then
      _SP.Logger.LogCfgError("C_CharacterClientTable", character_id, "BodySize", "s_PlayerDetailData_CharacterData:GetCharacterBodySize: invalid BodySize = %s", tostring(character_client_cfg.BodySize))
    end
    return nil
  end
  return body_size
end

function s_PlayerDetailData_CharacterData:GetBodySizeHeight(body_size, try)
  if type(body_size) ~= "number" or body_size <= 0 then
    if not try then
      _SP.Logger.LogCfgError("C_CharacterBodySizeTable", body_size, "Height", "s_PlayerDetailData_CharacterData:GetBodySizeHeight: invalid body_size = %s", tostring(body_size))
    end
    return nil
  end
  local body_size_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterBodySizeTable, body_size)
  if nil == body_size_cfg then
    if not try then
      _SP.Logger.LogCfgError("C_CharacterBodySizeTable", body_size, "Height", "s_PlayerDetailData_CharacterData:GetBodySizeHeight: C_CharacterBodySizeTable row not found by ID = %s", tostring(body_size))
    end
    return nil
  end
  local height = math.tointeger(body_size_cfg.Height)
  if nil == height then
    if not try then
      _SP.Logger.LogCfgError("C_CharacterBodySizeTable", body_size, "Height", "s_PlayerDetailData_CharacterData:GetBodySizeHeight: invalid Height = %s", tostring(body_size_cfg.Height))
    end
    return nil
  end
  return height
end

function s_PlayerDetailData_CharacterData:GetCharacterHeight(character_id, try)
  local body_size = self:GetCharacterBodySize(character_id, try)
  if nil == body_size then
    return nil
  end
  return self:GetBodySizeHeight(body_size, try)
end

function s_PlayerDetailData_CharacterData:GetCharacterUnlockGainItems(item_id, out_item_id_list)
  if type(item_id) ~= "number" then
    return nil
  end
  local item_config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item_id)
  if nil == item_config then
    return nil
  end
  local use_effect_type = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  if nil == use_effect_type then
    return nil
  end
  local target_table_type
  if item_config.UseType == use_effect_type.AddCharacter then
    target_table_type = _SP.DataManager.DBConfig.TableType.P_CharacterTable
  elseif nil ~= use_effect_type.AddCharacterSkin and item_config.UseType == use_effect_type.AddCharacterSkin then
    target_table_type = _SP.DataManager.DBConfig.TableType.P_CharacterSkinTable
  else
    return nil
  end
  if type(item_config.Param) ~= "table" or "number" ~= type(item_config.Param[1]) then
    return nil
  end
  local target_config = _SP.DataManager:GetTableRowByID(target_table_type, item_config.Param[1])
  if nil == target_config then
    return nil
  end
  local item_id_list = type(out_item_id_list) == "table" and out_item_id_list or {}
  for _, gain_item_id in ipairs(target_config.UnlockGainItems or {}) do
    item_id_list[#item_id_list + 1] = gain_item_id
  end
  return item_id_list
end

function s_PlayerDetailData_CharacterData:GetCharacterList()
  local const_character_data_map = _SP.SPUtil.MakeConst(self._const_character_data_map)
  return const_character_data_map
end

function s_PlayerDetailData_CharacterData:GetSortedCharacterList(entry_type, team_index)
  local character_list = {}
  for _, character_data in pairs(self._const_character_data_map) do
    character_list[#character_list + 1] = character_data
  end
  if type(entry_type) ~= "number" then
    entry_type = _SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Character
  end
  local sorter = self:MakeSorter(entry_type, team_index) or function(left, right)
    return left.character_id < right.character_id
  end
  table.sort(character_list, sorter)
  return character_list
end

function s_PlayerDetailData_CharacterData:GetCharacterBaseInfo(inst_id)
  if self._const_character_data_map == nil then
    return nil
  end
  local const_character_data = self._const_character_data_map[inst_id]
  if nil == const_character_data then
    return nil
  end
  return const_character_data
end

function s_PlayerDetailData_CharacterData:BuildCharacterDataByLevel(character_id, level, inst_id, data_source)
  if type(level) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:BuildCharacterDataByLevel: Invalid level = %s", tostring(level))
    return nil
  end
  local character_data_class = self.ParentSubModule.CharacterDataClass
  local target_level = math.max(character_data_class.MIN_LEVEL, math.min(math.tointeger(level) or level, character_data_class.MAX_LEVEL))
  local target_data_source = data_source or _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Override
  local character_data = character_data_class.New(character_id, inst_id or 0, target_data_source)
  if nil == character_data then
    return nil
  end
  character_data.level = target_level
  character_data.break_level = character_data_class.GetBreakLevelByCharacterLevel(target_level)
  local attribute_data_map = self:BuildCharacterLevelAttributeDataMap(character_id, target_level, character_data.break_level)
  return character_data, attribute_data_map
end

function s_PlayerDetailData_CharacterData:GetCharacterDataByTID(character_id, try)
  for _, character_data in pairs(self._character_data_map) do
    if character_data.character_id == character_id then
      return self._const_character_data_map[character_data.inst_id]
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetCharacterDataByTID: Character data not found by character id = %s", tostring(character_id))
  end
  return nil
end

function s_PlayerDetailData_CharacterData:HasCharacter(inst_id)
  return self._character_data_map[inst_id] ~= nil
end

function s_PlayerDetailData_CharacterData:GetCharacterIDByInstID(inst_id, try)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data and not try then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetCharacterIDByInstID: Character data not found by inst id = %s", tostring(inst_id))
  end
  return nil ~= character_data and self._character_data_map[inst_id].character_id or 0
end

function s_PlayerDetailData_CharacterData:GetInstIDByCharacterID(character_id, try)
  for _, character_data in pairs(self._character_data_map) do
    if character_data.character_id == character_id then
      return character_data.inst_id
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetInstIDByCharacterID: Character data not found by character id = %s", tostring(character_id))
  end
  return 0
end

function s_PlayerDetailData_CharacterData:GetCharacterUnlockCount()
  return _SP.SPUtil.CountTableNum(self._character_data_map)
end

function s_PlayerDetailData_CharacterData:GetDevelopAttributeID(inst_id)
  return self._character_data_map[inst_id] and self._character_data_map[inst_id].Develop_Attribute_Id or -1
end

function s_PlayerDetailData_CharacterData:GetDevelopAttributeIDFromTable(character_id)
  local public_cfg = self:GetCharacterPublicConfig(character_id)
  return nil ~= public_cfg and public_cfg.Develop_Attribute_Id or -1
end

function s_PlayerDetailData_CharacterData:GetDevelopAttributeConfig(character_id, try)
  local develop_attribute_id = self:GetDevelopAttributeIDFromTable(character_id)
  if develop_attribute_id < 0 then
    if not try then
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetDevelopAttributeConfig: Develop attribute id not found by character id = %s", tostring(character_id))
    end
    return nil
  end
  local develop_attribute_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DevelopAttributeTable, develop_attribute_id)
  if nil == develop_attribute_cfg and not try then
    _SP.Logger.LogCfgError("P_DevelopAttributeTable", develop_attribute_id, nil, "s_PlayerDetailData_CharacterData:GetDevelopAttributeConfig: Develop attribute config not found by id = %s from character id = %s", tostring(develop_attribute_id), tostring(character_id))
  end
  return develop_attribute_cfg
end

function s_PlayerDetailData_CharacterData:GetCharacterAttributes(inst_id)
  return self.OutsideAttribute:GetAttributeDataMap(inst_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterCurrentHp(inst_id)
  return self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP)
end

function s_PlayerDetailData_CharacterData:GetCharacterMaxHp(inst_id)
  return self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP)
end

function s_PlayerDetailData_CharacterData:SetCharacterHPPercentage(inst_id, HP_Percentage)
  local character_data = self._character_data_map[inst_id]
  if not character_data then
    _SP.Logger.LogFormat("s_PlayerDetailData_CharacterData:SetCharacterHPPercentage fail, character instance id not found: %q", inst_id)
    return
  end
  if type(HP_Percentage) ~= "number" then
    _SP.Logger.LogError("s_PlayerDetailData_CharacterData:SetCharacterHPPercentage fail, HP_Percentage is %s", tostring(HP_Percentage))
    return
  end
  if HP_Percentage < 0 then
    HP_Percentage = 0
  elseif HP_Percentage > 10000 then
    HP_Percentage = 10000
  end
  self.OutsideAttribute:SetLocalAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP, HP_Percentage * 1.0E-4 * self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP, false))
  local BattleAttribute = self:GetOtherSubModule("BattleAttribute")
  local BattleAttributeMainData = nil ~= BattleAttribute and BattleAttribute:GetSubModuleSystem("MainData") or nil
  if nil ~= BattleAttributeMainData then
    BattleAttributeMainData:SetCharacterHPPercentage_Internal(inst_id, HP_Percentage)
  else
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetCharacterHPPercentage: Module \"BattleAttribute\" system \"MainData\" not found !")
  end
  self.OnHPChangeDelegate:Broadcast(inst_id, self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP, false), self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP, false))
end

function s_PlayerDetailData_CharacterData:GetCharacterCurrentPermanentLiquid(inst_id)
  return self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID)
end

function s_PlayerDetailData_CharacterData:GetCharacterMaxPermanentLiquid(inst_id)
  return self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID_MAX)
end

function s_PlayerDetailData_CharacterData:SetCharacterPermanentLiquidPercentage(inst_id, PL_Percentage)
  local character_data = self._character_data_map[inst_id]
  if not character_data then
    _SP.Logger.LogFormat("s_PlayerDetailData_CharacterData:SetCharacterPermanentLiquidPercentage fail, inst_id not found: %q", inst_id)
    return
  end
  if type(PL_Percentage) ~= "number" then
    _SP.Logger.LogError("s_PlayerDetailData_CharacterData:SetCharacterPermanentLiquidPercentage fail, PL_Percentage is %s", tostring())
    return
  end
  self.OutsideAttribute:SetLocalAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID, PL_Percentage * 1.0E-4 * self.OutsideAttribute:GetAttributeValue(inst_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID_MAX, false))
  local BattleAttribute = self:GetOtherSubModule("BattleAttribute")
  local BattleAttributeMainData = nil ~= BattleAttribute and BattleAttribute:GetSubModuleSystem("MainData") or nil
  if nil ~= BattleAttributeMainData then
    BattleAttributeMainData:SetCharacterPermanentLiquidPercentage_Internal(inst_id, PL_Percentage)
  else
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetCharacterPermanentLiquidPercentage: Module \"BattleAttribute\" system \"MainData\" not found !")
  end
  self.OnPermanentLiquidChangeDelegate:Broadcast(inst_id, PL_Percentage)
end

function s_PlayerDetailData_CharacterData:OnAttributeChanged(inst_id, attribute_data_map)
  local Attr_Enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  local character_data = self._character_data_map[inst_id]
  if nil ~= character_data then
    character_data:SetAttributeDataMap(attribute_data_map)
  end
  local hp = attribute_data_map[Attr_Enum.HP]
  if nil ~= hp then
    if nil ~= character_data then
      character_data.current_hp = hp.Value
    end
    local max_hp = attribute_data_map[Attr_Enum.MAXHP]
    self.OnHPChangeDelegate:Broadcast(inst_id, hp.Value, nil ~= max_hp and max_hp.Value or hp.Value)
  end
  local permanent_liquid = attribute_data_map[Attr_Enum.PERMANENT_LIQUID]
  if nil ~= permanent_liquid then
    if nil ~= character_data then
      character_data.permanent_liquid = permanent_liquid.Value
    end
    self.OnPermanentLiquidChangeDelegate:Broadcast(inst_id, permanent_liquid.Value)
  end
end

function s_PlayerDetailData_CharacterData:IsCharacterNeedHeal(inst_id)
  local Attr_Enum = _SP.DataManager.DataEnumTypeConfig.Attr_Enum
  return self.OutsideAttribute:GetAttributeValue(inst_id, Attr_Enum.HP) < self.OutsideAttribute:GetAttributeValue(inst_id, Attr_Enum.MAXHP)
end

function s_PlayerDetailData_CharacterData:IsAnyCharacterNeedHeal()
  for _, character_data in pairs(self._character_data_map) do
    if self:IsCharacterNeedHeal(character_data.inst_id) then
      return true
    end
  end
  return false
end

function s_PlayerDetailData_CharacterData:TryHealAllCharacter()
  if not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterOutsideHeal) then
    return false
  end
  if self:IsAnyCharacterNeedHeal() then
    self:Request_HealAllCharacter()
    return true
  else
    return false
  end
end

function s_PlayerDetailData_CharacterData:GetMoneyType()
  return self.ParentSubModule.CharacterDataClass.LEVEL_UP_COST_MONEY_TYPE
end

function s_PlayerDetailData_CharacterData:GetLevelUpMoneyCostFromTable(character_id, from_level, to_level)
  if type(character_id) ~= "number" or type(from_level) ~= "number" or type(to_level) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetLevelUpMoneyCostFromTable: Invalid parameter, character_id = %s, from_level = %s, to_level = %s", tostring(character_id), tostring(from_level), tostring(to_level))
    return 0
  end
  local rare = self:GetCharacterRareFromTable(character_id)
  local money_cost = 0
  for level = from_level, to_level - 1 do
    local level_cache_info = self.ParentSubModule.CharacterDataClass.GetLevelUpCostCache(level, rare)
    if nil ~= level_cache_info then
      money_cost = money_cost + (level_cache_info.Money or 0)
    else
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetLevelUpMoneyCostFromTable: P_LevelUpCostTable row not found by Rare = %s and Level = %s", tostring(rare), tostring(level))
    end
  end
  return money_cost
end

local level_up_cost_item_list

function s_PlayerDetailData_CharacterData:GetExpItemList()
  if nil == level_up_cost_item_list then
    local CharacterDataClass = self.ParentSubModule.CharacterDataClass
    local item_id_list = {
      CharacterDataClass.LEVEL_UP_COST_ITEM_ID_1,
      CharacterDataClass.LEVEL_UP_COST_ITEM_ID_2,
      CharacterDataClass.LEVEL_UP_COST_ITEM_ID_3,
      CharacterDataClass.LEVEL_UP_COST_ITEM_ID_4
    }
    for _, item_id in ipairs(item_id_list) do
      local item_info = nil ~= self.ParentSubModule.ItemTableReader and self.ParentSubModule.ItemTableReader:GetReadonlyItemInfoById(item_id) or nil
      if nil ~= item_info then
        if type(item_info.Param) == "table" and #item_info.Param > 0 and item_info.Param[1] > 0 then
          if nil == level_up_cost_item_list then
            level_up_cost_item_list = {}
          end
          level_up_cost_item_list[#level_up_cost_item_list + 1] = {
            item_id = item_id,
            exp = item_info.Param[1]
          }
        else
          _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetExpItemList: Exp item %s has invalid config exp = %s", tostring(item_id), _SP.TableToString(item_info.Param, 1))
        end
      else
        _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetExpItemList: Exp item config not found by id = %s", tostring(item_id))
      end
    end
    if nil ~= level_up_cost_item_list then
      table.sort(level_up_cost_item_list, function(left, right)
        return left.exp < right.exp
      end)
      level_up_cost_item_list = _SP.SPUtil.MakeConst(level_up_cost_item_list)
    end
  end
  return level_up_cost_item_list
end

function s_PlayerDetailData_CharacterData:GetExp(inst_id)
  return self._character_data_map[inst_id] and self._character_data_map[inst_id].exp or self.ParentSubModule.CharacterDataClass.MIN_EXP
end

function s_PlayerDetailData_CharacterData:GetMaxExp(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and self:GetMaxExpFromTable(character_data.character_id, character_data.level) or self.ParentSubModule.CharacterDataClass.MIN_EXP
end

function s_PlayerDetailData_CharacterData:GetMaxExpFromTable(character_id, level)
  return self.ParentSubModule.CharacterDataClass.GetLevelMaxExp(level, self:GetCharacterRareFromTable(character_id))
end

function s_PlayerDetailData_CharacterData:GetLevel(inst_id)
  return self._character_data_map[inst_id] and self._character_data_map[inst_id].level or self.ParentSubModule.CharacterDataClass.MIN_LEVEL
end

function s_PlayerDetailData_CharacterData:GetMaxLevel(inst_id)
  return self.ParentSubModule.CharacterDataClass.MAX_LEVEL
end

function s_PlayerDetailData_CharacterData:GetMaxLevelFromTable(character_id)
  return self.ParentSubModule.CharacterDataClass.MAX_LEVEL
end

function s_PlayerDetailData_CharacterData:GetCurrentMaxLevel(inst_id)
  local character_data = self.ParentSubModule:GetCharacterData(inst_id)
  if nil == character_data then
    return self.ParentSubModule.CharacterDataClass.MIN_LEVEL
  end
  return self.ParentSubModule.CharacterDataClass.GetMaxLevelByBreakLevel(character_data.break_level)
end

function s_PlayerDetailData_CharacterData:GetAutoMatchExpItem(inst_id)
  local character_data = self._character_data_map[inst_id]
  if nil ~= character_data then
    local cost_item_list, spill_exp = self:GetAutoMatchExpItemFromTable(character_data.character_id, character_data.exp, character_data.level, self:GetCurrentMaxLevel(inst_id))
    return cost_item_list, spill_exp
  else
    return nil, 0
  end
end

function s_PlayerDetailData_CharacterData:GetAutoMatchExpItemFromTable(character_id, exp, level, level_max)
  local exp_item_list = self:GetExpItemList()
  if nil == exp_item_list then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetAutoMatchExpItemFromTable: Exp item list not found !")
    return nil, 0
  end
  local GetLevelMaxExp = self.ParentSubModule.CharacterDataClass.GetLevelMaxExp
  local rare = self:GetCharacterRareFromTable(character_id)
  local total_exp = -exp
  for level = level, level_max - 1 do
    total_exp = total_exp + GetLevelMaxExp(level, rare)
  end
  if total_exp <= 0 then
    return nil, 0
  end
  local BagData = self:GetSubModuleOtherSystem("BagData")
  local current_exp = 0
  local cost_item_list = {}
  for _, exp_item in ipairs(exp_item_list) do
    local count = math.min(math.ceil((total_exp - current_exp) / exp_item.exp), BagData:GetItemNumByID(exp_item.item_id))
    if count > 0 then
      cost_item_list[#cost_item_list + 1] = {
        item_id = exp_item.item_id,
        count = count
      }
      current_exp = current_exp + count * exp_item.exp
      if total_exp <= current_exp then
        break
      end
    end
  end
  local spill_exp = math.max(current_exp - total_exp, 0)
  if spill_exp > 0 then
    for i = #exp_item_list, 1, -1 do
      local exp_item = exp_item_list[i]
      local spill_count = math.floor(spill_exp / exp_item.exp)
      if spill_count > 0 then
        for index, cost_item in ipairs(cost_item_list) do
          if cost_item.item_id == exp_item.item_id then
            if spill_count < cost_item.count then
              spill_exp = spill_exp - spill_count * exp_item.exp
              cost_item.count = cost_item.count - spill_count
              break
            end
            spill_exp = spill_exp - cost_item.count * exp_item.exp
            table.remove(cost_item_list, index)
            break
          end
        end
      end
    end
  end
  return cost_item_list, spill_exp
end

function s_PlayerDetailData_CharacterData:GetDestLevelByExpItem(inst_id, cost_item_list)
  local character_data = self._character_data_map[inst_id]
  if nil ~= character_data then
    local total_exp, currency_count, dest_level, dest_exp = self:GetDestLevelByExpItemFromTable(character_data.character_id, character_data.exp, character_data.level, self:GetCurrentMaxLevel(inst_id), cost_item_list)
    return total_exp, currency_count, dest_level, dest_exp
  else
    return nil, nil, nil, nil
  end
end

function s_PlayerDetailData_CharacterData:GetDestLevelByExpItemFromTable(character_id, exp, level, level_max, cost_item_list)
  local exp_item_list = self:GetExpItemList()
  if nil == exp_item_list then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetDestLevelByExpItemFromTable: Exp item list not found !")
    return nil, nil, nil, nil
  end
  local total_exp = 0
  for _, cost_item in pairs(cost_item_list) do
    for _, exp_item in pairs(exp_item_list) do
      if exp_item.item_id == cost_item.item_id then
        total_exp = total_exp + exp_item.exp * cost_item.count
        break
      end
    end
  end
  local GetLevelUpCostCache = self.ParentSubModule.CharacterDataClass.GetLevelUpCostCache
  local rare = self:GetCharacterRareFromTable(character_id)
  local cost_money = 0
  local current_exp = total_exp + exp
  for current_level = level, level_max - 1 do
    local level_cache_info = GetLevelUpCostCache(current_level, rare)
    if nil ~= level_cache_info then
      if current_exp >= level_cache_info.MaxExp then
        current_exp = current_exp - level_cache_info.MaxExp
        cost_money = cost_money + level_cache_info.Money
      else
        return total_exp, cost_money, current_level, current_exp
      end
    else
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetAutoMatchExpItemFromTable: P_LevelUpCostTable row not found by Rare = %s and Level = %s !", tostring(rare), tostring(level))
      return total_exp, cost_money, current_level, current_exp
    end
  end
  return total_exp, cost_money, level_max, 0
end

function s_PlayerDetailData_CharacterData:GetAttributesWhenLevelUp(inst_id)
  local develop_attribute_cfg = self:GetDevelopAttributeConfig(self:GetCharacterIDByInstID(inst_id))
  if nil == develop_attribute_cfg then
    return nil
  end
  local attribute_scale_map = self.ParentSubModule.CharacterDataClass.GetLevelUpAttributeScaleMap(self:GetLevel(inst_id), self:GetBreakLevel(inst_id))
  local AttributesIncreaseMap = {}
  local EntryDetailsTable = self.ParentSubModule.OutsideAttribute:GetAttributeDisplayEntryDetailsTable(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterLevel)
  if nil ~= EntryDetailsTable then
    local OutsideAttributeData = self.ParentSubModule.OutsideAttribute.Utility.OutsideAttributeDataClass
    for _, v in pairs(EntryDetailsTable) do
      local attr_name = v.Attribute
      local attr_enum = OutsideAttributeData.GetAttrEnum(attr_name)
      local display_cfg = OutsideAttributeData.GetOutsideAttributeDisplayConfigByName(attr_name)
      if nil ~= attr_name and nil ~= attr_enum and nil ~= display_cfg then
        local value = (develop_attribute_cfg[attr_name] or 0) * (attribute_scale_map and attribute_scale_map[attr_name] or 10000) * 1.0E-4
        if 0 ~= value then
          if OutsideAttributeData.IsPercentageAttribute(attr_enum) then
            value = string.format("%.2f%%", value * 0.01)
          else
            value = tostring(math.floor(value))
          end
          local attribute_info = {}
          attribute_info.ShowName = _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Name)
          attribute_info.Icon = self.ParentSubModule.OutsideAttribute:GetAttributeIconPath(attr_enum)
          attribute_info.Order = v.Order
          attribute_info.ValueBefore = value
          attribute_info.ValueAfter = value
          attribute_info.ID = attr_name
          AttributesIncreaseMap[attr_name] = attribute_info
        end
      end
    end
  end
  local AttributesList = {}
  for _, attribute_info in pairs(AttributesIncreaseMap) do
    AttributesList[#AttributesList + 1] = attribute_info
  end
  _SP.SPUtil.SortByField(AttributesList, "Order", true)
  return AttributesList
end

function s_PlayerDetailData_CharacterData:GetAttributesIncreaseWhenLevelUp(inst_id, level_to, level_from, changed_only)
  local develop_attribute_cfg = self:GetDevelopAttributeConfig(self:GetCharacterIDByInstID(inst_id))
  if nil == develop_attribute_cfg then
    return nil
  end
  if type(level_from) ~= "number" or level_to <= level_from then
    local level = self:GetLevel(inst_id)
    if level_to > level then
      level_from = level
    else
      level_from = level_to - 1
    end
  end
  local break_level = self.ParentSubModule.CharacterDataClass.GetBreakLevelByCharacterLevel(level_to)
  local attribute_scale_to = self.ParentSubModule.CharacterDataClass.GetLevelUpAttributeScaleMap(level_to, break_level)
  local attribute_scale_from = level_from and self.ParentSubModule.CharacterDataClass.GetLevelUpAttributeScaleMap(level_from, break_level) or nil
  local AttributesIncreaseMap = {}
  local EntryDetailsTable = self.ParentSubModule.OutsideAttribute:GetAttributeDisplayEntryDetailsTable(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterLevel)
  if nil ~= EntryDetailsTable then
    local OutsideAttributeData = self.ParentSubModule.OutsideAttribute.Utility.OutsideAttributeDataClass
    for _, v in pairs(EntryDetailsTable) do
      local attr_name = v.Attribute
      local attr_enum = OutsideAttributeData.GetAttrEnum(attr_name)
      local display_cfg = OutsideAttributeData.GetOutsideAttributeDisplayConfigByName(attr_name)
      if nil ~= attr_name and nil ~= attr_enum and nil ~= display_cfg then
        local base_value = develop_attribute_cfg[attr_name] or 0
        local value_to = base_value * (attribute_scale_to and attribute_scale_to[attr_name] or 10000) * 1.0E-4
        local value_from = base_value * (attribute_scale_from and attribute_scale_from[attr_name] or 10000) * 1.0E-4
        local need_show = false
        if 0 ~= value_to or 0 ~= value_from then
          if not changed_only then
            need_show = true
          else
            need_show = value_to ~= value_from
          end
        end
        if need_show then
          if OutsideAttributeData.IsPercentageAttribute(attr_enum) then
            value_to = string.format("%.2f%%", value_to * 0.01)
            value_from = string.format("%.2f%%", value_from * 0.01)
          else
            value_to = tostring(math.floor(value_to))
            value_from = tostring(math.floor(value_from))
          end
          local attribute_info = {}
          attribute_info.ShowName = _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Name)
          attribute_info.Icon = self.ParentSubModule.OutsideAttribute:GetAttributeIconPath(attr_enum)
          attribute_info.Order = v.Order
          attribute_info.ValueBefore = value_from
          attribute_info.ValueAfter = value_to
          AttributesIncreaseMap[attr_name] = attribute_info
        end
      end
    end
  end
  local AttributesIncreaseList = {}
  for _, attribute_info in pairs(AttributesIncreaseMap) do
    AttributesIncreaseList[#AttributesIncreaseList + 1] = attribute_info
  end
  _SP.SPUtil.SortByField(AttributesIncreaseList, "Order", true)
  return AttributesIncreaseList
end

function s_PlayerDetailData_CharacterData:GetBreakUpTemplateID(inst_id)
  return self._character_data_map[inst_id] and self._character_data_map[inst_id].Break_Up_TemplateID or -1
end

function s_PlayerDetailData_CharacterData:GetBreakUpTemplateIDFromTable(character_id)
  local public_cfg = self:GetCharacterPublicConfig(character_id)
  return nil ~= public_cfg and public_cfg.Break_Up_TemplateID or -1
end

function s_PlayerDetailData_CharacterData:GetBreakLevel(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and character_data.break_level or self.ParentSubModule.CharacterDataClass.MIN_BREAK_LEVEL
end

function s_PlayerDetailData_CharacterData:GetMinBreakLevel()
  return self.ParentSubModule.CharacterDataClass.MIN_BREAK_LEVEL
end

function s_PlayerDetailData_CharacterData:GetMaxBreakLevel(inst_id)
  return self.ParentSubModule.CharacterDataClass.MAX_BREAK_LEVEL
end

function s_PlayerDetailData_CharacterData:GetMaxBreakLevelFromTable(character_id)
  return self.ParentSubModule.CharacterDataClass.MAX_BREAK_LEVEL
end

function s_PlayerDetailData_CharacterData:GetBreakNeedWorldLevel(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and self.ParentSubModule.CharacterDataClass.GetBreakNeedWorldLevel(character_data.break_level) or 0
end

function s_PlayerDetailData_CharacterData:GetBreakNeedWorldLevelFromTable(character_id, break_level)
  return self.ParentSubModule.CharacterDataClass.GetBreakNeedWorldLevel(break_level)
end

function s_PlayerDetailData_CharacterData:GetBreakUpCost(inst_id)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    return nil, nil
  end
  local cost_items, cost_currency = self:GetBreakUpCostFromTable(character_data.character_id, character_data.break_level)
  return cost_items, cost_currency
end

function s_PlayerDetailData_CharacterData:GetBreakUpCostFromTable(character_id, break_level)
  local break_up_template_id = self:GetBreakUpTemplateIDFromTable(character_id)
  local break_cache_info = self.ParentSubModule.CharacterDataClass.GetBreakUpTemplateCache(break_up_template_id, break_level)
  if nil == break_cache_info then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetBreakUpCostFromTable: P_BreakTemplateTable row not found by Template_Id = %s and BreakLevel = %s !", break_up_template_id, break_level)
    return nil, nil
  end
  local BagData = self:GetSubModuleOtherSystem("BagData")
  local cost_item_list
  if type(break_cache_info.CostItemList) == "table" then
    for _, cost_item in pairs(break_cache_info.CostItemList) do
      if nil == cost_item_list then
        cost_item_list = {}
      end
      cost_item_list[#cost_item_list + 1] = {
        item_id = cost_item.item_id,
        cost_count = cost_item.count,
        current_count = BagData:GetItemNumByID(cost_item.item_id)
      }
    end
  end
  local cost_currency
  if type(break_cache_info.CostCurrency) == "number" then
    local currency_id = self:GetMoneyType()
    cost_currency = {
      item_id = currency_id,
      current_count = _SP.NetWork:GetMoneyAmount(currency_id),
      cost_count = break_cache_info.CostCurrency or 0
    }
  end
  return cost_item_list, cost_currency
end

function s_PlayerDetailData_CharacterData:GetBreakUpAwardFromTable(character_id, break_level)
  local break_up_template_id = self:GetBreakUpTemplateIDFromTable(character_id)
  local break_cache_info = self.ParentSubModule.CharacterDataClass.GetBreakUpTemplateCache(break_up_template_id, break_level)
  if nil == break_cache_info then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetBreakUpAwardFromTable: P_BreakTemplateTable row not found by Template_Id = %s and BreakLevel = %s !", break_up_template_id, break_level)
    return nil
  end
  local award_item_list = {}
  for _, award_item in pairs(break_cache_info.AwardItemList) do
    award_item_list[#award_item_list + 1] = {
      item_id = award_item.item_id,
      count = award_item.count
    }
  end
  return award_item_list
end

function s_PlayerDetailData_CharacterData:GetAttributesIncreaseWhenBreakUp(inst_id, changed_only)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and self:GetAttributesIncreaseWhenBreakUpFromTable(character_data.character_id, character_data.Level, character_data.break_level, character_data.break_level + 1, changed_only) or nil
end

function s_PlayerDetailData_CharacterData:GetAttributesIncreaseWhenBreakUpFromTable(character_id, level, break_level_from, break_level_to, changed_only)
  local develop_attribute_cfg = self:GetDevelopAttributeConfig(character_id)
  if nil == develop_attribute_cfg then
    return nil
  end
  local attribute_scale_from = self.ParentSubModule.CharacterDataClass.GetLevelUpAttributeScaleMap(level, break_level_from)
  local attribute_scale_to = self.ParentSubModule.CharacterDataClass.GetLevelUpAttributeScaleMap(level, break_level_to)
  local AttributesIncreaseMap = {}
  local EntryDetailsTable = self.ParentSubModule.OutsideAttribute:GetAttributeDisplayEntryDetailsTable(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterLevel)
  if nil ~= EntryDetailsTable then
    local OutsideAttributeData = self.ParentSubModule.OutsideAttribute.Utility.OutsideAttributeDataClass
    for _, v in pairs(EntryDetailsTable) do
      local attr_name = v.Attribute
      local attr_enum = OutsideAttributeData.GetAttrEnum(attr_name)
      local display_cfg = OutsideAttributeData.GetOutsideAttributeDisplayConfigByName(attr_name)
      if nil ~= attr_name and nil ~= attr_enum and nil ~= display_cfg then
        local base_value = develop_attribute_cfg[attr_name] or 0
        local value_to = base_value * (attribute_scale_to and attribute_scale_to[attr_name] or 10000) * 1.0E-4
        local value_from = base_value * (attribute_scale_from and attribute_scale_from[attr_name] or 10000) * 1.0E-4
        local need_show = false
        if 0 ~= value_to or 0 ~= value_from then
          if not changed_only then
            need_show = true
          else
            need_show = value_to ~= value_from
          end
        end
        if need_show then
          if OutsideAttributeData.IsPercentageAttribute(attr_enum) then
            value_to = string.format("%.2f%%", value_to * 0.01)
            value_from = string.format("%.2f%%", value_from * 0.01)
          else
            value_to = tostring(math.floor(value_to))
            value_from = tostring(math.floor(value_from))
          end
          local attribute_info = {}
          attribute_info.ShowName = _SP.MultiLanguageManager:GetLanguageTransData(display_cfg.Name)
          attribute_info.Icon = self.ParentSubModule.OutsideAttribute:GetAttributeIconPath(attr_enum)
          attribute_info.Order = v.Order
          attribute_info.ValueBefore = value_from
          attribute_info.ValueAfter = value_to
          AttributesIncreaseMap[attr_name] = attribute_info
        end
      end
    end
  end
  local AttributesIncreaseList = {}
  for _, attribute_info in pairs(AttributesIncreaseMap) do
    AttributesIncreaseList[#AttributesIncreaseList + 1] = attribute_info
  end
  _SP.SPUtil.SortByField(AttributesIncreaseList, "Order", true)
  return AttributesIncreaseList
end

function s_PlayerDetailData_CharacterData:GetAfterBreakMaxLevel(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and self:GetAfterBreakMaxLevelFromTable(character_data.character_id, character_data.break_level) or self:GetMaxLevel(inst_id)
end

function s_PlayerDetailData_CharacterData:GetAfterBreakMaxLevelFromTable(character_id, break_level)
  return self.ParentSubModule.CharacterDataClass.GetMaxLevelByBreakLevel(break_level + 1)
end

function s_PlayerDetailData_CharacterData:IsNeedBreak(inst_id, print_warn)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:IsNeedBreak: Character data not found by inst_id = %s", tostring(inst_id))
    return false
  end
  if character_data.break_level >= self:GetMaxBreakLevelFromTable(character_data.character_id) then
    if print_warn then
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:IsNeedBreak: Character %s already max break !", tostring(inst_id))
    end
    return false
  end
  local max_level = self.ParentSubModule.CharacterDataClass.GetMaxLevelByBreakLevel(character_data.break_level)
  if max_level > character_data.level then
    if print_warn then
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:IsNeedBreak: Character %s level %s not reach max level %s !", tostring(inst_id), tostring(character_data.level), tostring(max_level))
    end
    return false
  end
  return true
end

function s_PlayerDetailData_CharacterData:IsReachBreakWorldLevel(inst_id)
  return _SP.NetWork:GetWorldLevelMax() >= self:GetBreakNeedWorldLevel(inst_id)
end

function s_PlayerDetailData_CharacterData:IsBreakCostEnough(inst_id)
  local cost_items, cost_currency = self:GetBreakUpCost(inst_id)
  if nil == cost_items then
    return false
  end
  if nil == cost_currency then
    return false
  end
  for _, cost_item in pairs(cost_items) do
    if cost_item.current_count < cost_item.cost_count then
      return false
    end
  end
  if cost_currency.current_count < cost_currency.cost_count then
    return false
  end
  return true
end

function s_PlayerDetailData_CharacterData:IsCanBreak(inst_id, print_warn)
  if not self:IsNeedBreak(inst_id, print_warn) then
    return false
  end
  if not self:IsReachBreakWorldLevel(inst_id) then
    if print_warn then
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:IsCanBreak: Current world level %s not reach target world level %s !", tostring(_SP.NetWork:GetWorldLevelMax()), tostring(self:GetBreakNeedWorldLevel(inst_id)))
    end
    return false
  end
  if not self:IsBreakCostEnough(inst_id) then
    if print_warn then
      _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:IsCanBreak: Break cost not enough !")
    end
    return false
  end
  return true
end

function s_PlayerDetailData_CharacterData:GetBreakAudioID(inst_id)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data then
    return nil
  end
  return self:GetBreakAudioIDFromTable(character_data.character_id, character_data.break_level)
end

function s_PlayerDetailData_CharacterData:GetBreakAudioIDFromTable(character_id, break_level)
  local break_up_template_id = self:GetBreakUpTemplateIDFromTable(character_id)
  local break_cache_info = self.ParentSubModule.CharacterDataClass.GetBreakUpTemplateCache(break_up_template_id, break_level)
  if nil == break_cache_info then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetBreakAudioIDFromTable: P_BreakTemplateTable row not found by Template_Id = %s and BreakLevel = %s !", break_up_template_id, break_level)
    return nil
  end
  return break_cache_info.AudioID
end

function s_PlayerDetailData_CharacterData:IsBreakRewardClaimed(inst_id, break_lv)
  local character_data = self._character_data_map[inst_id]
  if nil == character_data or type(break_lv) ~= "number" then
    return false
  end
  for _, claimed_break_lv in ipairs(character_data.claimed_break_lvs) do
    if claimed_break_lv == break_lv then
      return true
    end
  end
  return false
end

function s_PlayerDetailData_CharacterData:GetCharacterMotiveUniqueIDMap()
  local const_character_motive_unique_id_map = _SP.SPUtil.MakeConst(self._character_motive_unique_id_map)
  return const_character_motive_unique_id_map
end

function s_PlayerDetailData_CharacterData:GetMotiveUniqueID(inst_id)
  return type(inst_id) == "number" and self._character_motive_unique_id_map[inst_id] or nil
end

function s_PlayerDetailData_CharacterData:GetCurrentTeamList()
  return self:GetSubModuleOtherSystem("TeamData"):GetCurrentTeamCharacterIDs()
end

function s_PlayerDetailData_CharacterData:TeamIndex2CharacterID(index)
  local currentTeam = self:GetSubModuleOtherSystem("TeamData"):GetCurrentTeamCharacterIDs()
  if currentTeam and currentTeam[index] then
    return currentTeam[index]
  end
end

function s_PlayerDetailData_CharacterData:CharacterID2TeamIndex(inst_id)
  local currentTeam = self:GetSubModuleOtherSystem("TeamData"):GetCurrentTeamCharacterIDs()
  if currentTeam then
    for i, v in pairs(currentTeam) do
      if v == inst_id then
        return i
      end
    end
  end
end

function s_PlayerDetailData_CharacterData:_IsCharacterDefaultSkinID(character_id, skin_id)
  skin_id = math.tointeger(skin_id)
  return nil == skin_id or 0 == skin_id or skin_id == self:GetCharacterDefaultSkinID(character_id)
end

function s_PlayerDetailData_CharacterData:_ToPublicSkinID(character_id, skin_id)
  skin_id = math.tointeger(skin_id)
  if nil == skin_id then
    return nil
  end
  if 0 == skin_id then
    return self:GetCharacterDefaultSkinID(character_id)
  end
  return skin_id
end

function s_PlayerDetailData_CharacterData:_AreSkinIDsEquivalent(character_id, left_skin_id, right_skin_id)
  return self:_ToPublicSkinID(character_id, left_skin_id) == self:_ToPublicSkinID(character_id, right_skin_id)
end

function s_PlayerDetailData_CharacterData:_ToProtocolSkinID(character_id, skin_id)
  skin_id = math.tointeger(skin_id)
  if nil == skin_id then
    return nil
  end
  if self:_IsCharacterDefaultSkinID(character_id, skin_id) then
    return 0
  end
  return skin_id
end

function s_PlayerDetailData_CharacterData:_IsAnyCharacterDefaultSkinID(skin_id)
  skin_id = math.tointeger(skin_id)
  if nil == skin_id then
    return false
  end
  if 0 == skin_id then
    return true
  end
  local character_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable) or {}
  for character_id in pairs(character_table) do
    if self:GetCharacterDefaultSkinID(character_id) == skin_id then
      return true
    end
  end
  return false
end

function s_PlayerDetailData_CharacterData:GetSkinConfig(skin_id, try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable, skin_id)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_CharacterSkinTable", skin_id, nil, "s_PlayerDetailData_CharacterData:GetSkinConfig: P_CharacterSkinTable row not found by ID = %s", tostring(skin_id))
  end
  return config
end

function s_PlayerDetailData_CharacterData:GetSkinCharacterID(skin_id)
  local skin_cfg = self:GetSkinConfig(skin_id)
  return skin_cfg and skin_cfg.CharacterID or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterPawnSkinID(skin_id)
  skin_id = math.tointeger(skin_id) or 0
  if 0 == skin_id then
    return self.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID
  end
  local skin_cfg = self:GetSkinConfig(skin_id)
  return nil ~= skin_cfg and math.tointeger(skin_cfg.PawnSkinID) or self.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID
end

function s_PlayerDetailData_CharacterData:GetCharacterAffinityPlotID(character_id, skin_id)
  if nil == skin_id or 0 == skin_id then
    skin_id = self:GetCharacterDefaultSkinID(character_id)
  end
  local skin_cfg = self:GetSkinConfig(skin_id)
  return nil ~= skin_cfg and skin_cfg.CharacterID == character_id and skin_cfg.AffinityPlotID or nil
end

function s_PlayerDetailData_CharacterData:GetUnlockedCharacterAffinityPlotID(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and self:GetCharacterAffinityPlotID(character_data.character_id, character_data.skin_id) or nil
end

function s_PlayerDetailData_CharacterData:GetSkinIDByPawnSkinID(pawn_skin_id)
  local pawn_skin_id_value = math.tointeger(pawn_skin_id)
  if nil == pawn_skin_id_value then
    return nil
  end
  local skin_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable)
  if nil == skin_table then
    return nil
  end
  local matched_skin_id
  local match_count = 0
  for skin_id, row in pairs(skin_table) do
    if nil ~= row.PawnSkinID and math.tointeger(row.PawnSkinID) == pawn_skin_id_value then
      matched_skin_id = skin_id
      match_count = match_count + 1
    end
  end
  return 1 == match_count and matched_skin_id or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterIDByPawnSkinID(pawn_skin_id)
  local skin_id = self:GetSkinIDByPawnSkinID(pawn_skin_id)
  return nil ~= skin_id and self:GetSkinCharacterID(skin_id) or nil
end

function s_PlayerDetailData_CharacterData:GetSkinUnlockItemID(skin_id)
  if nil == skin_id or 0 == skin_id then
    return nil
  end
  local skin_cfg = self:GetSkinConfig(skin_id)
  return skin_cfg and skin_cfg.UnlockItemID or nil
end

function s_PlayerDetailData_CharacterData:GetSkinIDByUnlockItemID(item_id)
  if type(item_id) ~= "number" then
    return nil
  end
  local item_config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item_id)
  if nil == item_config then
    return nil
  end
  local use_effect_type = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  if nil == use_effect_type or nil == use_effect_type.AddCharacterSkin then
    return nil
  end
  if item_config.UseType ~= use_effect_type.AddCharacterSkin then
    return nil
  end
  if type(item_config.Param) ~= "table" or "number" ~= type(item_config.Param[1]) then
    return nil
  end
  return item_config.Param[1]
end

function s_PlayerDetailData_CharacterData:GetSkinName(character_id, skin_id)
  if nil == skin_id or 0 == skin_id then
    skin_id = self:GetCharacterDefaultSkinID(character_id)
  end
  local skin_cfg = self:GetSkinConfig(skin_id, true)
  return skin_cfg and skin_cfg.SkinName or nil
end

function s_PlayerDetailData_CharacterData:GetSkinDesc(character_id, skin_id)
  if nil == skin_id or 0 == skin_id then
    skin_id = self:GetCharacterDefaultSkinID(character_id)
  end
  local skin_cfg = self:GetSkinConfig(skin_id, true)
  return skin_cfg and skin_cfg.SkinDesc or nil
end

function s_PlayerDetailData_CharacterData:GetSkinUnlockMoviePath(skin_id)
  local skin_cfg = self:GetSkinConfig(skin_id)
  if nil == skin_cfg or nil == skin_cfg.UnlockMovie then
    return nil
  end
  return _SP.PathUtil.GetMoviePath((_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterSkinConstConfig, "UnlockMoviePathBase") or "") .. skin_cfg.UnlockMovie)
end

function s_PlayerDetailData_CharacterData:GetSkinUnlockIllustrationPath(skin_id)
  local skin_cfg = self:GetSkinConfig(skin_id)
  if nil == skin_cfg or nil == skin_cfg.UnlockIllustration then
    return nil
  end
  local path_base = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterSkinConstConfig, "UnlockIllustrationPathBase")
  return nil ~= path_base and path_base .. skin_cfg.UnlockIllustration .. "." .. skin_cfg.UnlockIllustration or nil
end

function s_PlayerDetailData_CharacterData:IsSkinUnlocked(skin_id)
  return self:_IsAnyCharacterDefaultSkinID(skin_id) or self._unlocked_skin_id_map[skin_id] == true
end

function s_PlayerDetailData_CharacterData._CharacterSkinIDSorter(left, right)
  if 0 == left then
    return true
  end
  if 0 == right then
    return false
  end
  local skin_cfg_left = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable, left)
  local skin_cfg_right = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable, right)
  if nil == skin_cfg_left then
    return false
  elseif nil == skin_cfg_right then
    return true
  end
  if skin_cfg_left.Order ~= skin_cfg_right.Order then
    return (skin_cfg_left.Order or math.huge) < (skin_cfg_right.Order or math.huge)
  end
  return left < right
end

function s_PlayerDetailData_CharacterData:GetCharacterCurrentSkinID(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and self:_ToPublicSkinID(character_data.character_id, character_data.skin_id) or 0
end

function s_PlayerDetailData_CharacterData:GetCharacterSkinIDList(inst_id, unlocked_only, out_skin_id_list)
  local character_data = self.ParentSubModule:GetCharacterData(inst_id)
  if nil == character_data then
    return out_skin_id_list or {}
  end
  if type(out_skin_id_list) ~= "table" then
    out_skin_id_list = {}
  end
  local default_skin_id = self:GetCharacterDefaultSkinID(character_data.character_id)
  local current_skin_id = self:_ToPublicSkinID(character_data.character_id, character_data.skin_id)
  out_skin_id_list[#out_skin_id_list + 1] = default_skin_id
  if current_skin_id ~= default_skin_id then
    out_skin_id_list[#out_skin_id_list + 1] = current_skin_id
  end
  local unlocked_skin_id_list = self.ParentSubModule:BorrowTempTable()
  local locked_skin_id_list = not unlocked_only and self.ParentSubModule:BorrowTempTable() or nil
  for _, skin_id in ipairs(self._character_skin_id_list_map[character_data.character_id] or {}) do
    if self:IsSkinUnlocked(skin_id) then
      if skin_id ~= default_skin_id and skin_id ~= current_skin_id then
        unlocked_skin_id_list[#unlocked_skin_id_list + 1] = skin_id
      end
    elseif nil ~= locked_skin_id_list then
      locked_skin_id_list[#locked_skin_id_list + 1] = skin_id
    end
  end
  table.sort(unlocked_skin_id_list, s_PlayerDetailData_CharacterData._CharacterSkinIDSorter)
  for _, skin_id in ipairs(unlocked_skin_id_list) do
    out_skin_id_list[#out_skin_id_list + 1] = skin_id
  end
  self.ParentSubModule:ReturnTempTable(unlocked_skin_id_list)
  if nil ~= locked_skin_id_list then
    table.sort(locked_skin_id_list, s_PlayerDetailData_CharacterData._CharacterSkinIDSorter)
    for _, skin_id in ipairs(locked_skin_id_list) do
      out_skin_id_list[#out_skin_id_list + 1] = skin_id
    end
    self.ParentSubModule:ReturnTempTable(locked_skin_id_list)
  end
  return out_skin_id_list
end

function s_PlayerDetailData_CharacterData:GetCharacterSkinIDListFromTable(character_id, unlocked_only, out_skin_id_list)
  if type(out_skin_id_list) ~= "table" then
    out_skin_id_list = {}
  end
  local default_skin_id = self:GetCharacterDefaultSkinID(character_id)
  out_skin_id_list[#out_skin_id_list + 1] = default_skin_id
  local unlocked_skin_id_list = self.ParentSubModule:BorrowTempTable()
  local locked_skin_id_list = not unlocked_only and self.ParentSubModule:BorrowTempTable() or nil
  for _, skin_id in ipairs(self._character_skin_id_list_map[character_id] or {}) do
    if skin_id ~= default_skin_id and self:IsSkinUnlocked(skin_id) then
      unlocked_skin_id_list[#unlocked_skin_id_list + 1] = skin_id
    elseif skin_id ~= default_skin_id and nil ~= locked_skin_id_list then
      locked_skin_id_list[#locked_skin_id_list + 1] = skin_id
    end
  end
  table.sort(unlocked_skin_id_list, s_PlayerDetailData_CharacterData._CharacterSkinIDSorter)
  for _, skin_id in ipairs(unlocked_skin_id_list) do
    out_skin_id_list[#out_skin_id_list + 1] = skin_id
  end
  self.ParentSubModule:ReturnTempTable(unlocked_skin_id_list)
  if nil ~= locked_skin_id_list then
    table.sort(locked_skin_id_list, s_PlayerDetailData_CharacterData._CharacterSkinIDSorter)
    for _, skin_id in ipairs(locked_skin_id_list) do
      out_skin_id_list[#out_skin_id_list + 1] = skin_id
    end
    self.ParentSubModule:ReturnTempTable(locked_skin_id_list)
  end
  return out_skin_id_list
end

function s_PlayerDetailData_CharacterData:GetSwitchCharacterSequenceID(inst_id, training_func)
  local character_data = self.ParentSubModule:GetCharacterData(inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSwitchCharacterSequenceID: Character data not found by inst id = %s", tostring(inst_id))
    return nil
  end
  return self:GetSwitchCharacterSequenceIDByCharacterID(character_data.character_id, training_func, character_data.skin_id)
end

function s_PlayerDetailData_CharacterData:GetSwitchCharacterSequenceIDByCharacterID(character_id, training_func, skin_id)
  if type(character_id) ~= "number" or character_id <= 0 then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSwitchCharacterSequenceIDByCharacterID: Invalid character id = %s", tostring(character_id))
    return nil
  end
  if type(training_func) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSwitchCharacterSequenceIDByCharacterID: Invalid training function = %s", tostring(training_func))
    return nil
  end
  if nil == skin_id then
    local character_data = self._character_data_map[self:GetInstIDByCharacterID(character_id, true)]
    skin_id = nil ~= character_data and character_data.skin_id or nil
  elseif self:_IsCharacterDefaultSkinID(character_id, skin_id) then
    skin_id = 0
  end
  local skin_row = self:_QuerySkinCharacterSequenceRow(skin_id, training_func)
  if nil ~= skin_row and nil ~= skin_row.SequenceID then
    return skin_row.SequenceID, skin_row.AudioID
  end
  local base_row = self:_QuerySwitchCharacterSequenceRow(character_id, training_func)
  if nil == base_row then
    return nil
  end
  return base_row.SequenceID, base_row.AudioID
end

function s_PlayerDetailData_CharacterData:GetSwitchFunctionSequenceID(inst_id, training_func_from, training_func_to)
  local character_data = self.ParentSubModule:GetCharacterData(inst_id)
  if nil == character_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSwitchFunctionSequenceID: Character data not found by inst id = %s", tostring(inst_id))
    return nil
  end
  return self:GetSwitchFunctionSequenceIDByCharacterID(character_data.character_id, training_func_from, training_func_to, character_data.skin_id)
end

function s_PlayerDetailData_CharacterData:GetSwitchFunctionSequenceIDByCharacterID(character_id, training_func_from, training_func_to, skin_id)
  if type(character_id) ~= "number" or character_id <= 0 then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSwitchFunctionSequenceIDByCharacterID: Invalid character id = %s", tostring(character_id))
    return nil
  end
  if type(training_func_from) ~= "number" or type(training_func_to) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSwitchFunctionSequenceIDByCharacterID: Invalid training function from = %s, to = %s", tostring(training_func_from), tostring(training_func_to))
    return nil
  end
  if nil == skin_id then
    local character_data = self._character_data_map[self:GetInstIDByCharacterID(character_id, true)]
    skin_id = nil ~= character_data and character_data.skin_id or nil
  elseif self:_IsCharacterDefaultSkinID(character_id, skin_id) then
    skin_id = 0
  end
  local skin_row = self:_QuerySkinFunctionSequenceRow(skin_id, training_func_from, training_func_to)
  if nil ~= skin_row and nil ~= skin_row.SequenceID then
    return skin_row.SequenceID, skin_row.AudioID
  end
  local base_row = self:_QuerySwitchFunctionSequenceRow(character_id, training_func_from, training_func_to)
  if nil == base_row then
    return nil
  end
  return base_row.SequenceID, base_row.AudioID
end

function s_PlayerDetailData_CharacterData:GetFilterMap(entry_type)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetFilterMap: Invalid entry_type = %s !", tostring(entry_type))
    return {}, {}
  end
  local filter_data = self._filter_data_map[entry_type]
  if nil == filter_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetFilterMap: Unsupported entry_type = %d !", entry_type)
    return {}, {}
  end
  return filter_data.element_map or {}, filter_data.identity_map or {}
end

function s_PlayerDetailData_CharacterData:IsEmptyFilterMap(enum_map, data_map)
  local first_can_show
  for _, enum_value in pairs(enum_map) do
    local can_show = not not data_map[enum_value]
    if nil == first_can_show then
      first_can_show = can_show
    elseif first_can_show ~= can_show then
      return false
    end
  end
  return true
end

function s_PlayerDetailData_CharacterData:SetFilterMap(entry_type, element_map, identity_map)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetFilterMap: Invalid entry_type = %s !", tostring(entry_type))
    return
  end
  if type(element_map) ~= "table" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetFilterMap: Invalid element_map = %s", tostring(element_map))
    return
  end
  if type(identity_map) ~= "table" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetFilterMap: Invalid identity_map = %s", tostring(identity_map))
    return
  end
  local filter_data = self._filter_data_map[entry_type]
  if nil == filter_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetFilterMap: Unsupported entry_type = %d !", entry_type)
    return
  end
  filter_data.element_map = not self:IsEmptyFilterMap(_SP.DataManager.DataEnumTypeConfig.ElementType, element_map) and element_map or nil
  filter_data.identity_map = not self:IsEmptyFilterMap(_SP.DataManager.DataEnumTypeConfig.IdentityType, identity_map) and identity_map or nil
end

function s_PlayerDetailData_CharacterData:HasFilterMap(entry_type)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:HasFilterMap: Invalid entry_type = %s !", tostring(entry_type))
    return false
  end
  local filter_data = self._filter_data_map[entry_type]
  if nil == filter_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:HasFilterMap: Unsupported entry_type = %d !", entry_type)
    return false
  end
  return nil ~= filter_data.element_map or nil ~= filter_data.identity_map
end

function s_PlayerDetailData_CharacterData:ResetFilterMap(entry_type)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:ResetFilterMap: Invalid entry_type = %s !", tostring(entry_type))
    return false
  end
  local filter_data = self._filter_data_map[entry_type]
  if nil == filter_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:ResetFilterMap: Unsupported entry_type = %d !", entry_type)
    return false
  end
  filter_data.element_map = nil
  filter_data.identity_map = nil
end

function s_PlayerDetailData_CharacterData:MakeFilter(entry_type, team_index)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter: Invalid entry_type = %s !", tostring(entry_type))
    return nil
  end
  local filter_data = self._filter_data_map[entry_type]
  if nil == filter_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter: Unsupported entry_type = %d !", entry_type)
    return nil
  end
  local TeamData = self:GetSubModuleOtherSystem("TeamData")
  if nil == TeamData then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter: System \"TeamData\" not found !")
    return nil
  end
  if type(team_index) ~= "number" then
    team_index = TeamData.CurrentTeamContainer:GetActiveTeamIndex()
  end
  local inst_id_to_slot_index_map = {}
  local team_data = TeamData.CurrentTeamContainer:GetTeamRef(team_index)
  if nil ~= team_data then
    for slot_index, inst_id in pairs(team_data.characters) do
      inst_id_to_slot_index_map[inst_id] = slot_index
    end
  end
  return function(character_data)
    if nil == character_data then
      return false
    end
    if nil ~= inst_id_to_slot_index_map[character_data.inst_id] then
      return true
    end
    if nil ~= filter_data.element_map and not filter_data.element_map[character_data.Element_Type] then
      return false
    end
    if nil ~= filter_data.identity_map and not filter_data.identity_map[character_data.Identity_Type] then
      return false
    end
    return true
  end
end

function s_PlayerDetailData_CharacterData:MakeFilter_TmpTeam(entry_type, team_index, team_type)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter_TmpTeam: Invalid entry_type = %s !", tostring(entry_type))
    return nil
  end
  local filter_data = self._filter_data_map[entry_type]
  if nil == filter_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter_TmpTeam: Unsupported entry_type = %d !", entry_type)
    return nil
  end
  local TeamData = self:GetSubModuleOtherSystem("TeamData")
  if nil == TeamData then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter_TmpTeam: System \"TeamData\" not found !")
    return nil
  end
  local inst_id_to_slot_index_map = {}
  local team_data = TeamData:GetTeamDataList_Temp(team_type, team_index)
  for _, team_data_item in pairs(team_data) do
    for slot_index, inst_id in pairs(team_data_item.characters) do
      inst_id_to_slot_index_map[inst_id] = slot_index
    end
  end
  return function(character_data)
    if nil == character_data then
      return false
    end
    if nil ~= inst_id_to_slot_index_map[character_data.inst_id] then
      return true
    end
    if nil ~= filter_data.element_map and not filter_data.element_map[character_data.Element_Type] then
      return false
    end
    if nil ~= filter_data.identity_map and not filter_data.identity_map[character_data.Identity_Type] then
      return false
    end
    return true
  end
end

function s_PlayerDetailData_CharacterData:MakeFilter_Affinity(entry_type)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter_Affinity: Invalid entry_type = %s !", tostring(entry_type))
    return nil
  end
  local filter_data = self._filter_data_map[entry_type]
  if nil == filter_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeFilter_Affinity: Unsupported entry_type = %d !", entry_type)
    return nil
  end
  return function(character_data)
    if nil == character_data then
      return false
    end
    if nil ~= filter_data.element_map and not filter_data.element_map[character_data.Element_Type] then
      return false
    end
    if nil ~= filter_data.identity_map and not filter_data.identity_map[character_data.Identity_Type] then
      return false
    end
    return true
  end
end

function s_PlayerDetailData_CharacterData:GetSortData(entry_type)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSortData: Invalid entry_type = %s !", tostring(entry_type))
    return _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level, _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
  end
  local sort_data = self._sort_data_map[entry_type]
  if nil == sort_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:GetSortData: Unsupported entry_type = %d !", entry_type)
    return _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level, _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
  end
  return sort_data.type, sort_data.order
end

function s_PlayerDetailData_CharacterData:SetSortData(entry_type, sort_type, sort_order)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetSortData: Invalid entry_type = %s !", tostring(entry_type))
    return
  end
  local sort_data = self._sort_data_map[entry_type]
  if nil == sort_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetSortData: Unsupported entry_type = %d !", entry_type)
    return
  end
  if not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.CharacterSortType, sort_type) then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetSortData: Invalid sort_type = %s !", tostring(sort_type))
    return
  end
  if not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.CharacterSortOrder, sort_order) then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:SetSortData: Invalid sort_order = %s !", tostring(sort_order))
    return
  end
  sort_data.type = sort_type
  sort_data.order = sort_order
end

function s_PlayerDetailData_CharacterData:MakeSorter(entry_type, team_index)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeSorter: Invalid entry_type = %s !", tostring(entry_type))
    return nil
  end
  local sort_data = self._sort_data_map[entry_type]
  if nil == sort_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeSorter: Unsupported entry_type = %d !", entry_type)
    return nil
  end
  local TeamData = self:GetSubModuleOtherSystem("TeamData")
  if nil == TeamData then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeSorter: System \"TeamData\" not found !")
    return nil
  end
  if type(team_index) ~= "number" then
    team_index = TeamData.CurrentTeamContainer:GetActiveTeamIndex()
  end
  local inst_id_to_slot_index_map = {}
  local team_data = TeamData.CurrentTeamContainer:GetTeamRef(team_index)
  if nil ~= team_data then
    for slot_index, inst_id in pairs(team_data.characters) do
      inst_id_to_slot_index_map[inst_id] = slot_index
    end
  end
  local CharacterSortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType
  local CharacterSortOrder = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder
  local sort_type_list = {
    CharacterSortType.Source,
    CharacterSortType.TeamIndex,
    sort_data.type
  }
  if sort_data.type ~= CharacterSortType.Rare then
    sort_type_list[#sort_type_list + 1] = CharacterSortType.Rare
  end
  if sort_data.type ~= CharacterSortType.Level then
    sort_type_list[#sort_type_list + 1] = CharacterSortType.Level
  end
  sort_type_list[#sort_type_list + 1] = CharacterSortType.ID
  return function(left, right)
    if left == right then
      return false
    end
    for _, sort_type in ipairs(sort_type_list) do
      if CharacterSortType.TeamIndex == sort_type then
        local slot_index_left = inst_id_to_slot_index_map[left.inst_id]
        local slot_index_right = inst_id_to_slot_index_map[right.inst_id]
        if slot_index_left ~= slot_index_right then
          if nil == slot_index_left or nil == slot_index_right then
            return nil == slot_index_right
          else
            return slot_index_left < slot_index_right
          end
        end
      else
        local field_left = self:_GetFieldBySortType(left, sort_type)
        local field_right = self:_GetFieldBySortType(right, sort_type)
        if field_left ~= field_right then
          local order = CharacterSortType.Source == sort_type and CharacterSortOrder.Descending or sort_data.order
          if nil == field_left or nil == field_right then
            if CharacterSortOrder.Ascending == order then
              return nil == field_left
            else
              return nil == field_right
            end
          elseif CharacterSortOrder.Ascending == order then
            return field_left < field_right
          else
            return field_left > field_right
          end
        end
      end
    end
    return false
  end
end

function s_PlayerDetailData_CharacterData:MakeSorter_TmpTeam(entry_type, team_index, team_type)
  if type(entry_type) ~= "number" then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeSorter: Invalid entry_type = %s !", tostring(entry_type))
    return nil
  end
  local sort_data = self._sort_data_map[entry_type]
  if nil == sort_data then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeSorter: Unsupported entry_type = %d !", entry_type)
    return nil
  end
  local TeamData = self:GetSubModuleOtherSystem("TeamData")
  if nil == TeamData then
    _SP.Logger.LogWarn("s_PlayerDetailData_CharacterData:MakeSorter: System \"TeamData\" not found !")
    return nil
  end
  local inst_id_to_team_info_map = {}
  local team_data_map = TeamData:GetTeamByTypeAndID(team_type, team_index)
  for _, team_data in pairs(team_data_map) do
    for slot_index, inst_id in pairs(team_data.characters) do
      inst_id_to_team_info_map[inst_id] = {
        team_id = team_data.team_src,
        slot_index = slot_index
      }
    end
  end
  local CharacterSortType = _SP.DataManager.DataEnumTypeConfig.CharacterSortType
  local CharacterSortOrder = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder
  local sort_type_list = {
    CharacterSortType.Source,
    CharacterSortType.TeamIndex,
    sort_data.type
  }
  if sort_data.type ~= CharacterSortType.Rare then
    sort_type_list[#sort_type_list + 1] = CharacterSortType.Rare
  end
  if sort_data.type ~= CharacterSortType.Level then
    sort_type_list[#sort_type_list + 1] = CharacterSortType.Level
  end
  sort_type_list[#sort_type_list + 1] = CharacterSortType.ID
  return function(left, right)
    if left == right then
      return false
    end
    for _, sort_type in ipairs(sort_type_list) do
      if CharacterSortType.TeamIndex == sort_type then
        local team_info_left = inst_id_to_team_info_map[left.inst_id]
        local team_info_right = inst_id_to_team_info_map[right.inst_id]
        if team_info_left ~= team_info_right then
          if nil == team_info_left or nil == team_info_right then
            return nil == team_info_right
          elseif team_info_left.team_id ~= team_info_right.team_id then
            return team_info_left.team_id < team_info_right.team_id
          elseif team_info_left.slot_index ~= team_info_right.slot_index then
            return team_info_left.slot_index < team_info_right.slot_index
          end
        end
      else
        local field_left = self:_GetFieldBySortType(left, sort_type)
        local field_right = self:_GetFieldBySortType(right, sort_type)
        if field_left ~= field_right then
          if nil == field_left or nil == field_right then
            if CharacterSortOrder.Ascending == sort_data.order then
              return nil == field_left
            else
              return nil == field_right
            end
          elseif CharacterSortOrder.Ascending == sort_data.order then
            return field_left < field_right
          else
            return field_left > field_right
          end
        end
      end
    end
    return false
  end
end

function s_PlayerDetailData_CharacterData:RegisterOnDataChanged(luaobject, callback, ...)
  return self.OnDataChangedDelegate:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnDataChanged(bindId)
  self.OnDataChangedDelegate:UnRegister(bindId)
end

function s_PlayerDetailData_CharacterData:BroadcastCharacterLevelDataChanged(inst_id)
  self.OnCharacterLevelDataChanged:Broadcast(inst_id)
end

function s_PlayerDetailData_CharacterData:RegisterCharacterLevelDataChangedDelegate(lua_object, callback, ...)
  return self.OnCharacterLevelDataChanged:Register(lua_object, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterCharacterLevelDataChangedDelegate(bind_id)
  self.OnCharacterLevelDataChanged:UnRegister(bind_id)
end

function s_PlayerDetailData_CharacterData:RegisterOnLevelUp(lua_obj, callback, ...)
  return self.OnCharacterLevelUp:Register(lua_obj, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnLevelUp(bind_id)
  self.OnCharacterLevelUp:UnRegister(bind_id)
end

function s_PlayerDetailData_CharacterData:RegisterOnBreakUp(lua_obj, callback, ...)
  return self.OnCharacterBreakUp:Register(lua_obj, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnBreakUp(bind_id)
  self.OnCharacterBreakUp:UnRegister(bind_id)
end

function s_PlayerDetailData_CharacterData:RegisterBreakRewardClaimDelegate(lua_object, callback, ...)
  return self._break_reward_claim_delegate:Register(lua_object, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterBreakRewardClaimDelegate(bind_id)
  self._break_reward_claim_delegate:UnRegister(bind_id)
end

function s_PlayerDetailData_CharacterData:RegisterOnNewCharacter(luaobject, callback, ...)
  return self.OnNewCharacterDelegate:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnNewCharacter(bindId)
  return self.OnNewCharacterDelegate:UnRegister(bindId)
end

function s_PlayerDetailData_CharacterData:RegisterOnHPChange(luaobject, callback, ...)
  return self.OnHPChangeDelegate:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnHPChange(bindId)
  return self.OnHPChangeDelegate:UnRegister(bindId)
end

function s_PlayerDetailData_CharacterData:RegisterOnPermanentLiquidChange(luaobject, callback, ...)
  return self.OnPermanentLiquidChangeDelegate:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnPermanentLiquidChange(bindId)
  return self.OnPermanentLiquidChangeDelegate:UnRegister(bindId)
end

function s_PlayerDetailData_CharacterData:RegisterOnEquipDataChange(luaobject, callback, ...)
  return self.OnEquipDataChangeDelegate:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnEquipDataChange(bindId)
  return self.OnEquipDataChangeDelegate:UnRegister(bindId)
end

function s_PlayerDetailData_CharacterData:RegisterOnMotiveUniqueIDMapChanged(luaobject, callback, ...)
  return self.OnMotiveUniqueIDMapChanged:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterOnMotiveUniqueIDMapChanged(bindId)
  return self.OnMotiveUniqueIDMapChanged:UnRegister(bindId)
end

function s_PlayerDetailData_CharacterData:RegisterSkinUnlockedDelegate(lua_object, callback, ...)
  return self.OnSkinUnlocked:Register(lua_object, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterSkinUnlockedDelegate(bind_id)
  self.OnSkinUnlocked:UnRegister(bind_id)
end

function s_PlayerDetailData_CharacterData:RegisterCharacterSkinChangedDelegate(lua_object, callback, ...)
  return self.OnCharacterSkinChanged:Register(lua_object, callback, ...)
end

function s_PlayerDetailData_CharacterData:UnRegisterCharacterSkinChangedDelegate(bind_id)
  self.OnCharacterSkinChanged:UnRegister(bind_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterIDListByDisplayType(display_type, out_character_id_list)
  if type(out_character_id_list) ~= "table" then
    out_character_id_list = {}
  end
  local character_client_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if nil == character_client_table then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, nil, "s_PlayerDetailData_CharacterData:GetCharacterIDListByDisplayType: C_CharacterClientTable not found !")
    return out_character_id_list
  end
  local CharacterDisplayType = _SP.DataManager.DataEnumTypeConfig.CharacterDisplayType
  for character_id, character_cfg in pairs(character_client_table) do
    if nil ~= display_type and character_cfg.DisplayType == display_type or nil == display_type and character_cfg.DisplayType ~= CharacterDisplayType.Never then
      out_character_id_list[#out_character_id_list + 1] = character_id
    end
  end
  table.sort(out_character_id_list)
  return out_character_id_list
end

function s_PlayerDetailData_CharacterData:GetCharacterDisplayType(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and client_cfg.DisplayType or _SP.DataManager.DataEnumTypeConfig.CharacterDisplayType.Never
end

function s_PlayerDetailData_CharacterData:IsCharacterDisplayable(character_id)
  return self:GetCharacterDisplayType(character_id) ~= _SP.DataManager.DataEnumTypeConfig.CharacterDisplayType.Never
end

function s_PlayerDetailData_CharacterData:GetCharacterName(inst_id)
  return self:GetCharacterNameFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterNameFromTable(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and _SP.MultiLanguageManager:GetLanguageTransData(client_cfg.Name) or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterNameTransIDFromTable(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and client_cfg.Name or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterNameWithJob(inst_id)
  return self:GetCharacterNameWithJobFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterNameWithJobFromTable(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and _SP.MultiLanguageManager:GetLanguageTransData(client_cfg.NameWithJob) or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterNameWithJobTransIDFromTable(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and client_cfg.NameWithJob or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterNameIcon(inst_id)
  return self:GetCharacterNameIconFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterNameIconFromTable(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and client_cfg.NameIcon or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterTitle(inst_id)
  return self:GetCharacterTitleFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterTitleFromTable(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and _SP.MultiLanguageManager:GetLanguageTransData(client_cfg.Title) or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterHeadIcon(inst_id)
  local character_data = self._character_data_map[inst_id]
  return character_data and character_data:GetHeadIcon() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterHeadIconFromTable(character_id, skin_id)
  return self:_GetSkinOverrideAssetPath(character_id, "HeadIcon", skin_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterCardIcon(inst_id)
  local character_data = self._character_data_map[inst_id]
  return character_data and character_data:GetCardIcon() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterCardIconFromTable(character_id, skin_id)
  return self:_GetSkinOverrideAssetPath(character_id, "CardIcon", skin_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterCardLargeIcon(inst_id)
  local character_data = self._character_data_map[inst_id]
  return character_data and character_data:GetCardLargeIcon() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterCardLargeIconFromTable(character_id, skin_id)
  return self:_GetSkinOverrideAssetPath(character_id, "CardLargeIcon", skin_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterSkinDisplayIcon(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and self:GetCharacterSkinDisplayIconFromTable(character_data.character_id, character_data.skin_id) or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterSkinDisplayIconFromTable(character_id, skin_id)
  if nil == skin_id or 0 == skin_id then
    skin_id = self:GetCharacterDefaultSkinID(character_id)
  end
  local _, skin_asset_path = self.ParentSubModule.CharacterDataClass.GetSkinAssetPathFromConfig(self:GetSkinConfig(skin_id, true), "SkinDisplayIcon")
  return skin_asset_path
end

function s_PlayerDetailData_CharacterData:GetCharacterTeamHeadIcon(inst_id)
  local character_data = self._character_data_map[inst_id]
  return character_data and character_data:GetTeamHeadIcon() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterTeamHeadIconFromTable(character_id, skin_id)
  return self:_GetSkinOverrideAssetPath(character_id, "TeamHeadIcon", skin_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterImg(inst_id)
  local character_data = self._character_data_map[inst_id]
  return character_data and character_data:GetCharacterImg() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterImgFromTable(character_id, skin_id)
  return self:_GetSkinOverrideAssetPath(character_id, "CharacterImg", skin_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterTrialImg(inst_id)
  local character_data = self._character_data_map[inst_id]
  return character_data and character_data:GetCharacterTrialImg() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterTrialImgFromTable(character_id, skin_id)
  return self:_GetSkinOverrideAssetPath(character_id, "CharacterTrialImg", skin_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterPortraitImgPath(inst_id)
  local character_data = self._character_data_map[inst_id]
  return character_data and character_data:GetPortraitImgPath() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterPortraitImgPathFromTable(character_id, skin_id)
  return self:_GetSkinOverrideAssetPath(character_id, "PortraitImgPath", skin_id)
end

function s_PlayerDetailData_CharacterData:GetCharacterIdentity(inst_id)
  return self:GetCharacterIdentityFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterIdentityFromTable(character_id)
  local public_cfg = self:GetCharacterPublicConfig(character_id)
  return nil ~= public_cfg and public_cfg.Identity_Type or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterElement(inst_id)
  return self:GetCharacterElementFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterElementFromTable(character_id)
  local public_cfg = self:GetCharacterPublicConfig(character_id)
  return nil ~= public_cfg and public_cfg.Element_Type or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterRare(inst_id)
  return self:GetCharacterRareFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterRareFromTable(character_id)
  local public_cfg = self:GetCharacterPublicConfig(character_id)
  return nil ~= public_cfg and public_cfg.Rare_Type or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterBattlePosition(inst_id)
  return self:GetCharacterBattlePositionFromTable(self:GetCharacterIDByInstID(inst_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterBattlePositionFromTable(character_id)
  local client_cfg = self:GetCharacterClientConfig(character_id)
  return nil ~= client_cfg and client_cfg.BattlePosition or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterCardIllustration(inst_id)
  return self:_GetCharacterAssetPath(inst_id, "CardIllustration")
end

function s_PlayerDetailData_CharacterData:GetCharacterCardIllustrationFromTable(character_id)
  return self:_GetSkinOverrideAssetPath(character_id, "CardIllustration")
end

function s_PlayerDetailData_CharacterData:GetCharacterAcquireMoviePath(inst_id)
  local character_data = self._character_data_map[inst_id]
  return nil ~= character_data and character_data:GetAcquireMoviePath() or nil
end

function s_PlayerDetailData_CharacterData:GetCharacterAcquireMoviePathFromTable(character_id)
  return self.ParentSubModule.CharacterDataClass.GetClientAcquireMoviePathFromConfig(self:GetCharacterClientConfig(character_id))
end

function s_PlayerDetailData_CharacterData:GetCharacterShowAttributes(inst_id)
  return self.ParentSubModule.OutsideAttribute:GetCharacterAttributeDisplayDataFullList(inst_id)
end

return s_PlayerDetailData_CharacterData
