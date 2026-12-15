local LocalizeReParser = {}
local RichTextUtilConfig = require("Util/RichTextUtil/RichTextUtilConfig")

function LocalizeReParser:OnConstruct()
  self.bIsChangedLanguage = false
  self.LocalizeInfoCache = {}
  self.ScenarioLocalizeInfoCache = {}
  self.LocalizeInfoCacheByControllerID = {}
  self.ScenarioLocalizeInfoCacheByControllerID = {}
  _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
end

function LocalizeReParser:UpdateExistedLocalizeCache(ExistedCache, LocalizeID, LocalizeMark, ...)
  ExistedCache.LocalizeID = LocalizeID
  ExistedCache.LocalizeMark = LocalizeMark
  local NewArgsLength = select("#", ...)
  if 0 == NewArgsLength then
    ExistedCache.Args = nil
    return
  end
  if not ExistedCache.Args then
    ExistedCache.Args = table.pack(...)
    return
  end
  local ExistedCacheArgs = ExistedCache.Args
  for i = 1, NewArgsLength do
    ExistedCacheArgs[i] = select(i, ...)
  end
  for i = NewArgsLength + 1, ExistedCacheArgs.n do
    ExistedCacheArgs[i] = nil
  end
  ExistedCacheArgs.n = NewArgsLength
end

function LocalizeReParser:TryRememberLocalizeText(ViewModelID, FieldName, LocalizeID, LocalizeMark, ...)
  local ExistedCache = self.LocalizeInfoCache[ViewModelID][FieldName]
  if not ExistedCache then
    self.LocalizeInfoCache[ViewModelID][FieldName] = {
      LocalizeID = LocalizeID,
      LocalizeMark = LocalizeMark,
      Args = table.pack(...)
    }
    return
  end
  self:UpdateExistedLocalizeCache(ExistedCache, LocalizeID, LocalizeMark, ...)
end

function LocalizeReParser:TryRememberLocalizeTextInVMLuaBinding(ControllerID, ViewModelID, FieldName, LocalizeID, LocalizeMark, ...)
  if not self.LocalizeInfoCacheByControllerID[ViewModelID] then
    return
  end
  local UniqueFieldName = ControllerID .. FieldName
  local ExistedCache = self.LocalizeInfoCacheByControllerID[ViewModelID][UniqueFieldName]
  if not ExistedCache then
    self.LocalizeInfoCacheByControllerID[ViewModelID][UniqueFieldName] = {
      LocalizeID = LocalizeID,
      LocalizeMark = LocalizeMark,
      FieldName = FieldName,
      ControllerID = ControllerID,
      Args = table.pack(...)
    }
    return
  end
  self:UpdateExistedLocalizeCache(ExistedCache, LocalizeID, LocalizeMark, ...)
end

function LocalizeReParser:TryRememberScenarioLocalizeText(ViewModelName, FieldName, ScenarioID)
  local ExistedCache = self.ScenarioLocalizeInfoCache[ViewModelName][FieldName]
  if not ExistedCache then
    self.ScenarioLocalizeInfoCache[ViewModelName][FieldName] = {ScenarioID = ScenarioID}
    return
  end
  ExistedCache.ScenarioID = ScenarioID
end

function LocalizeReParser:TryRememberScenarioLocalizeTextInVMLuaBinding(ControllerID, ViewModelName, FieldName, ScenarioID)
  local UniqueFieldName = ControllerID .. FieldName
  local ExistedCache = self.ScenarioLocalizeInfoCacheByControllerID[ViewModelName][UniqueFieldName]
  if not ExistedCache then
    self.ScenarioLocalizeInfoCacheByControllerID[ViewModelName][UniqueFieldName] = {
      ScenarioID = ScenarioID,
      ControllerID = ControllerID,
      FieldName = FieldName
    }
    return
  end
  ExistedCache.ScenarioID = ScenarioID
  ExistedCache.ControllerID = ControllerID
  ExistedCache.FieldName = FieldName
end

function LocalizeReParser:OnLanguageChanged()
  self.bIsChangedLanguage = true
  if _SP.UIManager ~= nil and nil ~= _SP.UIManager.RichTextReParser then
    _SP.UIManager.RichTextReParser:OnParserChange(RichTextUtilConfig.ParserType.Localize)
  end
end

function LocalizeReParser:ForgetBindingText(ViewModelID, ControllerID, FieldName)
  local Key = ControllerID and ControllerID .. FieldName
  local Localized = self.LocalizeInfoCacheByControllerID[ViewModelID]
  local Scenario = self.ScenarioLocalizeInfoCacheByControllerID[ViewModelID]
  if Localized and Key then
    Localized[Key] = nil
  end
  if Scenario and Key then
    Scenario[Key] = nil
  end
  if self.LocalizeInfoCache[ViewModelID] then
    self.LocalizeInfoCache[ViewModelID][FieldName] = nil
  end
  if self.ScenarioLocalizeInfoCache[ViewModelID] then
    self.ScenarioLocalizeInfoCache[ViewModelID][FieldName] = nil
  end
end

function LocalizeReParser:RegistViewmodel(ViewModelID)
  self.LocalizeInfoCache[ViewModelID] = self.LocalizeInfoCache[ViewModelID] or {}
  self.ScenarioLocalizeInfoCache[ViewModelID] = self.ScenarioLocalizeInfoCache[ViewModelID] or {}
  self.LocalizeInfoCacheByControllerID[ViewModelID] = self.LocalizeInfoCacheByControllerID[ViewModelID] or {}
  self.ScenarioLocalizeInfoCacheByControllerID[ViewModelID] = self.ScenarioLocalizeInfoCacheByControllerID[ViewModelID] or {}
end

function LocalizeReParser:UnRegistViewmodel(ViewModelID)
  self.LocalizeInfoCache[ViewModelID] = nil
  self.ScenarioLocalizeInfoCache[ViewModelID] = nil
  self.LocalizeInfoCacheByControllerID[ViewModelID] = nil
  self.ScenarioLocalizeInfoCacheByControllerID[ViewModelID] = nil
end

function LocalizeReParser:RequestReLocalize()
  _SP.Logger.Log("LocalizeReParser: RequestReLocalize")
  for ViewModelID, Fields in pairs(self.LocalizeInfoCache) do
    local vm = _SP.UIManager:GetViewModel(ViewModelID)
    if vm then
      for FieldName, TextInfo in pairs(Fields) do
        if TextInfo.Args then
          vm:SetVMLocalize(FieldName, TextInfo.LocalizeID, TextInfo.LocalizeMark, table.unpack(TextInfo.Args, 1, TextInfo.Args.n))
        else
          vm:SetVMLocalize(FieldName, TextInfo.LocalizeID)
        end
      end
    else
      _SP.Logger.LogWarn("ViewModel not found: " .. tostring(ViewModelID))
    end
  end
  for ViewModelID, Fields in pairs(self.ScenarioLocalizeInfoCache) do
    local vm = _SP.UIManager:GetViewModel(ViewModelID)
    if vm then
      for FieldName, TextInfo in pairs(Fields) do
        vm:SetVMScenarioLocalize(FieldName, TextInfo.ScenarioID)
      end
    else
      _SP.Logger.LogWarn("ViewModel not found: " .. tostring(ViewModelID))
    end
  end
  for ViewModelName, Fields in pairs(self.LocalizeInfoCacheByControllerID) do
    local vm = _SP.UIManager:GetViewModel(ViewModelName)
    if vm then
      for UniqueFieldName, TextInfo in pairs(Fields) do
        if TextInfo.Args then
          vm:SetWidgetLuaBindingLocalizedText(TextInfo.ControllerID, TextInfo.FieldName, TextInfo.LocalizeID, TextInfo.LocalizeMark, table.unpack(TextInfo.Args, 1, TextInfo.Args.n))
        else
          vm:SetWidgetLuaBindingLocalizedText(TextInfo.ControllerID, TextInfo.FieldName, TextInfo.LocalizeID)
        end
      end
    else
      _SP.Logger.LogWarn("ViewModel not found: " .. tostring(ViewModelName))
    end
  end
  for ViewModelName, Fields in pairs(self.ScenarioLocalizeInfoCacheByControllerID) do
    local vm = _SP.UIManager:GetViewModel(ViewModelName)
    if vm then
      for UniqueFieldName, TextInfo in pairs(Fields) do
        vm:SetWidgetLuaBindingScenarioLocalized(TextInfo.ControllerID, TextInfo.FieldName, TextInfo.ScenarioID)
      end
    else
      _SP.Logger.LogWarn("ViewModel not found: " .. tostring(ViewModelName))
    end
  end
  self.bIsChangedLanguage = false
end

function LocalizeReParser:RequestReLocalize_ParserToID_GM()
end

function LocalizeReParser:OnCoreTick(DeltaTime)
  if self.bIsChangedLanguage then
    self:RequestReLocalize()
  end
end

return LocalizeReParser
