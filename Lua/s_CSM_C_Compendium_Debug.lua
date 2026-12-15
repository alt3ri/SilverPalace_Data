local s_CSM_C_Compendium_Debug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ModuleName = "Compendium"

function s_CSM_C_Compendium_Debug:OnConstruct()
end

function s_CSM_C_Compendium_Debug:OnInitialize()
  self:InitializeDebugPanel()
end

function s_CSM_C_Compendium_Debug:OnUnInitialize()
end

function s_CSM_C_Compendium_Debug:InitializeDebugPanel()
  _SP.Logger.Log("s_CSM_C_Compendium_Debug:InitializeDebugPanel DebugModuleName = " .. ModuleName)
  local PrintAllCompendiumDataByTypeButton = {
    ModuleName,
    "\230\137\147\229\141\176\229\175\185\229\186\148\229\155\190\233\137\180\231\177\187\229\158\139\228\184\139\231\154\132\230\137\128\230\156\137\229\155\190\233\137\180\230\149\176\230\141\174, \231\187\147\230\158\156\229\156\168 Log \233\135\140",
    self,
    self.PrintAllCompendiumDataByType,
    {
      {
        type = "input",
        hinttext = "\232\190\147\229\133\165\229\155\190\233\137\180\231\177\187\229\158\139",
        width = 500,
        value = "-1"
      }
    }
  }
  local PrintCompendiumDataByTypeInGroupButton = {
    ModuleName,
    "\230\137\147\229\141\176\229\175\185\229\186\148\229\155\190\233\137\180\231\177\187\229\158\139\228\184\139\231\154\132\230\137\128\230\156\137\229\155\190\233\137\180\230\149\176\230\141\174(\230\140\137\231\187\132), \231\187\147\230\158\156\229\156\168 Log \233\135\140",
    self,
    self.PrintCompendiumDataByTypeInGroup,
    {
      {
        type = "input",
        hinttext = "\232\190\147\229\133\165\229\155\190\233\137\180\231\177\187\229\158\139",
        width = 500,
        value = "-1"
      },
      {
        type = "input",
        hinttext = "\232\190\147\229\133\165\231\187\132 ID",
        width = 500,
        value = "-1"
      }
    }
  }
  local GetCompendiumGroupIdsPanel = {
    ModuleName,
    "\230\137\147\229\141\176\229\155\190\233\137\180\231\187\132",
    self,
    self.GetCompendiumGroupIds,
    {
      {
        type = "input",
        hinttext = "\232\190\147\229\133\165\229\155\190\233\137\180 ID",
        width = 500,
        value = "-1"
      }
    }
  }
  local FindCompendiumEntryDataPanel = {
    ModuleName,
    "\230\159\165\231\156\139\229\155\190\233\137\180\230\149\176\230\141\174",
    self,
    self.FindCompendiumEntryData,
    {
      {
        type = "input",
        hinttext = "\232\190\147\229\133\165\229\155\190\233\137\180 ID",
        width = 500,
        value = "-1"
      }
    }
  }
end

function s_CSM_C_Compendium_Debug:PrintCompendiumDataByTypeInGroup(InCompendiumType, InGroupID)
  local CompendiumType = tonumber(InCompendiumType)
  local GroupId = tonumber(InGroupID)
  if not (CompendiumType and not (CompendiumType <= 0) and GroupId) or GroupId <= 0 then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_Debug:PrintCompendiumDataByTypeInGroup InputData is not a number")
    return
  end
  local CompendiumDataList = self.ParentSubModule:GetCompendiumDataListByTypeAndGroupId(CompendiumType, GroupId)
  local OutputStr = "CompendiumDataList = \n"
  for i, Data in ipairs(CompendiumDataList) do
    OutputStr = OutputStr .. self:CompendiumDataToString(Data)
    if i ~= #CompendiumDataList then
      OutputStr = OutputStr .. [[


]]
    end
  end
  _SP.Logger.Log("s_CSM_C_Compendium_Debug:PrintCompendiumDataByTypeInGroup " .. OutputStr)
end

function s_CSM_C_Compendium_Debug:PrintAllCompendiumDataByType(InputData)
  local CompendiumType = tonumber(InputData)
  if not CompendiumType or CompendiumType <= 0 then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_Debug:PrintAllCompendiumDataByType InputData is not a number")
    return
  end
  local CompendiumDataList = self.ParentSubModule:GetCompendiumDataListByType(CompendiumType)
  local OutputStr = "CompendiumDataList = \n"
  for i, Data in ipairs(CompendiumDataList) do
    OutputStr = OutputStr .. self:CompendiumDataToString(Data)
    if i ~= #CompendiumDataList then
      OutputStr = OutputStr .. [[


]]
    end
  end
  _SP.Logger.Log("s_CSM_C_Compendium_Debug:PrintAllCompendiumDataByType " .. OutputStr)
end

function s_CSM_C_Compendium_Debug:GetCompendiumGroupIds(InputData)
  local CompendiumType = tonumber(InputData)
  if not CompendiumType or CompendiumType <= 0 then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_Debug:GetCompendiumGroupIds InputData is not a number")
    return
  end
  local GroupIds = self.ParentSubModule:GetCompendiumGroupIds(CompendiumType)
  local OutputStr = "GroupIds = "
  for i, GroupId in ipairs(GroupIds) do
    OutputStr = OutputStr .. GroupId
    if i ~= #GroupIds then
      OutputStr = OutputStr .. ", "
    end
  end
  _SP.Logger.Log("s_CSM_C_Compendium_Debug:GetCompendiumGroupIds " .. OutputStr)
end

function s_CSM_C_Compendium_Debug:FindCompendiumEntryData(InputData)
  local CompendiumID = tonumber(InputData)
  if not CompendiumID then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_Debug:FindCompendiumEntryData InputData is not a number")
    return
  end
  local CompendiumData = self.ParentSubModule:FindCompendiumEntryData(CompendiumID)
  if not CompendiumData then
    _SP.Logger.LogWarn("s_CSM_C_Compendium_Debug:FindCompendiumEntryData CompendiumData is nil, CompendiumID = %q", CompendiumID)
    return
  end
  local OutputStr = self:CompendiumDataToString(CompendiumData)
  _SP.Logger.Log("s_CSM_C_Compendium_Debug:FindCompendiumEntryData " .. OutputStr)
end

function s_CSM_C_Compendium_Debug:CompendiumDataToString(Data)
  if not Data then
    return "nil"
  end
  local CompendiumDataStr = {}
  CompendiumDataStr[#CompendiumDataStr + 1] = "[Compendium]\229\155\190\233\137\180ID=" .. Data.CompendiumID
  CompendiumDataStr[#CompendiumDataStr + 1] = "   [Compendium]\229\155\190\233\137\180\231\177\187\229\158\139=" .. Data.CompendiumType
  CompendiumDataStr[#CompendiumDataStr + 1] = "   [Compendium]\232\167\163\233\148\129\231\138\182\230\128\129=" .. Data.State
  CompendiumDataStr[#CompendiumDataStr + 1] = "   [Compendium]\229\155\190\233\137\180\229\134\133\229\174\185ID\229\136\151\232\161\168=" .. table.concat(Data.ContentIds, ", ")
  CompendiumDataStr[#CompendiumDataStr + 1] = "   [Compendium]\229\133\179\232\129\148\229\155\190\233\137\180ID\229\136\151\232\161\168=" .. table.concat(Data.RelatedCompendiumIDs, ", ")
  CompendiumDataStr[#CompendiumDataStr + 1] = "   [Compendium]\230\142\146\229\186\143\229\186\143\229\143\183=" .. Data.Order
  return table.concat(CompendiumDataStr, "\n")
end

return s_CSM_C_Compendium_Debug
