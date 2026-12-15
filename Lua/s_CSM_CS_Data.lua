local s_CSM_CS_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CS_Data:OnConstruct(waitingList)
  self.entry_skin_id = 0
  self.b_exit_prepared = false
  self.b_committing_skin = false
  self.role_manager = nil
  self.skin_apply_event_handle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHeroSkinChanged, self, self.CPPCallBack_HeroSkinChanged)
  self.skin_apply_failed_event_handle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHeroSkinChangeFailed, self, self.CPPCallBack_HeroSkinChangeFailed)
end

function s_CSM_CS_Data:OnInitialize(waitingList)
  self.player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  self:_ResetShowParams()
end

function s_CSM_CS_Data:OnInitializeNetworkData(waitingList)
end

function s_CSM_CS_Data:OnActive()
end

function s_CSM_CS_Data:OnClear(waitingList)
  self:_ResetShowParams()
end

function s_CSM_CS_Data:OnUnInitialize()
  if self.skin_apply_event_handle ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.skin_apply_event_handle)
    self.skin_apply_event_handle = nil
  end
  if nil ~= self.skin_apply_failed_event_handle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.skin_apply_failed_event_handle)
    self.skin_apply_failed_event_handle = nil
  end
  self:_ResetShowParams()
  self.sequence_system = nil
  self.role_manager = nil
end

function s_CSM_CS_Data:SetCharacterID(character_id)
  self.cur_character_id = character_id
end

function s_CSM_CS_Data:GetCharacterID()
  return self.cur_character_id
end

function s_CSM_CS_Data:SetCharacterInstID(character_inst_id)
  self.cur_character_inst_id = character_inst_id
end

function s_CSM_CS_Data:GetCharacterInstID()
  return self.cur_character_inst_id
end

function s_CSM_CS_Data:GetCharacterSkinType(skin_id)
  local SkinType = _SP.DataManager.DataEnumTypeConfig.CharacterSkinType.Advance
  if 0 ~= skin_id then
    local SkinConfig = self.player_detail_data:GetCharacterSkinConfig(skin_id)
    if SkinConfig then
      SkinType = SkinConfig.SkinType
    end
  end
  return SkinType
end

function s_CSM_CS_Data:ParseShowParams(Params)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:ParseShowParams")
  self:_ResetShowParams()
  local CharacterSkinParams = self:_FindCharacterSkinParams(Params)
  if nil == CharacterSkinParams then
    _SP.Logger.LogWarn("s_CSM_CS_Data:ParseShowParams CharacterSkin params not found")
    return false
  end
  local ItemID = math.tointeger(CharacterSkinParams.ItemID) or 0
  if ItemID > 0 then
    return self:_ParseShowParamsByItemID(ItemID)
  end
  local CharacterID = math.tointeger(CharacterSkinParams.CharacterID) or 0
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("s_CSM_CS_Data:ParseShowParams invalid CharacterID: %s", tostring(CharacterSkinParams.CharacterID))
    return false
  end
  local PawnID = self:_QueryPawnID(CharacterID)
  if PawnID <= 0 then
    _SP.Logger.LogWarn("s_CSM_CS_Data:ParseShowParams PawnID not found CharacterID: %s", tostring(CharacterID))
    return false
  end
  local CharacterInstID = math.tointeger(CharacterSkinParams.CharacterInstID) or 0
  self.cur_character_id = CharacterID
  self.cur_character_inst_id = CharacterInstID > 0 and CharacterInstID or nil
  self.cur_pawn_id = PawnID
  self.cur_skin_id = self:_ResolveShowSkinID(CharacterInstID, math.tointeger(CharacterSkinParams.SkinID) or 0, CharacterID)
  self.entry_skin_id = self.cur_skin_id
  self.cur_pawn_skin_id = self:_QueryPawnSkinIDBySkinID(self.cur_skin_id)
  self.b_show_params_valid = true
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:ParseShowParams CharacterID: %s CharacterInstID: %s PawnID: %s PawnSkinID: %s", tostring(CharacterID), tostring(CharacterInstID), tostring(PawnID), tostring(self.cur_pawn_skin_id))
  return true
end

function s_CSM_CS_Data:IsShowParamsValid()
  return self.b_show_params_valid
end

function s_CSM_CS_Data:GetShowPawnID()
  return self.cur_pawn_id
end

function s_CSM_CS_Data:GetShowPawnSkinID()
  return self.cur_pawn_skin_id
end

function s_CSM_CS_Data:SetShowSkinID(SkinID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:SetShowSkinID SkinID: %s", tostring(SkinID))
  self.cur_skin_id = math.tointeger(SkinID) or 0
  self.cur_pawn_skin_id = self:_QueryPawnSkinIDBySkinID(self.cur_skin_id)
  local SequenceSystem = self:_GetSequenceSystem()
  if nil == SequenceSystem then
    _SP.Logger.LogWarn("s_CSM_CS_Data:SetShowSkinID SequenceSystem is nil")
    return
  end
  SequenceSystem:ChangeSkin(self.cur_pawn_skin_id)
end

function s_CSM_CS_Data:GetShowSkinID()
  return self.cur_skin_id
end

function s_CSM_CS_Data:PrepareExit()
  if self.b_exit_prepared then
    return
  end
  self.b_exit_prepared = true
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:PrepareExit")
  local SequenceSystem = self:_GetSequenceSystem()
  if nil == SequenceSystem then
    _SP.Logger.LogWarn("s_CSM_CS_Data:PrepareExit SequenceSystem is nil")
    return
  end
  if nil == self.cur_character_inst_id or nil ~= self.player_detail_data and not self.player_detail_data:IsCharacterInCurrentTeam(self.cur_character_inst_id) then
    SequenceSystem:NotifySkinApplyExitReady()
    return
  end
  local CommittedSkinID = self:_GetCommittedSkinID()
  if nil == CommittedSkinID or CommittedSkinID == self.entry_skin_id then
    SequenceSystem:NotifySkinApplyExitReady()
    return
  end
  local RoleManager = self:_GetRoleManager()
  if nil == RoleManager or nil == self.cur_pawn_id or self.cur_pawn_id <= 0 then
    _SP.Logger.LogWarn("s_CSM_CS_Data:PrepareExit invalid RoleManager or PawnID, skip skin apply. PawnID=%s", tostring(self.cur_pawn_id))
    SequenceSystem:NotifySkinApplyExitReady()
    return
  end
  local PawnSkinID = self:_QueryPawnSkinIDBySkinID(CommittedSkinID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:PrepareExit apply skin PawnID=%s PawnSkinID=%s committed_skin_id=%s entry_skin_id=%s", tostring(self.cur_pawn_id), tostring(PawnSkinID), tostring(CommittedSkinID), tostring(self.entry_skin_id))
  self.b_committing_skin = true
  local bAccepted = RoleManager:ApplyCharacterSkin(self.cur_pawn_id, PawnSkinID)
  if not bAccepted then
    _SP.Logger.LogWarn("s_CSM_CS_Data:PrepareExit ApplyCharacterSkin rejected, pass through. PawnID=%s PawnSkinID=%s", tostring(self.cur_pawn_id), tostring(PawnSkinID))
    self:_OnSkinApplyFinished(self.cur_pawn_id, false)
  end
end

function s_CSM_CS_Data:ReleaseShow()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:ReleaseShow")
  self:_ResetShowParams()
end

function s_CSM_CS_Data:CPPCallBack_HeroSkinChanged(Param)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:CPPCallBack_HeroSkinChanged Param: %s", tostring(Param))
  self:_OnSkinApplyFinished(Param >> 32, true)
end

function s_CSM_CS_Data:CPPCallBack_HeroSkinChangeFailed(Param)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:CPPCallBack_HeroSkinChangeFailed Param: %s", tostring(Param))
  self:_OnSkinApplyFinished(Param >> 32, false)
end

function s_CSM_CS_Data:_GetSequenceSystem()
  if self.sequence_system == nil then
    self.sequence_system = self:GetSubModuleOtherSystem("Sequence")
  end
  return self.sequence_system
end

function s_CSM_CS_Data:_ResetShowParams()
  self.cur_character_id = nil
  self.cur_character_inst_id = nil
  self.cur_skin_id = 0
  self.entry_skin_id = 0
  self.cur_pawn_id = 0
  self.cur_pawn_skin_id = self:_QueryPawnSkinIDBySkinID(0)
  self.b_show_params_valid = false
  self.b_exit_prepared = false
  self.b_committing_skin = false
end

function s_CSM_CS_Data:_FindCharacterSkinParams(Params)
  local LoadParams = Params and Params.LoadParams
  if type(LoadParams) ~= "table" then
    return nil
  end
  local CharacterSkinParams = LoadParams.CharacterSkin
  if type(CharacterSkinParams) == "table" then
    return CharacterSkinParams
  end
  if LoadParams.CharacterID ~= nil or nil ~= LoadParams.ItemID then
    return LoadParams
  end
  return nil
end

function s_CSM_CS_Data:_ParseShowParamsByItemID(ItemID)
  if self.player_detail_data == nil then
    _SP.Logger.LogWarn("s_CSM_CS_Data:_ParseShowParamsByItemID player_detail_data is nil")
    return false
  end
  local SkinID = self.player_detail_data:GetSkinIDByUnlockItemID(ItemID)
  if nil == SkinID then
    _SP.Logger.LogWarn("s_CSM_CS_Data:_ParseShowParamsByItemID invalid skin unlock item: %s", tostring(ItemID))
    return false
  end
  local CharacterID = self:_QuerySkinCharacterID(SkinID)
  if nil == CharacterID then
    _SP.Logger.LogWarn("s_CSM_CS_Data:_ParseShowParamsByItemID skin CharacterID not found SkinID: %s", tostring(SkinID))
    return false
  end
  local PawnID = self:_QueryPawnID(CharacterID)
  if PawnID <= 0 then
    _SP.Logger.LogWarn("s_CSM_CS_Data:_ParseShowParamsByItemID PawnID not found CharacterID: %s", tostring(CharacterID))
    return false
  end
  self.cur_character_id = CharacterID
  self.cur_character_inst_id = nil
  self.cur_pawn_id = PawnID
  self.cur_skin_id = SkinID
  self.entry_skin_id = SkinID
  self.cur_pawn_skin_id = self:_QueryPawnSkinIDBySkinID(SkinID)
  self.b_show_params_valid = true
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:_ParseShowParamsByItemID ItemID: %s SkinID: %s CharacterID: %s PawnID: %s PawnSkinID: %s", tostring(ItemID), tostring(SkinID), tostring(CharacterID), tostring(PawnID), tostring(self.cur_pawn_skin_id))
  return true
end

function s_CSM_CS_Data:_QueryPawnID(CharacterID)
  if nil == CharacterID or CharacterID <= 0 then
    return 0
  end
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable, CharacterID)
  if nil == Row then
    _SP.Logger.LogCfgError("C_CharacterPawnIDTable", CharacterID, nil, "s_CSM_CS_Data:_QueryPawnID row not found")
    return 0
  end
  return math.tointeger(Row.PawnID) or 0
end

function s_CSM_CS_Data:_ResolveShowSkinID(CharacterInstID, SkinID, CharacterID)
  if nil ~= CharacterInstID and CharacterInstID > 0 then
    if nil == self.player_detail_data then
      return 0
    end
    return self.player_detail_data:GetCharacterCurrentSkinID(CharacterInstID)
  end
  if nil == SkinID or SkinID <= 0 then
    return 0
  end
  local SkinCharacterID = self:_QuerySkinCharacterID(SkinID)
  if nil == SkinCharacterID or SkinCharacterID ~= CharacterID then
    _SP.Logger.LogWarn("s_CSM_CS_Data:_ResolveShowSkinID SkinID %s does not belong to CharacterID %s, fallback to default skin", tostring(SkinID), tostring(CharacterID))
    return 0
  end
  return SkinID
end

function s_CSM_CS_Data:_QuerySkinCharacterID(SkinID)
  if self.player_detail_data == nil then
    _SP.Logger.LogWarn("s_CSM_CS_Data:_QuerySkinCharacterID player_detail_data is nil")
    return nil
  end
  return self.player_detail_data:GetCharacterSkinCharacterID(SkinID)
end

function s_CSM_CS_Data:_QueryPawnSkinIDBySkinID(SkinID)
  if self.player_detail_data == nil then
    _SP.Logger.LogWarn("s_CSM_CS_Data:_QueryPawnSkinIDBySkinID player_detail_data is nil")
    return 0
  end
  return self.player_detail_data:GetCharacterPawnSkinID(SkinID)
end

function s_CSM_CS_Data:_OnSkinApplyFinished(PawnID, bSuccess)
  if not self.b_committing_skin then
    return
  end
  if math.tointeger(PawnID) ~= self.cur_pawn_id then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CS_Data:_OnSkinApplyFinished PawnID=%s bSuccess=%s", tostring(PawnID), tostring(bSuccess))
  self.b_committing_skin = false
  local SequenceSystem = self:_GetSequenceSystem()
  if nil ~= SequenceSystem then
    SequenceSystem:NotifySkinApplyExitReady()
  end
end

function s_CSM_CS_Data:_GetCommittedSkinID()
  if self.cur_character_inst_id == nil or self.cur_character_inst_id <= 0 or nil == self.player_detail_data then
    return nil
  end
  return self.player_detail_data:GetCharacterCurrentSkinID(self.cur_character_inst_id)
end

function s_CSM_CS_Data:_GetRoleManager()
  if self.role_manager == nil then
    self.role_manager = self:GetOtherSubModule("RoleManager")
  end
  return self.role_manager
end

return s_CSM_CS_Data
