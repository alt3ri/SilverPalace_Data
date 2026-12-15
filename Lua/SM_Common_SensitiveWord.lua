local SM_Common_SensitiveWord = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SensitiveWord.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SensitiveWord/SMC_Common_SensitiveWord"):New()
SM_Common_SensitiveWord.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_SensitiveWord/SL_Common_SensitiveWord"):New()

function SM_Common_SensitiveWord:OnConstruct(MainModuleConfig)
  self._data_system = self:GetSubModuleSystem("Data")
end

function SM_Common_SensitiveWord:OnInitialize(MainModuleConfig)
end

function SM_Common_SensitiveWord:OnUnInitialize()
end

function SM_Common_SensitiveWord:GetValidCodePointRanges()
  return self._data_system:GetValidCodePointRanges()
end

function SM_Common_SensitiveWord:GetNumberCodePointRanges()
  return self._data_system:GetNumberCodePointRanges()
end

function SM_Common_SensitiveWord:CheckValidWord(text, allow_space)
  local is_valid, text_length = self._data_system:CheckValidWord(text, allow_space)
  return is_valid, text_length
end

function SM_Common_SensitiveWord:GetTextLength(text)
  return self._data_system:GetTextLength(text)
end

function SM_Common_SensitiveWord:GetNumberCharacterCount(text)
  return self._data_system:GetNumberCharacterCount(text)
end

function SM_Common_SensitiveWord:IsNameCheckUnavailableResult(result)
  return self._data_system:IsNameCheckUnavailableResult(result)
end

function SM_Common_SensitiveWord:CheckSensitiveWord(type, text, lua_object, callback)
  self._data_system:CheckSensitiveWord(type, text, lua_object, callback)
end

return SM_Common_SensitiveWord
