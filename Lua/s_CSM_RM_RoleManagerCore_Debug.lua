local s_CSM_RM_RoleManagerCore_Debug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RM_RoleManagerCore_Debug:OnConstruct(waitingList)
end

function s_CSM_RM_RoleManagerCore_Debug:OnInitialize(waitingList)
end

function s_CSM_RM_RoleManagerCore_Debug:OnActive()
end

function s_CSM_RM_RoleManagerCore_Debug:CreateCharacterList(tCreateCharacterInfo, InElementAttributeInfo)
  _SP.Logger.Log("s_CSM_RM_RoleManagerCore_Debug:CreateCharacterList")
  self:GetSubModuleOtherSystem("CharacterOperatorSystem"):CreateCharacterList(tCreateCharacterInfo, InElementAttributeInfo)
end

function s_CSM_RM_RoleManagerCore_Debug:OnClear(waitingList)
end

function s_CSM_RM_RoleManagerCore_Debug:OnUnInitialize()
end

return s_CSM_RM_RoleManagerCore_Debug
