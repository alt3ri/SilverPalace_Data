local s_CSM_OB_MainData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OB_MainData:GetOutsideBuffDataMap()
  local const_data_map = _SP.SPUtil.MakeConst(self.OutsideBuffDataMap)
  return const_data_map
end

function s_CSM_OB_MainData:GetOutsideBuffDataList()
  local data_list = {}
  for _, outside_buff_data in pairs(self.OutsideBuffDataMap) do
    local insert_flag = false
    for index, current_buff_data in ipairs(data_list) do
      if self:CompareBuffPriority(outside_buff_data, current_buff_data) then
        table.insert(data_list, index, outside_buff_data)
        insert_flag = true
        break
      end
    end
    if not insert_flag then
      data_list[#data_list + 1] = outside_buff_data
    end
  end
  return data_list
end

function s_CSM_OB_MainData:GetCharacterBuffEffectInitData(inst_id)
  if self.PlayerDetailData == nil then
    local BuffEffectIDs = UE.TArray(0)
    for _, buff_data in pairs(self.OutsideBuffDataMap) do
      if nil ~= buff_data.BuffEffectID then
        BuffEffectIDs:Add(buff_data.BuffEffectID)
      end
    end
    local FSP_PlayerBuffEffectInitData = UE.FSP_PlayerBuffEffectInitData()
    FSP_PlayerBuffEffectInitData.BuffEffectIDs = BuffEffectIDs
    return FSP_PlayerBuffEffectInitData
  end
  local character_data = self.PlayerDetailData:GetCharacterData(inst_id)
  if nil == character_data then
    return nil
  end
  local buff_effect_id_list
  for _, buff_data in pairs(self.OutsideBuffDataMap) do
    if self:IsBuffEffectiveForCharacter(buff_data, character_data) then
      if nil == buff_effect_id_list then
        buff_effect_id_list = {}
      end
      buff_effect_id_list[#buff_effect_id_list + 1] = buff_data.BuffEffectID
    end
  end
  if nil ~= buff_effect_id_list then
    local BuffEffectIDs = UE.TArray(0)
    for _, buff_effect_id in pairs(buff_effect_id_list) do
      BuffEffectIDs:Add(buff_effect_id)
    end
    local FSP_PlayerBuffEffectInitData = UE.FSP_PlayerBuffEffectInitData()
    FSP_PlayerBuffEffectInitData.InstID = inst_id
    FSP_PlayerBuffEffectInitData.BuffEffectIDs = BuffEffectIDs
    return FSP_PlayerBuffEffectInitData
  else
    return nil
  end
end

function s_CSM_OB_MainData:GetSilverCreatureBuffEffectIDList(silver_creature_id)
  local buff_effect_id_list
  for _, buff_data in pairs(self.OutsideBuffDataMap) do
    if self:IsBuffEffectiveForSilverCreature(buff_data, silver_creature_id) then
      if nil == buff_effect_id_list then
        buff_effect_id_list = {}
      end
      buff_effect_id_list[#buff_effect_id_list + 1] = buff_data.BuffEffectID
    end
  end
  if nil ~= buff_effect_id_list then
    local BuffEffectIDs = UE.TArray(0)
    for _, buff_effect_id in pairs(buff_effect_id_list) do
      BuffEffectIDs:Add(buff_effect_id)
    end
    return BuffEffectIDs
  else
    return nil
  end
end

function s_CSM_OB_MainData:RequestRefreshOutsideBuffData()
  if _SP.NetWork:IsNetMode() then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BUFF_SYNC, {}, false)
    _SP.Logger.Log("OutSideBuff.s_CSM_OB_MainData:RequestRefreshOutsideBuffData(CS_BUFF_SYNC)")
  end
end

function s_CSM_OB_MainData:GetBuffHealInfo(buff_id)
  local heal_info_list = {}
  if self.OutsideBuffTable == nil then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffHealInfo: P_OutsideBuffTable not found !")
    return heal_info_list
  end
  if nil == self.OutsideAttribute then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffHealInfo: OutsideAttribute module not found !")
    return heal_info_list
  end
  local buff_cfg = self.OutsideBuffTable[buff_id]
  if nil == buff_cfg then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffHealInfo: P_OutsideBuffTable row not found by buff id = %s !", tostring(buff_id))
    return heal_info_list
  end
  for i = 1, 2 do
    local column_type = "ImmediateAttributeType" .. tostring(i)
    local column_value = "ImmediateAttributeValue" .. tostring(i)
    local attr_name = buff_cfg[column_type]
    local attr_enum = nil ~= attr_name and self.OutsideAttribute:GetAttributeEnum(attr_name) or nil
    local attr_base_enum = nil ~= attr_enum and self.OutsideAttribute:GetAttributeBaseEnum(attr_enum) or nil
    local attr_value = buff_cfg[column_value]
    if nil ~= attr_enum and nil ~= attr_base_enum and nil ~= attr_value then
      local heal_info
      for _, existing_heal_info in ipairs(heal_info_list) do
        if existing_heal_info.HealAttr == attr_base_enum then
          heal_info = existing_heal_info
          break
        end
      end
      if nil == heal_info then
        heal_info = {
          HealAttr = attr_base_enum,
          HealValue = 0,
          HealRatio = 0
        }
        heal_info_list[#heal_info_list + 1] = heal_info
      end
      if self.OutsideAttribute:IsAttributeMultiEnum(attr_enum) then
        heal_info.HealRatio = heal_info.HealRatio + attr_value
      else
        heal_info.HealValue = heal_info.HealValue + attr_value
      end
    end
  end
  return heal_info_list
end

function s_CSM_OB_MainData:FindBuffHealInfo(buff_id, attr_enum)
  if self.OutsideBuffTable == nil then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffHealInfo: P_OutsideBuffTable not found !")
    return nil
  end
  if nil == self.OutsideAttribute then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffHealInfo: OutsideAttribute module not found !")
    return nil
  end
  local buff_cfg = self.OutsideBuffTable[buff_id]
  if nil == buff_cfg then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffHealInfo: P_OutsideBuffTable row not found by buff id = %s !", tostring(buff_id))
    return nil
  end
  local heal_info
  for i = 1, 2 do
    local column_type = "ImmediateAttributeType" .. tostring(i)
    local column_value = "ImmediateAttributeValue" .. tostring(i)
    local cfg_attr_name = buff_cfg[column_type]
    local cfg_attr_enum = nil ~= cfg_attr_name and self.OutsideAttribute:GetAttributeEnum(cfg_attr_name) or nil
    local cfg_attr_base_enum = nil ~= cfg_attr_enum and self.OutsideAttribute:GetAttributeBaseEnum(cfg_attr_enum) or nil
    local cfg_attr_value = buff_cfg[column_value]
    if cfg_attr_base_enum == attr_enum and nil ~= cfg_attr_enum and nil ~= cfg_attr_base_enum and nil ~= cfg_attr_value then
      local is_multi = self.OutsideAttribute:IsAttributeMultiEnum(cfg_attr_enum)
      if nil == heal_info then
        heal_info = {
          HealAttr = cfg_attr_base_enum,
          HealValue = is_multi and 0 or cfg_attr_value,
          HealRatio = is_multi and cfg_attr_value or 0
        }
      elseif is_multi then
        heal_info.HealRatio = heal_info.HealRatio + cfg_attr_value
      else
        heal_info.HealValue = heal_info.HealValue + cfg_attr_value
      end
    end
  end
  return heal_info
end

function s_CSM_OB_MainData:IsBuffHasHealEffect(buff_id, attr_enum)
  if self.OutsideBuffTable == nil then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:IsBuffHasHealEffect: P_OutsideBuffTable not found !")
    return false
  end
  if nil == self.OutsideAttribute then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffHealInfo: OutsideAttribute module not found !")
    return false
  end
  local buff_cfg = self.OutsideBuffTable[buff_id]
  if nil == buff_cfg then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:IsBuffHasHealEffect: P_OutsideBuffTable row not found by buff id = %s !", tostring(buff_id))
    return false
  end
  for i = 1, 2 do
    local column_type = "ImmediateAttributeType" .. tostring(i)
    local column_value = "ImmediateAttributeValue" .. tostring(i)
    local cfg_attr_name = buff_cfg[column_type]
    local cfg_attr_enum = nil ~= cfg_attr_name and self.OutsideAttribute:GetAttributeEnum(cfg_attr_name) or nil
    local cfg_attr_base_enum = nil ~= cfg_attr_enum and self.OutsideAttribute:GetAttributeBaseEnum(cfg_attr_enum) or nil
    local cfg_attr_value = buff_cfg[column_value]
    if cfg_attr_base_enum == attr_enum and nil ~= cfg_attr_enum and nil ~= cfg_attr_base_enum and nil ~= cfg_attr_value and 0 ~= cfg_attr_value then
      return true
    end
  end
  return false
end

function s_CSM_OB_MainData:FindHPHealInfo(buff_id)
  return self:FindBuffHealInfo(buff_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP) or self:FindBuffHealInfo(buff_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP)
end

function s_CSM_OB_MainData:FindPermanentLiquidHealInfo(buff_id)
  return self:FindBuffHealInfo(buff_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID) or self:FindBuffHealInfo(buff_id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID_MAX)
end

function s_CSM_OB_MainData:GetBuffTemporaryLiquidInfo(buff_id)
  local AddElementType, AddValue
  local BuffConfig = self.OutsideBuffTable[buff_id]
  if nil ~= BuffConfig then
    if type(BuffConfig.TemporaryLiquid) == "table" then
      AddElementType = BuffConfig.TemporaryLiquid[1]
      AddValue = BuffConfig.TemporaryLiquid[2]
    end
  else
    _SP.Logger.LogWarn("s_CSM_OB_MainData:GetBuffTemporaryLiquidInfo: P_OutsideBuffTable row not found by buff id = %s !", tostring(buff_id))
  end
  local TemporaryLiquidInfo = {}
  for _, ElementType in pairs(_SP.DataManager.DataEnumTypeConfig.ElementType) do
    if AddElementType == ElementType then
      TemporaryLiquidInfo[ElementType] = AddValue or 0
    else
      TemporaryLiquidInfo[ElementType] = 0
    end
  end
  return TemporaryLiquidInfo
end

function s_CSM_OB_MainData:CheckBuffCanShow(character_id, display_info)
  if 0 == character_id then
    return true
  end
  if nil == display_info then
    return false
  end
  if nil == display_info.OutsideBuffData then
    return true
  end
  local character_cfg = self.CharacterTable[character_id]
  if nil == character_cfg then
    return false
  end
  local buff_cfg = self.OutsideBuffTable[display_info.OutsideBuffData.ID]
  if nil == buff_cfg then
    return false
  end
  local BuffTargetType = _SP.DataManager.DataEnumTypeConfig.BuffTargetType
  if buff_cfg.TargetType == BuffTargetType.CharacterID then
    if nil ~= buff_cfg.TargetParams then
      for _, param in pairs(buff_cfg.TargetParams) do
        if param == character_id then
          return true
        end
      end
    end
    return false
  elseif buff_cfg.TargetType == BuffTargetType.CharacterIdentity then
    if nil ~= buff_cfg.TargetParams then
      for _, param in pairs(buff_cfg.TargetParams) do
        if param == character_cfg.Identity_Type then
          return true
        end
      end
    end
    return false
  elseif buff_cfg.TargetType == BuffTargetType.CharacterElement then
    if nil ~= buff_cfg.TargetParams then
      for _, param in pairs(buff_cfg.TargetParams) do
        if param == character_cfg.Element_Type then
          return true
        end
      end
    end
    return false
  elseif buff_cfg.TargetType == BuffTargetType.SilverCreature or buff_cfg.TargetType == BuffTargetType.Vehicle then
    return false
  else
    return true
  end
end

function s_CSM_OB_MainData:GetBuffDisplayInfo(max_count, out_display_info_list)
  if nil == out_display_info_list then
    out_display_info_list = {}
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight then
    local USPCharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if nil ~= USPCharacterInfoFacade then
      local HasBuff, BuffArray = USPCharacterInfoFacade:GetCharacterBuffList()
      if HasBuff then
        for i = BuffArray:Length(), 1, -1 do
          table.insert(out_display_info_list, 1, BuffArray:Get(i))
          if #out_display_info_list == max_count then
            return out_display_info_list
          end
        end
      end
    else
      _SP.Logger.LogWarn(string.format("s_CSM_OB_MainData:GetBuffDisplayInfo USPCharacterInfoFacade is nil"))
    end
  end
  local current_character_inst_id = nil ~= self.RoleManager and self.RoleManager:GetCurrentCharacterInstID() or 0
  local current_character_table_id = 0 ~= current_character_inst_id and nil ~= self.PlayerDetailData and self.PlayerDetailData:GetCharacterIDByInstID(current_character_inst_id) or 0
  for i = #self.BuffDisplayInfoList, 1, -1 do
    if self:CheckBuffCanShow(current_character_table_id, self.BuffDisplayInfoList[i]) then
      table.insert(out_display_info_list, 1, self.BuffDisplayInfoList[i])
      if #out_display_info_list == max_count then
        return out_display_info_list
      end
    end
  end
  return out_display_info_list
end

function s_CSM_OB_MainData:GetBuffEffectID(buff_id)
  if type(buff_id) ~= "number" then
    return nil
  end
  if self.OutsideBuffDescTable == nil then
    return nil
  end
  local buff_desc_cfg = self.OutsideBuffDescTable[buff_id]
  if nil == buff_desc_cfg then
    return nil
  end
  return buff_desc_cfg.BuffEffectID
end

function s_CSM_OB_MainData:GetBuffDescText(buff_id)
  if type(buff_id) ~= "number" then
    return nil
  end
  local desc_config = self.OutsideBuffDescTable ~= nil and self.OutsideBuffDescTable[buff_id] or nil
  local desc_id = nil ~= desc_config and desc_config.Desc or nil
  if type(desc_id) ~= "number" then
    return nil
  end
  local desc_text = _SP.MultiLanguageManager:GetLanguageTransData(desc_id)
  local desc_params = desc_config.DescParams
  if type(desc_params) == "string" and "" ~= desc_params then
    desc_params = _SP.SPUtil.split(desc_params, "#", true)
  end
  if type(desc_params) == "table" and #desc_params > 0 then
    return _SP.LocalizeUtil.FormatText(desc_text, table.unpack(desc_params))
  end
  return desc_text
end

function s_CSM_OB_MainData:_BuildTeamBuffDisplayInfo(buff_id, buff_cfg, buff_data, out_display_info)
  local outside_buff_instance = {
    ID = buff_id,
    BuffEffectID = self:GetBuffEffectID(buff_id),
    AttachTime = nil ~= buff_data and buff_data.AttachTime or 0,
    LeftTime = nil ~= buff_data and buff_data.LeftTime or buff_cfg.DurationTime,
    LeftBattle = nil ~= buff_data and buff_data.LeftBattle or buff_cfg.DurationBattle,
    IsActive = true
  }
  local display_info = out_display_info or {}
  display_info.OutsideBuffData = outside_buff_instance
  display_info.BuffEffectID = outside_buff_instance.BuffEffectID
  display_info.BuffLevel = 1
  display_info.BuffGrade = math.max(outside_buff_instance.LeftBattle, 1)
  display_info.LifeExpireTime = -1 == buff_cfg.DurationTime and -1 or outside_buff_instance.LeftTime
  display_info.LifeTime = buff_cfg.DurationTime
  return display_info
end

function s_CSM_OB_MainData:PreviewTeamBuffChange(buff_id)
  if self.OutsideBuffTable == nil then
    _SP.Logger.LogCfgError("P_OutsideBuffTable", nil, nil, "s_CSM_OB_MainData:PreviewTeamBuffChange: P_OutsideBuffTable not found !")
    return nil
  end
  if type(buff_id) ~= "number" or buff_id <= 0 then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:PreviewTeamBuffChange: invalid buff ID = %s", tostring(buff_id))
    return nil
  end
  local buff_cfg = self.OutsideBuffTable[buff_id]
  if nil == buff_cfg then
    return nil
  end
  local buff_target_type = _SP.DataManager.DataEnumTypeConfig.BuffTargetType
  if buff_cfg.TargetType ~= buff_target_type.Team and buff_cfg.TargetType ~= buff_target_type.TeamAll then
    _SP.Logger.LogWarn("s_CSM_OB_MainData:PreviewTeamBuffChange: buff ID = %s is not a team buff", tostring(buff_id))
    return nil
  end
  local preview_result = self.ParentSubModule.TeamBuffChangePreviewResult
  local instance = {
    CurrentTeamBuffDisplayInfoList = {},
    NewBuffDisplayInfo = self:_BuildTeamBuffDisplayInfo(buff_id, buff_cfg),
    PreviewResult = preview_result.Add,
    ReplaceBuffIndex = nil
  }
  local display_info_list = instance.CurrentTeamBuffDisplayInfoList
  local replace_buff_reverse_index
  for i = #self.BuffDisplayInfoList, 1, -1 do
    local display_info = self.BuffDisplayInfoList[i]
    local buff_data = display_info.OutsideBuffData
    local current_buff_cfg = nil ~= buff_data and self.OutsideBuffTable[buff_data.ID] or nil
    if nil ~= current_buff_cfg and (current_buff_cfg.TargetType == buff_target_type.Team or current_buff_cfg.TargetType == buff_target_type.TeamAll) then
      table.insert(display_info_list, 1, display_info)
      if buff_data.ID == buff_id or 0 ~= buff_cfg.MutexGroup and current_buff_cfg.MutexGroup == buff_cfg.MutexGroup then
        instance.PreviewResult = preview_result.Replace
        replace_buff_reverse_index = #display_info_list
      end
    end
  end
  if nil ~= replace_buff_reverse_index then
    instance.ReplaceBuffIndex = #display_info_list - replace_buff_reverse_index + 1
  end
  return instance
end

function s_CSM_OB_MainData:OnConstruct(waitingList)
  self.CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  if self.CharacterTable == nil then
    _SP.Logger.LogCfgError("P_CharacterTable", nil, nil, "s_CSM_OB_MainData:OnConstruct: P_CharacterTable is nil")
  end
  self.OutsideBuffTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_OutsideBuffTable)
  if nil == self.OutsideBuffTable then
    _SP.Logger.LogCfgError("P_OutsideBuffTable", nil, nil, "s_CSM_OB_MainData:OnConstruct: P_OutsideBuffTable is nil")
  end
  self.OutsideBuffUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BuffUITable)
  if nil == self.OutsideBuffUITable then
    _SP.Logger.LogCfgError("C_BuffUITable", nil, nil, "s_CSM_OB_MainData:OnConstruct: C_BuffUITable is nil")
  end
  self.OutsideBuffDescTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideBuffTable)
  if nil == self.OutsideBuffDescTable then
    _SP.Logger.LogCfgError("C_OutsideBuffTable", nil, nil, "s_CSM_OB_MainData:OnConstruct: C_OutsideBuffTable is nil")
  end
  self.OutsideBuffDataMap = {}
  self.BuffDisplayInfoList = {}
  self.OnOutsideBuffUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BuffSyncRspID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BUFF_SYNC.cmd, self, self.OnBuffSyncRsp)
  self.BuffUpdateNtfID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BUFF_UPDATE.cmd, self, self.OnBuffUpdateNtf)
  self.BuffAddNtfID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BUFF_ADD.cmd, self, self.OnBuffAddNtf)
  self.BuffDelNtfID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BUFF_DEL.cmd, self, self.OnBuffDelNtf)
end

function s_CSM_OB_MainData:OnInitialize(waitingList)
  self.PlayerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  self.RoleManager = self:GetOtherSubModule("RoleManager")
  self.OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
end

function s_CSM_OB_MainData:OnInitializeNetworkData(waitingList)
  if _SP.NetWork:IsNetMode() then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BUFF_SYNC, {}, false)
    self.BuffDataSyncHandle = waitingList:RegisterWaitingList("OutsideBuff_NetData")
    _SP.Logger.Log("OutSideBuff.s_CSM_OB_MainData:OnInitializeNetworkData(CS_BUFF_SYNC)")
  end
end

function s_CSM_OB_MainData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.BuffSyncRspID)
  _SP.NetWork:UnRegisterNetHandler(self.BuffUpdateNtfID)
  _SP.NetWork:UnRegisterNetHandler(self.BuffAddNtfID)
  _SP.NetWork:UnRegisterNetHandler(self.BuffDelNtfID)
  local buff_id_list = {}
  for _, buff_data in pairs(self.OutsideBuffDataMap) do
    buff_id_list[#buff_id_list + 1] = buff_data.ID
  end
  if #buff_id_list > 0 then
    self:CallUnRegisteredPlayerBuffEffectList(buff_id_list)
  end
  self.OutsideBuffDataMap = {}
  self.BuffDisplayInfoList = {}
end

function s_CSM_OB_MainData:OnBuffSyncRsp(msg)
  if self.BuffDataSyncHandle then
    self.BuffDataSyncHandle:OnWaitingOver()
    self.BuffDataSyncHandle = nil
  end
  if msg and 0 == msg.result then
    _SP.Logger.Log("OutSideBuff.s_CSM_OB_MainData:OnBuffSyncRsp(SC_BUFF_SYNC)")
    for _, v in pairs(msg.data) do
      self:UpdateBuff(v)
    end
  elseif msg and 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_OB_MainData:OnBuffSyncRsp", msg.result)
  end
end

function s_CSM_OB_MainData:OnBuffUpdateNtf(msg)
  if msg and 0 == msg.result then
    _SP.Logger.Log("OutSideBuff.s_CSM_OB_MainData:OnBuffUpdateNtf(SC_BUFF_UPDATE)")
    self:UpdateBuff(msg.data)
  elseif msg and 0 ~= msg.result then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    _SP.Logger.LogWarn("OutSideBuff.s_CSM_OB_MainData:OnBuffUpdateNtf() error:" .. errorMsg)
  end
end

function s_CSM_OB_MainData:OnBuffAddNtf(msg)
  if msg and 0 == msg.result then
    _SP.Logger.Log("OutSideBuff.s_CSM_OB_MainData:OnBuffAddNtf(SC_BUFF_ADD)")
    self:UpdateBuff(msg.data)
  elseif msg and 0 ~= msg.result then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    _SP.Logger.LogWarn("OutSideBuff.s_CSM_OB_MainData:OnBuffAddNtf() error:" .. errorMsg)
  end
  if self:IsBuffHasHealEffect(msg.data.id, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP) then
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if nil ~= RoleManager then
      RoleManager:PlayHealEffect()
    else
      _SP.Logger.LogWarn("s_CSM_OB_MainData:OnBuffAddNtf: Sub module RoleManager not found !")
    end
  end
end

function s_CSM_OB_MainData:OnBuffDelNtf(msg)
  if msg and 0 == msg.result then
    local OutsideBuffData = self.OutsideBuffDataMap[msg.id]
    if nil == OutsideBuffData then
      return
    end
    _SP.Logger.LogFormat("OutSideBuff.s_CSM_OB_MainData:OnBuffDelNtf(SC_BUFF_DEL) buffData.id=%d was delete", msg.id)
    self:CallUnRegisteredPlayerBuffEffectList({
      msg.id
    })
    self.OutsideBuffDataMap[msg.id] = nil
    OutsideBuffData.IsActive = false
    self:UpdateDisplayInfo(OutsideBuffData)
    self:OnOutsideBuffUpdate(OutsideBuffData)
  elseif msg and 0 ~= msg.result then
    local errorMsg = _SP.NetWork:GetErrorMessage(msg.result)
    _SP.Logger.LogWarn("OutSideBuff.s_CSM_OB_MainData:OnBuffDelNtf() error:" .. errorMsg)
  end
end

function s_CSM_OB_MainData:UpdateBuff(buffData)
  if self.OutsideBuffTable == nil then
    _SP.Logger.LogWarn("OutSideBuff.s_CSM_OB_MainData:UpdateBuff() self.OutsideBuffTable is nil")
    return
  end
  if nil == self.OutsideBuffTable[buffData.id] then
    _SP.Logger.LogWarn("OutSideBuff.s_CSM_OB_MainData:UpdateBuff() self.OutsideBuffTable[%d] is nil", buffData.id)
    return
  end
  _SP.Logger.LogFormat("OutSideBuff.s_CSM_OB_MainData:UpdateBuff() buffData.id=%d, LeftTime=%d, LeftBattle=%d", buffData.id, buffData.left_time, buffData.left_battle)
  local OutsideBuffData = self.OutsideBuffDataMap[buffData.id]
  if nil == OutsideBuffData then
    OutsideBuffData = {
      ID = buffData.id,
      BuffEffectID = self:GetBuffEffectID(buffData.id),
      IsActive = true
    }
    self.OutsideBuffDataMap[buffData.id] = OutsideBuffData
    self:CallRegisteredPlayerBuffEffectList({
      buffData.id
    })
  end
  OutsideBuffData.AttachTime = buffData.attach_time
  OutsideBuffData.LeftTime = buffData.left_time
  OutsideBuffData.LeftBattle = buffData.left_battle
  self:UpdateDisplayInfo(OutsideBuffData)
  self:OnOutsideBuffUpdate(OutsideBuffData)
end

function s_CSM_OB_MainData:CompareBuffPriority(left, right)
  return left.AttachTime < right.AttachTime
end

function s_CSM_OB_MainData:UpdateDisplayInfo(outsideBuffData)
  local BuffDisplayInfo
  for Index, ExistingBuffDisplayInfo in ipairs(self.BuffDisplayInfoList) do
    if ExistingBuffDisplayInfo.OutsideBuffData == outsideBuffData then
      if outsideBuffData.IsActive then
        BuffDisplayInfo = ExistingBuffDisplayInfo
        break
      else
        table.remove(self.BuffDisplayInfoList, Index)
        return
      end
    end
  end
  if not outsideBuffData.IsActive or self.OutsideBuffUITable == nil or nil == self.OutsideBuffUITable[outsideBuffData.BuffEffectID] then
    return
  end
  if nil == BuffDisplayInfo then
    BuffDisplayInfo = {
      OutsideBuffData = outsideBuffData,
      BuffEffectID = outsideBuffData.BuffEffectID,
      BuffLevel = 1,
      BuffGrade = 1,
      LifeTime = self.OutsideBuffTable[outsideBuffData.ID].DurationTime
    }
    local InsertFlag = false
    for i = 1, #self.BuffDisplayInfoList do
      if self:CompareBuffPriority(outsideBuffData, self.BuffDisplayInfoList[i].OutsideBuffData) then
        table.insert(self.BuffDisplayInfoList, i, BuffDisplayInfo)
        InsertFlag = true
        break
      end
    end
    if not InsertFlag then
      self.BuffDisplayInfoList[#self.BuffDisplayInfoList + 1] = BuffDisplayInfo
    end
  end
  if -1 ~= BuffDisplayInfo.LifeTime then
    BuffDisplayInfo.LifeExpireTime = outsideBuffData.LeftTime
  else
    BuffDisplayInfo.LifeExpireTime = BuffDisplayInfo.LifeTime
  end
  BuffDisplayInfo.BuffGrade = math.max(outsideBuffData.LeftBattle, 1)
end

function s_CSM_OB_MainData:OnOutsideBuffUpdate(buffData)
  if nil == buffData then
    return
  end
  self.OnOutsideBuffUpdateDelegate:Broadcast(_SP.SPUtil.MakeConst(buffData))
end

function s_CSM_OB_MainData:CallRegisteredPlayerBuffEffectList(buff_id_list)
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager then
    local buff_effect_id_list = {}
    for _, buff_id in ipairs(buff_id_list) do
      local buff_data = self.OutsideBuffDataMap[buff_id]
      if nil ~= buff_data and type(buff_data.BuffEffectID) == "number" then
        buff_effect_id_list[#buff_effect_id_list + 1] = buff_data.BuffEffectID
      end
    end
    if #buff_effect_id_list > 0 then
      RoleManager:CallRegisteredPlayerBuffEffectList(buff_effect_id_list)
    end
  else
    _SP.Logger.LogWarn("s_CSM_OB_MainData:CallRegisteredPlayerBuffEffectList: Sub module RoleManager not found !")
  end
end

function s_CSM_OB_MainData:CallUnRegisteredPlayerBuffEffectList(buff_id_list)
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManager then
    local buff_effect_id_list = {}
    for _, buff_id in ipairs(buff_id_list) do
      local buff_data = self.OutsideBuffDataMap[buff_id]
      if nil ~= buff_data and type(buff_data.BuffEffectID) == "number" then
        buff_effect_id_list[#buff_effect_id_list + 1] = buff_data.BuffEffectID
      end
    end
    if #buff_effect_id_list > 0 then
      RoleManager:CallUnRegisteredPlayerBuffEffectList(buff_effect_id_list)
    end
  else
    _SP.Logger.LogWarn("s_CSM_OB_MainData:CallUnRegisteredPlayerBuffEffectList: Sub module RoleManager not found !")
  end
end

function s_CSM_OB_MainData:IsBuffEffectiveForCharacter(buff_data, character_data)
  if nil == buff_data or nil == character_data then
    return false
  end
  local buff_cfg = self.OutsideBuffTable[buff_data.ID]
  if nil == buff_cfg then
    return false
  end
  local character_cfg = self.CharacterTable[character_data.character_id]
  if nil == character_cfg then
    return false
  end
  local BuffTargetType = _SP.DataManager.DataEnumTypeConfig.BuffTargetType
  if buff_cfg.TargetType == BuffTargetType.CharacterID then
    if nil ~= buff_cfg.TargetParams then
      for _, param in pairs(buff_cfg.TargetParams) do
        if param == character_data.character_id then
          return true
        end
      end
    end
    return false
  elseif buff_cfg.TargetType == BuffTargetType.CharacterIdentity then
    if nil ~= buff_cfg.TargetParams then
      for _, param in pairs(buff_cfg.TargetParams) do
        if param == character_cfg.Identity_Type then
          return true
        end
      end
    end
    return false
  elseif buff_cfg.TargetType == BuffTargetType.CharacterElement then
    if nil ~= buff_cfg.TargetParams then
      for _, param in pairs(buff_cfg.TargetParams) do
        if param == character_cfg.Element_Type then
          return true
        end
      end
    end
    return false
  elseif buff_cfg.TargetType == BuffTargetType.SilverCreature or buff_cfg.TargetType == BuffTargetType.Vehicle then
    return false
  else
    return true
  end
end

function s_CSM_OB_MainData:IsBuffEffectiveForSilverCreature(buff_data, silver_creature_id)
  local buff_cfg = self.OutsideBuffTable[buff_data.ID]
  if nil == buff_cfg then
    return false
  end
  local BuffTargetType = _SP.DataManager.DataEnumTypeConfig.BuffTargetType
  if buff_cfg.TargetType == BuffTargetType.TeamAll then
    return true
  elseif buff_cfg.TargetType ~= BuffTargetType.SilverCreature then
    return false
  end
  if type(buff_cfg.TargetParams) ~= "table" or #buff_cfg.TargetParams < 1 then
    return true
  end
  for _, param in pairs(buff_cfg.TargetParams) do
    if param == silver_creature_id then
      return true
    end
  end
  return false
end

return s_CSM_OB_MainData
