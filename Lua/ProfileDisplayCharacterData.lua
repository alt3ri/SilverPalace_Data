local CharacterData = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/CharacterData")
local TalentData = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/TalentData")
local MotiveData = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/MotiveData")
local CharacterEquipmentData = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/CharacterEquipmentData")
local ProfileDisplayCharacterData = {}
ProfileDisplayCharacterData.__metatable = false
ProfileDisplayCharacterData.__index = ProfileDisplayCharacterData

function ProfileDisplayCharacterData:__newindex(key, value)
  _SP.Logger.LogWarn("[ProfileDisplayCharacterData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ProfileDisplayCharacterData:__tostring()
  return "ProfileDisplayCharacterData"
end

function ProfileDisplayCharacterData.New(character_id, inst_id)
  local character_data = CharacterData.New(character_id, inst_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview)
  if nil == character_data then
    return nil
  end
  local instance = setmetatable({
    _owner_profile_data = false,
    _is_complete = false,
    CharacterData = character_data,
    TalentData = TalentData.New(inst_id, character_id),
    CharacterEquipmentData = CharacterEquipmentData.New(inst_id),
    ConstellationData = {}
  }, ProfileDisplayCharacterData)
  return instance
end

function ProfileDisplayCharacterData.NewFromInstance(instance)
  if nil == instance then
    return nil
  end
  local new_instance = ProfileDisplayCharacterData.New(instance.CharacterData.character_id, instance.CharacterData.inst_id)
  if nil == new_instance then
    return nil
  end
  new_instance._is_complete = instance._is_complete
  new_instance.CharacterData = CharacterData.NewFromInstance(instance.CharacterData)
  new_instance.TalentData = TalentData.NewFromInstance(instance.TalentData)
  rawset(new_instance, "MotiveData", nil ~= instance.MotiveData and MotiveData.NewFromInstance(instance.MotiveData) or nil)
  new_instance.CharacterEquipmentData = CharacterEquipmentData.NewFromInstance(instance.CharacterEquipmentData)
  new_instance.ConstellationData = _SP.DeepCopyTable(instance.ConstellationData, {})
  return new_instance
end

function ProfileDisplayCharacterData.NewFromProtocol(protocol_data)
  if nil == protocol_data then
    return nil
  end
  local character_protocol_data = protocol_data.character_data
  if nil == character_protocol_data then
    return nil
  end
  local instance = ProfileDisplayCharacterData.New(character_protocol_data.character_id, character_protocol_data.inst_id)
  if nil == instance or not instance:ParseFromProtocol(protocol_data) then
    return nil
  end
  return instance
end

function ProfileDisplayCharacterData.NewFromBriefProtocol(brief_protocol_data)
  if nil == brief_protocol_data then
    return nil
  end
  local instance = ProfileDisplayCharacterData.New(brief_protocol_data.character_id, brief_protocol_data.inst_id)
  if nil == instance or not instance:ParseFromBriefProtocol(brief_protocol_data) then
    return nil
  end
  return instance
end

function ProfileDisplayCharacterData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
  if self._owner_profile_data then
    self._owner_profile_data:_ClearConstSelf()
  end
end

function ProfileDisplayCharacterData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function ProfileDisplayCharacterData:SetOwnerProfileData(owner_profile_data)
  rawset(self, "_owner_profile_data", owner_profile_data or false)
  self:_ClearConstSelf()
end

function ProfileDisplayCharacterData:ParseFromProtocol(protocol_data)
  if nil == protocol_data or nil == protocol_data.character_data then
    return false
  end
  local character_protocol_data = protocol_data.character_data
  local inst_id = self.CharacterData.inst_id
  if not self.CharacterData:ParseProtocolData(character_protocol_data) then
    return false
  end
  self.CharacterData.inst_id = inst_id
  self.TalentData:Reset(inst_id, character_protocol_data.character_id)
  if nil ~= protocol_data.talent_data then
    for _, node_info in ipairs(protocol_data.talent_data.nodes or {}) do
      self.TalentData:ParseNodeFromProtocol(node_info)
    end
  end
  rawset(self, "MotiveData", nil ~= protocol_data.motive_data and nil ~= protocol_data.motive_data.motive_uniq_id and MotiveData.NewFromProtocol(protocol_data, protocol_data.motive_id) or nil)
  self.CharacterEquipmentData:ParseFromProtocol(protocol_data.equip_data_list, inst_id)
  _SP.SPUtil.ResetTable(self.ConstellationData)
  _SP.CopyTable(nil ~= protocol_data.constellation_data and protocol_data.constellation_data.points or nil, self.ConstellationData)
  self._is_complete = true
  self:_ClearConstSelf()
  return true
end

function ProfileDisplayCharacterData:ParseFromBriefProtocol(brief_protocol_data)
  if nil == brief_protocol_data then
    return false
  end
  local inst_id = brief_protocol_data.inst_id
  local character_id = brief_protocol_data.character_id or self.CharacterData.character_id
  if not self.CharacterData:Reset(character_id, inst_id, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview) then
    return false
  end
  self.CharacterData.level = brief_protocol_data.level or 1
  self.CharacterData.skin_id = brief_protocol_data.skin_id or 0
  self.CharacterData.break_level = CharacterData.GetBreakLevelByCharacterLevel(brief_protocol_data.level)
  self.TalentData:Reset(inst_id, character_id)
  rawset(self, "MotiveData", nil)
  self.CharacterEquipmentData:Reset(inst_id)
  _SP.SPUtil.ResetTable(self.ConstellationData)
  for index = 1, brief_protocol_data.constellation do
    self.ConstellationData[index] = 1
  end
  self._is_complete = false
  self:_ClearConstSelf()
  return true
end

function ProfileDisplayCharacterData:GetInstID()
  return self.CharacterData.inst_id
end

function ProfileDisplayCharacterData:GetCharacterID()
  return self.CharacterData.character_id
end

function ProfileDisplayCharacterData:GetLevel()
  return self.CharacterData.level
end

function ProfileDisplayCharacterData:GetConstellation()
  local constellation = 0
  for index, constellation_id in pairs(self.ConstellationData) do
    if type(index) == "number" and index > constellation and 0 ~= constellation_id then
      constellation = index
    end
  end
  return constellation
end

function ProfileDisplayCharacterData:IsCompleteData()
  return self._is_complete
end

function ProfileDisplayCharacterData:GetDebugString()
  return ProfileDisplayCharacterData.__tostring(self)
end

return ProfileDisplayCharacterData
