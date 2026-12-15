local QAGMSubModuleListExtender = {}
local GM_SUBMODULE_PATH = "Module/CommonSubModule/SubModule_GM/SM_Common_GM"
local QAGM_SUBMODULE_PATH = "Module/CommonSubModule/SubModule_QAGM/SM_Common_QAGM"

local function NormalizePath(path)
  return string.gsub(tostring(path or ""), "^/", "")
end

function QAGMSubModuleListExtender.Extend(subModuleList)
  local gmIndex
  for i = 1, #subModuleList do
    local path = NormalizePath(subModuleList[i].SubModulePath)
    if path == QAGM_SUBMODULE_PATH then
      return
    end
    if path == GM_SUBMODULE_PATH then
      gmIndex = i
    end
  end
  if nil ~= gmIndex then
    table.insert(subModuleList, gmIndex, {
      SubModuleName = "QAGMSubModule",
      SubModulePath = QAGM_SUBMODULE_PATH
    })
  end
end

return QAGMSubModuleListExtender
