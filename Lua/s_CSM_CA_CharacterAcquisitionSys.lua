local s_CSM_CA_CharacterAcquisitionSys = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CA_CharacterAcquisitionSys:OnConstruct()
end

function s_CSM_CA_CharacterAcquisitionSys:OnInitialize()
  self.CharacterAwardData = nil
end

function s_CSM_CA_CharacterAcquisitionSys:OnUnInitialize()
end

function s_CSM_CA_CharacterAcquisitionSys:SetCharacterData(PreciousAwardList)
  self.CharacterAwardData = PreciousAwardList[1]
end

function s_CSM_CA_CharacterAcquisitionSys:GetCharacterData()
  return self.CharacterAwardData
end

return s_CSM_CA_CharacterAcquisitionSys
