local s_CSM_FI_FeatureInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FI_FeatureInfo:OnConstruct()
  self.FeatureConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FeatureInfoTable)
end

function s_CSM_FI_FeatureInfo:OnInitialize()
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    self.SystemFunctionControllerHandle = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.FeatureInfo)
  end
end

function s_CSM_FI_FeatureInfo:OnUnInitialize()
  self.FeatureConfig = nil
end

function s_CSM_FI_FeatureInfo:GetFeatureInfo(FeatureID)
  if self.FeatureConfig == nil then
    return nil
  end
  return self:FormatFeatureContent(FeatureID)
end

function s_CSM_FI_FeatureInfo:FormatFeatureContent(FeatureID)
  for _, Info in pairs(self.FeatureConfig) do
    if Info.FeatureKey == FeatureID then
      local FeatureInfo = {}
      FeatureInfo.Title = _SP.MultiLanguageManager:GetLanguageTransData(Info.FeatureTitle)
      FeatureInfo.Content = _SP.MultiLanguageManager:GetLanguageTransData(Info.FeatureContent)
      return FeatureInfo
    end
  end
end

function s_CSM_FI_FeatureInfo:HandleLineBreak(text)
  if text then
    local zeroWidthSpace = "<Blank></>"
    text = string.gsub(text, "\r\n", "\n")
    text = string.gsub(text, [[


]], "\n" .. zeroWidthSpace .. "\n")
    if "\n" == string.sub(text, 1, 1) then
      text = zeroWidthSpace .. text
    end
    if "\n" == string.sub(text, -1) then
      text = text .. zeroWidthSpace
    end
  end
  return text
end

return s_CSM_FI_FeatureInfo
