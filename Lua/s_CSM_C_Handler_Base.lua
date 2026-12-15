local s_CSM_C_Handler_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_C_Handler_Base:OnConstruct()
end

function s_CSM_C_Handler_Base:OnInitialize()
end

function s_CSM_C_Handler_Base:OnUnInitialize()
end

function s_CSM_C_Handler_Base:InitCompendiumDataList(CompendiumDataList)
end

function s_CSM_C_Handler_Base:GetAllCompendiumIds()
  return {}
end

function s_CSM_C_Handler_Base:HasGroup()
  return false
end

function s_CSM_C_Handler_Base:GetCompendiumIdsByGroupId(GroupId)
  return {}
end

function s_CSM_C_Handler_Base:GetGroupIds()
  return {}
end

function s_CSM_C_Handler_Base:FindGroupIdByCompendiumId(CompendiumId)
  return nil
end

function s_CSM_C_Handler_Base:OnCompendiumStateUpdate(CompendiumIds)
end

return s_CSM_C_Handler_Base
